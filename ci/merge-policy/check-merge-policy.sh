#!/usr/bin/env bash
# pike-platform :: ci/merge-policy/check-merge-policy.sh
#
# The ADR-0011 merge policy: decides whether an app team's PR may merge on
# machine checks alone (non-prod), needs its domain leads (prod), or falls
# back to normal cloud-team review. It only decides; it never merges,
# approves or deploys. How the verdict is enforced (who approves or merges
# for a non-prod PR, how team membership is read) is ADR-0011's open
# decision 3, recorded in ci/merge-policy/README.md.
#
# A PR qualifies only when EVERY changed file:
#   - is a modified or added main.bicep or main.bicepparam directly in a
#     unit folder, workloads/<domain>/<nonprod|prod>/<rg>/. Deletes and
#     renames (decommissioning, ADR-0009), unit.json (scope, mode, stack)
#     and any other file go to normal review;
#   - belongs to a domain in domains.json that is enabled, whose developers
#     team the author is in;
#   - belongs to a unit whose unit.json, unchanged by the PR, says mode
#     "managed", has a stage matching the folder, and names a resource
#     group that isn't one of the domain's protected (shared network and
#     environment) groups;
#   - for main.bicep: declares no Microsoft.Authorization/* resource. RBAC
#     stays inside modules (ADR-0011 section 2);
#   - for main.bicepparam: any `param environment` agrees with the stage.
#   - isn't in a unit generated from a workload request (its main.bicepparam
#     carries the GENERATED marker at base or head): generated units change
#     only through their request.
# All files must be in one domain. Any failure, for any file, means normal
# review for the whole PR: all or nothing, as Tier 1's merge gate does.
#
# Request PRs (decision G2, ADR-0011 section 4, non-prod only). A PR that
# adds or modifies workload requests (workload-requests/<domain>/<w>.json)
# and otherwise only adds or modifies files those requests generate is
# judged by the request engine instead (ci/units/generate-from-request.sh,
# run from this checkout against an extracted copy of head; it reads the
# PR's files as data and never runs them). It qualifies, as nonprod-auto
# only, when:
#   - every request's domain is enabled and the author is in its developers
#     team, and the request renders no prod unit;
#   - every other file is byte-identical to what one of those requests
#     renders, and the engine's --check passes on head (no stale, missing or
#     hand-edited generated file anywhere);
#   - a request's own unit isn't a protected group and doesn't overwrite a
#     hand-written unit;
#   - a generated file in some other unit (a G1 contribution file in a host
#     unit) is judged by its source request: the host must already exist,
#     be managed and non-prod, with its unit.json unchanged.
#   - the engine's onboarding output for a new non-prod unit (its grant
#     instance, modules/iac-deploy-workloads-nonprod-rg-grant/instances/
#     <unit>.bicepparam, and the generated block of
#     ci/units/granted-nonprod-units.txt) qualifies only for approval, not
#     for machine checks alone (decision D1, 2026-11-06): verdict
#     "nonprod-onboarding", one approval from the domains file's
#     onboardingApprovers team. The instance must match the render byte for
#     byte, replace no hand-written instance and grant no protected group;
#     the list may change only inside its generated block.
# Prod request PRs go to normal review: the cloud team still reviews them.
# A request PR with any other file (or a delete or rename) falls back to
# the unit rules above, which send it to normal review.
#
# Usage: check-merge-policy.sh --base <rev> --head <rev> --author <login>
#          --author-teams <slug,slug> [--domains <file>] [--repo-root <dir>]
#          [--engine <generate-from-request.sh>]
# Stdout: {verdict: "nonprod-auto"|"nonprod-onboarding"|"prod-leads"|"normal-review",
#          basis: "units"|"request", domain, leadsTeam, approvers (nonprod-onboarding), reasons: [...],
#          files: [{file, stage, ok, reason}]}
# Exit: 0 with a verdict (normal-review is a valid answer), 1 usage error.

set -euo pipefail

BASE="" HEAD="" AUTHOR="" TEAMS="" DOMAINS="" ROOT="" ENGINE=""
while [ $# -gt 0 ]; do
  case "$1" in
    --base) BASE="${2:-}"; shift 2 ;;
    --head) HEAD="${2:-}"; shift 2 ;;
    --author) AUTHOR="${2:-}"; shift 2 ;;
    --author-teams) TEAMS="${2:-}"; shift 2 ;;
    --domains) DOMAINS="${2:-}"; shift 2 ;;
    --repo-root) ROOT="${2:-}"; shift 2 ;;
    --engine) ENGINE="${2:-}"; shift 2 ;;
    *) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
  esac
done
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="${ROOT:-$(cd "$HERE/../.." && pwd)}"
DOMAINS="${DOMAINS:-$HERE/domains.json}"
# The engine comes from this checkout (main), never from the PR.
ENGINE="${ENGINE:-$HERE/../units/generate-from-request.sh}"
if [ -z "$BASE" ] || [ -z "$HEAD" ] || [ -z "$AUTHOR" ]; then
  echo "::error::Usage: check-merge-policy.sh --base <rev> --head <rev> --author <login> --author-teams <slugs> [--domains <file>] [--repo-root <dir>]" >&2
  exit 1
fi
jq -e '.domains | type == "object"' "$DOMAINS" >/dev/null 2>&1 || { echo "::error::Not a domains file: $DOMAINS" >&2; exit 1; }

git_show() { git -C "$ROOT" show "$1:$2" 2>/dev/null; }
MARKER="// GENERATED by ci/units/generate-from-request.sh"
# A hand-written grant instance deploy-units applies when it changes (O7).
APPLIED_MARKER="// PIPELINE-APPLIED by deploy-units' onboard job"
# Reads whole streams (sed -n 1p, awk) rather than stopping early: under
# pipefail an early exit's SIGPIPE upstream would read as "no".
is_generated() {
  local first
  first=$(git_show "$1" "$2/main.bicepparam" | sed -n 1p || true)
  [[ "$first" == *"$MARKER"* ]]
}
REQUEST_RE='^workload-requests/([^/]+)/([^/]+)\.json$'
INSTANCE_RE='^modules/iac-deploy-workloads-nonprod-rg-grant/instances/([^/]+)\.bicepparam$'
GRANTED='ci/units/granted-nonprod-units.txt'

FILES='[]'
add() { FILES=$(jq -c --arg f "$1" --arg s "$2" --argjson ok "$3" --arg r "$4" --arg d "$5" --argjson o "${6:-false}" \
  '. + [{file: $f, stage: $s, ok: $ok, reason: $r, domain: $d} + (if $o then {onboarding: true} else {} end)]' <<<"$FILES"); }
# A granted-units list without its generated block (awk reads it all).
outside_block() { awk '/^# BEGIN GENERATED/ {skip = 1} !skip {print} /^# END GENERATED/ {skip = 0}'; }

CHANGES=$(git -C "$ROOT" diff --name-status -M "$BASE" "$HEAD")

# Owning team check shared by both rules: prints a failure reason, or nothing.
ownership() {
  local domain="$1" cfg devteam
  cfg=$(jq -c --arg d "$domain" '.domains[$d] // empty' "$DOMAINS")
  if [ -z "$cfg" ] || [ "$(jq -r '.enabled // false' <<<"$cfg")" != "true" ]; then
    echo "Domain '$domain' isn't switched on for app-team authoring (domains.json, ADR-0011 section 7)."; return
  fi
  devteam=$(jq -r '.developers' <<<"$cfg")
  if ! tr ',' '\n' <<<"$TEAMS" | grep -qxF "$devteam"; then
    echo "Author $AUTHOR isn't in $devteam, which owns '$domain'."
  fi
}

unit_rules() {
while IFS=$'\t' read -r status path newpath; do
  [ -n "$status" ] || continue
  case "$status" in
    M|A) ;;
    D) add "$path" "" false "Deletes go through normal review (decommissioning, ADR-0009)." ""; continue ;;
    R*) add "$path -> $newpath" "" false "Renames go through normal review." ""; continue ;;
    *) add "$path" "" false "Change type '$status' goes through normal review." ""; continue ;;
  esac
  if [[ ! "$path" =~ ^workloads/([^/]+)/(nonprod|prod)/([^/]+)/(main\.bicep|main\.bicepparam)$ ]]; then
    if [[ "$path" =~ ^workloads/[^/]+/(nonprod|prod)/[^/]+/unit\.json$ ]]; then
      add "$path" "" false "unit.json sets a unit's scope, mode and stack; changing it is never self-service." ""
    elif [[ "$path" =~ $INSTANCE_RE ]] && [[ "$(git_show "$HEAD" "$path" | sed -n 1p || true)" == *"$APPLIED_MARKER"* ]]; then
      add "$path" "" false "Pipeline-applied grant instance: merging applies it as id-iac-onboard-nonprod, so the cloud team reviews it." ""
    else
      add "$path" "" false "Not a unit's main.bicep or main.bicepparam under workloads/<domain>/<nonprod|prod>/<rg>/." ""
    fi
    continue
  fi
  domain="${BASH_REMATCH[1]}"; stage="${BASH_REMATCH[2]}"; unitdir="workloads/$domain/$stage/${BASH_REMATCH[3]}"; file="${BASH_REMATCH[4]}"

  owner=$(ownership "$domain")
  if [ -n "$owner" ]; then add "$path" "$stage" false "$owner" "$domain"; continue; fi
  cfg=$(jq -c --arg d "$domain" '.domains[$d]' "$DOMAINS")
  devteam=$(jq -r '.developers' <<<"$cfg")

  unit_head=$(git_show "$HEAD" "$unitdir/unit.json" || true)
  unit_base=$(git_show "$BASE" "$unitdir/unit.json" || true)
  if [ -z "$unit_head" ] || ! jq -e . >/dev/null 2>&1 <<<"$unit_head"; then
    add "$path" "$stage" false "No readable unit.json for $unitdir." "$domain"; continue
  fi
  if [ "$unit_head" != "$unit_base" ]; then
    add "$path" "$stage" false "$unitdir is new or its unit.json changed; new units and unit.json changes go through normal review." "$domain"; continue
  fi
  if is_generated "$BASE" "$unitdir" || is_generated "$HEAD" "$unitdir"; then
    add "$path" "$stage" false "$unitdir is generated from a workload request; change the request and regenerate (ADR-0012, G2)." "$domain"; continue
  fi
  if [ "$(jq -r '.mode // empty' <<<"$unit_head")" != "managed" ]; then
    add "$path" "$stage" false "$unitdir isn't mode \"managed\"; adoption units stay with the cloud team." "$domain"; continue
  fi
  if [ "$(jq -r '.stage // empty' <<<"$unit_head")" != "$stage" ]; then
    add "$path" "$stage" false "Folder says '$stage' but unit.json stage is '$(jq -r '.stage // "missing"' <<<"$unit_head")'; refusing to resolve the conflict." "$domain"; continue
  fi
  rg=$(jq -r '.resourceGroup // empty' <<<"$unit_head")
  if jq -e --arg rg "$rg" '(.protectedResourceGroups // []) | index($rg)' >/dev/null <<<"$cfg"; then
    add "$path" "$stage" false "$rg is one of '$domain''s shared network and environment groups, which stay with the cloud team." "$domain"; continue
  fi

  content=$(git_show "$HEAD" "$path" || true)
  if [ "$file" = "main.bicep" ]; then
    if grep -qE "^[[:space:]]*resource[[:space:]]+[A-Za-z0-9_]+[[:space:]]+'Microsoft\.Authorization/" <<<"$content"; then
      add "$path" "$stage" false "Declares a Microsoft.Authorization resource; role assignments stay inside modules (ADR-0011 section 2)." "$domain"; continue
    fi
  else
    env=$(grep -oE "^param environment[[:space:]]*=[[:space:]]*'[a-zA-Z-]+'" <<<"$content" | sed -E "s/.*'([a-zA-Z-]+)'/\1/" | head -1 || true)
    if [ -n "$env" ]; then
      if { [ "$stage" = "prod" ] && [ "$env" != "prod" ]; } || { [ "$stage" = "nonprod" ] && [ "$env" = "prod" ]; }; then
        add "$path" "$stage" false "Stage '$stage' but param environment = '$env'; refusing to resolve the conflict." "$domain"; continue
      fi
    fi
  fi
  add "$path" "$stage" true "Managed unit in '$domain' ($stage), owned by $devteam." "$domain"
done <<<"$CHANGES"
}

# The request rule (G2). Returns 1, with FALLBACK saying why, when the PR
# isn't a request PR, so the unit rules judge it instead.
FALLBACK="" CHECK_PROBLEMS='[]'
request_rules() {
  local status path newpath req_paths="" others="" n=0
  while IFS=$'\t' read -r status path newpath; do
    [ -n "$status" ] || continue
    if [[ "$path" =~ $REQUEST_RE ]] && { [ "$status" = M ] || [ "$status" = A ]; }; then
      req_paths="$req_paths$path"$'\n'
    else
      case "$status" in M|A) others="$others$path"$'\n' ;; *) FALLBACK="it also deletes or renames $path." ;; esac
    fi
  done <<<"$CHANGES"
  [ -n "$req_paths" ] || return 1
  [ -z "$FALLBACK" ] || return 1

  # Head as plain files for the engine. git archive only reads objects.
  WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT
  mkdir -p "$WORK/tree"
  git -C "$ROOT" archive "$HEAD" | tar -x -C "$WORK/tree"

  # What each request renders: "<generated path>\t<request>\t<output dir>".
  local rendered="$WORK/rendered.tsv" out report rc reason req_problems=""
  : >"$rendered"
  while IFS= read -r path; do
    [ -n "$path" ] || continue
    n=$((n + 1)); out="$WORK/out$n"
    rc=0; report=$(bash "$ENGINE" "$WORK/tree/$path" --root "$WORK/tree" --out "$out" 2>/dev/null) || rc=$?
    if [ "$rc" -ne 0 ]; then
      reason=$(jq -r '(.problems // []) | join(" ")' <<<"$report" 2>/dev/null || true)
      req_problems="$req_problems$path"$'\t'"${reason:-the engine failed (exit $rc).}"$'\n'
      continue
    fi
    [ -d "$out" ] && (cd "$out" && find . -type f | sed 's|^\./||' | sort) | while IFS= read -r g; do
      printf '%s\t%s\t%s\n' "$g" "$path" "$out"
    done >>"$rendered"
  done <<<"$req_paths"

  while IFS= read -r path; do
    [ -n "$path" ] || continue
    # With a request that doesn't render, unmatched files stay here so the
    # verdict carries the engine's reason.
    if [ -z "$req_problems" ] && ! awk -F'\t' -v p="$path" '$1 == p {f = 1} END {exit !f}' "$rendered"; then
      FALLBACK="$path isn't generated by a request in this PR."; return 1
    fi
  done <<<"$others"

  rc=0; report=$(bash "$ENGINE" --check --root "$WORK/tree" 2>/dev/null) || rc=$?
  if [ "$rc" -ne 0 ]; then
    CHECK_PROBLEMS=$(jq -c '[(.problems // [])[] | "engine --check: \(.)"]' <<<"$report" 2>/dev/null || true)
    [ "${CHECK_PROBLEMS:-[]}" != "[]" ] || CHECK_PROBLEMS="[\"engine --check failed (exit $rc).\"]"
  fi

  local domain stage owner unitdir unit_head unit_base cfg rg src outdir
  while IFS= read -r path; do
    [ -n "$path" ] || continue
    [[ "$path" =~ $REQUEST_RE ]]; domain="${BASH_REMATCH[1]}"
    reason=$(awk -F'\t' -v p="$path" '$1 == p {print $2}' <<<"$req_problems")
    owner=$(ownership "$domain")
    if [ -n "$owner" ]; then add "$path" "" false "$owner" "$domain"
    elif [ -n "$reason" ]; then add "$path" "" false "The engine can't render it: $reason" "$domain"
    elif awk -F'\t' -v p="$path" '$2 == p && $1 ~ /^workloads\/[^\/]+\/prod\// {f = 1} END {exit !f}' "$rendered"; then
      add "$path" "prod" false "The request renders prod units; prod request PRs need cloud-team review (G2: non-prod only)." "$domain"
    else
      add "$path" "nonprod" true "Workload request in '$domain', rendered by the engine." "$domain"
    fi
  done <<<"$req_paths"

  while IFS= read -r path; do
    [ -n "$path" ] || continue
    src=$(awk -F'\t' -v p="$path" '$1 == p {print $2; exit}' "$rendered")
    outdir=$(awk -F'\t' -v p="$path" '$1 == p {print $3; exit}' "$rendered")
    if [ -z "$src" ]; then
      add "$path" "" false "Not proven: a request in this PR doesn't render." ""; continue
    fi
    [[ "$src" =~ $REQUEST_RE ]]; domain="${BASH_REMATCH[1]}"
    cfg=$(jq -c --arg d "$domain" '.domains[$d] // {}' "$DOMAINS")
    if [[ "$path" =~ $INSTANCE_RE ]]; then
      # The pipeline's grant on a new non-prod unit: approval, not auto.
      if ! cmp -s "$WORK/tree/$path" "$outdir/$path"; then
        add "$path" "nonprod" false "Doesn't match what $src renders (hand-edited or stale)." "$domain"; continue
      fi
      if git_show "$BASE" "$path" >/dev/null && [[ "$(git_show "$BASE" "$path" | sed -n 1p || true)" != *"$MARKER"* ]]; then
        add "$path" "nonprod" false "Replaces a hand-written grant instance; converting it to a request goes through normal review." "$domain"; continue
      fi
      rg=$(sed -nE "s/^param appResourceGroupName = '([^']+)'.*/\1/p" "$WORK/tree/$path" | head -1)
      if [ -z "$rg" ] || jq -e --arg rg "$rg" '(.protectedResourceGroups // []) | index($rg)' >/dev/null <<<"$cfg"; then
        add "$path" "nonprod" false "Grants ${rg:-no resource group}, one of '$domain''s shared network and environment groups, which stay with the cloud team." "$domain"; continue
      fi
      add "$path" "nonprod" true "Grant instance for $rg rendered by $src, matching the engine: needs onboarding approval." "$domain" true
      continue
    fi
    if [ "$path" = "$GRANTED" ]; then
      if ! cmp -s "$WORK/tree/$path" "$outdir/$path"; then
        add "$path" "nonprod" false "Its generated block doesn't match what the requests render." "$domain"; continue
      fi
      if [ "$(git_show "$BASE" "$path" | outside_block || true)" != "$(outside_block <"$WORK/tree/$path")" ]; then
        add "$path" "nonprod" false "Changes hand-granted lines outside the generated block; those go through normal review." "$domain"; continue
      fi
      add "$path" "nonprod" true "Generated block rendered by the requests: needs onboarding approval." "$domain" true
      continue
    fi
    if [[ ! "$path" =~ ^workloads/[^/]+/(nonprod|prod)/[^/]+/ ]]; then
      add "$path" "" false "Generated outside a unit folder." "$domain"; continue
    fi
    stage="${BASH_REMATCH[1]}"; unitdir="${path%/*}"
    if [ "$stage" = "prod" ]; then
      add "$path" "$stage" false "Generated into a prod unit; prod request PRs need cloud-team review (G2: non-prod only)." "$domain"; continue
    fi
    if ! cmp -s "$WORK/tree/$path" "$outdir/$path"; then
      add "$path" "$stage" false "Doesn't match what $src renders (hand-edited or stale)." "$domain"; continue
    fi
    if [ -f "$outdir/$unitdir/unit.json" ]; then
      # The request's own unit.
      if git_show "$BASE" "$unitdir/main.bicepparam" >/dev/null && ! is_generated "$BASE" "$unitdir"; then
        add "$path" "$stage" false "$unitdir is a hand-written unit; converting it to a request goes through normal review." "$domain"; continue
      fi
      rg=$(jq -r '.resourceGroup // empty' "$outdir/$unitdir/unit.json")
      if jq -e --arg rg "$rg" '(.protectedResourceGroups // []) | index($rg)' >/dev/null <<<"$cfg"; then
        add "$path" "$stage" false "$rg is one of '$domain''s shared network and environment groups, which stay with the cloud team." "$domain"; continue
      fi
      add "$path" "$stage" true "Generated by $src, matching the engine." "$domain"
    else
      # A contribution file in a host unit, judged by its source request.
      unit_head=$(git_show "$HEAD" "$unitdir/unit.json" || true)
      unit_base=$(git_show "$BASE" "$unitdir/unit.json" || true)
      if [ -z "$unit_base" ] || [ "$unit_head" != "$unit_base" ]; then
        add "$path" "$stage" false "Host unit $unitdir is new or its unit.json changed." "$domain"; continue
      fi
      if [ "$(jq -r '.mode // empty' <<<"$unit_head" 2>/dev/null)" != "managed" ] || [ "$(jq -r '.stage // empty' <<<"$unit_head" 2>/dev/null)" != "$stage" ]; then
        add "$path" "$stage" false "Host unit $unitdir isn't a managed $stage unit." "$domain"; continue
      fi
      add "$path" "$stage" true "Contribution to $unitdir generated by $src, matching the engine." "$domain"
    fi
  done <<<"$others"
  return 0
}

BASIS=request
if ! request_rules; then
  BASIS=units FILES='[]'
  unit_rules
fi

jq -n --argjson files "$FILES" --argjson domains "$(jq -c '.domains' "$DOMAINS")" \
  --arg approvers "$(jq -r '.onboardingApprovers // empty' "$DOMAINS")" \
  --arg basis "$BASIS" --arg fallback "$FALLBACK" --argjson check "$CHECK_PROBLEMS" '
  ($files | map(.domain) | map(select(. != "")) | unique) as $ds
  | ([ $files[] | select(.ok | not) | "\(.file): \(.reason)" ]
     + $check
     + (if ($files | length) == 0 then ["The PR changes no files."] else [] end)
     + (if ($ds | length) > 1 then ["The PR spans domains (\($ds | join(", "))); one domain per PR."] else [] end)) as $reasons
  | (if $fallback != "" then ["Not judged as a request PR (G2): \($fallback)"] else [] end) as $note
  | if ($reasons | length) > 0 then
      {verdict: "normal-review", basis: $basis, domain: null, leadsTeam: null, reasons: ($note + $reasons), files: $files}
    elif $basis == "request" and any($files[]; .stage == "prod") then
      {verdict: "normal-review", basis: $basis, domain: null, leadsTeam: null, reasons: ["Prod request PRs need cloud-team review (G2: non-prod only)."], files: $files}
    elif $basis == "request" and any($files[]; .onboarding) and $approvers == "" then
      {verdict: "normal-review", basis: $basis, domain: null, leadsTeam: null, reasons: ["The request renders onboarding for a new unit, and the domains file names no onboardingApprovers team."], files: $files}
    elif $basis == "request" and any($files[]; .onboarding) then
      {verdict: "nonprod-onboarding", basis: $basis, domain: $ds[0], leadsTeam: null, approvers: $approvers, reasons: ["Non-prod workload request and exactly the files the engine renders from it, owned by the author'"'"'s team, including onboarding for a new unit (its resource group and the pipeline'"'"'s grant): one approval from \($approvers) plus every required check (D1: rendered grants are approved, not auto-merged)."], files: $files}
    elif $basis == "request" then
      {verdict: "nonprod-auto", basis: $basis, domain: $ds[0], leadsTeam: null, reasons: ["Non-prod workload request and exactly the files the engine renders from it, owned by the author'"'"'s team: machine checks alone may merge it."], files: $files}
    elif any($files[]; .stage == "prod") then
      {verdict: "prod-leads", basis: $basis, domain: $ds[0], leadsTeam: $domains[$ds[0]].leads, reasons: ["Prod change in \($ds[0]): one approval from \($domains[$ds[0]].leads) plus every required check."], files: $files}
    else
      {verdict: "nonprod-auto", basis: $basis, domain: $ds[0], leadsTeam: null, reasons: ["Non-prod managed units only, all owned by the author'"'"'s team: machine checks alone may merge it."], files: $files}
    end'

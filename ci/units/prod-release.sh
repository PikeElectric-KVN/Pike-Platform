#!/usr/bin/env bash
# pike-platform :: ci/units/prod-release.sh
#
# The prod release steps of deploy-prod.yml (plan PS-3, Joel 2026-11-11:
# prod deploys only through the pipeline, from a `prod/YYYY.MM.DD-N` git tag
# on a commit already on main). No Azure access; git and jq only.
#
#   --check-tag <tag>        refuses a tag whose name isn't prod/YYYY.MM.DD-N
#       or whose commit isn't an ancestor of --main (default origin/main; the
#       caller fetches it first). Prints the tag's commit SHA.
#   --previous <tag>         the tag this release diffs from: the highest
#       prod/ tag, in version order, below <tag> that --deployed (one ref per
#       line: the refs of successful `prod` environment deployments) lists.
#       A tag whose deploy failed, was rejected or never ran isn't a base:
#       diffing from it would drop its changes from prod for good. Prints
#       nothing when there is none: the first-ever release.
#   --affected               affected-units.sh output for this release:
#       with --base <tag>, the units changed between that tag and HEAD, plus
#       every unit --held named at <tag> and no longer names (released from
#       the hold: its changes waited, so it deploys now); with no --base
#       (first-ever release), every unit named in --granted.
#   --filter <deploy-plan.json>  keeps only the prod wave, and in it only
#       the units --granted names and --held doesn't; everything else is
#       listed as skipped with the reason. Needs --units (deploy-plan.sh
#       --units-out), --plan-out and --units-out; --markdown appends the
#       release plan.
#   --commits                the commits whose pull requests' what-if:allow-
#       labels carry forward to the re-check: every commit in --base..HEAD,
#       or with no --base, the commits that touched the --units' folders.
#
# --granted is ci/units/granted-prod-units.txt: one unit name per line,
# '#' comments and blank lines ignored. A missing file is treated as empty
# (nothing is granted, so nothing deploys), and a ::warning:: says so.
#
# --held is ci/units/held-prod-units.txt (Joel, 2026-11-20): granted units
# a release must not deploy yet (an app that isn't prod-ready), in the same
# format. A held unit is skipped and listed as held; its changes aren't
# lost, because taking it off the list counts as changing it, so the first
# release after that deploys it (--affected). A missing file holds nothing.
#
# Usage: prod-release.sh --check-tag <tag> [--main <ref>] [--root <repo>]
#        prod-release.sh --previous <tag> --deployed <file> [--root <repo>]
#        prod-release.sh --affected [--base <tag>] --granted <file> [--held <file>] [--root <repo>]
#        prod-release.sh --filter <deploy-plan.json> --units <deploy-units.json> --granted <file>
#                        [--held <file>] --plan-out <file> --units-out <file> [--markdown <file>]
#        prod-release.sh --commits [--base <tag>] --units <deploy-units.json> [--root <repo>]
# Exit: 0 ok, 1 usage error or a refused tag.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
TAG_PATTERN='^prod/[0-9]{4}\.[0-9]{2}\.[0-9]{2}-[0-9]+$'
MODE="" ARG="" MAIN="origin/main" DEPLOYED="" BASE="" GRANTED="" HELD="" UNITS=""
PLAN_OUT="" UNITS_OUT="" MARKDOWN="/dev/null"

while [ $# -gt 0 ]; do
  case "$1" in
    --check-tag|--previous|--filter) MODE="${1#--}"; ARG="${2:-}"; shift 2 ;;
    --affected|--commits) MODE="${1#--}"; shift ;;
    --main) MAIN="${2:-}"; shift 2 ;;
    --deployed) DEPLOYED="${2:-}"; shift 2 ;;
    --base) BASE="${2:-}"; shift 2 ;;
    --granted) GRANTED="${2:-}"; shift 2 ;;
    --held) HELD="${2:-}"; shift 2 ;;
    --units) UNITS="${2:-}"; shift 2 ;;
    --plan-out) PLAN_OUT="${2:-}"; shift 2 ;;
    --units-out) UNITS_OUT="${2:-}"; shift 2 ;;
    --markdown) MARKDOWN="${2:-}"; shift 2 ;;
    --root) ROOT="$(cd "${2:-}" && pwd)"; shift 2 ;;
    *) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
  esac
done

WORK="$(mktemp -d)"
# Fail closed: under bash 3.2 a fatal error in a script with an EXIT trap
# exits 0. COMPLETED is set only at the very end.
COMPLETED=""
# shellcheck disable=SC2329  # invoked by the EXIT trap
on_exit() {
  local rc=$?
  rm -rf "$WORK"
  if [ -z "$COMPLETED" ] && [ "$rc" -eq 0 ]; then
    echo "::error::prod-release aborted before finishing; treating as a failure" >&2
    rc=1
  fi
  exit "$rc"
}
trap on_exit EXIT

# The granted unit names, one per line, without comments or blanks.
granted_names() {
  if [ -z "$GRANTED" ] || [ ! -f "$GRANTED" ]; then
    echo "::warning::${GRANTED:-granted-prod-units.txt} doesn't exist yet: treating it as empty, so no prod unit deploys." >&2
    return 0
  fi
  sed -e 's/#.*//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' "$GRANTED" | grep -v '^$' || true
}

# Unit names in a list file's text (stdin), without comments or blanks.
list_names() {
  sed -e 's/#.*//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' | grep -v '^$' || true
}

# The held unit names now, from --held. A missing file holds nothing.
held_names() {
  if [ -n "$HELD" ] && [ -f "$HELD" ]; then list_names < "$HELD"; fi
}

case "$MODE" in
  check-tag)
    if ! printf '%s\n' "$ARG" | grep -Eq "$TAG_PATTERN"; then
      echo "::error::Tag '$ARG' isn't prod/YYYY.MM.DD-N (for example prod/2026.11.12-1). Nothing deploys." >&2
      exit 1
    fi
    sha="$(git -C "$ROOT" rev-parse --verify --quiet "refs/tags/$ARG^{commit}")" || {
      echo "::error::Tag '$ARG' doesn't exist in this checkout." >&2; exit 1; }
    git -C "$ROOT" rev-parse --verify --quiet "$MAIN^{commit}" >/dev/null || {
      echo "::error::$MAIN doesn't exist in this checkout; fetch it before checking the tag." >&2; exit 1; }
    if ! git -C "$ROOT" merge-base --is-ancestor "$sha" "$MAIN"; then
      echo "::error::Tag '$ARG' points at $sha, which isn't on main. Only a commit that's already merged to main can go to prod." >&2
      exit 1
    fi
    echo "$sha"
    ;;

  previous)
    [ -n "$DEPLOYED" ] && [ -f "$DEPLOYED" ] || { echo "::error::--previous needs --deployed <file>" >&2; exit 1; }
    sed -e 's#^refs/tags/##' "$DEPLOYED" | grep -E "$TAG_PATTERN" | grep -vxF "$ARG" | sort -u > "$WORK/deployed" || true
    # Version order (sort -V), so prod/2026.11.12-10 sorts after -9. Keep the
    # deployed tags that sort before this one, and take the last.
    { cat "$WORK/deployed"; echo "$ARG"; } | sort -V | awk -v t="$ARG" '$0 == t { exit } { prev = $0 } END { if (prev != "") print prev }'
    ;;

  affected)
    if [ -n "$BASE" ]; then
      # Units the base held and HEAD doesn't: released from the hold, so
      # they deploy now with everything that waited (their unit.json counts
      # as changed). The base's list is read from git at that tag, at the
      # same path as --held, relative to the repo root.
      : > "$WORK/released"
      if [ -n "$HELD" ]; then
        rel="$(cd "$(dirname "$HELD")" && pwd)/$(basename "$HELD")"
        rel="${rel#"$ROOT"/}"
        git -C "$ROOT" show "$BASE:$rel" 2>/dev/null | list_names | sort -u > "$WORK/held-base" || true
        held_names | sort -u > "$WORK/held-head"
        comm -23 "$WORK/held-base" "$WORK/held-head" > "$WORK/released"
      fi
      if [ -s "$WORK/released" ]; then
        git -C "$ROOT" diff --name-only "$BASE"...HEAD > "$WORK/changed"
        PIKE_REPO_ROOT="$ROOT" bash "$HERE/validate-units.sh" --json 2>/dev/null \
          | jq -r --rawfile names "$WORK/released" '
              ($names | split("\n") | map(select(length > 0))) as $n
              | .[] | select(.name as $x | any($n[]; . == $x)) | "\(.path)/unit.json"' >> "$WORK/changed"
        PIKE_REPO_ROOT="$ROOT" bash "$HERE/affected-units.sh" --changed "$WORK/changed"
      else
        PIKE_REPO_ROOT="$ROOT" bash "$HERE/affected-units.sh" --base "$BASE"
      fi
    else
      # First-ever release: every granted unit, as if its unit.json changed.
      granted_names > "$WORK/names"
      PIKE_REPO_ROOT="$ROOT" bash "$HERE/validate-units.sh" --json 2>/dev/null \
        | jq -r --rawfile names "$WORK/names" '
            ($names | split("\n") | map(select(length > 0))) as $n
            | .[] | select(.name as $x | any($n[]; . == $x)) | "\(.path)/unit.json"' > "$WORK/changed"
      PIKE_REPO_ROOT="$ROOT" bash "$HERE/affected-units.sh" --changed "$WORK/changed"
    fi
    ;;

  filter)
    [ -f "$ARG" ] && [ -f "$UNITS" ] && [ -n "$PLAN_OUT" ] && [ -n "$UNITS_OUT" ] || {
      echo "::error::--filter needs <deploy-plan.json>, --units, --plan-out and --units-out" >&2; exit 1; }
    granted_names > "$WORK/names"
    held_names > "$WORK/held"
    jq --rawfile names "$WORK/names" --rawfile held "$WORK/held" '
      ($names | split("\n") | map(select(length > 0))) as $g
      | ($held | split("\n") | map(select(length > 0))) as $h
      | def granted: .name as $x | any($g[]; . == $x);
      def held: .name as $x | any($h[]; . == $x);
      ([ .waves[] | select(.stage == "prod") | .units[] ]) as $prod
      | .mode = "prod-release"
      | .skipped = (.skipped
          + [ .waves[] | select(.stage != "prod") as $w | $w.units[]
              | {name, path, reason: "\($w.stage) stage: deploy-units.yml deploys it on merge to main"} ]
          + [ $prod[] | select(granted | not)
              | {name, path, reason: "not on ci/units/granted-prod-units.txt: id-iac-deploy-workloads-prod has no grant on its resource group yet"} ]
          + [ $prod[] | select(granted and held)
              | {name, path, reason: "held (ci/units/held-prod-units.txt): not deployed until it comes off the list; the release that takes it off deploys it"} ])
      | .waves = [ .waves[] | select(.stage == "prod") | .units |= map(select(granted and (held | not))) | select(.units | length > 0) | .order = 1 ]
      | .deployCount = ([ .waves[].units[] ] | length)
    ' "$ARG" > "$PLAN_OUT"
    jq --slurpfile plan "$PLAN_OUT" '
      ([ $plan[0].waves[].units[].path ]) as $keep
      | .units |= [ .[] | select(.path as $p | any($keep[]; . == $p)) ]
    ' "$UNITS" > "$UNITS_OUT"
    jq -r '
      "### Prod release plan: \(.deployCount) unit(s) to deploy",
      "",
      (if .deployCount == 0 then "No granted prod unit changed in this release." else
        (.waves[].units | to_entries[] | "\(.key + 1). `\(.value.path)`: `\(.value.command)`") end),
      "",
      (if (.skipped | length) > 0 then "<details><summary>Not deployed by this release (\(.skipped | length))</summary>\n",
        (.skipped[] | "- `\(.path)`: \(.reason)"), "\n</details>" else empty end)
    ' "$PLAN_OUT" >> "$MARKDOWN"
    ;;

  commits)
    [ -f "$UNITS" ] || { echo "::error::--commits needs --units <deploy-units.json>" >&2; exit 1; }
    if [ -n "$BASE" ]; then
      git -C "$ROOT" rev-list "$BASE..HEAD"
    else
      jq -r '.units[].path' "$UNITS" > "$WORK/paths"
      if [ -s "$WORK/paths" ]; then
        # shellcheck disable=SC2046  # one pathspec per unit folder; paths have no spaces
        git -C "$ROOT" rev-list HEAD -- $(cat "$WORK/paths")
      fi
    fi
    ;;

  *)
    echo "::error::Pass one of --check-tag, --previous, --affected, --filter or --commits" >&2
    exit 1
    ;;
esac

COMPLETED=1

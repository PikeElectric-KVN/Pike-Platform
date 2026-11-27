#!/usr/bin/env bash
# pike-platform :: ci/units/affected-units.sh
#
# Answers "which deployment units does this change affect?" (ADR-0007 §4), so
# CI previews and deploys only those, not the whole tenant. A unit is
# affected when:
#
#   changed      a file inside its folder changed
#   module       a .bicep file it depends on changed. Followed transitively:
#                module -> composing module -> ... -> the unit's main.bicepparam,
#                using ci/units/bicep-impact.sh (the same consumer walk the AI
#                Development Factory uses). A data file a .bicep file
#                compiles in with loadJsonContent (and the other load*
#                functions), such as a golden-path catalog.json, counts as
#                a dependency too, and the walk starts from its loaders.
#   dependency   the unit.json of a unit it dependsOn changed
#   global       a file that can change every unit's what-if or verdict
#                changed (bicepconfig.json, the gate or unit-selection
#                tooling itself; not docs, tests, fixtures, ps-rule.yaml or
#                the scaffolding and deploy-plan scripts). Global matches
#                are for preview only; the deploy phase ignores them.
#   static       ps-rule.yaml changed: every unit is re-checked by lint and
#                PSRule (staticOnly: true) but not previewed or deployed.
#
# The output flags wideBlastRadius when more than --threshold units would
# deploy, or any landing-zone/ unit would, so reviewers see the size of a
# change before approving it. It never hides or drops units to stay under
# the threshold.
#
# Usage:
#   affected-units.sh --base <git-ref> [--threshold N]
#   affected-units.sh --changed <file-with-one-path-per-line> [--threshold N]
# Env:
#   PIKE_REPO_ROOT   tree to scan (default: this checkout). Tests use a fixture.
# Stdout: JSON (see the final jq below). Exit: 0 ok, 1 usage/validation error.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
ROOT="$(cd "${PIKE_REPO_ROOT:-$HERE/../..}" && pwd -P)"
export PIKE_REPO_ROOT="$ROOT"

BASE=""
CHANGED_FILE=""
THRESHOLD=10

while [ $# -gt 0 ]; do
  case "$1" in
    --base) BASE="${2:-}"; shift 2 ;;
    --changed) CHANGED_FILE="${2:-}"; shift 2 ;;
    --threshold) THRESHOLD="${2:-}"; shift 2 ;;
    *) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
  esac
done

if { [ -n "$BASE" ] && [ -n "$CHANGED_FILE" ]; } || { [ -z "$BASE" ] && [ -z "$CHANGED_FILE" ]; }; then
  echo "::error::Pass exactly one of --base <git-ref> or --changed <file>" >&2
  exit 1
fi
case "$THRESHOLD" in ''|*[!0-9]*) echo "::error::--threshold must be a number" >&2; exit 1 ;; esac

WORK="$(mktemp -d)"
# Fail closed (found 2026-09-27): under bash 3.2, the default on macOS, a
# fatal error such as an unbound variable in a script with an EXIT trap
# exits 0, so a crash looks like success. COMPLETED is set only at the
# very end; exiting without it is always a failure.
COMPLETED=""
# shellcheck disable=SC2329  # invoked by the EXIT trap
on_exit() {
  local rc=$?
  rm -rf "$WORK"
  if [ -z "$COMPLETED" ] && [ "$rc" -eq 0 ]; then
    echo "::error::affected-units aborted before finishing; treating as a failure" >&2
    rc=1
  fi
  exit "$rc"
}
trap on_exit EXIT

if [ -n "$BASE" ]; then
  # Three-dot: what this branch changed since it diverged from base, not
  # whatever else landed on base meanwhile.
  git -C "$ROOT" diff --name-only "$BASE"...HEAD > "$WORK/changed"
else
  [ -f "$CHANGED_FILE" ] || { echo "::error::No such file: $CHANGED_FILE" >&2; exit 1; }
  grep -v '^[[:space:]]*$' "$CHANGED_FILE" > "$WORK/changed" || true
fi

# Invalid units fail here on purpose: we can't compute a trustworthy blast
# radius from manifests we can't read.
if ! bash "$HERE/validate-units.sh" --json > "$WORK/units.json"; then
  echo "::error::unit validation failed; fix the errors above before affected units can be computed" >&2
  exit 1
fi

REASONS="$WORK/reasons.tsv"   # <unit path>\t<reason>
: > "$REASONS"

GLOBAL="false"
: > "$WORK/global-files"
while IFS= read -r f; do
  case "$f" in
    ps-rule.yaml)
      # Static-checks trigger, not global (ADR-0007 §4, amended
      # 2026-10-30). It configures PSRule, so every unit is re-checked by
      # PSRule (and listed), but it can't change any unit's what-if output
      # or verdict, so none is previewed. Found 2026-10-29: a one-line
      # waiver here forced a 617-unit preview (56 min) for a 2-unit PR,
      # and unrelated portal drift in one of the other 615 units blocked
      # it.
      jq -r --arg f "$f" '.[] | "\(.path)\tstatic: \($f)"' "$WORK/units.json" >> "$REASONS"
      ;;
    # (In a case pattern `*` also matches `/`, so these cover every depth.)
    ci/*.md|ci/*.tests.ps1|ci/*/fixtures/*)
      # Not a trigger at all: docs, Pester tests and their fixtures are
      # exercised by their own test jobs, not by previewing live Azure.
      # In the 60 days to 2026-10-30 these were touched in more ci/ changes
      # than any other kind of file.
      ;;
    ci/units/granted-nonprod-units.txt|ci/units/granted-prod-units.txt|ci/units/generate-from-request.sh|ci/units/scaffold-adoption.sh|ci/units/lib/scaffold-bicep.jq|ci/units/lib/export-curation.jq|ci/units/deploy-plan.sh|ci/units/lib/deploy-plan.jq|ci/units/lint-targets.sh|ci/units/request-from-dispatch.sh|ci/units/onboard-units.sh|ci/units/deploy-base.sh|ci/units/prod-release.sh|ci/units/job-triggers.sh|ci/units/run-job.sh)
      # Not global either: none of these feed unit selection or the
      # what-if gate. granted-nonprod-units.txt and the deploy-plan pair
      # are read only by deploy-units.yml's deploy job (found 2026-10-01:
      # a one-line allowlist addition triggered a 330-of-330 preview), and
      # granted-prod-units.txt only by deploy-prod.yml.
      # The scaffold-adoption trio only generates the first draft of a new
      # unit, and that unit's own files then make it affected as usual.
      # lint-targets.sh only picks which affected units lint compiles.
      # The rest run in other workflows and never in the what-if job:
      # request-from-dispatch.sh (workload-request-pr), onboard-units.sh and
      # deploy-base.sh (deploy-units), prod-release.sh (deploy-prod). Found
      # 2026-11-16: #470 touched request-from-dispatch.sh, and the gate
      # previewed all 620 units for 38 minutes.
      # job-triggers.sh (ADR-0013) previews and applies the registered job
      # triggers of units that are affected anyway; it never changes which
      # units are previewed or a what-if verdict. run-job.sh runs only in
      # run-job.yml.
      ;;
    bicepconfig.json|ci/units/*|ci/what-if-gate/*)
      # What's left changes compilation (bicepconfig.json), unit discovery
      # and validation, or how what-if results are judged (noise.json,
      # evaluate-what-if.sh, run-gate.sh): a change here can alter the
      # verdict for any unit, so every unit is previewed.
      GLOBAL="true"
      echo "$f" >> "$WORK/global-files"
      jq -r --arg f "$f" '.[] | "\(.path)\tglobal: \($f)"' "$WORK/units.json" >> "$REASONS"
      ;;
  esac
done < "$WORK/changed"

# changed: a file inside the unit's folder.
jq -r --rawfile changed "$WORK/changed" '
  ($changed | split("\n") | map(select(length > 0))) as $files
  | .[] as $u | $files[] | select(startswith($u.path + "/")) | "\($u.path)\tchanged: \(.)"
' "$WORK/units.json" >> "$REASONS"

# dependency: a changed unit.json -> the units that dependsOn it.
jq -r --rawfile changed "$WORK/changed" '
  ($changed | split("\n") | map(select(length > 0))) as $files
  | . as $all
  | [ $all[] | select((.path + "/unit.json") as $uj | any($files[]; . == $uj)) | .name ] as $changedNames
  | $all[] as $u | ($u.dependsOn // [])[] | select(. as $d | any($changedNames[]; . == $d))
  | "\($u.path)\tdependency: \(.) unit.json changed"
' "$WORK/units.json" >> "$REASONS"

# module: walk consumers of each changed .bicep file, breadth-first.
QUEUE="$WORK/queue"      # <origin changed file>\t<file to find consumers of>
SEEN="$WORK/seen"
: > "$SEEN"
grep -E '\.bicep$' "$WORK/changed" | while IFS= read -r f; do
  if [ -f "$ROOT/$f" ]; then
    printf '%s\t%s\n' "$f" "$f"
  else
    # Deleted module: anything still pointing at it fails validate-units
    # (its `using` no longer resolves), so there's nothing to walk.
    echo "affected-units: skipping deleted file $f" >&2
  fi
done > "$QUEUE" || true

# Data files compiled in with load*Content: one scan of the repo, then
# start the walk from each changed file that something loads. bicep-impact
# reports its loaders as "loads-file" consumers.
bash "$HERE/bicep-impact.sh" --list-loads > "$WORK/loads.tsv"
cut -f1 "$WORK/loads.tsv" | sort -u > "$WORK/loaded"
grep -vE '\.bicep$' "$WORK/changed" | grep -xFf "$WORK/loaded" | while IFS= read -r f; do
  if [ -f "$ROOT/$f" ]; then
    printf '%s\t%s\n' "$f" "$f"
  else
    echo "affected-units: skipping deleted file $f" >&2
  fi
done >> "$QUEUE" || true

while [ -s "$QUEUE" ]; do
  IFS=$'\t' read -r origin target < "$QUEUE"
  tail -n +2 "$QUEUE" > "$QUEUE.tmp" && mv "$QUEUE.tmp" "$QUEUE"
  grep -qxF "$target" "$SEEN" && continue
  echo "$target" >> "$SEEN"

  consumers="$(bash "$HERE/bicep-impact.sh" --module "$target" --json)"
  # .bicepparam consumers that are a unit's main.bicepparam -> affected unit.
  echo "$consumers" | jq -r --arg origin "$origin" --slurpfile units "$WORK/units.json" '
    .consumers[] | select(.kind == "bicepparam") | .file as $f
    | $units[0][] | select(.parameters == $f) | "\(.path)\tmodule: \($origin)"
  ' >> "$REASONS"
  # Composing modules and files that load a changed data file -> keep
  # walking up.
  echo "$consumers" | jq -r --arg origin "$origin" '
    .consumers[] | select(.kind == "composing-module" or .kind == "loads-file") | "\($origin)\t\(.file)"
  ' >> "$QUEUE"
done

jq -n \
  --arg base "$BASE" \
  --argjson threshold "$THRESHOLD" \
  --argjson global "$GLOBAL" \
  --rawfile changed "$WORK/changed" \
  --rawfile reasons "$REASONS" \
  --rawfile globalFiles "$WORK/global-files" \
  --slurpfile units "$WORK/units.json" '
  ($reasons | split("\n") | map(select(length > 0) | split("\t") | {path: .[0], reason: .[1]})) as $r
  | [ $units[0][] | .path as $p
      | ([ $r[] | select(.path == $p) | .reason ] | unique) as $why
      | select(($why | length) > 0)
      # Collapse the per-file global (and static) reasons into one line so
      # a tooling PR does not bury the real reasons under a dozen identical
      # ones.
      | def collapse($kind):
          [ $why[] | select(startswith($kind + ": ")) | ltrimstr($kind + ": ") ] as $fs
          | if ($fs | length) == 0 then []
            elif ($fs | length) == 1 then ["\($kind): \($fs[0])"]
            else ["\($kind): \($fs[0]) (+\($fs | length - 1) more)"] end;
        {path, name, scope, mode, stage, status: (.status // "active"), subscriptionId, resourceGroup, location, template, parameters, stack,
         dependsOn: (.dependsOn // []),
         reasons: ([ $why[] | select((startswith("global: ") or startswith("static: ")) | not) ]
                   + collapse("global") + collapse("static")),
         previewOnly: ($why | all(startswith("global: ") or startswith("static: "))),
         # Lint and PSRule only: the what-if gate skips it (run-gate.sh).
         staticOnly: ($why | all(startswith("static: ")))}
    ] as $affected
  | {
      base: (if $base == "" then null else $base end),
      changedFiles: ($changed | split("\n") | map(select(length > 0)) | length),
      totalUnits: ($units[0] | length),
      global: $global,
      # The changed files that made it global. run-gate.sh compares main
      # and PR gates on unchanged units only when all of them are
      # under ci/ (they judge or select; bicepconfig.json changes the
      # what-if output itself).
      globalFiles: ($globalFiles | split("\n") | map(select(length > 0))),
      threshold: $threshold,
      # Counts only units that would deploy: global and static
      # (preview-only) matches re-check everything by design and should not
      # raise the flag alone.
      wideBlastRadius: ([ $affected[] | select(.previewOnly | not) ] as $deploying
        | (($deploying | length) > $threshold) or any($deploying[]; .path | startswith("landing-zone/"))),
      units: ($affected | sort_by(.path))
    }
'
COMPLETED=1

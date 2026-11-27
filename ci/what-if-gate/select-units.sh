#!/usr/bin/env bash
# pike-platform :: ci/what-if-gate/select-units.sh
#
# Emits the units matching a filter, in the same shape
# ci/units/affected-units.sh produces, so run-gate.sh consumes it with
# --units and nothing downstream needs to know where the list came from.
#
# This exists for ADR-0010's scheduled drift run, which asks a different
# question from a PR. A PR asks "what did this change affect?"; the drift run
# asks "which units claim to describe live?" -- that is every unit in
# `mode: adoption`, whether or not anybody touched them.
#
# Filtering on stage is what makes ADR-0010's cadence possible: prod-stage
# units are previewed nightly, everything else weekly.
#
# Read-only: this only reads unit.json files. It never calls Azure.
#
# Usage: select-units.sh [--mode <mode>] [--stage <stage>]
#   --mode    only units with this mode (e.g. adoption, managed)
#   --stage   only units with this stage (e.g. prod, nonprod)
#   Both default to "any". Planned units (no subscription yet) are always
#   included in the output and skipped by run-gate, same as on a PR, so the
#   count in the report stays honest about what exists.
# Exit: 0 on success (even if nothing matched), 1 on usage or validation error.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${PIKE_REPO_ROOT:-$HERE/../..}" && pwd)"
MODE=""
STAGE=""

while [ $# -gt 0 ]; do
  case "$1" in
    --mode) MODE="${2:-}"; shift 2 ;;
    --stage) STAGE="${2:-}"; shift 2 ;;
    *) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
  esac
done

WORK="$(mktemp -d)"
# Fail closed (ci/*.sh convention, see GAPS #86-era change): under bash 3.2 a
# fatal error in a script with an EXIT trap exits 0, so a crash looks like
# success. COMPLETED is set only at the very end.
COMPLETED=""
# shellcheck disable=SC2329  # invoked by the EXIT trap
on_exit() {
  local rc=$?
  rm -rf "$WORK"
  if [ -z "$COMPLETED" ] && [ "$rc" -eq 0 ]; then
    echo "::error::select-units aborted before finishing; treating as a failure" >&2
    rc=1
  fi
  exit "$rc"
}
trap on_exit EXIT

# Reuse validate-units.sh rather than globbing for unit.json: it is the one
# place that knows what a valid unit is, and a drift run over units that do
# not validate would report nonsense.
if ! PIKE_REPO_ROOT="$REPO_ROOT" bash "$HERE/../units/validate-units.sh" --json > "$WORK/units.json"; then
  echo "::error::unit validation failed; fix the errors above first" >&2
  exit 1
fi

jq --arg mode "$MODE" --arg stage "$STAGE" '
  [ .[] | select(($mode == "" or .mode == $mode) and ($stage == "" or .stage == $stage)) ] as $matched
  | { totalUnits: length,
      wideBlastRadius: false,
      selector: { mode: (if $mode == "" then "any" else $mode end),
                  stage: (if $stage == "" then "any" else $stage end) },
      units: [ $matched[] | . + {
        status: (.status // "active"),
        reasons: ["selected: mode=\(.mode), stage=\(.stage)"],
        previewOnly: false
      } ] }
' "$WORK/units.json"

COMPLETED=1

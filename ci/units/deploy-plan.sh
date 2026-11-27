#!/usr/bin/env bash
# pike-platform :: ci/units/deploy-plan.sh
#
# Turns affected-units.sh output into an ordered deploy plan (ADR-0007 §5):
# which units a merge would deploy, in what order, and the exact
# `az stack group create` command for each. It never runs anything itself.
# deploy-units.yml publishes the plan on every merge to main; in Phase 3's
# dry-run stage that's all that happens.
#
# Scope for Phase 3 (ADR-0007 migration step 3): only active workloads/
# units at resource-group scope deploy. Everything else affected is listed
# under `skipped` with the reason, never silently dropped:
#   preview-only   only a global tooling file changed (affected-units' global)
#   planned        no subscription yet (status: planned)
#   disabled       the subscription is disabled in Azure (status: disabled)
#   out-of-scope   landing-zone/, subscription-vending/, connectivity/ units,
#                  or a non-RG scope: they deploy in a later phase
#
# Order: waves by stage (global, then nonprod, then prod; prod is marked
# requiresApproval), and within a wave, dependsOn order among the units
# being deployed. A dependency that isn't part of this deploy is assumed
# to be deployed already. A unit whose dependency deploys in a LATER wave
# (e.g. nonprod dependsOn prod) is an error: that ordering can't be honored.
#
# Usage: deploy-plan.sh --units <affected.json> [--markdown <out.md>] [--units-out <file>]
#   --units-out   writes just the deployable units, in affected-units format,
#                 for run-gate.sh's pre-deploy what-if re-check.
# Stdout: JSON plan. Exit: 0 ok (including an empty plan), 1 usage/plan error.

set -euo pipefail

UNITS_FILE=""
MARKDOWN_FILE=""
UNITS_OUT=""

while [ $# -gt 0 ]; do
  case "$1" in
    --units) UNITS_FILE="${2:-}"; shift 2 ;;
    --markdown) MARKDOWN_FILE="${2:-}"; shift 2 ;;
    --units-out) UNITS_OUT="${2:-}"; shift 2 ;;
    *) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
  esac
done

if [ -z "$UNITS_FILE" ] || ! jq -e '.units | type == "array"' "$UNITS_FILE" >/dev/null 2>&1; then
  echo "::error::--units must be affected-units.sh output (a JSON object with a .units array)" >&2
  exit 1
fi

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLAN="$(jq -f "$HERE/lib/deploy-plan.jq" "$UNITS_FILE")"

ERRORS="$(echo "$PLAN" | jq -r '.errors[]')"
if [ -n "$ERRORS" ]; then
  while IFS= read -r e; do echo "::error::$e" >&2; done <<< "$ERRORS"
  exit 1
fi

if [ -n "$UNITS_OUT" ]; then
  # The plan goes in on stdin, not as --argjson: a global or ps-rule.yaml
  # change lists every unit under skipped, and that plan is larger than
  # Linux allows for one argument (found 2026-10-30: "jq: Argument list
  # too long" failed deploy-units on the merges of #262 and #259).
  echo "$PLAN" | jq --slurpfile affected "$UNITS_FILE" '
    ([ .waves[].units[].path ]) as $deploying
    | $affected[0] | .units |= [ .[] | select(.path as $p | any($deploying[]; . == $p)) ]
  ' > "$UNITS_OUT"
fi

if [ -n "$MARKDOWN_FILE" ]; then
  echo "$PLAN" | jq -r '
    "### Deploy plan (\(.mode)): \(.deployCount) unit(s) would deploy"
    + (if .mode == "dry-run" then ". **Nothing was deployed.**" else "" end),
    "",
    (if .deployCount == 0 then "No deployment units would deploy for this change." else
      (.waves[] |
        "**Wave \(.order): \(.stage)**" + (if .requiresApproval then " (requires approval via the `prod` environment)" else "" end),
        "",
        (.units | to_entries[] | "\(.key + 1). `\(.value.path)` (\(.value.mode)): `\(.value.command)`"),
        "")
    end),
    (if (.skipped | length) > 0 then
      "<details><summary>Skipped: \(.skipped | length) affected unit(s)</summary>", "",
      (.skipped[] | "- `\(.path)`: \(.reason)"),
      "", "</details>"
    else empty end),
    ""
  ' >> "$MARKDOWN_FILE"
fi

echo "$PLAN" | jq 'del(.errors)'

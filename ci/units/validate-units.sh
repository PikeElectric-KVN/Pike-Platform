#!/usr/bin/env bash
# pike-platform :: ci/units/validate-units.sh
#
# Discovers every deployment unit (ADR-0007: a folder with unit.json and
# main.bicepparam) and validates it. Two kinds of rule:
#
#   Per unit, driven by unit.schema.json itself (required, enum, type,
#   pattern, additionalProperties, items), so the schema is the real source
#   of truth and not just editor documentation. Plus the checks a schema
#   can't express:
#     - the IDs each scope needs (and no IDs for other scopes)
#     - exactly one .bicepparam, named main.bicepparam
#     - its `using` line resolves to a file that exists
#
#   Across units:
#     - unique names (the name is also the Deployment Stack name)
#     - no unit nested inside another unit's folder
#     - one unit per resource group, and one subscription-scope unit per
#       subscription (ADR-0007 decision 3: every resource belongs to exactly
#       one unit)
#     - every dependsOn names a real unit, and there are no cycles
#
# Pure bash + jq: no jsonschema/ajv dependency, and no network (Netskope,
# GAPS.md #4).
#
# Usage: validate-units.sh [--json]
#   --json   on success, print the discovered units as a JSON array (used by
#            affected-units.sh and run-gate.sh). Paths are repo-relative.
# Env:
#   PIKE_REPO_ROOT   tree to scan (default: this checkout). Tests use a fixture.
# Exit: 0 valid (including zero units), 1 any problem.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
ROOT="$(cd "${PIKE_REPO_ROOT:-$HERE/../..}" && pwd -P)"
SCHEMA="$HERE/unit.schema.json"
JSON_OUTPUT="false"

# The only places units may live (ADR-0007 §2). Anything else, including test
# fixtures elsewhere in the tree, is not a unit.
UNIT_ROOTS="landing-zone subscription-vending/subscriptions connectivity workloads"

while [ $# -gt 0 ]; do
  case "$1" in
    --json) JSON_OUTPUT="true"; shift ;;
    *) echo "::error::Unknown argument: $1. Usage: validate-units.sh [--json]" >&2; exit 1 ;;
  esac
done

ERRORS=0
err() {
  # $1 = repo-relative file, $2 = message
  echo "::error file=$1::$2" >&2
  ERRORS=$((ERRORS + 1))
}

UNITS_FILE="$(mktemp)"
# Fail closed (found 2026-09-27): under bash 3.2, the default on macOS, a
# fatal error such as an unbound variable in a script with an EXIT trap
# exits 0, so a crash looks like success. COMPLETED is set only at the
# very end; exiting without it is always a failure.
COMPLETED=""
# shellcheck disable=SC2329  # invoked by the EXIT trap
on_exit() {
  local rc=$?
  rm -f "$UNITS_FILE"
  if [ -z "$COMPLETED" ] && [ "$rc" -eq 0 ]; then
    echo "::error::validate-units aborted before finishing; treating as a failure" >&2
    rc=1
  fi
  exit "$rc"
}
trap on_exit EXIT
echo "[]" > "$UNITS_FILE"

UNIT_JSON_LIST=""
for r in $UNIT_ROOTS; do
  [ -d "$ROOT/$r" ] || continue
  found="$(find "$ROOT/$r" -name unit.json -type f | sort)"
  [ -n "$found" ] && UNIT_JSON_LIST="${UNIT_JSON_LIST}${found}"$'\n'
done

while IFS= read -r uj; do
  [ -z "$uj" ] && continue
  dir="$(cd "$(dirname "$uj")" && pwd -P)"
  rel="${dir#"$ROOT"/}"
  relfile="$rel/unit.json"

  if ! jq -e 'type == "object"' "$uj" >/dev/null 2>&1; then
    err "$relfile" "not a valid JSON object"
    continue
  fi

  # --- Schema keywords, read from unit.schema.json ---
  if ! schema_errors="$(jq -r --slurpfile schema "$SCHEMA" -f "$HERE/lib/schema-check.jq" "$uj")"; then
    err "$relfile" "internal error: schema check crashed (see jq error above)"
    continue
  fi
  if [ -n "$schema_errors" ]; then
    while IFS= read -r e; do err "$relfile" "$e"; done <<< "$schema_errors"
    continue
  fi

  # --- Scope-specific IDs ---
  if ! scope_errors="$(jq -r -f "$HERE/lib/scope-check.jq" "$uj")"; then
    err "$relfile" "internal error: scope check crashed (see jq error above)"
    continue
  fi
  if [ -n "$scope_errors" ]; then
    while IFS= read -r e; do err "$relfile" "$e"; done <<< "$scope_errors"
  fi

  # --- main.bicepparam ---
  bp_count="$(find "$dir" -maxdepth 1 -name '*.bicepparam' -type f | wc -l | tr -d ' ')"
  template=""
  if [ ! -f "$dir/main.bicepparam" ]; then
    err "$relfile" "unit folder must contain main.bicepparam"
  elif [ "$bp_count" -ne 1 ]; then
    err "$rel/main.bicepparam" "unit folder must contain exactly one .bicepparam (found $bp_count)"
  else
    using_path="$(grep -m1 -E "^using[[:space:]]+'" "$dir/main.bicepparam" | sed -E "s/^using[[:space:]]+'([^']+)'.*/\1/" || true)"
    if [ -z "$using_path" ]; then
      err "$rel/main.bicepparam" "no \`using '<path>'\` line"
    elif [ ! -f "$dir/$using_path" ]; then
      err "$rel/main.bicepparam" "\`using '$using_path'\` does not resolve to a file"
    else
      tdir="$(cd "$(dirname "$dir/$using_path")" && pwd -P)"
      template="${tdir#"$ROOT"/}/$(basename "$using_path")"
    fi
  fi

  jq --arg path "$rel" --arg template "$template" --slurpfile u "$uj" \
    '. + [ $u[0] + {path: $path, template: $template, parameters: ($path + "/main.bicepparam")} ]' \
    "$UNITS_FILE" > "$UNITS_FILE.tmp" && mv "$UNITS_FILE.tmp" "$UNITS_FILE"
done <<< "$UNIT_JSON_LIST"

# --- Cross-unit rules ---
if ! cross_errors="$(jq -r -f "$HERE/lib/cross-check.jq" "$UNITS_FILE")"; then
  echo "::error::internal error: cross-unit check crashed (see jq error above)" >&2
  exit 1
fi
if [ -n "$cross_errors" ]; then
  while IFS=$'\t' read -r f m; do err "$f" "$m"; done <<< "$cross_errors"
fi

COUNT="$(jq length "$UNITS_FILE")"
if [ "$ERRORS" -gt 0 ]; then
  echo "validate-units: ${ERRORS} problem(s) across ${COUNT} unit(s)" >&2
  exit 1
fi

echo "validate-units: ${COUNT} unit(s) valid" >&2
[ "$JSON_OUTPUT" = "true" ] && cat "$UNITS_FILE"
COMPLETED=1
exit 0

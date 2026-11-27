#!/usr/bin/env bash
# pike-platform :: ci/units/lint-targets.sh
#
# Prints the main.bicepparam files iac-ci's lint job compiles, one per line,
# from affected-units.sh output. Skips units that compiling can't tell us
# anything new about:
#
#   staticOnly   only ps-rule.yaml touched them; PSRule re-checks them.
#   previewOnly  only a global file (the what-if gate or unit tooling)
#                touched them. Those change which units are previewed and how
#                results are judged, not how a unit compiles. Kept when
#                bicepconfig.json changed, which does change compilation.
#
# Found 2026-11-01: a noise.json-only PR (#275) rebuilt all 617 units' params,
# 16 of the lint job's 19 minutes.
#
# Usage: lint-targets.sh --affected <affected.json> --changed <file-with-one-path-per-line>
set -euo pipefail

AFFECTED="" CHANGED=""
while [ $# -gt 0 ]; do
  case "$1" in
    --affected) AFFECTED="$2"; shift 2 ;;
    --changed) CHANGED="$2"; shift 2 ;;
    *) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
  esac
done
if [ -z "$AFFECTED" ] || [ -z "$CHANGED" ]; then
  echo "::error::Usage: lint-targets.sh --affected <affected.json> --changed <file>" >&2
  exit 1
fi

if grep -qxF bicepconfig.json "$CHANGED"; then
  SKIP_PREVIEW_ONLY=false
else
  SKIP_PREVIEW_ONLY=true
fi

jq -r --argjson skipPreviewOnly "$SKIP_PREVIEW_ONLY" '
  .units[]
  | select((.staticOnly // false) | not)
  | select(($skipPreviewOnly and (.previewOnly // false)) | not)
  | .parameters' "$AFFECTED"

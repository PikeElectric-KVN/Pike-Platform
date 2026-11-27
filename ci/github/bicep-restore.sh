#!/usr/bin/env bash
# pike-platform :: ci/github/bicep-restore.sh
#
# Restores the external modules of every .bicep file given on stdin
# (NUL-separated) into the local module cache, one file at a time, retrying
# each file. iac-ci's lint job runs this before its parallel
# `bicep build --no-restore`.
#
# Why: lint built ~70 files with 8-16 parallel `bicep build` processes, each
# restoring the same br:mcr.microsoft.com/bicep/avm modules into ~/.bicep at
# once. One of them intermittently reported "BCP190: The artifact ... has not
# been restored" (#322 on 2026-11-05; #326, #327 and #331 on 2026-11-06);
# a re-run always passed. Restoring serially
# first means the parallel builds never fetch anything.
#
# Usage: find ... -print0 | bicep-restore.sh [attempts]
# Env: BICEP_PATH (default: bicep on PATH), RESTORE_RETRY_DELAY (seconds, default 5).

set -uo pipefail

BICEP="${BICEP_PATH:-bicep}"
ATTEMPTS="${1:-3}"
DELAY="${RESTORE_RETRY_DELAY:-5}"

failed=0
while IFS= read -r -d '' f; do
  for ((a = 1; a <= ATTEMPTS; a++)); do
    if out="$("$BICEP" restore "$f" 2>&1)"; then
      break
    fi
    if [ "$a" -eq "$ATTEMPTS" ]; then
      echo "::error file=$f::bicep restore failed after $ATTEMPTS attempts: $out"
      failed=1
    else
      echo "Attempt $a: bicep restore $f failed, retrying in ${DELAY}s: $out" >&2
      sleep "$DELAY"
    fi
  done
done
exit "$failed"

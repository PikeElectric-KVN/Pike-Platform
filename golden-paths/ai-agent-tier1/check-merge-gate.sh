#!/usr/bin/env bash
# pike-platform :: golden-paths/ai-agent-tier1/check-merge-gate.sh
#
# BACKLOG.md S11.3 — Tier 1 may merge ONLY its own PR, and ONLY when
# every changed file is confirmed non-production. Two independent
# real checks, both required -- neither one alone is enough:
#
#   1. Is this actually a Tier 1 PR? Checked via the branch name
#      convention (tier1-agent/...) AND the exact attribution marker
#      propose-fix.sh puts in every PR body. Real, honest limitation,
#      stated plainly: no separate GitHub bot/App identity exists yet
#      for Tier 1 (same class of gap as E10/E15's GitHub App) -- these
#      are the best real signals available today, not a
#      cryptographic identity check. Revisit once a real distinct
#      identity exists.
#   2. Is every changed file confirmably non-production? Delegated
#      entirely to classify-file-environment.sh, per file. A single
#      "prod" or "unconfirmable" result on ANY changed file refuses
#      the whole PR -- this is deliberately all-or-nothing, not
#      averaged or majority-based.
#
# Usage:
#   check-merge-gate.sh --repo <owner/repo> --pr <number> [--merge]
#
# Without --merge, only evaluates and reports -- no GitHub action
# taken. With --merge, actually calls `gh pr merge` if and only if
# mergeable is true.
#
# Output is always JSON: {mergeable, reason, checks: {...}}. Exits 0
# whether mergeable or not -- refusing to merge is a correct, real
# outcome. Exits non-zero only for a real usage/lookup error.

set -euo pipefail

REPO=""
PR_NUMBER=""
DO_MERGE="false"
while [ $# -gt 0 ]; do
  case "$1" in
    --repo) REPO="$2"; shift 2 ;;
    --pr) PR_NUMBER="$2"; shift 2 ;;
    --merge) DO_MERGE="true"; shift ;;
    *) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
  esac
done

if [ -z "$REPO" ] || [ -z "$PR_NUMBER" ]; then
  echo "::error::Usage: check-merge-gate.sh --repo <owner/repo> --pr <number> [--merge]" >&2
  exit 1
fi

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

PR_JSON=$(gh pr view "$PR_NUMBER" --repo "$REPO" --json headRefName,body,files 2>&1) \
  || { echo "::error::Could not fetch PR ${PR_NUMBER} from ${REPO}: ${PR_JSON}" >&2; exit 1; }

HEAD_REF=$(echo "$PR_JSON" | jq -r '.headRefName')
PR_BODY=$(echo "$PR_JSON" | jq -r '.body')
CHANGED_FILES=$(echo "$PR_JSON" | jq -r '.files[].path')

refuse() {
  jq -n --arg reason "$1" '{mergeable: false, reason: $reason}'
  exit 0
}

# --- Check 1: is this actually a Tier 1 PR? ---
if ! echo "$HEAD_REF" | grep -qE '^tier1-agent/'; then
  refuse "Branch '${HEAD_REF}' does not match the tier1-agent/ naming convention -- refusing to treat this as a Tier 1 PR."
fi

TIER1_MARKER="Opened automatically by the Tier 1 (diagnose & propose) AI agent"
if ! echo "$PR_BODY" | grep -qF "$TIER1_MARKER"; then
  refuse "PR body does not contain the expected Tier 1 attribution marker -- refusing to treat this as a Tier 1 PR."
fi

if [ -z "$CHANGED_FILES" ]; then
  refuse "PR has no changed files -- nothing to classify, refusing to merge an empty change."
fi

# --- Check 2: is every changed file confirmably non-production? ---
WORKDIR=$(mktemp -d)
trap 'rm -rf "$WORKDIR"' EXIT

ALL_RESULTS="[]"
while IFS= read -r FILE_PATH; do
  [ -z "$FILE_PATH" ] && continue
  LOCAL_COPY="${WORKDIR}/${FILE_PATH}"
  mkdir -p "$(dirname "$LOCAL_COPY")"
  if ! gh api "repos/${REPO}/contents/${FILE_PATH}?ref=${HEAD_REF}" --jq '.content' 2>/dev/null | base64 -d > "$LOCAL_COPY" 2>/dev/null; then
    refuse "Could not fetch the real content of ${FILE_PATH} at ${HEAD_REF} -- refusing to classify from a file this script cannot actually see."
  fi

  # A deployment unit's param file is classified against its unit.json
  # stage (ADR-0007), which usually isn't in the PR's changed files. Fetch
  # it too. If that fails the classifier sees no unit.json and refuses,
  # which is the safe outcome.
  if [ "$(basename "$FILE_PATH")" = "main.bicepparam" ]; then
    UNIT_JSON_PATH="$(dirname "$FILE_PATH")/unit.json"
    if [ ! -f "${WORKDIR}/${UNIT_JSON_PATH}" ]; then
      gh api "repos/${REPO}/contents/${UNIT_JSON_PATH}?ref=${HEAD_REF}" --jq '.content' 2>/dev/null \
        | base64 -d > "${WORKDIR}/${UNIT_JSON_PATH}" 2>/dev/null || rm -f "${WORKDIR}/${UNIT_JSON_PATH}"
    fi
  fi

  CLASSIFICATION=$(bash "${SCRIPT_DIR}/classify-file-environment.sh" "$LOCAL_COPY")
  ENV=$(echo "$CLASSIFICATION" | jq -r '.environment')
  REASON=$(echo "$CLASSIFICATION" | jq -r '.reason')

  ALL_RESULTS=$(echo "$ALL_RESULTS" | jq --arg file "$FILE_PATH" --arg env "$ENV" --arg reason "$REASON" \
    '. + [{file: $file, environment: $env, reason: $reason}]')

  if [ "$ENV" = "prod" ]; then
    jq -n --argjson checks "$ALL_RESULTS" --arg file "$FILE_PATH" \
      '{mergeable: false, reason: ("Refusing: " + $file + " targets production."), checks: $checks}'
    exit 0
  fi
  if [ "$ENV" = "unconfirmable" ]; then
    jq -n --argjson checks "$ALL_RESULTS" --arg file "$FILE_PATH" \
      '{mergeable: false, reason: ("Refusing: " + $file + "'"'"'s environment could not be confirmed non-production."), checks: $checks}'
    exit 0
  fi
done <<< "$CHANGED_FILES"

RESULT=$(jq -n --argjson checks "$ALL_RESULTS" '{mergeable: true, reason: "All changed files confirmed non-production; PR is from a recognized Tier 1 branch with the expected attribution marker.", checks: $checks}')

if [ "$DO_MERGE" = "true" ]; then
  gh pr merge "$PR_NUMBER" --repo "$REPO" --squash --delete-branch >&2
  echo "$RESULT" | jq '. + {merged: true}'
else
  echo "$RESULT" | jq '. + {merged: false}'
fi

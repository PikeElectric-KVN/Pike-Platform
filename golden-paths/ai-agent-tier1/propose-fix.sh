#!/usr/bin/env bash
# pike-platform :: golden-paths/ai-agent-tier1/propose-fix.sh
#
# BACKLOG.md S11.2 — the "propose" half of "diagnose & propose."
# Takes detect-failure.sh's classification output plus the specific
# file that produced the failure, and either opens a real PR with a
# real, safe, mechanical fix, or refuses and says exactly why a human
# is needed. There is no third option — this script never guesses at
# a fix it cannot ground in something already true in the repo.
#
# Real constraint, not glossed over: for the "missing-tag" class,
# Tier 1 can safely know a tag is *missing*, but it cannot safely
# *invent* a real value (a CostCenter code, an Owner team name) --
# that would be worse than no tag at all, a confidently wrong value
# nobody asked for. The ONLY safe auto-fix this script performs is
# the case where the correct value already exists in the same file as
# an unused parameter -- a wiring bug (the tag was declared as an
# input but never wired into the tags object), not a missing business
# input. Every other case, including every other failure class this
# platform has fixtures for, gets refused with a clear reason and NO
# git/GitHub action taken -- not a lesser attempt, a real refusal.
#
# Usage:
#   propose-fix.sh <classification-json> <target-bicep-file> \
#     --repo <owner/repo> [--base <branch>] [--dry-run]
#
# <classification-json> is detect-failure.sh's own output.
# <target-bicep-file> is the specific file the caller knows produced
# the failure -- this script has no way to infer that on its own; the
# classification alone only tells you WHAT is wrong, never WHERE.
#
# --dry-run applies the edit locally and reports what would be
# committed/opened, without touching git or GitHub at all. Always
# start here for anything new.
#
# Output is always JSON to stdout: {status, reason, ...}. status is
# one of: "pr-opened", "dry-run", "needs-human-input". Exits 0 in all
# three cases -- refusing to auto-fix is a correct, real outcome, not
# a script failure. Exits non-zero only for a real usage error.

set -euo pipefail

CLASSIFICATION_FILE="${1:?Usage: propose-fix.sh <classification-json> <target-bicep-file> --repo <owner/repo> [--base <branch>] [--dry-run]}"
TARGET_FILE="${2:?Usage: propose-fix.sh <classification-json> <target-bicep-file> --repo <owner/repo> [--base <branch>] [--dry-run]}"
shift 2

REPO=""
BASE_BRANCH="main"
DRY_RUN="false"
while [ $# -gt 0 ]; do
  case "$1" in
    --repo) REPO="$2"; shift 2 ;;
    --base) BASE_BRANCH="$2"; shift 2 ;;
    --dry-run) DRY_RUN="true"; shift ;;
    *) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
  esac
done

if [ ! -f "$CLASSIFICATION_FILE" ]; then
  echo "::error::No such file: ${CLASSIFICATION_FILE}" >&2
  exit 1
fi
if [ ! -f "$TARGET_FILE" ]; then
  echo "::error::No such file: ${TARGET_FILE}" >&2
  exit 1
fi
if [ "$DRY_RUN" != "true" ] && [ -z "$REPO" ]; then
  echo "::error::--repo is required unless --dry-run" >&2
  exit 1
fi

CLASS=$(jq -r '.failureClass // empty' "$CLASSIFICATION_FILE")
CONFIDENCE=$(jq -r '.confidence // empty' "$CLASSIFICATION_FILE")
TAG_NAME=$(jq -r '.suggestedFix.tag // empty' "$CLASSIFICATION_FILE")

refuse() {
  jq -n --arg reason "$1" '{status: "needs-human-input", reason: $reason}'
  exit 0
}

if [ "$CLASS" != "missing-tag" ]; then
  refuse "No safe generic auto-fix exists for failure class '${CLASS}' yet -- only missing-tag has one, and only when the value is already derivable from the same file. A human needs to diagnose this one."
fi
if [ "$CONFIDENCE" != "high" ]; then
  refuse "Classification confidence is '${CONFIDENCE}', not high -- refusing to act on a low-confidence diagnosis."
fi
if [ -z "$TAG_NAME" ]; then
  refuse "Classified as missing-tag but no specific tag name was identified -- refusing rather than guessing which tag."
fi

# The one safe fix: a parameter matching the missing tag already
# exists in this file but isn't wired into the tags object -- e.g.
# `param costCenter string` exists, but `mandatoryTags` (or `tags`)
# doesn't reference it. Find that parameter, case-insensitively.
PARAM_NAME=$(grep -oE "^param [a-zA-Z_][a-zA-Z0-9_]*" "$TARGET_FILE" \
  | awk '{print $2}' \
  | grep -iE "^${TAG_NAME}\$" \
  | head -1 || true)

if [ -z "$PARAM_NAME" ]; then
  refuse "The tag '${TAG_NAME}' is missing and no parameter in ${TARGET_FILE} looks like it already holds that value -- this needs a real business input (e.g. a real CostCenter code) that only a human can supply. Not auto-fixable."
fi

# Confirm it is not already wired in -- if it is, the failure has some
# other cause this script does not understand; refuse rather than
# apply a no-op fix and claim credit for it. Values passed via env,
# not interpolated into the Python source, to keep this script's own
# quoting simple and safe regardless of what the values contain.
ALREADY_WIRED=$(PF_TARGET_FILE="$TARGET_FILE" PF_TAG="$TAG_NAME" python3 <<'PYEOF'
import os
import re

path = os.environ["PF_TARGET_FILE"]
tag = os.environ["PF_TAG"]
content = open(path).read()

m = re.search(r"(var\s+mandatoryTags\s*=\s*\{|tags\s*:\s*\{)", content)
if not m:
    print("no-tags-block")
else:
    depth = 1
    i = m.end()
    while i < len(content) and depth > 0:
        if content[i] == "{":
            depth += 1
        elif content[i] == "}":
            depth -= 1
        i += 1
    block = content[m.end():i]
    print("wired" if re.search(r"\b" + re.escape(tag) + r"\s*:", block) else "not-wired")
PYEOF
)

if [ "$ALREADY_WIRED" = "no-tags-block" ]; then
  refuse "Found a parameter (${PARAM_NAME}) matching the missing tag, but no mandatoryTags/tags object exists in ${TARGET_FILE} to wire it into -- the fix here is more structural than a one-line addition. Not auto-fixable."
fi
if [ "$ALREADY_WIRED" = "wired" ]; then
  refuse "${TAG_NAME} already appears wired to ${PARAM_NAME} in the tags block -- the real cause of this denial is something this script does not understand. Not auto-fixing a case that contradicts its own assumption."
fi

# Apply the real, mechanical fix: add the missing key to the tags block.
PF_TARGET_FILE="$TARGET_FILE" PF_TAG="$TAG_NAME" PF_PARAM="$PARAM_NAME" python3 <<'PYEOF'
import os
import re

path = os.environ["PF_TARGET_FILE"]
tag = os.environ["PF_TAG"]
param = os.environ["PF_PARAM"]
content = open(path).read()

m = re.search(r"(var\s+mandatoryTags\s*=\s*\{|tags\s*:\s*\{)", content)
insertion = "\n  " + tag + ": " + param
new_content = content[:m.end()] + insertion + content[m.end():]
open(path, "w").write(new_content)
PYEOF

TARGET_DIR=$(cd "$(dirname "$TARGET_FILE")" && pwd)
DIFF=$(git -C "$TARGET_DIR" diff --no-color -- "$(basename "$TARGET_FILE")" 2>/dev/null || echo "")

if [ "$DRY_RUN" = "true" ]; then
  jq -n \
    --arg tag "$TAG_NAME" \
    --arg param "$PARAM_NAME" \
    --arg file "$TARGET_FILE" \
    --arg diff "$DIFF" \
    '{
      status: "dry-run",
      reason: "Would wire the existing \($param) parameter into the tags block to supply the missing \($tag) tag.",
      file: $file,
      diff: $diff
    }'
  exit 0
fi

FILE_DISPLAY_NAME=$(basename "$TARGET_FILE")
BRANCH_NAME="tier1-agent/fix-missing-tag-$(basename "$TARGET_FILE" .bicep)-$(date +%s)"

COMMIT_MSG_FILE=$(mktemp)
PR_BODY_FILE=$(mktemp)
trap 'rm -f "$COMMIT_MSG_FILE" "$PR_BODY_FILE"' EXIT

{
  echo "Tier 1 agent: wire ${PARAM_NAME} into the tags block to fix a missing ${TAG_NAME} tag"
  echo ""
  echo "Diagnosed automatically (golden-paths/ai-agent-tier1/detect-failure.sh)"
  echo "from a real RequestDisallowedByPolicy denial: ${TAG_NAME} was missing"
  echo "because ${FILE_DISPLAY_NAME} already declares ${PARAM_NAME} as a parameter"
  echo "but never wires it into the mandatory tags object."
  echo ""
  echo "This is a Tier 1 (diagnose & propose) automated fix, non-production"
  echo "scope only, per docs/ai-agent-access-model.md. Every action here is"
  echo "attributed to the Tier 1 identity, not a human."
} > "$COMMIT_MSG_FILE"

{
  echo "Opened automatically by the Tier 1 (diagnose & propose) AI agent --"
  echo "BACKLOG.md S11.2, docs/ai-agent-access-model.md."
  echo ""
  echo "**Diagnosis** (from detect-failure.sh): a real RequestDisallowedByPolicy"
  echo "denial because the ${TAG_NAME} tag was missing."
  echo ""
  echo "**Why this fix is safe to propose automatically**: ${FILE_DISPLAY_NAME}"
  echo "already declares ${PARAM_NAME} as a parameter -- it just was not"
  echo "wired into the mandatory tags object. This is a wiring fix, not an"
  echo "invented value; no business data (cost center codes, owner names) was"
  echo "guessed by the agent."
  echo ""
  echo "**Non-production only, per Tier 1 scope.** A human must review and"
  echo "merge -- Tier 1 does not merge its own PRs (that is S11.3, not yet"
  echo "built)."
} > "$PR_BODY_FILE"

# Redirected to stderr -- git commit's own summary output (unlike
# checkout/push, which write their status text to stderr) writes to
# stdout by default, which would corrupt the single JSON envelope this
# script promises on stdout. Found in golden-paths/ai-agent-factory/
# implement-request.sh (GAPS.md #55), which copied this exact
# checkout/add/commit/push pattern -- fixed here too since it is the
# same latent bug, not yet triggered only because this script has no
# live caller yet (GAPS.md #44).
git -C "$TARGET_DIR" checkout -b "$BRANCH_NAME" >&2
git -C "$TARGET_DIR" add "$(basename "$TARGET_FILE")" >&2
git -C "$TARGET_DIR" commit -F "$COMMIT_MSG_FILE" >&2
git -C "$TARGET_DIR" push -u origin "$BRANCH_NAME" >&2

PR_URL=$(gh pr create \
  --repo "$REPO" \
  --base "$BASE_BRANCH" \
  --head "$BRANCH_NAME" \
  --title "Tier 1 agent: fix missing ${TAG_NAME} tag in $(basename "$TARGET_FILE")" \
  --body-file "$PR_BODY_FILE")

jq -n --arg prUrl "$PR_URL" --arg branch "$BRANCH_NAME" '{status: "pr-opened", prUrl: $prUrl, branch: $branch}'

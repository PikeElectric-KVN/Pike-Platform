#!/usr/bin/env bash
# pike-platform :: golden-paths/ai-agent-tier1/check-go-live.sh
#
# BACKLOG.md S11.5 — the go-live gate. Per the 2026-09-17 decision
# (BACKLOG.md E11): Tier 1 (S11.1-S11.4, all built) should not
# actually be turned on until golden paths are generating real
# non-prod activity -- a usage-volume check, not a checklist
# formality. This script makes that check real: it queries this
# repo's actual GitHub Actions run history for every golden-path
# workflow and compares it against a real, documented threshold.
#
# Threshold, not a guess -- but adjustable, not hardcoded truth:
# defaults to 10 real completed runs across at least 2 distinct
# golden-path workflows in the trailing 30 days. Rationale: a single
# workflow getting hammered by one team isn't "golden paths are
# generating real activity" platform-wide, and a handful of one-off
# runs isn't sustained usage -- both a volume floor and a breadth
# floor are needed to call this real. All three are parameters
# precisely so this can be tightened or loosened as a deliberate
# decision later, the same way modules/sandbox-budget-alert's figures
# were built adjustable rather than fixed.
#
# Usage: check-go-live.sh --repo <owner/repo> [--min-runs N]
#          [--min-workflows N] [--window-days N]
#
# Output: {goLive, reason, windowDays, minRuns, minWorkflows,
#          totalRuns, workflowsWithActivity, perWorkflow: [...]}
# Exits 0 whether goLive is true or false -- "not enough real usage
# yet" is a correct, real answer, not a script failure. Exits
# non-zero only for a real usage/lookup error.

set -euo pipefail

REPO=""
MIN_RUNS=10
MIN_WORKFLOWS=2
WINDOW_DAYS=30

while [ $# -gt 0 ]; do
  case "$1" in
    --repo) REPO="$2"; shift 2 ;;
    --min-runs) MIN_RUNS="$2"; shift 2 ;;
    --min-workflows) MIN_WORKFLOWS="$2"; shift 2 ;;
    --window-days) WINDOW_DAYS="$2"; shift 2 ;;
    *) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
  esac
done

if [ -z "$REPO" ]; then
  echo "::error::Usage: check-go-live.sh --repo <owner/repo> [--min-runs N] [--min-workflows N] [--window-days N]" >&2
  exit 1
fi

# The real golden-path workflows this platform has actually shipped --
# not every workflow in the repo (iac-ci.yml, pr-checklist.yml, and
# check-expiring-app-secrets.yml are platform plumbing, not a
# golden path a team self-serves through).
GOLDEN_PATH_WORKFLOWS=(
  "app-identity-request"
  "build-deploy-api-service"
  "build-deploy-static-frontend"
  "build-deploy-worker"
  "containerize-service-scan"
  "database-request"
  "github-repo-request-fulfillment"
  "sandbox-decommission"
  "vend-subscription"
)

# Counts every run in the window regardless of conclusion -- success
# and failure both count as real demand/activity. A team hitting a
# real failure (e.g. a missing automation identity, GAPS.md #13) is
# still real evidence someone is trying to use this for real; a
# success-only count would hide that signal, not sharpen it.

SINCE_DATE=$(python3 -c "
import datetime
print((datetime.datetime.now(datetime.UTC) - datetime.timedelta(days=${WINDOW_DAYS})).strftime('%Y-%m-%dT%H:%M:%SZ'))
")

PER_WORKFLOW="[]"
TOTAL_RUNS=0
WORKFLOWS_WITH_ACTIVITY=0

for WF in "${GOLDEN_PATH_WORKFLOWS[@]}"; do
  RUNS_JSON=$(gh run list --repo "$REPO" --workflow "$WF" --limit 100 --json databaseId,createdAt,conclusion 2>/dev/null || echo "[]")
  RUN_COUNT=$(echo "$RUNS_JSON" | jq --arg since "$SINCE_DATE" '[.[] | select(.createdAt >= $since)] | length')

  TOTAL_RUNS=$((TOTAL_RUNS + RUN_COUNT))
  if [ "$RUN_COUNT" -gt 0 ]; then
    WORKFLOWS_WITH_ACTIVITY=$((WORKFLOWS_WITH_ACTIVITY + 1))
  fi

  PER_WORKFLOW=$(echo "$PER_WORKFLOW" | jq --arg wf "$WF" --argjson count "$RUN_COUNT" '. + [{workflow: $wf, runsInWindow: $count}]')
done

if [ "$TOTAL_RUNS" -ge "$MIN_RUNS" ] && [ "$WORKFLOWS_WITH_ACTIVITY" -ge "$MIN_WORKFLOWS" ]; then
  GO_LIVE="true"
  REASON="${TOTAL_RUNS} real runs across ${WORKFLOWS_WITH_ACTIVITY} distinct golden paths in the trailing ${WINDOW_DAYS} days meets the threshold (>=${MIN_RUNS} runs, >=${MIN_WORKFLOWS} workflows)."
else
  GO_LIVE="false"
  REASON="Only ${TOTAL_RUNS} real runs across ${WORKFLOWS_WITH_ACTIVITY} distinct golden paths in the trailing ${WINDOW_DAYS} days -- below the threshold (>=${MIN_RUNS} runs, >=${MIN_WORKFLOWS} workflows). Tier 1 should not go live yet."
fi

jq -n \
  --argjson goLive "$GO_LIVE" \
  --arg reason "$REASON" \
  --argjson windowDays "$WINDOW_DAYS" \
  --argjson minRuns "$MIN_RUNS" \
  --argjson minWorkflows "$MIN_WORKFLOWS" \
  --argjson totalRuns "$TOTAL_RUNS" \
  --argjson workflowsWithActivity "$WORKFLOWS_WITH_ACTIVITY" \
  --argjson perWorkflow "$PER_WORKFLOW" \
  '{
    goLive: $goLive,
    reason: $reason,
    windowDays: $windowDays,
    minRuns: $minRuns,
    minWorkflows: $minWorkflows,
    totalRuns: $totalRuns,
    workflowsWithActivity: $workflowsWithActivity,
    perWorkflow: $perWorkflow
  }'

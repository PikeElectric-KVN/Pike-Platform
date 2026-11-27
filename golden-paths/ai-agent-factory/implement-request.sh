#!/usr/bin/env bash
# pike-platform :: golden-paths/ai-agent-factory/implement-request.sh
#
# BACKLOG.md E22 (S22.2) -- the AI Development Factory's "implement &
# propose" step. Takes a structured request (request-schema.json) and
# actually delivers the capability, not just diagnoses/observes
# (that's Tier 0/1, golden-paths/ai-agent-tier0, ai-agent-tier1).
# Reuses Tier 1's PR-based safety model exactly (same branch/commit/PR
# pattern as propose-fix.sh) rather than inventing a new one -- a human
# still reviews and merges the PR; this script never merges its own
# work.
#
# Deliberately narrow, on purpose: only `kind: "database"` is
# implemented, calling E7's already-real, already-unblocked golden
# path (golden-paths/database-request/resolve-request.sh). `kind:
# "new-service"` is refused outright -- E19's GitHub-repo-creation half
# needs a real GitHub App that doesn't exist yet (S22.4), and this
# script does not guess at fulfillment it can't actually do.
#
# Every action is scoped to Field Services - Non-Prod only, for the
# 2026-09-25 capabilities demo (BACKLOG.md E22's own stated scope) --
# the real infra values below (subnet, DNS zone, Log Analytics
# workspace, Entra admin group) are hardcoded to that one subscription
# deliberately, not read from a broader config. Widening this to other
# subscriptions/domains is real, later, deliberate work.
#
# Usage:
#   implement-request.sh <request.json> [--apply]
# Default is --dry-run (what-if only, no PR, no real deployment) --
# matches propose-fix.sh's own default-safe convention. --apply
# actually deploys and opens a real PR.
#
# Output: a JSON status envelope on stdout. Exits 0 whether dry-run or
# apply succeeds; non-zero only on a real refusal or failure.

set -euo pipefail

REQUEST_FILE="${1:?Usage: implement-request.sh <request.json> [--apply]}"
APPLY=false
[ "${2:-}" = "--apply" ] && APPLY=true

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
CATALOG_FILE="$REPO_ROOT/golden-paths/database-request/catalog.json"
RESOLVE_SCRIPT="$REPO_ROOT/golden-paths/database-request/resolve-request.sh"

# --- Real, hardcoded Field Services - Non-Prod infra values ---
# All confirmed live before use (not guessed) while prepping this demo,
# 2026-09-25: snet-db already delegated to
# Microsoft.DBforPostgreSQL/flexibleServers; the private DNS zone and
# its VNet link were created the same day (GAPS.md #52's fix was a
# prerequisite for the DNS zone specifically). The Entra admin group
# reuses the one real group Field Services already has
# (Azure - Field Services Non-Prod Contributor, S16.1/S16.2) rather
# than minting a new one for this demo alone.
FS_NONPROD_SUB_ID="03614ca2-2e7d-4eb7-b2ec-293e243f9dc3"
FS_NONPROD_RG="rg-fieldservices-dev"
FS_NONPROD_VNET="vnet-fieldservices-dev-eastus2-001"
export LOG_ANALYTICS_WORKSPACE_ID="/subscriptions/${FS_NONPROD_SUB_ID}/resourceGroups/${FS_NONPROD_RG}/providers/Microsoft.OperationalInsights/workspaces/log-fieldservices-dev-eastus2-001"
export DELEGATED_SUBNET_ID="/subscriptions/${FS_NONPROD_SUB_ID}/resourceGroups/${FS_NONPROD_RG}/providers/Microsoft.Network/virtualNetworks/${FS_NONPROD_VNET}/subnets/snet-db"
export PRIVATE_DNS_ZONE_ID="/subscriptions/${FS_NONPROD_SUB_ID}/resourceGroups/${FS_NONPROD_RG}/providers/Microsoft.Network/privateDnsZones/privatelink.postgres.database.azure.com"
export ENTRA_ADMIN_GROUP_ID="af296139-56ca-47ff-8910-fb5530e7a65d"
export ENTRA_ADMIN_GROUP_NAME="Azure - Field Services Non-Prod Contributor"

KIND=$(jq -r '.kind' "$REQUEST_FILE")
if [ "$KIND" != "database" ]; then
  jq -n --arg kind "$KIND" \
    '{status: "refused", reason: "kind \($kind) is not implemented yet -- only \"database\" is real today (E7). \"new-service\" needs S22.4 (GitHub App registration) first, not guessed at."}'
  exit 1
fi

WORKLOAD=$(jq -r '.workloadName' "$REQUEST_FILE")
ENVIRONMENT=$(jq -r '.environment' "$REQUEST_FILE")
APPLICATION=$(jq -r '.applicationName' "$REQUEST_FILE")
OWNER=$(jq -r '.owner' "$REQUEST_FILE")
COST_CENTER=$(jq -r '.costCenter' "$REQUEST_FILE")
ENGINE=$(jq -r '.database.engine' "$REQUEST_FILE")
TIER=$(jq -r '.database.tier' "$REQUEST_FILE")

# resolve-request.sh reads its own config.json shape -- build one from
# this request rather than reshaping resolve-request.sh itself, so E7's
# real, already-tested code path stays untouched.
DB_CONFIG_FILE=$(mktemp)
trap 'rm -f "$DB_CONFIG_FILE"' EXIT
jq -n \
  --arg engine "$ENGINE" --arg tier "$TIER" --arg workloadName "$WORKLOAD" \
  --arg environment "$ENVIRONMENT" --arg applicationName "$APPLICATION" \
  --arg owner "$OWNER" --arg costCenter "$COST_CENTER" \
  '{engine: $engine, tier: $tier, workloadName: $workloadName, environment: $environment, applicationName: $applicationName, owner: $owner, costCenter: $costCenter}' \
  > "$DB_CONFIG_FILE"

RESOLVED_PARAMS=$("$RESOLVE_SCRIPT" "$DB_CONFIG_FILE" "$CATALOG_FILE")
MODULE_PATH=$(jq -r --arg engine "$ENGINE" '.[$engine].module' "$CATALOG_FILE")
RESOLVED_PARAMS_FILE=$(mktemp)
trap 'rm -f "$DB_CONFIG_FILE" "$RESOLVED_PARAMS_FILE"' EXIT
echo "$RESOLVED_PARAMS" > "$RESOLVED_PARAMS_FILE"

DEPLOYMENT_NAME="ai-factory-${WORKLOAD}-$(date +%s)"

echo "Running what-if against Field Services - Non-Prod ($MODULE_PATH)..." >&2
WHATIF_OUTPUT=$(az deployment group what-if \
  --name "$DEPLOYMENT_NAME" \
  --resource-group "$FS_NONPROD_RG" \
  --subscription "$FS_NONPROD_SUB_ID" \
  --template-file "$REPO_ROOT/$MODULE_PATH/main.bicep" \
  --parameters "@$RESOLVED_PARAMS_FILE" \
  --no-pretty-print -o json)

WHATIF_STATUS=$(echo "$WHATIF_OUTPUT" | jq -r '.status')
if [ "$WHATIF_STATUS" != "Succeeded" ]; then
  jq -n --arg status "$WHATIF_STATUS" --argjson whatif "$WHATIF_OUTPUT" \
    '{status: "what-if-failed", whatIfStatus: $status, whatIf: $whatif}'
  exit 1
fi

if [ "$APPLY" = "false" ]; then
  jq -n --arg module "$MODULE_PATH" --argjson whatif "$WHATIF_OUTPUT" \
    '{status: "dry-run", module: $module, whatIf: $whatif}'
  exit 0
fi

echo "Applying for real against Field Services - Non-Prod..." >&2
DEPLOY_OUTPUT=$(az deployment group create \
  --name "$DEPLOYMENT_NAME" \
  --resource-group "$FS_NONPROD_RG" \
  --subscription "$FS_NONPROD_SUB_ID" \
  --template-file "$REPO_ROOT/$MODULE_PATH/main.bicep" \
  --parameters "@$RESOLVED_PARAMS_FILE" \
  -o json)

# --- Open a real PR documenting what was built, matching Tier 1's
# exact branch/commit/PR pattern (golden-paths/ai-agent-tier1/
# propose-fix.sh) -- a human still reviews and merges; this script
# never merges its own work.
BRANCH_NAME="ai-agent-factory/provision-${WORKLOAD}-$(date +%s)"
RECORD_FILE="golden-paths/ai-agent-factory/requests/${WORKLOAD}-${ENVIRONMENT}-$(date +%s).json"
mkdir -p "$REPO_ROOT/golden-paths/ai-agent-factory/requests"

jq -n --argjson request "$(cat "$REQUEST_FILE")" --argjson resolvedParams "$RESOLVED_PARAMS" --argjson deployOutput "$DEPLOY_OUTPUT" \
  '{request: $request, resolvedParams: $resolvedParams, deployment: $deployOutput}' \
  > "$REPO_ROOT/$RECORD_FILE"

COMMIT_MSG_FILE=$(mktemp)
PR_BODY_FILE=$(mktemp)
trap 'rm -f "$DB_CONFIG_FILE" "$RESOLVED_PARAMS_FILE" "$COMMIT_MSG_FILE" "$PR_BODY_FILE"' EXIT

{
  echo "AI Development Factory: provision ${ENGINE} for ${WORKLOAD} (${ENVIRONMENT})"
  echo ""
  echo "Real deployment into Field Services - Non-Prod, per a structured"
  echo "request (${WORKLOAD}/${ENGINE}/${TIER}). This is an implement & propose"
  echo "action -- BACKLOG.md E22, docs/ai-agent-access-model.md's generalized"
  echo "Tier 1 safety model. Every action here is attributed to the AI"
  echo "Development Factory agent, not a human."
} > "$COMMIT_MSG_FILE"

{
  echo "Opened automatically by the AI Development Factory agent --"
  echo "BACKLOG.md E22, docs/ai-agent-access-model.md."
  echo ""
  echo "**Request**: provision a real \`${ENGINE}\` (\`${TIER}\`) for"
  echo "\`${WORKLOAD}\` in \`${ENVIRONMENT}\`, owned by \`${OWNER}\`."
  echo ""
  echo "**Already deployed for real** into \`Field Services - Non-Prod\`"
  echo "(this PR documents it, it does not gate it -- the resource already"
  echo "exists by the time this PR opens, matching how E7's own pipeline"
  echo "behaves on a direct merge to main)."
  echo ""
  echo "**Scope**: \`Field Services - Non-Prod\` only, per E22's stated demo"
  echo "scope. Widening beyond this subscription is a deliberate, later"
  echo "decision."
} > "$PR_BODY_FILE"

# Redirected to stderr, not left on the default fds -- git commit's own
# summary output (unlike checkout/push, which write their status text to
# stderr) writes to stdout by default, which corrupted the single JSON
# envelope this script promises on stdout (GAPS.md #55: a real --apply
# success got misread as a failure because of exactly this). Redirecting
# every git call here keeps that promise regardless of which subcommand
# picks which fd.
git -C "$REPO_ROOT" checkout -b "$BRANCH_NAME" >&2
git -C "$REPO_ROOT" add "$RECORD_FILE" >&2
git -C "$REPO_ROOT" commit -F "$COMMIT_MSG_FILE" >&2
git -C "$REPO_ROOT" push -u origin "$BRANCH_NAME" >&2

PR_URL=$(gh pr create \
  --repo "PikeElectric/pike-platform" \
  --base main \
  --head "$BRANCH_NAME" \
  --title "AI Development Factory: provision ${ENGINE} for ${WORKLOAD}" \
  --body-file "$PR_BODY_FILE")

jq -n --arg prUrl "$PR_URL" --arg branch "$BRANCH_NAME" --argjson deployment "$DEPLOY_OUTPUT" \
  '{status: "deployed-and-pr-opened", prUrl: $prUrl, branch: $branch, deployment: $deployment}'

#!/usr/bin/env bash
# golden-paths/ai-agent-tier0/correlate-incident.sh
#
# S10.2's Tier 0 capability: "summarize current incident, correlate
# error spike with recent deploy." Runs under the Tier 0 read-only
# identity (modules/tier0-agent-identity) — every call here is a read,
# nothing here can change anything, which is the entire point of this
# tier (docs/ai-agent-access-model.md).
#
# Usage: correlate-incident.sh <resource-group> <log-analytics-workspace-id> [lookback-hours]
#
# Prints two things side by side for a human (or an agent surfacing
# this to a human) to correlate: recent deployments in the resource
# group, and the error-log rate over the same window. Deliberately
# does not attempt to auto-conclude "the deploy caused the spike" —
# Tier 0's job is surfacing correlated signal, not diagnosis; a human
# (or a higher tier, per the access model) makes that call.

set -euo pipefail

RESOURCE_GROUP="$1"
WORKSPACE_ID="$2"
LOOKBACK_HOURS="${3:-4}"

# `az monitor log-analytics query --workspace` needs the workspace's
# Customer ID (a GUID), not its ARM resource ID — unlike almost every
# other `az` command, which takes the ARM ID. Verified the hard way:
# passing the ARM ID gives a generic, misleading "PathNotFoundError"
# with no hint that the ID format itself is the problem. Resolving it
# here keeps this script's own interface consistent with the rest of
# this platform (always ARM resource IDs), rather than pushing this
# quirk onto every caller.
WORKSPACE_CUSTOMER_ID=$(az monitor log-analytics workspace show --ids "$WORKSPACE_ID" --query customerId -o tsv)

CUTOFF=$(python3 -c "
import datetime
print((datetime.datetime.now(datetime.timezone.utc) - datetime.timedelta(hours=${LOOKBACK_HOURS})).strftime('%Y-%m-%dT%H:%M:%SZ'))
")

echo "=== Deployments in '$RESOURCE_GROUP' since $CUTOFF ==="
az deployment group list \
  --resource-group "$RESOURCE_GROUP" \
  --query "[?properties.timestamp >= '$CUTOFF'].{name:name, timestamp:properties.timestamp, state:properties.provisioningState}" \
  -o table

echo ""
echo "=== Error log volume, 5-minute bins, same window ==="
az monitor log-analytics query \
  --workspace "$WORKSPACE_CUSTOMER_ID" \
  --analytics-query "union isfuzzy=true ContainerAppConsoleLogs_CL, ContainerAppSystemLogs_CL | where TimeGenerated > datetime(${CUTOFF}) | where Log_s has 'error' or Log_s has 'Error' or Log_s has 'exception' | summarize ErrorCount=count() by bin(TimeGenerated, 5m) | order by TimeGenerated asc" \
  -o table

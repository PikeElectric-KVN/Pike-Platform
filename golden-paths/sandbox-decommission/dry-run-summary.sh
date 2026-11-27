#!/usr/bin/env bash
# pike-platform :: golden-paths/sandbox-decommission/dry-run-summary.sh
#
# Real inventory of what's actually in a sandbox subscription before
# anyone confirms tearing it down — "propose, then confirm," same
# shape as this platform's what-if/deploy split everywhere else.
# Deliberately does not call verify-sandbox.sh itself (the workflow
# calls both, in order) — this script only answers "what's in here,"
# not "should this be allowed at all."
#
# Usage: dry-run-summary.sh <subscription-id>
# Prints a JSON object: resourceGroups (name + resource count each),
# totalResourceCount, and a resourceTypeBreakdown — enough for a human
# to recognize "oh, that's actually got something real in it" before
# confirming, without needing a full Cost Management API integration
# for a first version.

set -euo pipefail

SUBSCRIPTION_ID="${1:?Usage: dry-run-summary.sh <subscription-id>}"

RESOURCE_GROUPS=$(az group list --subscription "$SUBSCRIPTION_ID" --query "[].name" -o json)

ALL_RESOURCES=$(az resource list --subscription "$SUBSCRIPTION_ID" -o json)

jq -n \
  --argjson resourceGroups "$RESOURCE_GROUPS" \
  --argjson resources "$ALL_RESOURCES" \
  '{
    resourceGroupCount: ($resourceGroups | length),
    resourceGroups: $resourceGroups,
    totalResourceCount: ($resources | length),
    resourceTypeBreakdown: (
      $resources | group_by(.type) | map({type: .[0].type, count: length}) | sort_by(-.count)
    )
  }'

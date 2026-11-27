#!/usr/bin/env bash
# pike-platform :: golden-paths/sandbox-decommission/verify-sandbox.sh
#
# Hard scope check for sandbox decommissioning — this is the one
# guardrail that must never be bypassable, per Joel's explicit
# direction: this platform only ever tears down subscriptions under
# the real Sandbox management group, never a domain's Non-Prod/Prod
# subscription. Checks the subscription's REAL management-group
# ancestry via a live Azure query — never trusts the subscription's
# name, a tag, or anything the caller asserts. If it isn't under
# Sandbox, this refuses outright; there is no override flag.
#
# Usage: verify-sandbox.sh <subscription-id>
# Prints a JSON object to stdout:
#   {
#     "isSandbox": true|false,
#     "displayName": "...",
#     "managementGroupChain": ["...", ...],
#     "expiryDate": "YYYY-MM-DD" | null,
#     "daysUntilExpiry": <int> | null,
#     "owner": "..." | null,
#     "reason": "..."   (only present when isSandbox is false)
#   }
# Exit code is always 0 for a successful check — "not a sandbox" is a
# real, reportable answer, not a script failure. Exit non-zero only
# for a real usage/lookup error (bad subscription ID, no access).

set -euo pipefail

SUBSCRIPTION_ID="${1:?Usage: verify-sandbox.sh <subscription-id>}"

ENTITY=$(az account management-group entities list \
  --query "[?name=='${SUBSCRIPTION_ID}'] | [0]" -o json 2>/dev/null)

if [ -z "$ENTITY" ] || [ "$ENTITY" = "null" ]; then
  echo "::error::No such subscription, or this identity can't see its management-group placement: ${SUBSCRIPTION_ID}" >&2
  exit 1
fi

DISPLAY_NAME=$(echo "$ENTITY" | jq -r '.displayName')
PARENT_CHAIN=$(echo "$ENTITY" | jq -c '.parentNameChain // []')
IS_SANDBOX=$(echo "$PARENT_CHAIN" | jq 'any(. == "mg-sandbox")')

TAGS=$(az tag list --resource-id "/subscriptions/${SUBSCRIPTION_ID}" --query "properties.tags" -o json 2>/dev/null || echo "{}")
EXPIRY_DATE=$(echo "$TAGS" | jq -r '.ExpiryDate // empty')
OWNER=$(echo "$TAGS" | jq -r '.Owner // empty')

DAYS_UNTIL_EXPIRY="null"
if [ -n "$EXPIRY_DATE" ]; then
  EXPIRY_EPOCH=$(date -u -d "$EXPIRY_DATE" +%s 2>/dev/null || echo "")
  if [ -n "$EXPIRY_EPOCH" ]; then
    NOW_EPOCH=$(date -u +%s)
    DAYS_UNTIL_EXPIRY=$(( (EXPIRY_EPOCH - NOW_EPOCH) / 86400 ))
  fi
fi

if [ "$IS_SANDBOX" = "true" ]; then
  jq -n \
    --arg displayName "$DISPLAY_NAME" \
    --argjson chain "$PARENT_CHAIN" \
    --arg expiryDate "${EXPIRY_DATE:-}" \
    --argjson daysUntilExpiry "$DAYS_UNTIL_EXPIRY" \
    --arg owner "${OWNER:-}" \
    '{
      isSandbox: true,
      displayName: $displayName,
      managementGroupChain: $chain,
      expiryDate: ($expiryDate | if . == "" then null else . end),
      daysUntilExpiry: $daysUntilExpiry,
      owner: ($owner | if . == "" then null else . end)
    }'
else
  jq -n \
    --arg displayName "$DISPLAY_NAME" \
    --argjson chain "$PARENT_CHAIN" \
    '{
      isSandbox: false,
      displayName: $displayName,
      managementGroupChain: $chain,
      expiryDate: null,
      daysUntilExpiry: null,
      owner: null,
      reason: "Not under the Sandbox management group — this subscription will not be decommissioned by this tool, no override exists."
    }'
fi

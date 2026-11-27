#!/usr/bin/env bash
# pike-platform :: golden-paths/app-identity-request/check-expiring-secrets.sh
#
# BACKLOG.md E9 (launch readiness for E8): finds app registrations
# with a long-lived-secret exception (S8.2) whose secret expires
# within WARN_DAYS, so this doesn't rely on Entra ID's own native
# credential-expiry feature — confirmed directly (not assumed) that
# feature is dashboard-first, sends at most one email ever (on first
# appearance), and is licensing-gated, not a reliable recurring alert.
#
# Detection marker: app-identity-request.yml's exception path always
# names the passwordCredential "exception: <reason>" — this script
# filters on that prefix rather than trying to distinguish "a Pike
# platform secret" from any other secret an app might have some other
# way, since Entra objects carry no Azure-style tags to key off of.
#
# Usage: check-expiring-secrets.sh <graph-token> <warn-days>
# Prints a JSON array of {appDisplayName, appId, secretDisplayName,
# daysUntilExpiry} for anything expiring within warn-days. Empty array
# (not an error) if nothing is close to expiring — this script reports,
# the caller decides what "found something" means for notification.
#
# Testing: set GRAPH_RESPONSE_FILE to a local JSON file matching
# Graph's /applications response shape to exercise the exact same
# filtering logic against synthetic data — check-expiring-secrets.tests.ps1
# uses this rather than re-implementing the filter in PowerShell.

set -euo pipefail

GRAPH_TOKEN="$1"
WARN_DAYS="${2:?Usage: check-expiring-secrets.sh <graph-token> <warn-days>}"

if [ -n "${GRAPH_RESPONSE_FILE:-}" ]; then
  RESPONSE=$(cat "$GRAPH_RESPONSE_FILE")
else
  # $select limits the response to what we actually need — this
  # platform's convention of not requesting broader Graph scope/data
  # than necessary.
  RESPONSE=$(curl -s -H "Authorization: Bearer ${GRAPH_TOKEN}" \
    "https://graph.microsoft.com/v1.0/applications?\$select=id,appId,displayName,passwordCredentials&\$top=999")
fi

if echo "$RESPONSE" | jq -e '.error' >/dev/null 2>&1; then
  echo "::error::Microsoft Graph request failed: $(echo "$RESPONSE" | jq -r '.error.message')" >&2
  exit 1
fi

NOW_EPOCH=$(date -u +%s)

echo "$RESPONSE" | jq --arg warnDays "$WARN_DAYS" --arg nowEpoch "$NOW_EPOCH" '
  [.value[] |
    .appId as $appId |
    .displayName as $appDisplayName |
    (.passwordCredentials // [])[] |
    select(.displayName != null and (.displayName | startswith("exception:"))) |
    {
      appDisplayName: $appDisplayName,
      appId: $appId,
      secretDisplayName: .displayName,
      endDateTime: .endDateTime
    }
  ] |
  map(. + {
    daysUntilExpiry: (((.endDateTime | fromdateiso8601) - ($nowEpoch | tonumber)) / 86400 | floor)
  }) |
  map(select(.daysUntilExpiry <= ($warnDays | tonumber)))
'

#!/usr/bin/env bash
# golden-paths/app-identity-request/resolve-request.sh
#
# Shared validation logic for the app-identity-request golden path
# (S8.1/S8.3). Used by both .github/workflows/app-identity-request.yml
# (the real pipeline) and app-identity-request.tests.ps1 (the
# end-to-end test) — same reasoning as golden-paths/database-request's
# resolve-request.sh: one script both exercise, not two that can drift.
#
# Usage: resolve-request.sh <config.json> <catalog.json>
#
# Validates a submitted app-identity request against
# docs/entra-permission-catalog.json and prints a resolved plan (JSON)
# to stdout: which delegated permissions to grant (Tier 1/2, always
# self-service) and whether the request needs escalation (any
# applicationPermissions requested — Tier 3 is gated pending the
# recurring access review docs/entra-permission-catalog.md's "Ongoing
# governance" section requires first). Exits non-zero with an
# ::error:: line for anything not in the catalog at all.

set -euo pipefail

CONFIG_FILE="$1"
CATALOG_FILE="$2"

APP_NAME=$(jq -r '.appName' "$CONFIG_FILE")
REQUESTING_TEAM=$(jq -r '.requestingTeam' "$CONFIG_FILE")
GITHUB_ORG=$(jq -r '.githubOrg' "$CONFIG_FILE")
GITHUB_REPO=$(jq -r '.githubRepo' "$CONFIG_FILE")
GITHUB_REF=$(jq -r '.githubRef // "refs/heads/main"' "$CONFIG_FILE")
DELEGATED_REQUESTED=$(jq -c '.delegatedPermissions // []' "$CONFIG_FILE")
APPLICATION_REQUESTED=$(jq -c '.applicationPermissions // []' "$CONFIG_FILE")
LONG_LIVED_SECRET_REASON=$(jq -r '.longLivedSecretReason // empty' "$CONFIG_FILE")

TIER2_ALLOWED=$(jq -c '.tier2Delegated.permissions' "$CATALOG_FILE")
TIER3_ALLOWED=$(jq -c '.tier3Application.permissions' "$CATALOG_FILE")

# Any requested Application permission at all is currently gated —
# Tier 3 needs the recurring access review that doesn't exist yet
# (docs/entra-permission-catalog.md "Ongoing governance"). Fail loud,
# don't silently drop the request down to Tier 1/2.
if [ "$(echo "$APPLICATION_REQUESTED" | jq 'length')" -gt 0 ]; then
  echo "::error::Application permissions requested (${APPLICATION_REQUESTED}) are not self-service yet — Tier 3 is gated pending the recurring Entra access review (docs/entra-permission-catalog.md). Route this request to capability-intake, not this pipeline." >&2
  exit 1
fi

# Every requested delegated permission must be in the Tier 2 allowlist.
UNAPPROVED=$(jq -n --argjson requested "$DELEGATED_REQUESTED" --argjson allowed "$TIER2_ALLOWED" \
  '$requested - $allowed')
if [ "$(echo "$UNAPPROVED" | jq 'length')" -gt 0 ]; then
  echo "::error::Delegated permission(s) ${UNAPPROVED} are not in the approved catalog (docs/entra-permission-catalog.json). Not self-service — route to capability-intake." >&2
  exit 1
fi

jq -n \
  --arg appName "$APP_NAME" \
  --arg requestingTeam "$REQUESTING_TEAM" \
  --arg githubOrg "$GITHUB_ORG" \
  --arg githubRepo "$GITHUB_REPO" \
  --arg githubRef "$GITHUB_REF" \
  --argjson delegatedPermissions "$DELEGATED_REQUESTED" \
  --arg longLivedSecretReason "$LONG_LIVED_SECRET_REASON" \
  '{
    appName: $appName,
    requestingTeam: $requestingTeam,
    federatedCredentialSubject: ("repo:" + $githubOrg + "/" + $githubRepo + ":ref:" + $githubRef),
    delegatedPermissions: $delegatedPermissions,
    needsLongLivedSecret: ($longLivedSecretReason != ""),
    longLivedSecretReason: $longLivedSecretReason
  }'

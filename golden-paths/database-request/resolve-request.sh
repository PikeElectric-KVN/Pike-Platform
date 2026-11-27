#!/usr/bin/env bash
# golden-paths/database-request/resolve-request.sh
#
# Shared resolution logic for the database-request golden path (S7.2).
# Used by BOTH .github/workflows/database-request.yml (the real
# pipeline) and database-request.tests.ps1 (S7.3's end-to-end test) —
# on purpose, so the test exercises the exact same code path
# production uses, not a re-implementation of it that could drift.
#
# Usage: resolve-request.sh <config.json> <catalog.json>
# Reads a submitted database request config, validates its engine/tier
# against the approved catalog, and prints a resolved Bicep parameters
# JSON (deployment-parameters.json format) to stdout. Exits non-zero
# with an ::error:: line if the engine/tier isn't in the catalog — the
# request isn't self-service, it's an escalation (see README.md).

set -euo pipefail

CONFIG_FILE="$1"
CATALOG_FILE="$2"

ENGINE=$(jq -r '.engine' "$CONFIG_FILE")
TIER=$(jq -r '.tier' "$CONFIG_FILE")
WORKLOAD=$(jq -r '.workloadName' "$CONFIG_FILE")
ENVIRONMENT=$(jq -r '.environment' "$CONFIG_FILE")
APPLICATION=$(jq -r '.applicationName' "$CONFIG_FILE")
OWNER=$(jq -r '.owner' "$CONFIG_FILE")
COST_CENTER=$(jq -r '.costCenter' "$CONFIG_FILE")

TIER_JSON=$(jq -e --arg engine "$ENGINE" --arg tier "$TIER" '.[$engine].tiers[$tier]' "$CATALOG_FILE" 2>/dev/null) || {
  echo "::error::'${ENGINE}/${TIER}' is not in the approved catalog (golden-paths/database-request/catalog.json). This isn't self-service — see golden-paths/database-request/README.md's capability-intake escalation path." >&2
  exit 1
}

# Native credential exception (BACKLOG.md E17, GAPS.md #41) — mirrors
# E8's longLivedSecretReason pattern: an optional object that, when
# present, makes the exception explicit and logged rather than a
# silent default. PostgreSQL Flexible Server only — SQL Database's
# azureADOnlyAuthentication is an exclusive, server-wide toggle with
# no per-database override, so the same exception there needs a whole
# separate server tier, deliberately out of scope here (GAPS.md #41).
HAS_EXCEPTION=$(jq -e '.nativeCredentialException != null' "$CONFIG_FILE" >/dev/null 2>&1 && echo true || echo false)
if [ "$HAS_EXCEPTION" = "true" ] && [ "$ENGINE" != "postgresql-flexible-server" ]; then
  echo "::error::nativeCredentialException is only supported for postgresql-flexible-server — SQL Database's azureADOnlyAuthentication has no per-database override (GAPS.md #41). This isn't self-service for sql-database; see README.md's escalation path." >&2
  exit 1
fi

NATIVE_CRED_REASON=""
NATIVE_CRED_ACCESS_TYPE=""
NATIVE_CRED_APP_PRINCIPAL_ID=""
NATIVE_CRED_HUMAN_GROUP_ID=""
NATIVE_CRED_HUMAN_GROUP_NAME=""
if [ "$HAS_EXCEPTION" = "true" ]; then
  NATIVE_CRED_REASON=$(jq -r '.nativeCredentialException.reason // empty' "$CONFIG_FILE")
  NATIVE_CRED_ACCESS_TYPE=$(jq -r '.nativeCredentialException.accessType // empty' "$CONFIG_FILE")
  NATIVE_CRED_APP_PRINCIPAL_ID=$(jq -r '.nativeCredentialException.appPrincipalId // empty' "$CONFIG_FILE")
  NATIVE_CRED_HUMAN_GROUP_ID=$(jq -r '.nativeCredentialException.humanGroupId // empty' "$CONFIG_FILE")
  NATIVE_CRED_HUMAN_GROUP_NAME=$(jq -r '.nativeCredentialException.humanGroupName // empty' "$CONFIG_FILE")

  if [ -z "$NATIVE_CRED_REASON" ]; then
    echo "::error::nativeCredentialException.reason is required — this exception must be logged with why, not just requested (matches E8's longLivedSecretReason precedent)." >&2
    exit 1
  fi
  case "$NATIVE_CRED_ACCESS_TYPE" in
    app|human|both) ;;
    *)
      echo "::error::nativeCredentialException.accessType must be 'app', 'human', or 'both', got '${NATIVE_CRED_ACCESS_TYPE}'." >&2
      exit 1
      ;;
  esac
  if { [ "$NATIVE_CRED_ACCESS_TYPE" = "app" ] || [ "$NATIVE_CRED_ACCESS_TYPE" = "both" ]; } && [ -z "$NATIVE_CRED_APP_PRINCIPAL_ID" ]; then
    echo "::error::nativeCredentialException.appPrincipalId is required when accessType is 'app' or 'both'." >&2
    exit 1
  fi
  if { [ "$NATIVE_CRED_ACCESS_TYPE" = "human" ] || [ "$NATIVE_CRED_ACCESS_TYPE" = "both" ]; } && { [ -z "$NATIVE_CRED_HUMAN_GROUP_ID" ] || [ -z "$NATIVE_CRED_HUMAN_GROUP_NAME" ]; }; then
    echo "::error::nativeCredentialException.humanGroupId and humanGroupName are both required when accessType is 'human' or 'both' — never grant an individual user, per this platform's least-privilege convention." >&2
    exit 1
  fi
fi

MODULE_PATH=$(jq -r --arg engine "$ENGINE" '.[$engine].module' "$CATALOG_FILE")
echo "MODULE_PATH=${MODULE_PATH}" >&2

case "$ENGINE" in
  sql-database)
    SKU_NAME=$(echo "$TIER_JSON" | jq -r '.skuName')
    SKU_TIER=$(echo "$TIER_JSON" | jq -r '.skuTier')
    # Optional per-tier fields (G5): passed only when the tier sets them, so
    # the module's own defaults apply to tiers that don't.
    TIER_EXTRAS=$(echo "$TIER_JSON" | jq -c '{zoneRedundant, backupStorageRedundancy, backupRetentionDays} | with_entries(select(.value != null) | .value = {value: .value})')
    jq -n \
      --arg workloadName "$WORKLOAD" \
      --arg environment "$ENVIRONMENT" \
      --arg applicationName "$APPLICATION" \
      --arg owner "$OWNER" \
      --arg costCenter "$COST_CENTER" \
      --arg skuName "$SKU_NAME" \
      --arg skuTier "$SKU_TIER" \
      --arg logAnalyticsWorkspaceId "${LOG_ANALYTICS_WORKSPACE_ID:-}" \
      --arg privateEndpointSubnetId "${PRIVATE_ENDPOINT_SUBNET_ID:-}" \
      --arg privateDnsZoneId "${PRIVATE_DNS_ZONE_ID:-}" \
      --arg entraAdminGroupId "${ENTRA_ADMIN_GROUP_ID:-}" \
      --arg entraAdminGroupName "${ENTRA_ADMIN_GROUP_NAME:-}" \
      --argjson tierExtras "$TIER_EXTRAS" \
      '{"$schema":"https://schema.management.azure.com/schemas/2019-04-01/deploymentParameters.json#","contentVersion":"1.0.0.0","parameters":({
        workloadName:{value:$workloadName}, environment:{value:$environment}, applicationName:{value:$applicationName},
        owner:{value:$owner}, costCenter:{value:$costCenter}, skuName:{value:$skuName}, skuTier:{value:$skuTier},
        logAnalyticsWorkspaceId:{value:$logAnalyticsWorkspaceId}, privateEndpointSubnetId:{value:$privateEndpointSubnetId},
        privateDnsZoneId:{value:$privateDnsZoneId}, entraAdminGroupId:{value:$entraAdminGroupId}, entraAdminGroupName:{value:$entraAdminGroupName}
      } + $tierExtras)}'
    ;;
  postgresql-flexible-server)
    SKU_NAME=$(echo "$TIER_JSON" | jq -r '.skuName')
    TIER_VALUE=$(echo "$TIER_JSON" | jq -r '.tier')
    HIGH_AVAILABILITY=$(echo "$TIER_JSON" | jq -r '.highAvailability // ""')
    # Optional per-tier backup fields (G5), passed only when the tier sets them.
    TIER_EXTRAS=$(echo "$TIER_JSON" | jq -c '{geoRedundantBackup, backupRetentionDays} | with_entries(select(.value != null) | .value = {value: .value})')
    PASSWORD_AUTH_ENABLED="false"
    [ "$HAS_EXCEPTION" = "true" ] && PASSWORD_AUTH_ENABLED="true"
    jq -n \
      --arg workloadName "$WORKLOAD" \
      --arg environment "$ENVIRONMENT" \
      --arg applicationName "$APPLICATION" \
      --arg owner "$OWNER" \
      --arg costCenter "$COST_CENTER" \
      --arg skuName "$SKU_NAME" \
      --arg tier "$TIER_VALUE" \
      --arg highAvailability "$HIGH_AVAILABILITY" \
      --arg logAnalyticsWorkspaceId "${LOG_ANALYTICS_WORKSPACE_ID:-}" \
      --arg delegatedSubnetId "${DELEGATED_SUBNET_ID:-}" \
      --arg privateDnsZoneId "${PRIVATE_DNS_ZONE_ID:-}" \
      --arg entraAdminGroupId "${ENTRA_ADMIN_GROUP_ID:-}" \
      --arg entraAdminGroupName "${ENTRA_ADMIN_GROUP_NAME:-}" \
      --argjson passwordAuthEnabled "$PASSWORD_AUTH_ENABLED" \
      --argjson needsNativeCredential "$HAS_EXCEPTION" \
      --argjson tierExtras "$TIER_EXTRAS" \
      --arg nativeCredentialReason "$NATIVE_CRED_REASON" \
      --arg nativeCredentialAccessType "$NATIVE_CRED_ACCESS_TYPE" \
      --arg nativeCredentialAppPrincipalId "$NATIVE_CRED_APP_PRINCIPAL_ID" \
      --arg nativeCredentialHumanGroupId "$NATIVE_CRED_HUMAN_GROUP_ID" \
      --arg nativeCredentialHumanGroupName "$NATIVE_CRED_HUMAN_GROUP_NAME" \
      '{"$schema":"https://schema.management.azure.com/schemas/2019-04-01/deploymentParameters.json#","contentVersion":"1.0.0.0","parameters":({
        workloadName:{value:$workloadName}, environment:{value:$environment}, applicationName:{value:$applicationName},
        owner:{value:$owner}, costCenter:{value:$costCenter}, skuName:{value:$skuName}, tier:{value:$tier},
        logAnalyticsWorkspaceId:{value:$logAnalyticsWorkspaceId}, delegatedSubnetId:{value:$delegatedSubnetId},
        privateDnsZoneId:{value:$privateDnsZoneId}, entraAdminGroupId:{value:$entraAdminGroupId}, entraAdminGroupName:{value:$entraAdminGroupName},
        passwordAuthEnabled:{value:$passwordAuthEnabled}
      } + (if $highAvailability == "" then {} else {highAvailability:{value:$highAvailability}} end) + $tierExtras),
      "metadata":{
        needsNativeCredential:$needsNativeCredential, nativeCredentialReason:$nativeCredentialReason,
        nativeCredentialAccessType:$nativeCredentialAccessType, nativeCredentialAppPrincipalId:$nativeCredentialAppPrincipalId,
        nativeCredentialHumanGroupId:$nativeCredentialHumanGroupId, nativeCredentialHumanGroupName:$nativeCredentialHumanGroupName
      }}'
    ;;
  *)
    echo "::error::Unknown engine '${ENGINE}' — this script only knows how to build parameters for engines listed in catalog.json. If the catalog was just extended, resolve-request.sh needs a matching case branch." >&2
    exit 1
    ;;
esac

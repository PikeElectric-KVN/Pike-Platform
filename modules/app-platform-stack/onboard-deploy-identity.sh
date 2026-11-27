#!/usr/bin/env bash
# pike-platform :: modules/app-platform-stack/onboard-deploy-identity.sh
#
# One script for the manual RBAC bootstrap a new app-platform-stack app
# needs before its deploy-units run can succeed — previously five
# hand-typed az commands (two role assignments, repeated reasoning about
# which GUIDs and conditions), now one call with the app's own values.
#
# Found 2026-10-02: onboarding aep-oncor-pdf-extractor took most of a day,
# much of it re-deriving the same two grants by hand, once, under real
# time pressure. Per docs/runbooks/pipeline-identities.md's "RBAC Grantor"
# section: a workload deploy identity's Contributor grant can never
# create app-platform-stack's own inline role assignments (Key Vault
# Secrets User/Officer) — Contributor structurally excludes
# Microsoft.Authorization/*/write everywhere, including within its own
# granted scope. Every app RG needs BOTH grants, paired, every time.
#
# This script does NOT grant AcrPull on the shared registry — that's a
# separate, one-time, tenant-wide grant (docs/runbooks/pipeline-identities.md
# step 3), not per-app.
#
# This is still a gated, manual action (AGENTS.md §2 / ADR-0008 principle
# 1): a cloud team lead runs it under their own PIM-activated access,
# never under a pipeline identity and never under an agent. This script
# only removes the risk of mistyping a GUID or condition string by hand —
# it does not change who is allowed to run it.
#
# Usage:
#   DEPLOY_PRINCIPAL_ID=<id-iac-deploy-workloads-nonprod principalId> \
#   GRANTOR_ROLE_GUID=<Pike IaC Deploy RBAC Grantor role GUID> \
#   ./modules/app-platform-stack/onboard-deploy-identity.sh \
#     --subscription <sub-id> --resource-group rg-<app>-<tier> --unit-name <unit.json "name">
#
# Prerequisites:
#   - modules/iac-deploy-rbac-grantor-role is already deployed (once per
#     tenant — docs/runbooks/pipeline-identities.md step 1).
#   - Azure CLI authenticated with an identity that holds role-assignment
#     write (with conditions) on the target resource group.

set -euo pipefail

SUBSCRIPTION=""
RESOURCE_GROUP=""
UNIT_NAME=""

while [ $# -gt 0 ]; do
  case "$1" in
    --subscription) SUBSCRIPTION="${2:-}"; shift 2 ;;
    --resource-group) RESOURCE_GROUP="${2:-}"; shift 2 ;;
    --unit-name) UNIT_NAME="${2:-}"; shift 2 ;;
    *) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
  esac
done

: "${DEPLOY_PRINCIPAL_ID:?Set DEPLOY_PRINCIPAL_ID (id-iac-deploy-workloads-nonprod's principalId)}"
: "${GRANTOR_ROLE_GUID:?Set GRANTOR_ROLE_GUID (the Pike IaC Deploy RBAC Grantor role's GUID)}"
[ -n "$SUBSCRIPTION" ] || { echo "::error::--subscription is required" >&2; exit 1; }
[ -n "$RESOURCE_GROUP" ] || { echo "::error::--resource-group is required" >&2; exit 1; }
[ -n "$UNIT_NAME" ] || { echo "::error::--unit-name is required" >&2; exit 1; }

KV_SECRETS_USER_GUID="4633458b-17de-408a-b874-0445c86b69e6"
KV_SECRETS_OFFICER_GUID="b86a8fe4-44ce-4948-aee5-eccb2c155cd7"
SCOPE="/subscriptions/$SUBSCRIPTION/resourceGroups/$RESOURCE_GROUP"

echo "Onboarding $RESOURCE_GROUP for deploy identity $DEPLOY_PRINCIPAL_ID..."

echo "1/2 Granting Contributor..."
az role assignment create --assignee-object-id "$DEPLOY_PRINCIPAL_ID" --assignee-principal-type ServicePrincipal \
  --role Contributor --scope "$SCOPE" --output none

echo "2/2 Granting RBAC Grantor, conditioned to Key Vault Secrets User + Officer only..."
az role assignment create --assignee-object-id "$DEPLOY_PRINCIPAL_ID" --assignee-principal-type ServicePrincipal \
  --role "$GRANTOR_ROLE_GUID" --scope "$SCOPE" \
  --condition-version "2.0" \
  --condition "((!(ActionMatches{'Microsoft.Authorization/roleAssignments/write'})) OR (@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {$KV_SECRETS_USER_GUID, $KV_SECRETS_OFFICER_GUID}))" \
  --output none

echo "Verifying..."
az role assignment list --assignee "$DEPLOY_PRINCIPAL_ID" --scope "$SCOPE" \
  --query "[].{role:roleDefinitionName, condition:condition}" -o table

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ALLOWLIST="$HERE/../../ci/units/granted-nonprod-units.txt"
if grep -qxF "$UNIT_NAME" "$ALLOWLIST" 2>/dev/null; then
  echo "'$UNIT_NAME' is already on $ALLOWLIST — nothing to add."
else
  echo "$UNIT_NAME" >> "$ALLOWLIST"
  echo "Added '$UNIT_NAME' to $ALLOWLIST — review and commit this change."
fi

echo "Done. Remaining manual step: if this app also needs AcrPull on a shared registry, that's the separate, one-time grant in docs/runbooks/pipeline-identities.md step 3 (not per-app)."

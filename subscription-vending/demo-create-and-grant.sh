#!/usr/bin/env bash
# pike-platform :: subscription-vending/demo-create-and-grant.sh
#
# Shannon-demo helper, not a production golden path: creates a real
# subscription (via subscription-alias.bicep, same mechanism
# vend-subscription.yml uses) under the caller's own already-
# authenticated identity (needs Billing Account Contributor + Owner
# at mg-pikeroot — confirmed real on Joel's -adm account), then grants
# the demo's OIDC identity (GitHub Actions - pike-platform - demo,
# appId 72e47e2f-c664-4e16-b376-99601bb76bde) Contributor on it —
# dynamically, per-subscription, never a standing grant on that
# identity itself.
#
# Deliberately NOT run through vend-subscription.yml's own GitHub
# Actions workflow: that workflow's create-subscription job needs a
# billing-scoped identity distinct from any build/deploy identity
# (its own header comment says so), and retrofitting that shared
# wiring for a demo-specific need isn't worth touching a
# senior-review-required file for. This script mirrors the same real
# logic (subscription-alias.bicep, MG placement) run directly.
#
# Usage: demo-create-and-grant.sh <display-name> <subscription-type: sandbox-individual|sandbox-team|landing-zone> [owner-upn]
#
# Real, non-negotiable check: refuses if a subscription with this
# exact display name already exists — Joel's explicit requirement,
# not a nice-to-have.
#
# owner-upn (optional): if given, that person gets real, standing RBAC
# on the new subscription -- Owner for sandbox types (docs/environment-
# strategy.md's "safe to hand out Owner on" reasoning: isolation here
# is network, not RBAC), Contributor for landing-zone (matches docs/
# rbac-design.md's non-prod/prod role split). Also sets the Owner tag
# (read by golden-paths/sandbox-decommission/verify-sandbox.sh) and an
# ExpiryDate 90 days out for sandbox types, closing the same gap
# GAPS.md/docs/environment-strategy.md flagged: existing sandboxes
# never got these tags backfilled. Omit owner-upn to keep the old
# behavior (demo identity only, no personal grant).

set -euo pipefail

DISPLAY_NAME="${1:?Usage: demo-create-and-grant.sh <display-name> <subscription-type> [owner-upn]}"
SUBSCRIPTION_TYPE="${2:?Usage: demo-create-and-grant.sh <display-name> <subscription-type> [owner-upn]}"
OWNER_UPN="${3:-}"

DEMO_IDENTITY_APP_ID="72e47e2f-c664-4e16-b376-99601bb76bde"
BILLING_SCOPE="/providers/Microsoft.Billing/billingAccounts/726ad558-8f14-412f-948f-b72f60fcab84:70d9d9d3-7d7e-472a-a71b-6c9fda3812db_2019-05-31/billingProfiles/BAV6-LCFY-BG7-PGB/invoiceSections/FXTT-WJYR-PJA-PGB"

echo "==> Checking for a name collision (real, live check, not assumed)..."
EXISTING=$(az account list --refresh --query "[?name=='${DISPLAY_NAME}'].id" -o tsv)
if [ -n "$EXISTING" ]; then
  echo "::error::A subscription named '${DISPLAY_NAME}' already exists (${EXISTING}). Choose a different name — this tool never overwrites or reuses an existing subscription." >&2
  exit 1
fi
echo "    No collision — '${DISPLAY_NAME}' is available."

WORKLOAD="DevTest"
MG_TARGET="mg-sandbox"
if [ "$SUBSCRIPTION_TYPE" = "landing-zone" ]; then
  WORKLOAD="Production"
  MG_TARGET="mg-pikeroot" # landing-zone placement is a real, separate decision (ADR-0001) — mg-pikeroot as a safe, generic default for a demo, not a claim about the right permanent home for a real domain.
fi

ALIAS_NAME=$(echo "$DISPLAY_NAME" | tr '[:upper:] ' '[:lower:]-')

echo "==> Creating subscription '${DISPLAY_NAME}' (alias: ${ALIAS_NAME})..."
az deployment tenant create \
  --name "demo-vend-${ALIAS_NAME}" \
  --location eastus2 \
  --template-file "$(dirname "$0")/subscription-alias.bicep" \
  --parameters \
    displayName="$DISPLAY_NAME" \
    aliasName="$ALIAS_NAME" \
    billingScope="$BILLING_SCOPE" \
    workload="$WORKLOAD" \
  -o none

SUB_ID=$(az deployment tenant show --name "demo-vend-${ALIAS_NAME}" --query properties.outputs.subscriptionId.value -o tsv)
echo "    Created: ${SUB_ID}"

# Real, confirmed-live gap (not a guess): a subscription created via
# subscription-alias.bicep reports Enabled immediately from
# `az account subscription show`, but every other ARM operation on it
# (management-group placement, RBAC, tagging) can 404 with "Subscription
# not found in the current context" for a long, HIGHLY VARIABLE time
# afterward. Measured live 2026-09-25 across three separate real runs:
# ~13 minutes, still not ready when killed at 10 minutes, and still not
# ready after 29 minutes. This is Azure-side propagation, not something
# a bigger timeout number reliably solves -- treat the bound below as a
# generous best-effort cap, not a guarantee, and do not run this live in
# front of an audience expecting a quick result.
echo "==> Waiting for ${SUB_ID} to be usable for ARM operations (real, HIGHLY VARIABLE propagation delay after subscription-alias creation -- measured 13 to 29+ minutes live, not a fixed number)..."
READY=false
for attempt in $(seq 1 40); do
  # A real ARM-level GET, not a local-cache read (az account show reads
  # the CLI's own cached subscription list, which is not what's actually
  # gating management-group/RBAC/tag operations) -- confirmed this is
  # the real signal by reproducing the race live and polling this exact
  # call until it stopped 404ing.
  if az rest --method get --url "https://management.azure.com/subscriptions/${SUB_ID}?api-version=2022-12-01" >/dev/null 2>&1; then
    READY=true
    break
  fi
  echo "    Not ready yet (attempt ${attempt}/40) -- retrying in 45s..."
  sleep 45
done
if [ "$READY" != "true" ]; then
  echo "::error::${SUB_ID} never became usable for ARM operations after 30 minutes. This is a real Azure-side delay, not a config problem -- check the subscription directly (az account subscription show --subscription-id ${SUB_ID}) before retrying." >&2
  exit 1
fi
echo "    Ready."

echo "==> Placing under ${MG_TARGET}..."
az account management-group subscription add --name "$MG_TARGET" --subscription "$SUB_ID"

echo "==> Granting the demo identity (appId ${DEMO_IDENTITY_APP_ID}) Contributor on this subscription only..."
DEMO_SP_ID=$(az ad sp show --id "$DEMO_IDENTITY_APP_ID" --query id -o tsv)
az role assignment create \
  --assignee-object-id "$DEMO_SP_ID" \
  --assignee-principal-type ServicePrincipal \
  --role "Contributor" \
  --scope "/subscriptions/${SUB_ID}" \
  -o none

TAGS="ManagedBy=pike-platform DemoResource=true"
if [ "$SUBSCRIPTION_TYPE" != "landing-zone" ]; then
  EXPIRY_DATE=$(python3 -c "import datetime; print((datetime.date.today()+datetime.timedelta(days=90)).isoformat())")
  TAGS="$TAGS ExpiryDate=${EXPIRY_DATE}"
fi

if [ -n "$OWNER_UPN" ]; then
  echo "==> Granting ${OWNER_UPN} standing access on this subscription..."
  OWNER_OBJECT_ID=$(az ad user show --id "$OWNER_UPN" --query id -o tsv)
  OWNER_ROLE="Owner"
  if [ "$SUBSCRIPTION_TYPE" = "landing-zone" ]; then
    OWNER_ROLE="Contributor"
  fi
  az role assignment create \
    --assignee-object-id "$OWNER_OBJECT_ID" \
    --assignee-principal-type User \
    --role "$OWNER_ROLE" \
    --scope "/subscriptions/${SUB_ID}" \
    -o none
  echo "    Granted ${OWNER_ROLE} to ${OWNER_UPN}."
  TAGS="$TAGS Owner=${OWNER_UPN}"
fi

echo "==> Tagging (${TAGS})..."
# shellcheck disable=SC2086 -- intentional word-splitting: TAGS is a
# space-separated list of key=value pairs built above, not one value.
az tag create --resource-id "/subscriptions/${SUB_ID}" --tags $TAGS -o none

echo ""
echo "Done. Subscription ID: ${SUB_ID}"
echo "AZURE_SUBSCRIPTION_ID for this demo run: ${SUB_ID}"

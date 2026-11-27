#!/usr/bin/env bash
# =============================================================================
# Seed (or rotate) app secrets into the platform-owned Key Vault.
#
# The Key Vault and the deploy identity are provisioned by pike-platform's
# modules/app-platform-stack; secret VALUES are NOT managed by IaC — they live
# only inside the vault and are seeded/rotated here, never in Bicep params or
# pipeline logs.
#
# Usage:
#   KV=<key-vault-name>   \
#   SECRET_FOO=<value>    \
#   SECRET_BAR=<value>    \
#   ./modules/app-platform-stack/seed-secrets.sh
#
# Find the vault name from the pike-platform deployment output:
#   az deployment group show \
#     -g <app-resource-group> \
#     -n <deployment-name> \
#     --query properties.outputs.keyVaultName.value -o tsv
#
# Prerequisites:
#   - Azure CLI authenticated with an identity that holds
#     Key Vault Secrets Officer on the target vault (the deploy identity
#     has Secrets User only and cannot write secrets).
#   - az keyvault command available.
#
# Security contract:
#   - All secret values come from environment variables, never command-line
#     arguments (which appear in process lists and shell history).
#   - `--output none` on every `az keyvault secret set` call prevents the
#     vault from echoing secret values in any form.
#   - Only the secret NAME is printed to stdout as confirmation.
#   - `set -euo pipefail` means a failed command (or an unset KV) aborts
#     immediately rather than silently continuing with a partial/empty value.
#     Individual app secrets are seed-if-set (see `seed_if_set` below), by
#     design — not every invocation needs every secret this app has.
# =============================================================================
set -euo pipefail

# --------------------------------------------------------------------------
# Required: the Key Vault to seed.
# --------------------------------------------------------------------------
: "${KV:?Set KV to the Key Vault name (from the app-platform-stack deployment output).}"

# --------------------------------------------------------------------------
# App-specific secrets — add one block per secret your app needs.
# Each block:
#   1. Only runs if its env var is actually set — this script seeds whichever
#      secrets you pass in a given invocation, not all of them every time.
#      (Changed 2026-10-03: pdf-extractor's three secrets get generated/rotated
#      at different times — e.g. the Entra client secret from
#      docs/runbooks/entra-app-registration.md is independent of the
#      Anthropic key — so hard-requiring every var on every run would force
#      re-entering ones you're not touching. KV above stays hard-required;
#      only the per-secret blocks below are conditional.)
#   2. Writes the value with --output none (no secret value ever hits stdout).
#   3. Prints the secret NAME as confirmation (not the value), or a "skipping"
#      notice if its env var wasn't set this run.
#
# Convention: secret names follow the app's own config-key convention, e.g.:
#   PikeTrack--DbUser, Jwt--SigningKey, etc.
# --------------------------------------------------------------------------

set_secret() { # <secret-name> <value-from-env-var>
  az keyvault secret set \
    --vault-name "$KV" \
    --name "$1" \
    --value "$2" \
    --output none
  echo "  seeded $1"
}

seed_if_set() { # <env-var-name> <secret-name>
  local value="${!1:-}"
  if [ -n "$value" ]; then
    set_secret "$2" "$value"
  else
    echo "  skipping $2 ($1 not set)"
  fi
}

echo "Seeding secrets into vault: $KV"

# Replace the blocks below with your app's real secrets.

# Example (uncomment and rename to match your app):
# seed_if_set APP_DB_USER 'AppName--DbUser'
# seed_if_set APP_DB_PASSWORD 'AppName--DbPassword'
# seed_if_set APP_JWT_SIGNING_KEY 'Jwt--SigningKey'

# aep-oncor-pdf-extractor (pdf-extractor, Field Services): run once per tier
# against that tier's own vault (KV=kv-pdf-extractor-<tier>-<suffix>) — never
# a shared vault. Secret names use hyphens, not the app's own underscore
# env-var convention — Key Vault secret names only allow [0-9a-zA-Z-].
seed_if_set ANTHROPIC_API_KEY 'Anthropic--ApiKey'
# Entra OIDC client secret — generated out-of-band per
# docs/runbooks/entra-app-registration.md (never declarable in Bicep, see
# modules/entra-app-registration/main.bicep's own header comment for why).
seed_if_set OIDC_CLIENT_SECRET 'Oidc--ClientSecret'
# Session-signing secret — not Entra-specific, just a random value; generate
# fresh per tier (docs/runbooks/entra-app-registration.md §4), never reuse.
seed_if_set SESSION_SECRET 'Session--Secret'

# --------------------------------------------------------------------------
# End of app-specific secrets.
# --------------------------------------------------------------------------

echo "Done. (Secret values were not logged; verify with: az keyvault secret list --vault-name \"\$KV\" -o table)"

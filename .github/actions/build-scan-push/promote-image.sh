#!/usr/bin/env bash
# pike-platform :: .github/actions/build-scan-push/promote-image.sh
#
# ADR-0004 promotion: copies <source-registry>/<app>:<tag> into this
# registry with `az acr import` (no rebuild), then writes the copied
# image's digest to $GITHUB_OUTPUT as digest=<sha256:...>.
#
# Env: REGISTRY (target registry name), SOURCE_ACR_LOGIN_SERVER,
# APP_NAME, TAG, GITHUB_OUTPUT.

set -euo pipefail

: "${REGISTRY:?}" "${SOURCE_ACR_LOGIN_SERVER:?}" "${APP_NAME:?}" "${TAG:?}" "${GITHUB_OUTPUT:?}"

az acr import \
  --name "$REGISTRY" \
  --source "${SOURCE_ACR_LOGIN_SERVER}/${APP_NAME}:${TAG}" \
  --image "${APP_NAME}:${TAG}" \
  --force
digest=$(az acr repository show --name "$REGISTRY" --image "${APP_NAME}:${TAG}" --query digest -o tsv)
echo "digest=${digest}" >> "$GITHUB_OUTPUT"

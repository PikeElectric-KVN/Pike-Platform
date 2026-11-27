#!/usr/bin/env bash
# pike-platform :: .github/actions/build-scan-push/image-ref.sh
#
# Names the image this run builds or promotes, and writes it to
# $GITHUB_OUTPUT:
#   image=<acr-login-server>/<app-name>:<tag>
#   tag=<source-image-tag, or the commit SHA>
#   registry=<the login server's first label>, the name az acr takes
#   commit=<the commit the image was built from>: GITHUB_SHA for a build
#     (build-args.sh bakes it in as COMMIT); for a promotion
#     (SOURCE_ACR_LOGIN_SERVER set) the promoted tag, because a promoted
#     image keeps the commit it was built with and the golden path tags
#     each build with its commit SHA. A smoke test that checks the
#     deployed /version compares against this, not github.sha.
#
# Env: ACR_LOGIN_SERVER, APP_NAME, SOURCE_IMAGE_TAG (may be empty),
# SOURCE_ACR_LOGIN_SERVER (may be empty), GITHUB_SHA, GITHUB_OUTPUT.

set -euo pipefail

: "${ACR_LOGIN_SERVER:?}" "${APP_NAME:?}" "${GITHUB_SHA:?}" "${GITHUB_OUTPUT:?}"
tag="${SOURCE_IMAGE_TAG:-$GITHUB_SHA}"
commit="$GITHUB_SHA"
[ -n "${SOURCE_ACR_LOGIN_SERVER:-}" ] && commit="$tag"

{
  echo "image=${ACR_LOGIN_SERVER}/${APP_NAME}:${tag}"
  echo "tag=${tag}"
  echo "registry=${ACR_LOGIN_SERVER%%.*}"
  echo "commit=${commit}"
} >> "$GITHUB_OUTPUT"

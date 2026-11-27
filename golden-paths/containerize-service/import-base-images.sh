#!/usr/bin/env bash
# pike-platform :: golden-paths/containerize-service/import-base-images.sh
#
# Imports every approved base image (base-images.md) into a target ACR.
# This is what makes the allowlist self-enforcing: once a consuming
# repo's Dockerfile pulls FROM its own domain's ACR instead of
# mcr.microsoft.com directly, an unapproved image simply doesn't exist
# there to pull — no separate CI check, no cross-repo file fetch needed
# (the real problem this replaces: a consuming repo's default
# GITHUB_TOKEN has no read access to this private repo at all, found
# 2026-10-20 the first time any real app reached this check).
#
# Usage: import-base-images.sh <acr-name>
# Run manually (via .github/workflows/import-base-images.yml) once per
# domain ACR when onboarding, and again whenever base-images.md changes
# (a golden-path version bump, AGENTS.md §5).

set -euo pipefail

ACR_NAME="${1:?Usage: $0 <acr-name>}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIST_FILE="$HERE/base-images.md"

# Only fully qualified references are imported: MCR images, and Docker
# Official Images (docker.io/library/...) where MCR has no current
# version. An image named without its registry (e.g. a .NET release
# that hasn't reached GA yet) is documented but deliberately not
# imported.
IMAGES=$(grep -oE '(mcr\.microsoft\.com|docker\.io/library)/[a-zA-Z0-9/_.-]+:[a-zA-Z0-9._-]+' "$LIST_FILE" | sort -u)

for IMAGE in $IMAGES; do
  # MCR images keep their path (dotnet/sdk:10.0); Docker Official
  # Images land under library/ (library/python:3.14-slim).
  DEST="${IMAGE#mcr.microsoft.com/}"
  DEST="${DEST#docker.io/}"
  echo "Importing $IMAGE -> $ACR_NAME/$DEST"
  az acr import --name "$ACR_NAME" --source "$IMAGE" --image "$DEST" --force
done

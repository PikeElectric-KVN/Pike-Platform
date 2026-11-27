# Pike golden path: containerize-service / node (v1.2.0)
# Base image pinned per golden-paths/containerize-service/base-images.md —
# do not change the FROM tag here without updating that file first
# (AGENTS.md §5: a base-image bump is a golden-path version bump).
#
# This is Node 24, the Recommended version. For Latest (Node 26), use
# docker.io/library/node:26-slim in both FROM lines; nothing else
# changes (verified by a real build+run, 2026-10-29: UID 1000 runs it).
#
# Known gap (see base-images.md): no distroless Node.js image exists on
# MCR today, so this stays non-distroless — verified, not an oversight.
#
# Verified via a real build+run (not assumed): this Azure Linux base
# has no useradd/groupadd/adduser (no shadow-utils installed), so a
# non-root UID is set numerically instead — Linux permits running as
# an arbitrary UID with no /etc/passwd entry required.
#
# v1.2.0 (2026-11-16, plan A8): adds a starter app (package.json with a
# lockfile, src/index.js) and src/telemetry.js, which sends requests,
# console logs and metrics to the tier's App Insights when the platform
# sets APPLICATIONINSIGHTS_CONNECTION_STRING. This file's build is
# unchanged.
#
# If your service genuinely can't fit this shape, document why in your
# own README under an "## Exceptions" heading — see this golden path's
# README.md "Escape hatch" section.

FROM mcr.microsoft.com/azurelinux/base/nodejs:24 AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build --if-present

FROM mcr.microsoft.com/azurelinux/base/nodejs:24 AS final
# v1.1.0 (2026-11-16): build-deploy's Trivy gate fails on fixed HIGH or
# CRITICAL findings, and this base carries some between its rebuilds
# (2026-11-16: curl, and nodejs 24.22.1 before 24.22.3). Azure Linux's
# updates fix them, as MDM's services do on their base.
RUN tdnf -y upgrade && tdnf clean all
WORKDIR /app
ENV NODE_ENV=production
COPY package.json package-lock.json ./
RUN npm ci --omit=dev
COPY --from=build --chown=1000:1000 /app/dist ./dist
USER 1000:1000
ENTRYPOINT ["node", "dist/index.js"]

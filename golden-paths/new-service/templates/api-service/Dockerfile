# Pike golden path: new-service / api-service template (v1.5.0)
# Copied from golden-paths/containerize-service/node/Dockerfile (E5) —
# a real GitHub template repo can't reference another repo's files, so
# this is a self-contained copy, not a symlink. If E5's base image
# changes, this template needs its own deliberate bump (AGENTS.md §5:
# a base-image change is a golden-path version bump), not an assumed
# sync.
#
# Known gap (see base-images.md): no distroless Node.js image exists on
# MCR today, so this stays non-distroless — verified, not an oversight.

FROM mcr.microsoft.com/azurelinux/base/nodejs:24 AS build
WORKDIR /app
COPY package.json package-lock.json* ./
RUN npm install
COPY . .
RUN npm run build --if-present

FROM mcr.microsoft.com/azurelinux/base/nodejs:24 AS final
# v1.1.0 (2026-11-16): build-deploy's Trivy gate fails on fixed HIGH or
# CRITICAL findings, and this base carries some between its rebuilds
# (2026-11-16: curl, and nodejs 24.22.1 before 24.22.3). Azure Linux's
# updates fix them, as containerize-service/node v1.1.0 and MDM's
# services do on their base.
RUN tdnf -y upgrade && tdnf clean all
WORKDIR /app
ENV NODE_ENV=production
COPY package.json package-lock.json* ./
RUN npm install --omit=dev
COPY --from=build --chown=1000:1000 /app/dist ./dist
USER 1000:1000
EXPOSE 8080
ENTRYPOINT ["node", "dist/index.js"]

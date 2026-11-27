# Pike golden path: new-service / worker template (v1.4.0)
# Copied from golden-paths/containerize-service/node/Dockerfile (E5) —
# see the api-service template's Dockerfile for why this is a copy,
# not a shared reference.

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
ENTRYPOINT ["node", "dist/index.js"]

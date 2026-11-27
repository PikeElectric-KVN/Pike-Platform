# Pike golden path: new-service — database migrations image (plan P3-4).
# Built and run by deploy.yml's `migrate` job as a Container Apps job in
# the app's resource group, so it reaches the VNet-only Postgres server.
# Build context is the repo root.
#
# Same approved base image as the app's own Dockerfile
# (golden-paths/containerize-service/base-images.md): it has node, which
# migrate.sh uses to read the token, and Azure Linux packages psql.

FROM mcr.microsoft.com/azurelinux/base/nodejs:24
# Azure Linux's updates too, for the same reason as the app's own
# Dockerfile (new-service v1.1.0): the base can carry fixed HIGH or
# CRITICAL findings that fail build-deploy's Trivy gate.
RUN tdnf -y upgrade && tdnf install -y postgresql && tdnf clean all
WORKDIR /migrate
COPY db/migrate.sh ./
COPY db/migrations/ ./migrations/
USER 1000:1000
ENTRYPOINT ["sh", "/migrate/migrate.sh"]

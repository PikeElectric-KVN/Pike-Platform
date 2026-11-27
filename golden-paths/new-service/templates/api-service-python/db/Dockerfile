# Pike golden path: new-service — database migrations image (plan P3-4),
# for the Python templates. Built and run by deploy.yml's `migrate` job as
# a Container Apps job in the app's resource group, so it reaches the
# VNet-only Postgres server. Build context is the repo root.
#
# Same approved base image as the app's own Dockerfile
# (golden-paths/containerize-service/base-images.md): it has python3, which
# migrate.sh uses to get the token, and Debian packages psql. Debian's
# updates and no pip, for the same reason as the app's own Dockerfile: the
# base can carry fixed HIGH or CRITICAL findings that fail build-deploy's
# Trivy gate.

FROM docker.io/library/python:3.14-slim
RUN apt-get update \
 && apt-get -y upgrade \
 && apt-get install -y --no-install-recommends postgresql-client \
 && rm -rf /var/lib/apt/lists/* \
 && python3 -m pip uninstall -y --root-user-action=ignore pip
WORKDIR /migrate
COPY db/migrate.sh ./
COPY db/migrations/ ./migrations/
USER 1000:1000
ENTRYPOINT ["sh", "/migrate/migrate.sh"]

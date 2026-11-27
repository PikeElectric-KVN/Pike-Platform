# pike-platform :: ai-dev-factory/service (BACKLOG.md E23/E24)
# Same base-image convention as golden-paths/containerize-service/python
# (mcr.microsoft.com/azurelinux/base/python:3.12, non-root numeric UID,
# no shadow-utils -- see that Dockerfile's own comments for why).
#
# Needs bash + jq at runtime: server.py shells out to
# golden-paths/database-request/resolve-request.sh (reused validation
# logic, not reimplemented), which itself needs both. Also needs git:
# story A2 -- server.py no longer assumes golden-paths/ is physically
# present in its own tree, it shallow-clones a pinned pike-platform ref
# at startup (ensure_platform_repo()) unless PLATFORM_REPO_LOCAL_PATH
# points it at a bind-mounted/local copy instead (see docker-compose.yml
# and service/.env.example).
#
# /app mirrors the real repo's own relative layout (ai-dev-factory/
# service/server.py, golden-paths/...) rather than flattening it --
# server.py's REPO_ROOT (this service's OWN repo root, for the
# orchestrator scripts and scratch temp files -- not pike-platform's
# golden-paths/, see server.py's comments) is computed relative to its
# own file location (parents[2]), the same computation whether running
# directly from a repo checkout or from this image. The golden-paths/
# copy below is a build-time convenience/fallback matching
# PLATFORM_REPO_LOCAL_PATH=/app for local compose testing -- a real
# deployment clones its own pinned copy at startup instead. Build
# context MUST be the repo root: `docker build -f
# ai-dev-factory/service/Dockerfile .`

FROM mcr.microsoft.com/azurelinux/base/python:3.12

# Unbuffered stdout so startup logging (ensure_platform_repo()'s clone/
# local-path messages included) shows up in `docker logs`/`docker compose
# logs` immediately instead of sitting in Python's block buffer.
ENV PYTHONUNBUFFERED=1

RUN tdnf install -y bash jq git ca-certificates && tdnf clean all

WORKDIR /app
COPY ai-dev-factory/service/ ai-dev-factory/service/
# The exact golden-path pieces this service reuses rather than
# reimplements -- not the whole repo, just what resolve-request.sh needs.
COPY golden-paths/database-request/ golden-paths/database-request/
COPY golden-paths/ai-agent-factory/request-schema.json golden-paths/ai-agent-factory/request-schema.json

RUN chmod +x golden-paths/database-request/resolve-request.sh
# HOME set for the same reason as the containerize-service golden path:
# no /etc/passwd entry exists for an arbitrary numeric UID.
ENV HOME=/home/nonroot
RUN mkdir -p /home/nonroot && chown -R 1000:1000 /home/nonroot /app
USER 1000:1000

EXPOSE 8080
ENTRYPOINT ["python3", "ai-dev-factory/service/server.py"]

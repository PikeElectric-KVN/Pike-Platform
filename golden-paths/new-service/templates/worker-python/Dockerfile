# Pike golden path: new-service / worker-python template (v1.0.0)
# Built like golden-paths/containerize-service/python/Dockerfile (E5,
# v2.2.0): a real GitHub template repo can't reference another repo's
# files, so this is a self-contained copy, not a symlink. If E5's base
# image changes, this template needs its own deliberate bump (AGENTS.md
# §5: a base-image change is a golden-path version bump), not an assumed
# sync. Differences: it copies only src/ (not tests/, db/ or .github/),
# and exposes no port (a worker has no ingress).
#
# python:3.14-slim is the Recommended Python (base-images.md); MCR has no
# Python newer than 3.12, so it is the Docker Official Image. For Latest,
# use python:3.15-slim in both FROM lines. No distroless Python image
# exists on MCR or Docker, so this stays non-distroless.
#
# The non-root UID is set numerically: UID 1000 has no /etc/passwd entry
# in this image, and Linux permits running as an arbitrary UID without one.

FROM docker.io/library/python:3.14-slim AS build
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir --user -r requirements.txt
COPY src/ .

FROM docker.io/library/python:3.14-slim AS final
# build-deploy's Trivy gate fails on fixed HIGH or CRITICAL findings, and
# python:3.14-slim carries some between its rebuilds (2026-11-14: zlib1g
# before deb13u1, and msgpack, setuptools and urllib3 vendored inside pip).
# Debian's updates fix the first; the service never runs pip, so the
# runtime image drops it (containerize-service python v2.2.0). If your
# service runs pip at runtime, install what it needs in the build stage.
RUN apt-get update \
 && apt-get -y upgrade \
 && rm -rf /var/lib/apt/lists/* \
 && python3 -m pip uninstall -y --root-user-action=ignore pip
WORKDIR /app
COPY --from=build --chown=1000:1000 /root/.local /home/nonroot/.local
COPY --from=build --chown=1000:1000 /app .
# HOME must be set: there's no /etc/passwd entry for UID 1000, and Python's
# user site-packages resolution needs $HOME to find /home/nonroot/.local.
# Unbuffered, so log lines reach Container Apps' console logs as they happen.
ENV HOME=/home/nonroot \
    PATH=/home/nonroot/.local/bin:$PATH \
    PYTHONUNBUFFERED=1
USER 1000:1000
ENTRYPOINT ["python3", "main.py"]

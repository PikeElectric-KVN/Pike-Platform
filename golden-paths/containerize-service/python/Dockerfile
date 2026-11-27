# Pike golden path: containerize-service / python (v2.2.0)
# Base image pinned per golden-paths/containerize-service/base-images.md —
# do not change the FROM tag here without updating that file first
# (AGENTS.md §5: a base-image bump is a golden-path version bump).
#
# v2.0.0 (2026-10-29): Python 3.12 (Azure Linux, MCR) -> 3.14 (the
# Recommended version), from the Docker Official Image because MCR has
# no Python newer than 3.12. For Latest, use python:3.15-slim in both
# FROM lines. Pull these from your domain ACR's library/ path, which
# import-base-images.sh fills; see base-images.md.
#
# Known gap (see base-images.md): no distroless Python image exists on
# MCR or Docker, so this stays non-distroless — verified, not an
# oversight.
#
# The non-root UID is set numerically: UID 1000 has no /etc/passwd
# entry in this image, and Linux permits running as an arbitrary UID
# without one. Verified by a real build+run on 2026-10-29.
#
# v2.1.0 (2026-11-13, plan A8): adds a starter main.py (FastAPI hello
# world), a pinned requirements.txt and telemetry.py, which sends traces,
# logs and metrics to the tier's App Insights when the platform sets
# APPLICATIONINSIGHTS_CONNECTION_STRING. This file's build is unchanged.
#
# v2.2.0 (2026-11-14): the final stage applies Debian's updates and
# removes pip, so a new app passes build-deploy's Trivy gate (HIGH and
# CRITICAL findings that have a fix). See the note on that RUN line. If
# your service runs pip at runtime, install what it needs in the build
# stage instead.
#
# If your service genuinely can't fit this shape, document why in your
# own README under an "## Exceptions" heading — see this golden path's
# README.md "Escape hatch" section.

FROM docker.io/library/python:3.14-slim AS build
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir --user -r requirements.txt
COPY . .

FROM docker.io/library/python:3.14-slim AS final
# build-deploy's Trivy scan fails on fixed HIGH findings, and python:3.14-slim
# carries some (2026-11-14: zlib1g before deb13u1, and msgpack, setuptools and
# urllib3 vendored inside pip). Debian's updates fix the first; the service
# never runs pip, so the runtime image drops it. Re-importing the base image
# doesn't help: upstream lags Debian's security updates.
RUN apt-get update \
 && apt-get -y upgrade \
 && rm -rf /var/lib/apt/lists/* \
 && python3 -m pip uninstall -y --root-user-action=ignore pip
WORKDIR /app
COPY --from=build --chown=1000:1000 /root/.local /home/nonroot/.local
COPY --from=build --chown=1000:1000 /app .
# HOME must be set explicitly: there's no /etc/passwd entry for UID
# 1000 (see note above), and Python's user-site-packages resolution
# needs $HOME to find /home/nonroot/.local — verified by a real build
# that failed with ModuleNotFoundError until this was added (Azure Linux
# 3.12 image; still required on python:3.14-slim, re-verified).
ENV HOME=/home/nonroot
ENV PATH=/home/nonroot/.local/bin:$PATH
USER 1000:1000
# python3 works on every Python image; the Azure Linux image this
# template used before had no `python` symlink.
ENTRYPOINT ["python3", "main.py"]

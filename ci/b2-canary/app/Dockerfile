# pike-platform :: ci/b2-canary/app/Dockerfile
# The B2 canary job (ci/b2-canary/README.md). Same shape as
# golden-paths/containerize-service/python: Python 3.14 slim from MDM's
# domain ACR (import-base-images.sh fills library/), non-root UID 1000.

FROM crmdmnonprodeastus2001.azurecr.io/library/python:3.14-slim AS build
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir --user -r requirements.txt
COPY main.py .

FROM crmdmnonprodeastus2001.azurecr.io/library/python:3.14-slim AS final
# build-deploy's Trivy scan fails on fixed HIGH findings, and python:3.14-slim
# carries some (2026-11-14: zlib1g before deb13u1, and msgpack, setuptools and
# urllib3 vendored inside pip). Debian's updates fix the first; the job never
# runs pip, so the runtime image drops it. MDM's services do the same upgrade
# (tdnf -y upgrade) on their own base.
RUN apt-get update \
 && apt-get -y upgrade \
 && rm -rf /var/lib/apt/lists/* \
 && python3 -m pip uninstall -y --root-user-action=ignore pip
WORKDIR /app
COPY --from=build --chown=1000:1000 /root/.local /home/nonroot/.local
COPY --from=build --chown=1000:1000 /app .
ENV HOME=/home/nonroot
ENV PATH=/home/nonroot/.local/bin:$PATH
ENV PYTHONUNBUFFERED=1
USER 1000:1000
ENTRYPOINT ["python3", "main.py"]

# New service: changelog

Each template with a container image is versioned on its own; the
version is the first line of its `Dockerfile`, and covers everything in
that template's folder, `db/` included. Templates become an app's own
repo when it's created, not referenced, so a new version reaches an
existing app only when its team copies the change across (`AGENTS.md`
§5). Add the entry here in the same PR as the change. A version is
released when it's on `main` with its entry dated, and
`template-image-scan` (`containerize-service-tests.yml`, build-deploy's
Trivy gate on each template's real images) passed on that PR. New apps
are created from the template repos, so they get it once an org owner
runs `publish-template-repos.sh --apply` for that template.

## api-service

### v1.5.0 (2026-11-19)

- `deploy.yml` and `promote-prod.yml` pass `tcp-probes: true`, so every
  new api-service gets TCP startup, readiness and liveness probes on port
  8080 in every environment (Tier 1 standard). Before, an app had no
  probes unless its team turned them on.
- To take it: add `tcp-probes: true` under `target-port: 8080` in both
  workflows' deploy job.
- `platform-bindings: true` isn't on yet: it needs a config file and the
  bindings secret the app's unit writes (#495, after the next prod tag).

### v1.4.0 (2026-11-18)

- `promote-prod.yml` sizes prod to the Tier 1 standard: 1 vCPU, 2Gi, 2
  to 10 replicas, so two copies always run and one can fail or be
  replaced without an outage. Non-prod (`deploy.yml`) keeps the workflow
  defaults: 0.5 vCPU, 1Gi, 0 to 3 replicas. Larger sizes or more than 10
  prod replicas need a cloud-team review.
- To take it: copy the four sizing lines into your `promote-prod.yml`'s
  deploy job. An app whose `scale` block (config file) sets replicas
  keeps those.

### v1.3.0 (2026-11-16)

- `src/telemetry.js` (the same file as containerize-service node v1.2.0)
  sends requests, console logs and metrics to the tier's App Insights
  with the Azure Monitor OpenTelemetry Distro, as the app's managed
  identity, when `APPLICATIONINSIGHTS_CONNECTION_STRING` is set; off
  otherwise (plan A8). `src/index.js` configures it first and flushes it
  on SIGTERM. `package.json` gains `@azure/monitor-opentelemetry` 1.20.1
  and `@azure/identity` 4.14.1, pinned exactly, with a lockfile.
- `deploy.yml` doesn't pass `platform-bindings: true` yet, so a new app's
  telemetry stays off until it does (GAPS.md #199).
- To take it: copy `src/telemetry.js`, the two dependencies and
  `package-lock.json`, and the first two and last lines of
  `src/index.js`.

### v1.2.0 (2026-11-16)

- New `.github/workflows/promote-prod.yml` (plan B5): a `vX.Y.Z` tag on the
  commit uat runs promotes that image (and the migrate image) to prod with
  no rebuild, runs the migrations, deploys, and publishes a GitHub release
  with generated notes. Canary is on (D-CAN): 10%, 50%, then all traffic, with automatic rollback. Needs build-deploy v2.5.0 for canary and the
  domain's prod tier for the `__PROD_*__` values.
- To take it: copy `promote-prod.yml` into your repo and replace its
  placeholders with your app's prod values (the platform team has them).

### v1.1.0 (2026-11-16)

- `Dockerfile`'s final stage and `db/Dockerfile` apply Azure Linux's
  updates (`tdnf -y upgrade`). An app created from v1.0.0 fails its
  first build-deploy run at the Trivy gate on the base image itself:
  `curl` before 8.11.1-14 (CRITICAL) and `nodejs` before 24.22.3
  (HIGH). Same fix as containerize-service node v1.1.0.
- To take it: copy the new `RUN tdnf -y upgrade && tdnf clean all` line
  into your `Dockerfile` after `FROM ... AS final`, and change
  `db/Dockerfile`'s `RUN` line to
  `RUN tdnf -y upgrade && tdnf install -y postgresql && tdnf clean all`.

### v1.0.0

- First version.

## api-service-python

### v1.0.0 (2026-11-19)

- First version: the api-service template in Python, so a Tier 1 app can
  start from Python as easily as from Node.js. Feature for feature the
  same as api-service v1.5.0:
  - `deploy.yml` and `promote-prod.yml` are api-service's, job for job:
    `build-deploy-api-service.yml`, TCP probes on in every environment,
    Tier 1 prod sizing (1 vCPU, 2Gi, 2 to 10 replicas), canary in prod,
    migrations first when `db/migrations/*.sql` exists, promote not
    rebuild.
  - `src/main.py`: FastAPI on uvicorn, `GET /health` on 8080, telemetry
    configured first, logs through `logging`, telemetry flushed in the
    lifespan shutdown when Container Apps sends SIGTERM (exit 0).
  - `src/telemetry.py`: containerize-service python v2.2.0's bootstrap
    (Azure Monitor OpenTelemetry Distro 1.8.11, the app's managed
    identity) plus `shutdown()`, which flushes spans, logs and metrics.
  - `Dockerfile` from `python:3.14-slim` (Recommended), Debian's updates
    and no pip in the runtime image, so it passes build-deploy's Trivy
    gate; installs `requirements.txt` and copies only `src/`; UID 1000.
  - `db/`: the same migrations as the Node templates, on a
    `python:3.14-slim` image with Debian's `postgresql-client`;
    `migrate.sh` gets the Entra token with python3 instead of curl and
    node.
  - pytest tests (`tests/`, `requirements-dev.txt`, `pyproject.toml`),
    devcontainer, README, RUNBOOK, SLO.
- No `platform-bindings: true` yet, as api-service v1.5.0 (#495).

## worker-python

### v1.0.0 (2026-11-19)

- First version: the worker template in Python, feature for feature the
  same as worker v1.4.0: `build-deploy-worker.yml`, Tier 1 prod sizing
  (0.5 vCPU, 1Gi, 1 to 10 replicas), migrations, promote not rebuild;
  each unit of work is a SERVER span (`tick()`), shown in App Insights as
  a request named `heartbeat`; telemetry flushed after the loop stops on
  SIGTERM. Same `telemetry.py`, `Dockerfile` (no port) and `db/` as
  api-service-python. Adds `opentelemetry-api` 1.45.2, the version the
  Distro's SDK pins, so the two share one tracer.

## worker

### v1.4.0 (2026-11-18)

- `promote-prod.yml` sizes prod to the Tier 1 standard: 0.5 vCPU, 1Gi, 1
  to 10 replicas, so queued work starts without a cold start. Use 1 vCPU
  and 2Gi for heavy processing. Non-prod (`deploy.yml`) keeps the
  workflow defaults: 0 to 3 replicas. Larger sizes or more than 10 prod
  replicas need a cloud-team review.
- To take it: copy the four sizing lines into your `promote-prod.yml`'s
  deploy job.

### v1.3.0 (2026-11-16)

- Same telemetry bootstrap as api-service v1.3.0. Each heartbeat is a
  span, which App Insights shows as a request named `heartbeat`: wrap
  each unit of real work the same way. Adds `@opentelemetry/api` 1.9.1
  (the version the Distro uses, so the two share one tracer).

### v1.2.0 (2026-11-16)

- New `.github/workflows/promote-prod.yml` (plan B5): a `vX.Y.Z` tag on the
  commit uat runs promotes that image (and the migrate image) to prod with
  no rebuild, runs the migrations, deploys, and publishes a GitHub release
  with generated notes. Needs build-deploy v2.5.0 for canary and the
  domain's prod tier for the `__PROD_*__` values.
- To take it: copy `promote-prod.yml` into your repo and replace its
  placeholders with your app's prod values (the platform team has them).

### v1.1.0 (2026-11-16)

- Same change as api-service v1.1.0, to `Dockerfile` and
  `db/Dockerfile`.

### v1.0.0

- First version.

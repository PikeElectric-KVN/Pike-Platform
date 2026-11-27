# __APP_NAME__

Created from Pike's `new-service` golden path (`worker-python`
template: the `worker` archetype in Python, `BACKLOG.md` `E19`). Same
model as the `api-service-python` template, minus
inbound HTTP ingress — a worker processes work, it doesn't serve
requests.

- `src/main.py` — a heartbeat stub; replace `do_work()` and the loop in
  `run()` with your real queue/event consumer, keeping one span per unit
  of work (`tick()`; see "Telemetry").
- `Dockerfile`/`.devcontainer` built like `golden-paths/containerize-
  service/python` (`E5`) — Pike's approved Recommended Python image,
  `python:3.14-slim`. The image installs `requirements.txt` only and
  copies `src/`.
- `tests/` — pytest tests for the starter. Add yours next to them.
- `.github/workflows/deploy.yml`, pre-wired to call
  `build-deploy-worker.yml` (`E6`) with your domain's values already
  substituted.
- `SLO.md` — deliberately has no p99 latency target (a worker has no
  request/response cycle); default 99.9% availability, meant to be
  overridden with a documented reason once you have a real
  throughput/lag metric of your own.
- `RUNBOOK.md` — empty but structured, for what only your team knows
  about this specific service.

## Running it locally

```bash
python3.14 -m venv .venv && . .venv/bin/activate
pip install -r requirements-dev.txt
pytest
python src/main.py   # logs a heartbeat every 30 seconds; Ctrl+C to stop
```

Or open the repo in its dev container, which installs the same.

Dependencies are pinned exactly. Add runtime ones to `requirements.txt`
(the image installs it) and test-only ones to `requirements-dev.txt`.

## Releasing to prod

`.github/workflows/promote-prod.yml` releases to prod when you push a tag:

```bash
git tag -a v1.0.0 -m "First release" <commit uat runs>
git push origin v1.0.0
```

- **What you tested is what ships.** The tag must be `vX.Y.Z`, and uat must
  run the image built from the tagged commit; otherwise nothing deploys.
- **No rebuild.** The image (and the migrate image, if you have
  migrations) is copied from the non-prod registry to prod by the
  domain's promotion identity (ADR-0004).
- **Migrations run first**, as in dev, then the app.
- **Sized for prod** (Tier 1 standard): 0.5 vCPU, 1Gi, 1 to 10 replicas,
  so queued work starts without a cold start; 1 vCPU and 2Gi for heavy
  processing. Non-prod uses the workflow defaults (0 to 3 replicas).
- **Release notes** are generated from the commits since the last tag.
- **Approval.** The `prod` GitHub environment has a required reviewer, and
  allows only `v*` tags.

Prod needs the domain's prod tier and the app's prod onboarding: the
`__PROD_*__` placeholders, the `prod` and `uat` environments' variables
(`UAT_RESOURCE_GROUP` on `uat`) and `ACR_PROMOTION_CLIENT_ID`. Until then
the workflow can't run; ask the platform team.

## Telemetry

`src/telemetry.py` sends each unit of work (a span, shown as a request),
`logging` records and metrics to your domain tier's Application
Insights, as this app's managed identity, when
`APPLICATIONINSIGHTS_CONNECTION_STRING` is set; without it, telemetry is
off and nothing else changes. Keep `import telemetry` and
`telemetry.configure()` as the first two statements of `src/main.py`,
and `telemetry.shutdown()` after the loop stops on SIGTERM. Log with
`logging.getLogger(...)`, not `print`: log records reach App Insights,
prints don't. See `golden-paths/containerize-service/README.md`,
"Telemetry with no hand wiring", in pike-platform.

## Database

If your workload request asked for a Postgres database, put your schema
in `db/migrations/` and `deploy.yml` applies it before each deploy. See
`db/README.md`. Without it, the migration jobs are skipped.

## If you see unsubstituted placeholders in this repo

The fulfillment step (`BACKLOG.md` `S19.3`) hasn't substituted real
values yet. Check with the platform team rather than guessing.

## Escape hatch

See `golden-paths/new-service/SPEC.md`.

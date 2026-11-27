# __APP_NAME__

Created from Pike's `new-service` golden path (`worker` archetype,
`BACKLOG.md` `E19`). Same model as the `api-service` template, minus
inbound HTTP ingress — a worker processes work, it doesn't serve
requests.

- `src/index.js` — a heartbeat stub; replace with your real queue/event
  consumer, keeping one span per unit of work (see "Telemetry").
- `Dockerfile`/`.devcontainer` copied from `golden-paths/containerize-
  service/node` (`E5`).
- `.github/workflows/deploy.yml`, pre-wired to call
  `build-deploy-worker.yml` (`E6`) with your domain's values already
  substituted.
- `SLO.md` — deliberately has no p99 latency target (a worker has no
  request/response cycle); default 99.9% availability, meant to be
  overridden with a documented reason once you have a real
  throughput/lag metric of your own.
- `RUNBOOK.md` — empty but structured, for what only your team knows
  about this specific service.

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
- **Release notes** are generated from the commits since the last tag.
- **Approval.** The `prod` GitHub environment has a required reviewer, and
  allows only `v*` tags.

Prod needs the domain's prod tier and the app's prod onboarding: the
`__PROD_*__` placeholders, the `prod` and `uat` environments' variables
(`UAT_RESOURCE_GROUP` on `uat`) and `ACR_PROMOTION_CLIENT_ID`. Until then
the workflow can't run; ask the platform team.

## Telemetry

`src/telemetry.js` sends each unit of work (a span, shown as a request),
console logs and metrics to your domain tier's Application Insights, as this app's managed identity, when
`APPLICATIONINSIGHTS_CONNECTION_STRING` is set; without it, telemetry is
off and nothing else changes. Keep `require("./telemetry").configure()`
as the first statement of `src/index.js`, and `telemetry.shutdown()` in
the SIGTERM handler. See `golden-paths/containerize-service/README.md`,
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

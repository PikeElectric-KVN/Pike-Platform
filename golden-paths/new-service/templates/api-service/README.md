# __APP_NAME__

Created from Pike's `new-service` golden path (`api-service` archetype,
`BACKLOG.md` `E19`). This repo already has:

- A minimal Node.js HTTP starter (`src/index.js`) — replace the
  framework, keep `GET /health` returning 200 (Container Apps uses it
  for liveness/readiness) and listening on `process.env.PORT`.
- `Dockerfile`/`.devcontainer` copied from `golden-paths/containerize-
  service/node` (`E5`) — Pike's curated, MCR-verified Node base image.
- `.github/workflows/deploy.yml`, pre-wired to call the real
  `build-deploy-api-service.yml` (`E6`) with your domain's values
  already substituted (registry, resource group, Log Analytics
  workspace) — you don't fill these in, `E19`'s fulfillment step did.
- `SLO.md` — a default 99.9% availability / 500ms p99 target, set by
  the platform, meant to be overridden with a documented reason, not
  silently edited.
- `RUNBOOK.md` — empty but structured. Platform-level failure modes
  are already covered by `docs/runbooks/container-apps.md`; this is
  for what only your team knows about this specific service.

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
- **Canary** (api-service): the new revision takes 10%, then 50%, then all
  traffic, checked for restarts and 5xx at each step, and rolls back by
  itself on a breach. Turn it off only with a written reason in
  `promote-prod.yml` (D-CAN).
- **Release notes** are generated from the commits since the last tag.
- **Approval.** The `prod` GitHub environment has a required reviewer, and
  allows only `v*` tags.

Prod needs the domain's prod tier and the app's prod onboarding: the
`__PROD_*__` placeholders, the `prod` and `uat` environments' variables
(`UAT_RESOURCE_GROUP` on `uat`) and `ACR_PROMOTION_CLIENT_ID`. Until then
the workflow can't run; ask the platform team.

## Telemetry

`src/telemetry.js` sends requests, console logs and metrics to your
domain tier's Application Insights, as this app's managed identity, when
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

That means the fulfillment step (`BACKLOG.md` `S19.3`) hasn't
substituted real values yet, or wasn't run for this request. Don't
guess values — check with the platform team.

## Escape hatch

If this service genuinely doesn't fit the `api-service` shape (e.g.,
you actually need `worker` or `static-frontend` instead, or a
significantly different deploy model), document why in this README
under an `## Exceptions` heading and note it in the PR that changes
this file — see `golden-paths/new-service/SPEC.md`.

## Prerequisites already handled

See `golden-paths/build-deploy/api-service/README.md` for what
`deploy.yml` assumes exists (a Container Apps environment for your
domain, the deploying identity's `AcrPull` grant, the OIDC app
registration) — all of this is domain-level setup handled once, not
per-service.

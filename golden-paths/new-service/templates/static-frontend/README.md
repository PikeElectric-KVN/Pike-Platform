# __APP_NAME__

Created from Pike's `new-service` golden path (`static-frontend`
archetype, `BACKLOG.md` `E19`). No Dockerfile here on purpose — static
assets deploy to Azure Static Web Apps directly, not through a
container (`golden-paths/build-deploy/static-frontend/README.md`
explains why).

- `src/index.html` — replace with your real frontend (any framework;
  `npm run build` just needs to produce `dist/`).
- `.github/workflows/deploy.yml`, pre-wired to call
  `build-deploy-static-frontend.yml` (`E6`) with your domain's resource
  group already substituted.
- `SLO.md` / `RUNBOOK.md` — starting points only. Unlike
  `api-service`/`worker`, `E9`'s alerting doesn't cover this archetype
  yet, so there's no platform-level monitoring or runbook to defer to
  — `SLO.md` says so plainly rather than implying coverage that
  doesn't exist.

## If you see unsubstituted placeholders in this repo

The fulfillment step (`BACKLOG.md` `S19.3`) hasn't substituted real
values yet. Check with the platform team rather than guessing.

## Escape hatch

See `golden-paths/new-service/SPEC.md`.

## No database step

The api-service and worker templates have a `db/` folder and migration
jobs for an app with a Postgres database. This one doesn't: a static site
has no server side to use a database. Put the data behind an
`api-service` and call it from here.

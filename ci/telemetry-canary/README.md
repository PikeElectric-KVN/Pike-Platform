# Telemetry canary: each template's telemetry, proven live

`.github/workflows/telemetry-canary.yml` is plan A8's acceptance test
(`GAPS.md` #199): each template's hello world, deployed the way a new
service is, sends telemetry that's found by KQL in MDM dev's App Insights
under its own `cloud_RoleName`. Every run proves it again; it isn't a
one-time check.

1. It deploys five canaries with build-deploy at a released version and
   `platform-bindings: true`, which supplies
   `APPLICATIONINSIGHTS_CONNECTION_STRING` and `AZURE_CLIENT_ID`. Each is
   built from its template's own folder on `main`, unchanged:

   | Canary | Template | build-deploy |
   |---|---|---|
   | `otel-canary-python` | `golden-paths/containerize-service/python` | api-service |
   | `otel-canary-dotnet` | `golden-paths/containerize-service/dotnet` | api-service |
   | `otel-canary-node` | `golden-paths/containerize-service/node` | api-service |
   | `otel-canary-api-service` | `golden-paths/new-service/templates/api-service` | api-service |
   | `otel-canary-worker` | `golden-paths/new-service/templates/worker` | worker |

2. `check.sh` queries `appi-mdm-dev-eastus2-001` until each canary has a
   record sent after the run started:
   - **An HTTP canary:** its bootstrap's startup line in `traces`,
     `Telemetry on: sending to Application Insights as <app>`.
     `cae-mdm-dev-eastus2-001` has public network access off, so a GitHub
     runner can't send the canaries requests. The startup line goes the
     same way a request would: the Distro, an Entra token as the app's
     identity, and the app's role name. Requests themselves are proven
     locally by `containerize-service.tests.ps1`.
   - **The worker:** its `heartbeat` spans in `requests`, one every 30
     seconds, with no ingress.

   It passes when every canary has a record. After 15 minutes it fails,
   naming the canaries that never reported.

The five canaries are pike-platform's own apps, not MDM services. Each
runs one replica, so each new revision starts and logs its line without
any traffic.

## When it runs

- **On merge to `main`** of a change to any of the five templates, this
  folder or the workflow. So a template change that breaks telemetry
  shows up on `main` the same day.
- **Mondays 14:40 UTC.** This catches an Azure, Distro or platform change
  that happens between template changes.
- **By hand** (Actions, from `main`).
- **On the PR that follows each build-deploy release.** The `uses:` refs
  are the release being proven (`@v2.6.0`), never `@main` or `@v2`.
  Bumping them to the new `@vX.Y.Z` and merging runs this canary; a green
  run is the api-service and worker evidence for `promote.sh`, as the B2
  canary's is for container-apps-job.

`otel-canary-api-service` deploys with `rollout: canary` (plan B4), the
way the new-service prod template does, in two 2-minute steps. Nothing
sends it traffic, so the gate judges restarts only, with no smoke test.
The other four use `rollout: single`.

It runs from `main` only. The `guard` job refuses any other ref, and the
`telemetry-canary` environment allows only `main`.

## What it is in Azure

All of it is in `rg-mdm-dev`, declared in that resource group's unit
(`workloads/mdm/nonprod/rg-mdm-dev/main.bicepparam`, the
`otel-canary-*` components). Per canary:

| Thing | Name | Notes |
|---|---|---|
| Identity | `id-deploy-otel-canary-<stack>-dev` | Trusts `repo:PikeElectric/pike-platform`, environment `telemetry-canary` only. It gets app-platform-stack's usual AcrPush, Contributor on `rg-mdm-dev` and environment join, plus Monitoring Metrics Publisher on the App Insights component, which every component gets. |
| Key Vault | `kv-oc<p,d,n,a,w>-dev-…` | Holds the `platform-bindings` secret only. |
| Container App | `otel-canary-<stack>` | Created by the workflow, not the unit (as for every MDM app). One replica. |

The canaries have no MDM data access: no Service Bus, no Postgres role and
no secrets. Their alerts are off; the workflow run is the signal.

The check signs in as the python canary's identity. Its Contributor on
`rg-mdm-dev` covers App Insights' query action, and the query is scoped to
the one component.

## One-time setup (repo admin)

1. **The `telemetry-canary` GitHub environment** in pike-platform:
   deployment branches `main` only, no reviewer (it writes only to its own
   apps in dev). Environments aren't managed from this repo.
2. **After `rg-mdm-dev`'s unit deploys with the components**, set two
   variables per canary on that environment, ten in all. `<STACK>` is
   `PYTHON`, `DOTNET`, `NODE`, `API_SERVICE` or `WORKER`:

   | Variable | Value |
   |---|---|
   | `OTEL_CANARY_<STACK>_AZURE_CLIENT_ID` | The unit's `componentClientIds` output, `otel-canary-<stack>` entry's `deployIdentityClientId` |
   | `OTEL_CANARY_<STACK>_AZURE_KEY_VAULT_NAME` | The vault name in that entry's `keyVaultUri` |

   They're prefixed so a missing one can't fall back to the repo's own
   `AZURE_CLIENT_ID`. The workflow passes each deploy identity's resource
   ID itself, because the ID is fixed by the name. The tenant comes from
   the repo's `AZURE_TENANT_ID`.

## Tests

`telemetry-canary.tests.ps1` (iac-ci, `network_module` filter) checks the
wiring between the workflow, `dev.yaml` and the unit, and runs `check.sh`
against a stubbed `az`.

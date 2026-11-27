# B2 canary: event-triggered jobs, proven live

`.github/workflows/b2-canary.yml` proves build-deploy's
`trigger-type: Event` (plan B2, v2.4.0) against a real Container Apps
Job in MDM dev, on every run, not once:

1. It deploys `ci/b2-canary/app` as the `b2-canary` job with
   `build-deploy-container-apps-job.yml` at the release under test,
   `trigger-type: Event` and `platform-bindings: true`. The scale rule
   (`dev.yaml`) names the job's own `b2-canary` queue.
2. `check.sh` sends three messages to that queue and checks that three
   executions start and succeed, the queue empties, and two minutes later
   nothing more has started. Any failed execution fails the run. If no
   execution starts at all, KEDA couldn't read the queue: the run says to
   look for scaler errors, which is how GAPS #197 (is Data Receiver
   enough for KEDA?) gets answered.

Why a canary of our own (Joel, 2026-11-13): none of MDM's jobs is shaped
for one execution per message. They're date-driven or scheduled passes,
and the per-message work on `employee-changes` is already done by the
concur-connector worker. Converting one would change what MDM does in dev
to test the platform.

## When it runs

- **On the PR that follows each build-deploy release.** The workflow's
  `uses:` ref is the release being proven (`@v2.6.0`), never `@main` or
  `@v2`. Bumping it to the new `@vX.Y.Z` and merging runs the canary; a
  green run is B2's evidence for `promote.sh`.
- **Mondays 14:10 UTC**, to catch a platform or Azure change between
  releases.
- **By hand** (Actions, from `main`).

From `main` only: the `guard` job refuses any other ref, and the
`b2-canary` environment allows only `main`.

## What it is in Azure

All in `rg-mdm-dev`, declared in its unit
(`workloads/mdm/nonprod/rg-mdm-dev/main.bicepparam`, the `b2-canary`
component and `serviceBusQueues`):

| Thing | Name | Notes |
|---|---|---|
| Queue | `b2-canary` in `sb-mdm-dev-eastus2-001` | One-hour TTL, expired messages dropped (not dead-lettered), 3 deliveries. |
| Identity | `id-deploy-b2-canary-dev` | Trusts `repo:PikeElectric/pike-platform`, environment `b2-canary` only. Data Receiver and Data Sender on the `b2-canary` queue only. app-platform-stack's usual AcrPush, Contributor on `rg-mdm-dev` and environment join. |
| Key Vault | `kv-b2c-dev-…` | Holds the `platform-bindings` secret only. |
| Job | `b2-canary` | Created by the workflow, not the unit (as for every MDM job). Event trigger, 0 to 3 executions, 300 s timeout. |

The job has no MDM data access: no Postgres role, no secrets, no
`employee-changes` grant. Its job-failure alert is off; the workflow run
is the signal.

The check sends as the job's own identity, so one identity covers both.
It's scoped to one queue nobody else uses.

## One-time setup (repo admin)

1. **The `b2-canary` GitHub environment** in pike-platform: deployment
   branches `main` only, no reviewer (it writes only to its own job and
   queue in dev). Environments aren't managed from this repo.
2. **After `rg-mdm-dev`'s unit deploys with the component**, set three
   variables on that environment:

   | Variable | Value |
   |---|---|
   | `B2_CANARY_AZURE_CLIENT_ID` | The unit's `componentClientIds` output, `b2-canary` entry's `deployIdentityClientId` |
   | `B2_CANARY_AZURE_DEPLOY_IDENTITY_ID` | `/subscriptions/ad482d17-e1b7-496f-9d97-f56b905c6530/resourceGroups/rg-mdm-dev/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-deploy-b2-canary-dev` |
   | `B2_CANARY_AZURE_KEY_VAULT_NAME` | The vault name in that entry's `keyVaultUri` |

   They're prefixed so a missing one can't fall back to the repo's own
   `AZURE_CLIENT_ID`. The tenant comes from the repo's `AZURE_TENANT_ID`.

## Tests

`b2-canary.tests.ps1` (iac-ci, network_module filter) checks the wiring
between the workflow, `dev.yaml` and the unit, and runs `check.sh` against
stubbed `az` and `curl`.

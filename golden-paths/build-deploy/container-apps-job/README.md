# Build & deploy: container-apps-job

**Status: in development.** See "Launch readiness" below.

Deploys a cron-scheduled batch/extraction job as a
`Microsoft.App/jobs` resource — a different ARM resource type from
`api-service`/`worker` (`Microsoft.App/containerApps`), not a
parameterized variant of one. Per `golden-paths/new-service/SPEC.md`'s
"Original open questions" #2, this is deliberately its own short golden
path rather than a fork of the api-service/worker/static-frontend
composition.

## Usage

```yaml
jobs:
  deploy:
    uses: PikeElectric/pike-platform/.github/workflows/build-deploy-container-apps-job.yml@v2
    with:
      dockerfile-path: dotnet/Dockerfile
      app-name: my-extractor-job
      environment: dev
      acr-login-server: pikeacr.azurecr.io
      container-apps-environment-name: cae-mdm-dev
      resource-group: rg-mdm-dev
      cron-expression: "0 2 * * *"
      # Reads MY_SVC_AZURE_CLIENT_ID, MY_SVC_AZURE_DEPLOY_IDENTITY_ID,
      # AZURE_TENANT_ID and AZURE_SUBSCRIPTION_ID from the `dev` GitHub
      # environment. Omit vars-prefix in a repo with one app.
      vars-prefix: MY_SVC_
    permissions:
      actions: read
      contents: read
      id-token: write
      attestations: write
      security-events: write
```

Environment variables and Key Vault references come from `config-file`; see
[`api-service/README.md`](../api-service/README.md#runtime-config).

Same prerequisites as `api-service/README.md` (existing Container Apps
environment, `AcrPull` on the managed identity, OIDC app registration).
`deploy-identity-resource-id` is `app-platform-stack`'s own
`deployIdentityId` output (the Azure resource ID, not `client-id`'s
AAD app ID) — the Job reuses this identity as its own runtime
identity, rather than a fresh system-assigned one, since that identity
already has `AcrPull`/`AcrPush` on the registry (GAPS.md #118 —
`--registry-identity system`'s own auto-grant doesn't reliably resolve
a registry living in a different resource group than the Job).

`trigger-type` is `Schedule` (the default, runs on `cron-expression`)
or `Manual` (runs only when started: `az containerapp job start`, the
ARM API, or `run-after-deploy`). Both apply on every deploy, so
changing either one changes the existing Job; switching type replaces
the old trigger's config. Use `Manual` for a Job that has to exist
before it may fire (credentials or settings not ready), or one an
outside scheduler starts. `cron-expression` is required for
`Schedule` and must be left out otherwise.

`trigger-type: Event` (v2.4.0) runs the Job once per message on a
Service Bus queue or subscription the Job receives on. The queue or
subscription goes in `config-file`'s `scale` section, and the Job needs
`platform-bindings: true`; KEDA reads the queue as the Job's own
identity, with no connection string. See
[Event-triggered jobs](../README.md#event-triggered-jobs-trigger-type-event-plan-b2).

`trigger-type: Registry` (v2.6.0, ADR-0013) leaves the trigger and
timeout to the Job's pike-platform unit, which registers them in its
workload request's `jobs` section. Every deploy leaves both alone; pass
no `cron-expression`. See
[Jobs whose unit owns the trigger](../README.md#jobs-whose-unit-owns-the-trigger-trigger-type-registry-adr-0013).

## What's different from `worker`

- Deploys `Microsoft.App/jobs`, not `Microsoft.App/containerApps` — no
  replicas to keep warm, no ingress, no min/max-replicas inputs.
- Trigger type is `Schedule`, `Manual`, `Event` or `Registry`. `Event` takes only
  Service Bus rules; open a platform request for another event source.
- **No alert wiring in the workflow.** As for the other archetypes in
  v2, alerts belong to the app's pike-platform unit. Per-execution
  failure alerting for Jobs is being added there for MDM first.
- The job's own application logic (e.g. a lease-guard table to prevent
  overlapping runs) is entirely the consuming app's concern — nothing
  here coordinates between executions.

## Deploy model

Git-triggered declarative apply — see
`golden-paths/build-deploy/README.md`'s "GitOps model" section. Same
model, applied to `az containerapp job create/update` instead of
`az containerapp create/update`.

## Escape hatch

See `golden-paths/build-deploy/README.md`.

## Launch readiness

**Not yet met**, beyond what `golden-paths/build-deploy/README.md`
tracks for the other archetypes: no alerting for job-execution failure,
and this hasn't yet had a real consuming app deploy through it (first
real usage is expected via the MDM platform's extractor jobs,
`MDM-Platform-Design.md` §7).

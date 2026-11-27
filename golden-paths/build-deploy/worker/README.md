# Build & deploy: worker

**Status: in development.** See "Launch readiness" below.

Deploys a containerized background/queue-processing service to Azure
Container Apps — same deploy model as `api-service`, but with no
inbound HTTP ingress configured (a worker has nothing to receive
traffic on).

## Usage

```yaml
jobs:
  deploy:
    uses: PikeElectric/pike-platform/.github/workflows/build-deploy-worker.yml@v2
    with:
      dockerfile-path: dotnet/Dockerfile
      app-name: my-worker
      environment: dev
      cost-center: CC-1234
      owner: checkout-team
      acr-login-server: pikeacr.azurecr.io
      container-apps-environment-name: cae-field-services-dev
      resource-group: rg-field-services-dev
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
A worker that consumes a Service Bus queue or subscription can scale on
it, down to zero, with `scale` in the same file (no `http` rules: a
worker has no ingress); see
[Scale and KEDA rules](../README.md#scale-and-keda-rules-scale-in-config-file-plan-b1).

Same prerequisites as `api-service/README.md` (existing Container Apps
environment, `AcrPull` on the managed identity, OIDC app registration).
Alerts are created by the app's pike-platform unit, not by this
workflow (v2) — see `docs/runbooks/container-apps.md`. `deploy-identity-resource-id` is
`app-platform-stack`'s own `deployIdentityId` output (the Azure
resource ID, not `client-id`'s AAD app ID) — the app reuses this
identity for registry auth instead of a fresh system-assigned one
(GAPS.md #118).

## Deploy model

Git-triggered declarative apply — see
`golden-paths/build-deploy/README.md`'s "GitOps model" section.

## Escape hatch

See `golden-paths/build-deploy/README.md`.

## Launch readiness

See `golden-paths/build-deploy/README.md`. Same two open gaps as
`api-service`: no alert proven to fire via a live synthetic fault yet,
and no on-call rotation tool wired in (email-only, by explicit
decision).

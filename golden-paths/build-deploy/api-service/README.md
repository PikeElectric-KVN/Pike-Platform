# Build & deploy: api-service

**Status: in development.** See "Launch readiness" below.

Deploys a containerized HTTP service to Azure Container Apps (the
default compute target — `E14`, `GAPS.md` #20). Pairs naturally with
`golden-paths/containerize-service/` for the Dockerfile itself.

## Usage

```yaml
jobs:
  deploy:
    uses: PikeElectric/pike-platform/.github/workflows/build-deploy-api-service.yml@v2
    with:
      dockerfile-path: dotnet/Dockerfile
      app-name: my-service
      environment: dev
      cost-center: CC-1234
      owner: checkout-team
      acr-login-server: pikeacr.azurecr.io
      container-apps-environment-name: cae-field-services-dev
      resource-group: rg-field-services-dev
      target-port: 8080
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

## Runtime config

Set `config-file` to a YAML file in your repo, one per environment, e.g.
`services/my-service/deploy/dev.yaml`:

```yaml
env:
  LOG_LEVEL: info
  ALLOWED_ORIGINS: https://my-app.pike.com
secrets:
  # variable name: secret name in the app's own Key Vault
  DATABASE_URL: database-url
  CONCUR_CLIENT_SECRET: concur-client-secret
```

Every deploy applies it, and the file is the whole set: a variable you
delete from it is removed from the app. Each secret becomes a Key Vault
reference that the app's deploy identity reads at run time (it has Key
Vault Secrets User on the app's vault from `app-platform-stack`), so no
secret value passes through GitHub. Put the secret value in the vault
once (a Secrets Officer does that; see `secretsOfficers` in your
workload request). Set `<vars-prefix>AZURE_KEY_VAULT_NAME` on the GitHub
environment, or pass `key-vault-name`, when the file has secrets. The
same input works for `worker` and `container-apps-job`.

The same file can also take a `scale` section (replicas, at most 30,
and KEDA rules: Service Bus through the app's identity, `http`, `cron`);
see [Scale and KEDA rules](../README.md#scale-and-keda-rules-scale-in-config-file-plan-b1).
`ingress: internal` (v2.4.0) limits the app to callers in its own Container
Apps environment; see
[Ingress](../README.md#ingress-ingress-in-config-file-plan-b3).

Alerts (image pull failure, crash-loop, scale-ceiling saturation) are
created by the app's pike-platform unit, not by this workflow (v2;
GAPS.md #115). See `docs/runbooks/container-apps.md` for what to do
when one fires. Deploys of the same app to the same environment queue
rather than overlap, and size, scale and port inputs apply on every
deploy. Upgrading from v1: see `../CHANGELOG.md`.

**Prerequisites** (one-time, not per-deploy):
- A Container Apps environment already exists for your domain
  (`modules/container-apps`, `E14`) — this workflow deploys an app
  *into* an existing environment, it doesn't create one.
- The generic (non-`bicep-template-path`) deploy path reuses your
  `app-platform-stack` deploy identity (`deploy-identity-resource-id`
  input — its `deployIdentityId` output, the Azure resource ID, not
  `client-id`'s AAD app ID) as the Container App's own runtime
  identity for registry auth, since that identity already has
  `AcrPull`/`AcrPush` on the registry granted at app-stack deploy time
  (`modules/container-registry/acr-pull-assignment.bicep`) — not a
  fresh system-assigned identity needing its own grant (`GAPS.md`
  #118).
- An Entra app registration with OIDC federated credential (no stored
  secret) and `Contributor` scoped to the target resource group — see
  `docs/entra-permission-catalog.md`.

## Health probes

Set `tcp-probes: true` to give the app TCP startup, readiness and
liveness probes on `target-port`. A replica gets about 100 seconds to
start listening, leaves rotation after about 50 seconds of refused
connections, and restarts after about 30. Off by default, and without it
the app has no probes: Container Apps adds its defaults only to apps
created in the portal.

TCP only proves the port accepts connections. HTTP probes on `/health`
and `/ready` need those endpoints to answer without sign-in. That isn't
supported yet; request it through `docs/capability-intake.md`.

## Deploy model

Git-triggered declarative apply, not continuous GitOps reconciliation
— see `golden-paths/build-deploy/README.md`'s "GitOps model" section
for why, and what the real tradeoff is.

## Escape hatch

See `golden-paths/build-deploy/README.md`.

## Launch readiness

See the top-level `golden-paths/build-deploy/README.md`'s "Launch
readiness" section — `E9` wired real alerting, a dashboard, and
runbooks for this archetype. Two items are still genuinely open (not
just unwritten): no alert has been proven to fire against a live
synthetic fault yet, and there's no on-call rotation tool wired in
(email-only, by explicit decision). Status stays "in development"
until both close.

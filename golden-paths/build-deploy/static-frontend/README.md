# Build & deploy: static-frontend

**Status: in development.** See "Launch readiness" below.

Deploys a static frontend (built assets — HTML/CSS/JS) to Azure Static
Web Apps, not Container Apps. A static frontend has no server process
to run; containerizing it just to serve files from behind Container
Apps would add operational surface (an image to scan/patch, a running
replica to size) for something that doesn't need compute at all.

## Usage

```yaml
jobs:
  deploy:
    uses: PikeElectric/pike-platform/.github/workflows/build-deploy-static-frontend.yml@v2
    with:
      app-name: my-frontend
      environment: dev
      resource-group: rg-field-services-dev
      app-location: /
      output-location: dist
      build-command: npm ci && npm run build
      # Reads AZURE_CLIENT_ID, AZURE_TENANT_ID and AZURE_SUBSCRIPTION_ID
      # from the `dev` GitHub environment (or set vars-prefix).
    permissions:
      contents: read
      id-token: write
```

**Prerequisites**: an Entra app registration with OIDC federated
credential (no stored secret) and `Contributor` scoped to the target
resource group. The Static Web App resource itself is created
idempotently by the workflow on first run — no manual portal step.

**No stored deployment token**: the workflow fetches a fresh deployment
token via `az staticwebapp secrets list` on every run rather than
asking your repo to store one as a secret.

## Deploy model

Git-triggered declarative apply — the deployed content *is* what's
committed to the repo at the triggering commit. See
`golden-paths/build-deploy/README.md`'s "GitOps model" section for how
this compares to the AKS escalation path's real Flux reconciliation.

## Escape hatch

See `golden-paths/build-deploy/README.md`.

## Launch readiness

Not yet run through `docs/launch-readiness-checklist.md` — done once
across all three archetypes together (`S6.5`).

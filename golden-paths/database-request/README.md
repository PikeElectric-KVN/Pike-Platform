# Golden path: Database Provisioning

**Status: in development** — not yet self-service. See "Launch
readiness" below.

Per `AGENTS.md` §2.3: self-service is a config-file PR (engine, tier,
environment) against the fixed catalog in `catalog.json` — not a
freeform request. If your need doesn't fit the catalog, that's an
escalation (see below), not something to improvise via a manual Azure
Portal action or an ad hoc Bicep module.

## Approved catalog

| Engine | Tiers | Auth |
|---|---|---|
| `sql-database` (`modules/sql-database`) | `dev-small` (serverless, auto-pause), `prod-standard` | Microsoft Entra-only — no SQL login/password exists to leak or rotate |
| `postgresql-flexible-server` (`modules/postgresql-flexible-server`) | `dev-small` (Burstable), `dev-general-purpose` (no HA; where Burstable isn't available), `prod-standard` (General Purpose) | Microsoft Entra-only by default (this AVM module's own default) |

`prod-standard` on both engines is zone-redundant, keeps geo-redundant
backups and keeps 35 days of point-in-time restore (G5, accepted
2026-11-05). It applies to **new** servers only. Postgres geo-redundant
backup is fixed when the server is created and can't be added or removed
afterwards. Callers pinned to `@v1` get it only when `v1` moves (§5
versioning).

Full SKU details: `capabilities/sql-database/catalog.json` and
`capabilities/postgresql-flexible-server/catalog.json`, the source of
truth since F4. `catalog.json` here is a copy for callers pinned to `@v1`,
which read it from their tag. A contract test
(`platform-mcp/tests/test_capabilities.py`) fails if the two disagree, so
a tier change goes in both places; the copy goes with the next
database-request major. Both engines connect over private
networking only (`publicNetworkAccess: Disabled`) — a private endpoint
for `sql-database`, a delegated subnet for
`postgresql-flexible-server`'s VNet-integrated model.

## Usage

1. Add a config file describing your request, e.g.
   `databases/checkout-db.json`:
   ```json
   {
     "engine": "sql-database",
     "tier": "dev-small",
     "workloadName": "checkout",
     "environment": "dev",
     "applicationName": "checkout-service",
     "owner": "checkout-team",
     "costCenter": "CC-1234"
   }
   ```
2. Call the pipeline from your workflow:
   ```yaml
   jobs:
     provision:
       uses: PikeElectric/pike-platform/.github/workflows/database-request.yml@v1
       with:
         config-path: databases/checkout-db.json
         resource-group: rg-field-services-dev
         log-analytics-workspace-id: /subscriptions/.../workspaces/law-field-services
         private-endpoint-subnet-id: /subscriptions/.../subnets/private-endpoints
         private-dns-zone-id: /subscriptions/.../privateDnsZones/privatelink.database.windows.net
         entra-admin-group-id: <your team's Azure - <app> DB Admins group object ID>
         entra-admin-group-name: "Azure - checkout SQL Admins"
         notification-emails: '["checkout-team@pike.com"]'
         client-id: ${{ vars.AZURE_CLIENT_ID }}
         tenant-id: ${{ vars.AZURE_TENANT_ID }}
         subscription-id: ${{ vars.AZURE_SUBSCRIPTION_ID }}
         deploy: ${{ github.ref == 'refs/heads/main' }}
   ```
3. Open the PR — CI resolves your config against the catalog and posts
   a `what-if` plan. An unapproved engine/tier fails the check
   immediately with a pointer to escalation, not a silent fallback.
4. On merge to `main`, the same resolved plan is actually applied, and
   the `E9` alert set (`modules/alerts-database`: storage nearing
   capacity, CPU saturation, connection exhaustion) is deployed
   alongside it — see `docs/runbooks/databases.md`.

## Native credential exception (`E17`, `GAPS.md` #41)

Both engines are Entra-only by default, deliberately — no password to
leak or rotate. If your client (an app's driver/ORM, or a human-facing
DBA tool) genuinely can't do Entra token auth, this is a real,
supported exception — **`postgresql-flexible-server` only**. SQL
Database's `azureADOnlyAuthentication` is an exclusive, server-wide
toggle with no per-database override (verified against Microsoft's
own docs) — supporting the same exception there needs a whole separate
server with Entra-only turned off, a bigger, distinct catalog addition
tracked separately, not available here.

Mirrors `golden-paths/app-identity-request`'s `longLivedSecretReason`
pattern: an explicit, logged exception, not a hidden default. Add
`nativeCredentialException` to your config:

```json
{
  "engine": "postgresql-flexible-server",
  "tier": "prod-standard",
  "workloadName": "piketrack",
  "environment": "prod",
  "applicationName": "piketrack-api",
  "owner": "field-services-team",
  "costCenter": "CC-4521",
  "nativeCredentialException": {
    "reason": "Legacy connection pooler doesn't support Entra token auth",
    "accessType": "both",
    "appPrincipalId": "<the app's managed identity/service principal object ID — required for 'app' or 'both'>",
    "humanGroupId": "<an Entra GROUP object ID, never an individual user — required for 'human' or 'both'>",
    "humanGroupName": "Azure - <scope> DB Admins"
  }
}
```

What actually happens, end to end:
1. `resolve-request.sh` validates the exception (engine restriction,
   required fields per `accessType`) and sets `passwordAuth: Enabled`
   in the resolved Bicep parameters — the server gets **mixed-mode**
   auth (Entra + password simultaneously), not a second server.
2. After the server deploys, `database-request.yml`'s
   `native-credential-exception` job connects using the pipeline's own
   Entra token (it must already be a member of the server's Entra
   admin group — a real, one-time prerequisite, not something this
   pipeline grants itself) and creates the native role via `CREATE
   ROLE`/`ALTER ROLE` — this can't be a Bicep resource, a native
   Postgres role isn't an ARM object.
3. The generated password is stored in Key Vault (`key-vault-name`
   input, required for this path) with a **90-day native Key Vault
   expiration** — not a silently-permanent secret.
4. `Key Vault Secrets User` is granted on that **specific secret only**
   (never vault-wide) to the app's principal and/or the named human
   group, per `accessType` — this is the entire "checkout" mechanism;
   nothing bespoke.

**Deliberately not built**: full credential rotation. Generating and
storing the password is the easy part; rotating it without breaking an
active connection is real, separate work — tracked as a fast-follow,
not bundled here. The 90-day expiration is the interim safeguard: past
that date, the secret becomes unreadable in Key Vault, which is a
forcing function to rotate, not rotation itself.

## Escape hatch

A custom engine, unusual size, or cross-region replication doesn't fit
this catalog — that's explicitly **not** self-service (`AGENTS.md`
§2.3). Don't improvise it as a one-off Bicep module or a manual portal
action. Go through `docs/capability-intake.md` instead.

## Launch readiness (`S7.5`, updated by `E9`)

Run against `docs/launch-readiness-checklist.md`, last updated
2026-09-17:

- **Telemetry flows**: **met** — both modules wire `diagnosticSettings`
  to the central Log Analytics workspace by default (no manual step).
- **Alerting for known failure modes**: **built** (`E9`) —
  `database-request.yml` deploys `modules/alerts-database` (storage
  nearing capacity, CPU saturation, connection exhaustion) alongside
  every real database deploy. Metric names verified against Microsoft
  Learn per engine (SQL's `connection_failed` vs. PostgreSQL's plural
  `connections_failed` genuinely differ), and the module was deployed
  for real against a live scratch SQL database before being considered
  done, not just built and reasoned about.
  **Not yet met**: no alert has been proven to fire against an actual
  synthetic fault (e.g. filling a test database past the storage
  threshold and watching the alert trigger) — that's the one piece of
  "built" that isn't yet "proven," per `AGENTS.md` §4.
- **Dashboard, filterable by owning team**: **met** —
  `modules/platform-workbook`, shared across every golden path's
  resources, not database-specific.
- **On-call/escalation path defined**: **still not met, by explicit
  decision** — email-only for now; see `docs/runbooks/databases.md`.
- **Runbook for top 2-3 failure modes**: **met** —
  `docs/runbooks/databases.md`.
- **Rollback without platform-team intervention**: **partially met** —
  reverting the config-file PR and re-running the pipeline updates the
  SKU/tier via the same idempotent deployment; it does not cover
  data-loss scenarios (there's no automated restore step here — Azure's
  own point-in-time restore is available but not wired into this
  pipeline).

**Still marked "in development."** Same two genuine gaps as
`build-deploy`: a live-fired-alert proof, and a real on-call path.

# P3: databases as a section of the workload request

**Status:** plan; D1–D5 accepted 2026-11-10 (section 8) · **Level of this doc:** L0 · **Date:** 2026-11-10

**Source items:**
- implementation plan §4 BF6: `database-request.yml` checks out private
  pike-platform with the caller's token (the GAPS #115/#125 failure mode),
  "absorbed by P3 (databases as request sections)";
- implementation plan §8 gaps: "databases still go through the
  database-request golden path (P3)";
- the first real need: Field Services' `unittrack` (an api-service plus a
  Postgres database). Joel chose MDM's route for its admin on 2026-11-10:
  a workload identity is the server's Entra admin, not a people group.

Nothing in this plan has been built, and no Azure, Entra or GitHub change
has been made.

---

## 1. Recommendation in one paragraph

A workload request gets an optional `database` section:

```json
"database": { "engine": "postgresql-flexible-server" }
```

- **Where it goes.** The engine renders a Postgres Flexible Server into the
  app's own unit, through `modules/app-database`: the unit gets a generated
  `main.bicep` that deploys app-platform-stack and app-database side by side.
  (P3-2 first put it in app-platform-stack behind a switch, the way A4 did
  messaging. Bicep inlines a module even when its condition is false, so the
  stack's compiled size doubled and rg-mdm-dev, with ~20 copies, failed
  `DeploymentSizeExceeded` on 2026-11-10. The database moved out.)
- **Topology.** Its subnet and private DNS zone come from the domain
  topology, never from the requester.
- **Size and settings.** They come from `capabilities/postgresql-flexible-server`,
  the non-prod default plus fallbacks; prod waits for prod.
- **Who is admin.** The server's Entra admin is a dedicated **migrate
  identity** that app-database creates beside the deploy identity. It
  is federated to the app repo's `migrate` GitHub environment only, so:
  - schema changes run from the app repo's pipeline as that identity;
  - the app's deploy identity and runtime never hold server admin;
  - no person holds standing admin.

  This is MDM's pattern (its `db-migrate` component's identity is the
  admin), without needing a second component, which the engine can't
  render yet (section 3).
- **Network.** For Field Services this needs no new network: the Postgres
  subnets and the hub zone link already exist. It needs one grant, so
  the deploy identity can join the subnets (section 5, P3-1, L3).
- **database-request.** `database-request.yml` stays as it is for its
  pinned callers, of which there are none in app repos. Requests stop
  pointing at it.

## 2. Verified facts this plan rests on (checked 2026-11-10)

| # | Fact | Source |
|---|---|---|
| F1 | `database-request.yml` does `actions/checkout` of `PikeElectric/pike-platform` (private) with no token, so a calling app repo's `GITHUB_TOKEN` can't read it ("Repository not found", GAPS #115/#125). No app repo calls it. | `.github/workflows/database-request.yml`; GAPS #115, #125; G5 inventory |
| F2 | Field Services non-prod already has Postgres-delegated subnets: `snet-postgres-dev` `10.240.43.0/26`, `-qa` `10.240.43.64/26`, `-uat` `10.240.43.128/26`, in `vnet-fieldservices-nonprod-eastus2-001` | `workloads/field-services/nonprod/rg-fieldservices-shared/main.bicep` |
| F3 | The hub zone `privatelink.postgres.database.azure.com` (rg-dns-privatelink) has a live link `link-vnet-fieldservices-nonprod` to that VNet. **The link isn't in the repo.** | `az network private-dns link vnet list` (read-only); repo grep |
| F4 | `id-iac-deploy-workloads-nonprod` (ad0f642c…) already holds Network Joiner on that hub zone. It's scoped to the zone and not per unit, so every unit deployed by that identity can register a server in it. | `modules/iac-deploy-workloads-nonprod-rg-grant/zone-instances/mdm-nonprod-rg-mdm-dev.bicepparam` |
| F5 | The same identity has **no** right to join subnets of the Field Services VNet. It has only the RBAC Grantor on `rg-fieldservices-shared`. | `az role assignment list` (read-only) |
| F6 | ops-request-assistant's three Postgres servers (`psql-ops-request-assistant-{dev,qa,uat}-eastus2-001`, Burstable `Standard_B2s`, v18) already run in those subnets, with password auth on and admin `Azure - ops-request-assistant DB Admins`. **They're not in their units.** | Resource Graph and `az postgres flexible-server microsoft-entra-admin list` (read-only); repo grep |
| F7 | Burstable places fine in the Field Services subscription (F6), so the catalog's `dev-small` default works there. MDM's subscription needs the `dev-general-purpose` fallback. | F6; `capabilities/postgresql-flexible-server/catalog.json` |
| F8 | The engine refuses to render a request with more than one component (`renderable_components`: the workload-stack module isn't built, D-COMPONENTS). | `platform-mcp/pike_request_engine/__init__.py` |
| F9 | `modules/postgresql-flexible-server` already takes `entraAdminPrincipalType: 'ServicePrincipal'`, `delegatedSubnetId`, `privateDnsZoneId` and `passwordAuthEnabled` (default off). | module params |
| F10 | MDM's admin is `db-migrate`'s deploy identity; db-migrate creates the services' database roles (`DB_SERVICE_ROLES`). | `workloads/mdm/nonprod/rg-mdm-dev/main.bicep{,param}` |

## 3. Why a migrate identity, not a second component

MDM gets least privilege by giving admin to a separate component. A
request can't have two components until the workload-stack module exists
(F8), and making the app's own deploy identity the admin would hand full
server admin to every app deploy. A **third identity in the same unit**
gives the same separation now:

| Identity | Created by | Federated to | Can |
|---|---|---|---|
| deploy (exists) | app-platform-stack | app repo, `dev`/`qa`/`uat` environments | deploy the Container App; read its Key Vault |
| **migrate (new)** | app-database, only when `database` is set | app repo, **`migrate` environment** only | Entra admin of the workload's server: run migrations, create roles |
| runtime | the app's Container App | – | the database role migrate grants it, never admin |

The app repo's template gets migration jobs (P3-4). **Built differently
from the line above:** the server is reachable only inside the VNet, so the
migrations run as a Container Apps job in the app's resource group, which
the deploy identity deploys and starts and which runs as the migrate
identity. Nothing runs in a GitHub `migrate` environment, so the migrate
identity's `environment:migrate` credential (P3-2) is unused, and the
separation is weaker than this table says: the deploy identity (Contributor
on the RG) can attach the migrate identity to a job, as it always could.
What still holds is that no person and no app runtime is admin, and the
admin token exists only inside the migrations job. That's where the hand-run schema SQL goes, for example
unittrack's `001_unittrack_inscope_schema.sql`. When workload-stack lands,
a request may name a component as admin instead, and the migrate identity
stays the default for single-component apps.

## 4. Request section and topology

**Request** (`capabilities/postgresql-flexible-server/request-section.schema.json`,
assembled into `request.schema.json` by the engine, as messaging is):

| Field | Required | Meaning |
|---|---|---|
| `engine` | yes | `postgresql-flexible-server` only at first. `sql-database` is a later PR (its admin is a single `administrators` block and private endpoints, not delegated subnets) |
| `profile` | no | A catalog profile name; default is the stage's default plus fallbacks. G4's guard applies: refuse, don't raise |
| `databases` | no | Database names to create on the server; default is one named after the workload |

There are deliberately no admin, network, SKU, password or HA fields. The
platform supplies them, and `nativeCredentialException` stays a
database-request-only path until someone needs it here.

**Domain topology** (`domains/<domain>.json`, per non-prod tier):

```json
"postgres": {
  "delegatedSubnetId": ".../vnet-fieldservices-nonprod-eastus2-001/subnets/snet-postgres-dev",
  "privateDnsZoneId": ".../rg-dns-privatelink/.../privatelink.postgres.database.azure.com"
}
```

A tier without a `postgres` block makes a `database` request `blocked`
("cloud-team setup"), the same rule as a missing Service Bus namespace for
messaging. F5's consistency test checks that each ID is declared by a unit.
F3's link isn't, so P3-1 codifies it.

**Server naming:** `psql-<workload>-<env>-eastus2-001`. The engine's
duplicate check and `find_existing` flag a clash with an adopted server.

## 5. Build order (each its own PR, tests in the same PR)

| # | PR | Level | Depends | Tests | Applied by |
|---|---|---|---|---|---|
| **P3-1** | **Field Services Postgres network, codified.** (a) The hub zone's live `link-vnet-fieldservices-nonprod` as code, matching live exactly: a no-op what-if. (b) A VNet-scoped Network Joiner for the deploy identity on `vnet-fieldservices-nonprod-eastus2-001`, the same shape as MDM's `vnetJoins` (O8), on the Field Services onboarding grant or its shared grant instance. (c) `postgres` blocks for dev/qa/uat in `domains/field-services.json`. | **L3: network RBAC** | – | Pester on the instance; topology consistency test; what-if shows one Create (the assignment) and NoChange for the link | Joel |
| **P3-2** | **app-platform-stack: optional database.** New params (`postgres*`); creates the migrate identity and its federated credential (`environment:migrate`), and the server via `modules/postgresql-flexible-server` with the migrate identity as admin. When unset, compiled output is byte-identical, so no existing unit changes. *Superseded 2026-11-10: the conditional modules still compiled into every copy of the stack (245 KB to 461 KB), which took rg-mdm-dev past ARM's deployment size limit. The same resources are now `modules/app-database`, and a database unit's generated `main.bicep` deploys it beside the stack.* | **L1** | – | Bicep build of every app-platform-stack unit unchanged; Pester for the new path; what-if NoChange on pdf-extractor and ops-request-assistant | pipeline |
| **P3-3** | **Engine: `database` section.** Schema section, render into P3-2's params, `check_request` plan entry ("platformSupplies": subnet, zone, profile), `blocked` without a topology block, G4 guard, `get_capabilities`/MCP text. | **L1** | P3-1(c), P3-2 | pytest at the engine and MCP interfaces; fixtures render identically without the section; a crewboard-with-database fixture renders the expected unit | pipeline |
| **P3-4** | **Template migrations, run inside the VNet.** The server has no public access, so a GitHub runner can't reach it and a `migrate` job on the runner (the first design) can't connect. Instead, the api-service and worker templates get three jobs before the deploy: `db-check` (off unless the repo has `db/migrations/*.sql` and the tier's environment has the database variables), `migrate-image` (`db/Dockerfile`, migrations plus `migrate.sh`, deployed with `build-deploy-container-apps-job.yml@v2` as a Manual job `<app>-migrate` in the app's RG) and `migrate` (the deploy identity attaches the migrate identity to that job, starts it and waits). The job gets an Entra token from Container Apps' identity endpoint as the migrate identity and runs each file once with `psql` (`ON_ERROR_STOP`, `sslmode=require`, one transaction per file, recorded in `schema_migrations`). static-frontend gets none: no server side. `wire-app` sets `AZURE_MIGRATE_CLIENT_ID`, `POSTGRES_SERVER_FQDN` and `POSTGRES_DATABASE_NAME` on the tier's environment (`dev`); no `migrate` environment is created, since nothing runs there (section 3 note). | **L1** (templates; republished with `publish-template-repos.sh --apply`) | P3-2 | `db-migrate.tests.ps1` (migrate.sh against real Postgres over SSL, stub identity endpoint); template structure in `build-deploy.tests.ps1`; `onboard-units.sh` tests for the new variables | pipeline; republish by an org owner |
| **P3-5** | **First use: unittrack (dev)**, by the unittrack team's own request PR. Its schema SQL moves to `db/migrations/001_….sql`. | per request | P3-1…P3-4 | Its PR's what-if: Creates only | pipeline, after cloud-engineers approval (`nonprod-onboarding`) |
| P3-6 | Docs: `database-request` README points requests at P3; `docs/runbooks/databases.md` covers the migrate identity; GAPS BF6 closed for requests. | L0 | P3-3 | – | – |

P3-1 and P3-2 don't depend on each other and can run in parallel. P3-3
needs both.

## 6. What P3 doesn't do

- **Adopt ops-request-assistant's live servers (F6).** They're drift: live
  but not in their units. By the drift rule they get codified as they are
  (password auth on, the per-app admin group) in their own PR, separate
  from P3. They don't move to the migrate identity unless someone decides
  that later.
- **Prod.** There's no prod deploy identity yet (GAPS #148). The
  `prod-standard` profile exists, but a prod `database` request is
  `blocked` until prod lands. *Update 2026-11-16 (F4): Field Services prod
  takes database requests at `prod-standard` in `snet-db`; the migrate
  identity has no GitHub credential in prod.*
- **Move `database-request.yml` callers.** It has no app-repo callers (F1).
  It stays at `v1` and is retired at its next major.
- **SQL Database.** A later PR, with its own admin and private-endpoint shape.
- **Several servers per workload, read replicas, cross-region.** These are
  capability intake (`docs/capability-intake.md`).

## 7. Security and SOC

- No person gets standing server admin. Admin is the workload's migrate
  identity, used only by the migrations job inside the VNet (P3-4; section 3
  note: the deploy identity starts that job, so reviewers on the tier's
  environment are what gate a migration).
- Entra-only auth by default (`passwordAuthEnabled: false`), no public
  network access, a delegated subnet only.
- P3-1's join right is limited to one VNet and the Network Joiner role
  (join only, no edit), for the one deploy identity: the same shape as
  MDM's, which Joel approved in O8.
- Every creation is a request PR: rendered, previewed by the what-if gate,
  and approved by cloud-engineers for a new unit (O3).

## 8. Decisions for Joel

| # | Decision | Recommendation (all accepted by Joel, 2026-11-10) |
|---|---|---|
| D1 | A migrate identity per workload, federated to a `migrate` environment, as the server admin | Yes (section 3) |
| D2 | P3-1's VNet join goes on the Field Services onboarding grant (`vnetJoins`, pipeline-applied like MDM's), not a hand-deployed instance | Yes, it's the O8 pattern |
| D3 | Codify the live hub zone link in P3-1 rather than leave it as drift | Yes, by the drift rule |
| D4 | Adopting ops-request-assistant's live servers is a separate PR, codified as they are | Yes |
| D5 | Default profile for Field Services non-prod: `dev-small` (Burstable works there, F7) | Yes |

## 9. Open checks during the build

- Whether `modules/postgresql-flexible-server`, given a ServicePrincipal
  admin and a database list, needs the migrate identity's object ID **and**
  its display name, as MDM passes. Settle it in P3-2's what-if.
- Whether the what-if gate reads the federated credential's subject on a
  new identity as `unverifiable` (#337). If so, add a noise entry.
- `snet-postgres-dev` is a /26 with one server today. Size it again when a
  third server lands.

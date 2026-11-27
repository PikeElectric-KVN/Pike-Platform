# Capability folders

One folder per capability the platform offers through a catalog
(implementation plan F4, M2). Each holds:

- `catalog.json`: what the capability offers, in the one shape every
  capability shares (`capability.schema.json`);
- optionally `request-section.schema.json`, the part of a workload request
  it adds, with `requestSection` in the catalog naming the property.
  `messaging` (plan A4), `postgresql-flexible-server` (P3), `storage`
  (S-3), `payload-archive` (C2) and `jobs` (ADR-0013) have one. `jobs` is the one section Bicep
  doesn't build: the engine renders it into `jobs.json` in each unit and
  `ci/units/job-triggers.sh` applies it, because the job resource itself
  is build-deploy's. Its section is also the whole of a domain's
  jobs-only file (`workload-requests/jobs-request.schema.json`, assembled
  the same way).

The module that builds the capability stays in `modules/`.

| Field | Meaning |
|---|---|
| `status` | `supported` (self-service), `preview` (built, not self-service yet; `statusNote` says why and who to ask) or `retired` (existing consumers only) |
| `nonprod` | The profile dev, qa and uat get, then the ordered fallbacks for when Azure can't place it |
| `prod` | The profile prod gets unless a request names another |
| `profiles.*` | Each profile's `stage`, `resilience`, `rtoMinutes`, `rpoMinutes`, `description` and flat `settings` (what the module is given). Every non-prod profile is `none` with null RTO/RPO; prod defaults are `zonal` or above |
| `creationOnly` | Settings Azure fixes at creation, each with why. The creation-only guard (G4) refuses a change to one on an existing resource, from a request or from an edit here |
| `sharedIn` | For a capability whose requests share one instance per domain tier: the `domains/<domain>.json` tier key naming it (`messaging`: `serviceBus`, `storage`: `storage`). Its profile is the instance's `profile` there, else this catalog's default |
| `family` | Groups capabilities offered as one choice: `database`'s members are its engines |
| `retention` | Storage only (plan C1): blob lifecycle profiles (`short`, `standard`), their `default`, and the tiers `forced` to one (dev and qa: `short`). `modules/app-storage`'s `retention` parameter turns one into the account's lifecycle policy; an account that names none has no policy. No immutability (WORM) profile until D-RET is decided |

## Payload archive (C2): why a separate account

A lifecycle policy is account-wide: Azure keeps one per storage account.
Archive containers come from many requests, so a per-container rule in the
domain's storage account would make every archive request rewrite one
policy owned by a cloud-team unit (and would put a delete rule on the
account that holds apps' other data). Instead each domain tier gets an
archive account of its own (`domains/<domain>.json` `archive`), built by
the cloud team with `modules/app-storage` and its profile's `retention`.
Its policy is set once, in that unit; requests add only a container and
container-scoped grants, as storage requests do. The cost is that a tier's
archive has one retention: a request asking for another is refused (G4
style), and dev and qa are always `short`.

## Tier policy (G4)

Accepted 2026-11-05: refuse, not raise.

- `resilience` is what a profile commits to: `none` < `zonal` <
  `regional-dr` < `active-active`. `rtoMinutes` and `rpoMinutes` are
  what its own recovery path delivers after the primary region is lost
  (Microsoft's documented figure, not an SLA); `null` is no commitment.
- **D-RTO figures, accepted 2026-11-10 (Joel) as proposed:**

  | Profile | RTO / RPO (minutes) |
  |---|---|
  | `postgresql-flexible-server` and `sql-database` `prod-standard` (geo-restore) | 720 / 60 |
  | `storage` `prod-standard` (GZRS) | 60 / 15 |
  | `messaging` `prod-premium` (no geo-replication) | no commitment |

  Postgres `highAvailability` stays changeable, not creation-only: Azure
  can turn HA on or off on an existing server. G5 applies it to new
  servers only by decision. A change to these figures is a catalog edit
  the cloud team reviews.
- A prod request states `prod.resilience` (or gets `zonal`). The engine
  compares it with every shared instance the request uses and refuses
  one that falls short, with the reason and the escalation route. It
  never changes the shared instance.
- The creation-only guard compares everything resolved before and after
  a change: every profile here, every domain tier's shared instance and
  every request's own resources. A creation-only setting that changes
  on any of them is refused. CI runs it on every PR
  (`generate-from-request.sh --guard`); `check_request` runs it against
  the committed request. To change one, add a new profile for new
  resources; re-creating an existing one is cloud-team work.

## Who reads them

- The request engine (`platform-mcp/pike_request_engine`) loads every
  folder. It assembles the MCP's `get_capabilities` answer from them and
  validates requests against `workload-requests/request.schema.json` with
  the folders' request sections in it.
- `modules/app-storage` reads `storage/catalog.json` with
  `loadJsonContent`, so editing it changes what MDM's dev unit deploys
  (a `retention` profile edit changes only accounts that name one).
  `ci/units/affected-units.sh` follows that, and the PR previews the unit.
- `golden-paths/database-request/catalog.json` is a copy of the database
  folders in the old shape, for database-request callers pinned to `v1`.
  It goes with the next database-request major. Until then a tier change
  goes in both places.

## Checks

```bash
ci/units/generate-from-request.sh --capabilities
ci/units/generate-from-request.sh --guard --base origin/main
cd platform-mcp && uv run --group dev pytest tests/test_capabilities.py
```

The contract test covers every folder: the schema, that the defaults and
fallbacks name profiles of the right stage, that creation-only fields are
real settings, and that the derived files still match.

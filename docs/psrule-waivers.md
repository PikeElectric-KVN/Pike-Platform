# PSRule for Azure — accepted waivers

Findings from running PSRule for Azure (`PSRule.Rules.Azure` v1.47.0)
against `modules/*/main.bicep`, using the `main.tests.bicepparam`
fixture in each module directory. Every finding not listed here has
been resolved in the module itself — this file exists only for the
findings we're explicitly not fixing right now, and why.

Wiring these into an enforced CI baseline (a `ps-rule.yaml` exclusion
list) is `S3.1` work in `BACKLOG.md` (E3); until then, this file is
the source of truth for what's been consciously accepted.

**Adoption-mode deployment units** (ADR-0007 §8) aren't waived here
finding by finding. `iac-ci` reports PSRule findings on them in the job
summary instead of failing, because they describe live resources as they
are. They become fully enforced once the unit is `mode: managed`.

---

## modules/key-vault

### Azure.Deployment.SecureParameter (AZR-000408)
**Finding**: `secretsOfficerGroupIds` and `secretsReaderGroupIds` (both
`array` params) are flagged as not using a `@secure()` decorator.

**Waived because**: these parameters hold Entra ID **group object
IDs**, not credentials or secrets — object IDs are directory metadata,
not sensitive in the way a password or connection string is. Marking
them `@secure()` would suppress them from deployment logs/outputs with
no actual confidentiality benefit, at the cost of debuggability.

**Revisit if**: a future version of this rule (or a Pike-specific
policy) starts distinguishing "sensitive-shaped" identifiers from
actual secrets — until then, no action needed.

---

## modules/app-platform-stack

### Azure.KeyVault.Firewall (AZR-000355)
**Finding**: `properties.networkAcls.defaultAction` doesn't exist —
the vault has no network firewall restricting it to specific clients.

**Waived because**: this module shipped with `networkAcls.defaultAction:
'Deny'` + `bypass: 'AzureServices'` originally, but removed it
2026-10-03 after the first real end-to-end app deploy proved it
unworkable: Key Vault's `AzureServices` trusted-service bypass does not
cover a VNet-integrated Container App's own managed-identity secret
reference fetch (confirmed against Microsoft's own documentation — the
same known limitation already documented for App Service/Functions Key
Vault references). No other app's Key Vault in this tenant was
actually protected by an equivalent setting either —
`pike-trac-webservice`'s own vault (created before this module existed)
has always had `networkAcls: null` and never exercised this
combination — so removing it matches the platform's actual current
baseline rather than a restriction this module uniquely imposed but
never validated against a real consumer. Joel's decision, 2026-10-03.

**Revisit if**: network-level restriction becomes a real requirement —
the documented fix (Microsoft's pattern, not improvised) is a
`Microsoft.KeyVault` service endpoint on the shared Container Apps
subnet plus a `virtualNetworkRules` entry on each app's Key Vault. Not
done now: meaningfully more infra (a `modules/network` change) to stand
up for a non-prod MVP app's first deploy, and no other app in this
tenant needed it either.

---

## modules/aks

### Azure.AKS.UptimeSLA (AZR-000285)
**Finding**: `skuTier` is `'Free'` for non-prod environments (the
module explicitly sets `Standard` only when `environment == 'prod'`).

**Waived because**: this is existing, intentional module design — see
the module's own comment ("Standard SLA only where it matters") and
`AGENTS.md` §3's "right-size, don't gold-plate" guidance. Paying for a
financially-backed SLA on dev/staging clusters isn't justified.

**Revisit if**: never, unless Pike's cost/reliability posture for
non-prod changes.

### Azure.AKS.MaintenanceWindow (AZR-000446)
**Finding**: no `maintenanceConfigurations` (`aksManagedAutoUpgradeSchedule`,
`aksManagedNodeOSUpgradeSchedule`) are configured.

**Waived because**: this requires an actual agreed maintenance window
(day/time, blackout periods around business-critical hours) — a real
operational decision, not a technical default this module should
invent. No such window has been decided yet.

**Revisit when**: platform/ops picks a standard maintenance window.
Not currently tracked as a story — worth adding to `BACKLOG.md` E6 or
a new small story once decided.

### Azure.AKS.ManagedAAD (AZR-000029) / Azure.AKS.AzureRBAC (AZR-000032)
**Finding**: no `aadProfile` (AKS-managed Entra ID integration +
Azure RBAC for Kubernetes Authorization) is configured.

**Waived because**: enabling this requires real Entra ID admin-group
object IDs for cluster-admin bindings — an RBAC-scope decision that
`CLAUDE.md` explicitly calls out as "prefer asking a specific, narrow
question over guessing." Per `GAPS.md` #0/#12, tenant discovery
(existing RBAC assignments, group inventory) hasn't happened yet, so
there's nothing real to wire in without guessing at tenant specifics —
which `AGENTS.md` §8 says not to do.

**Revisit when**: Phase -1 tenant discovery (`BACKLOG.md` E12)
completes and a specific admin-group object ID is confirmed with
Joel/Shannon.

### Azure.AKS.AuthorizedIPs (AZR-000030)
**Finding**: no `authorizedIPRanges` configured on the API server.

**Waived because**: this needs real, current IP ranges. `GAPS.md` #0
explicitly flags "existing IP address space in use" as unknown until
tenant discovery completes — guessing a range here risks locking out
legitimate access or, worse, encoding a wrong assumption about network
topology into a reusable module. Falls under `CLAUDE.md`'s "network
topology or address space" ask-first list.

**Revisit when**: Phase -1 discovery (E12) confirms real network
ranges.

---

## modules/container-apps

### Azure.ContainerApp.AvailabilityZone (AZR-000414)
**Finding**: `zoneRedundant` is `false` for non-prod environments (the
module explicitly sets it `true` only when `environment == 'prod'`).

**Waived because**: same reasoning as `Azure.AKS.UptimeSLA` above —
existing, intentional module design (see the module's own comment),
matching `AGENTS.md` §3's "right-size, don't gold-plate" guidance.
Zone redundancy requires the environment to be `internal` with a
properly sized subnet; paying that cost/complexity for dev/staging
isn't justified.

**Revisit if**: never, unless Pike's cost/reliability posture for
non-prod changes.

### Azure.ContainerApp.PublicAccess (AZR-000363)
**Finding**: `internal` defaults to `false` (public ingress) regardless
of environment tier.

**Waived because**: unlike a data store (Key Vault, Storage), a
Container Apps environment's public ingress is often the actual front
door of a customer-facing API — defaulting prod to internal-only would
break the primary golden-path use case (e.g., PikeTrack's
customer-facing API, `BACKLOG.md` E16). Whether an app needs
internal-only ingress is a per-workload architectural decision, not
something to universally flip based on dev/prod distinction. Confirmed
via a second fixture: setting `internal: true` explicitly for a
workload that needs it resolves this finding with zero other changes —
the module supports it, just doesn't force it.

**Revisit if**: a specific workload's needs point the other way — set
`internal: true` for that workload, not by changing this module's
default.

---

## modules/sql-database

### Azure.SQL.VAScan (AZR-000455)
**Finding**: no vulnerability assessment scanning configured for the
logical server.

**Waived because**: wiring this for real requires a storage account
resource ID to hold scan results (`vulnerabilityAssessmentsObj`'s
`storageAccountResourceId`) — a new dependency this module doesn't
have wired yet, not something to fake with a placeholder value just to
satisfy the rule.

**Revisit if**: when this catalog entry is actually used to provision
a real database (`S7.2`), wire a storage account for scan results —
either a dedicated one or the workload's existing
`modules/storage-account` instance — and remove this waiver.

### Azure.SQL.MaintenanceWindow (AZR-000440)
**Finding**: no customer-controlled maintenance window configured.

**Waived because**: same reasoning as `VAScan` above — requires a
`Microsoft.Maintenance/maintenanceConfigurations` resource this module
doesn't create or accept a reference to yet. Not a security gap the
way `VAScan`/`DefenderCloud` are — purely an operational-scheduling
nicety.

**Revisit if**: a real workload's on-call/change-window needs make this
worth wiring — not before, per "right-size, don't gold-plate"
(`AGENTS.md` §3).

---

## modules/postgresql-flexible-server

### Azure.PostgreSQL.ZoneRedundantHA (AZR-000434)
**Finding**: no zone-redundant high-availability configured.

**Waived because**: same reasoning as `Azure.AKS.UptimeSLA` and
`Azure.ContainerApp.AvailabilityZone` above — zone-redundant HA roughly
doubles compute cost for a capability most non-prod (and many prod)
workloads don't need. This is a per-catalog-tier decision
(`golden-paths/database-request/catalog.md`), not a blanket default
this module should force.

**Revisit if**: a catalog tier is added specifically for
HA-required workloads — wire `highAvailability: 'ZoneRedundant'` for
that tier, not by changing this module's default.

---

## workloads/mdm/nonprod/rg-mdm-dev

### Azure.Log.Replication (AZR-000425), log-mdm-dev-eastus2-001 only
**Finding**: the workspace has no workspace replication to a second
region.

**Waived because** (Joel, 2026-10-29): it's MDM's dev workspace.
Replication charges for every GB replicated, and losing a region's dev
logs for the length of an outage costs nothing that matters. Targeted
suppression for this one workspace, not a global exclusion, so any new
workspace (prod especially) is still checked.

**Revisit if**: MDM gets a prod workspace (it must replicate, or carry
its own decision), or dev logs become something people rely on during an
incident.

---

## workloads/platform/prod/rg-platform-logs

### Azure.Log.Replication (AZR-000425), law-platform-nonprod only
**Finding**: the central non-prod workspace has no workspace replication
to a second region.

**Waived because** (Joel, 2026-11-18, ADR-0014: prod logs in two regions, non-prod in one): it holds dev, qa and uat
logs only, kept 30 days. Replication charges for every GB replicated,
and losing a region's non-prod logs for the length of an outage costs
nothing that matters, the same reasoning as MDM's dev workspace. Its prod
twin, law-platform-prod, replicates to Central US and is not waived.

**Revisit if**: non-prod logs become something people rely on during a
prod incident.

---

## workloads/field-services/nonprod/rg-ops-request-assistant-{dev,qa,uat}

### Azure.PostgreSQL.AADOnly (AZR-000390), ops-request-assistant's three servers only
**Finding**: `psql-ops-request-assistant-{dev,qa,uat}-eastus2-001` have
password authentication enabled alongside Entra ID.

**Waived because** (Joel's D4, `docs/plans/p3-databases-in-requests.md`,
2026-11-10): these servers were adopted exactly as they run. Entra login
failed on them when they were built (`GAPS.md` #81), so the app signs in
with a native role under the `nativeCredentialException` pattern
(`GAPS.md` #41). Turning password auth off would break the app. Drift is
codified, not reverted. Targeted suppression for these three server names,
not a global exclusion, so every other Postgres server (including the ones
P3's database section creates) is still checked.

**Revisit if**: the app moves to P3's shape (migrate identity as admin,
Entra only), or Entra login to these servers is fixed (`GAPS.md` #81).
Then turn password auth off in the units and remove this suppression.

---

## modules/app-session-share

### Azure.Storage.SecureTransfer (AZR-000196), NFS session-share accounts only
**Finding**: `supportsHttpsTrafficOnly` is false on `stpdfextractorprodsess`,
the non-prod `stpdfextractor{dev,qa,uat}sess` (`nonprod.bicep`, SS-5,
2026-11-13) and the module's fixture account, `stpsrtestprodsess`.

**Waived because** (Joel's plan for #349, `docs/plans/app-session-share.md`
risk 1, 2026-11-12): Azure Files NFS doesn't use TLS, so an account holding
an NFS share can't require secure transfer. The account has public network
access off and is reached only through its private endpoint in `snet-pe`,
so the traffic stays on private addresses. Targeted suppression for these
account names, not a global exclusion, so every other storage account is
still checked. The non-prod accounts have no private endpoint: as live, their
firewall denies everything except the environment's own subnet
(`snet-cae-<tier>`) by service endpoint, so their traffic also stays inside
the VNet.

**Revisit if**: Azure Files NFS supports encryption in transit for Container
Apps mounts, or the app stops needing a shared file store for sessions. Each
new session-share account is added by name.

---

## modules/container-registry

### Azure.ACR.GeoReplica (AZR-000004)
**Finding**: no secondary-region replica configured.

**Waived because**: deliberate, documented choice (`ADR-0004`) —
`acrSku` is `Standard`, not `Premium` (which geo-replication requires).
Premium's geo-replication/Private Link isn't needed yet for a
single-region deployment; `ADR-0004`'s own revisit trigger is a real
Azure scale/throughput limit being hit, not a size preference. Matches
`AGENTS.md` §3's "right-size, don't gold-plate" guidance, same
reasoning as `modules/container-apps`'
`Azure.ContainerApp.AvailabilityZone` waiver above.

**Revisit if**: a domain's real registry usage justifies Premium (per
`ADR-0004`'s revisit trigger) — upgrading the SKU unlocks
geo-replication at that point, not before.

### Azure.ACR.ExportPolicy (AZR-000495)
**Finding**: `properties.policies.exportPolicy.status` doesn't exist
on the deployed resource.

**Waived because**: confirmed directly (Microsoft's own docs, not
assumed) — the export policy property only exists on **Premium** SKU
registries; it's not configurable at all on `Standard`, the SKU this
module deliberately uses (see the `GeoReplica` waiver above for why).
This rule can't be satisfied without the same SKU upgrade.

**Revisit if**: the SKU changes to `Premium` for the same reason as
`GeoReplica` above — at that point this becomes a real, fixable
finding, not an inapplicable one.

### Azure.ACR.AnonymousAccess (AZR-000401) — `crpikebaseimages` only
**Finding**: anonymous (unauthenticated) pull access is enabled.

**Waived because**: a real, deliberate exception, not a global
waiver — unlike every finding above, this is scoped to exactly one
named resource (`ps-rule.yaml`'s `suppression:` key, not `rule.exclude`,
which would blind CI to this same finding on every domain's own
registry, where it would be a genuine misconfiguration). `crpikebaseimages`
is a separate, shared registry (`workloads/platform/shared/
rg-platform-shared`, Shared Services subscription) containing nothing
but re-hosted, already-public Microsoft Container Registry base images
(`golden-paths/containerize-service/base-images.md`) — anonymous pull
there is the entire point (GAPS.md #116): it's what lets every
Dockerfile everywhere, including local dev and non-Azure-authenticated
CI, use the same plain `FROM` line without live credentials. No
domain's own proprietary application images live here; this registry
only ever gets written to via a rare, deliberate `import-base-images.sh`
run, never a routine CI push.

**Revisit if**: never, unless this registry's scope changes to hold
anything beyond re-hosted public base images — at that point anonymous
access would need to be reconsidered for whatever's newly in scope,
not this waiver removed outright.

## workloads/platform/prod/rg-platform-airflow-nonprod (targeted)

The non-prod Airflow (ADR-0013 Phase 3). Four findings, each suppressed
for these resources only in `ps-rule.yaml`:

- **`Azure.PostgreSQL.AADOnly`** on `psql-airflow-nonprod-eastus2-001`.
  Airflow signs in to its metadata database with a password held in Key
  Vault (ADR-0013 D4, Joel 2026-11-16: simpler than Entra token plumbing
  in Airflow for non-prod). Entra auth stays on, with Airflow's own
  identity as admin. **Revisit if**: D4's revisit before prod, or Airflow
  gains native Entra token auth for its metadata connection.
- **`Azure.ContainerApp.RestrictIngress`** on `ca-airflow-api-nonprod`.
  The UI is public with Entra sign-in as the gate (Joel, 2026-11-19, the
  same pattern as MDM dev's admin-ui); the registration requires
  assignment, so only its groups can sign in. **Revisit if**: the hub App
  Gateway with WAF publishes internal apps (GAPS.md, App Gateway questions).
- **`Azure.ContainerApp.MinReplicas`** on `ca-airflow-api-nonprod`,
  `ca-airflow-scheduler-nonprod` and `ca-airflow-dagproc-nonprod`. One of
  each: LocalExecutor runs every task inside the single scheduler, and a
  second scheduler would need a different executor. A restart costs a
  minute; a task the restart interrupts picks its running execution back up
  on retry. **Revisit if**: prod Airflow (ADR-0013 Phase 4), where HA is
  part of its design.
- **`Azure.Storage.Firewall`** on `stairflownpeus2001`, the task-log account
  (2026-11-24; proposed in the blob task-logging PR, accepted by Joel's merge
  of it). Airflow's Consumption environment has no VNet and no fixed outbound
  IP, so a firewall would shut Airflow out, as for its vault. The account is
  Entra-only (shared keys off, no public blobs), and the only data role is
  Airflow's own identity on the one log container. **Revisit if**: the
  environment gets a VNet (then a private endpoint), or prod Airflow
  (ADR-0013 Phase 4).

## Summary

| Module | Findings | Fixed | Waived |
|---|---|---|---|
| network | 1 (`Azure.VNET.UseNSGs`) | 1 | 0 |
| app-platform-stack | 1 (`Azure.KeyVault.Firewall`) | 0 | 1 |
| key-vault | 4 | 3 | 1 |
| storage-account | 1 (`Azure.Storage.LocalAuth`) | 1 | 0 |
| aks | 16 | 11 | 5 |
| container-apps | 2 | 0 | 2 |
| sql-database | 3 | 1 | 2 |
| postgresql-flexible-server | 1 | 0 | 1 |
| container-registry | 3 (`Azure.ACR.GeoReplica`, `Azure.ACR.ExportPolicy`, `Azure.ACR.AnonymousAccess`) | 0 | 2 global + 1 targeted (`crpikebaseimages` only) |
| rg-ops-request-assistant-{dev,qa,uat} | 1 (`Azure.PostgreSQL.AADOnly`) | 0 | 1 targeted (the three adopted servers only) |
| app-session-share | 1 (`Azure.Storage.SecureTransfer`) | 0 | 1 targeted (the session-share accounts only) |
| rg-platform-airflow-nonprod | 6 | 2 (`Azure.PostgreSQL.GeoRedundantBackup`, `Azure.Storage.UseReplication`) | 4 targeted (`AADOnly`, `RestrictIngress`, `MinReplicas`, `Storage.Firewall`, these resources only) |

All waived findings are blocked on external inputs (a tenant-discovery
fact or a human operational decision), not on engineering effort —
consistent with `AGENTS.md` §7: don't improvise a workaround for a gap
that isn't self-service.

**Note (2026-09-16)**: three of the `modules/aks` waivers above
(`ManagedAAD`/`AzureRBAC`/`AuthorizedIPs`) say "revisit when Phase -1
discovery completes" — `BACKLOG.md` E12 is now done, with real tenant
RBAC and IP-address-space data available (`GAPS.md` #34–36). Worth a
follow-up pass to see whether any of these three can now be resolved
for real rather than left waived — not done as part of this change,
flagged so it isn't forgotten.

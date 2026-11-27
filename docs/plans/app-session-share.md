# NFS session shares for Container Apps (#349)

**Status:** plan; D1-D6 accepted by Joel 2026-11-12 (section 6); checked against the tenant 2026-11-12 (section 2.1) · **Level of this doc:** L0 · **Date:** 2026-11-12

**Why now:** `aep-oncor-pdf-extractor` is ready for prod except for one
thing. Its sign-in sessions are files, and every replica must see the same
files, so the app mounts an NFS Azure Files share registered on the
Container Apps environment as `pdf-extractor-<tier>-sessions`, at
`/app/data/sessions` (`infra/app.bicep`, app repo #40). Prod has no such
share, and nothing in this repo can make one: `modules/app-storage` is blob
only and lists file shares as an escalation. The three non-prod shares were
made by hand and aren't in any unit (drift).

Everything else for pdf-extractor prod is done: unit, vault and its private
endpoint, deploy identity, secrets, sign-in registration (PV-1 to PV-5,
2026-11-11/12). This is the last blocker for app repo #40.

Progress (2026-11-13): SS-1 merged (#428) and applied by Joel 2026-11-12
(role defined; both prod assignments live). SS-2 merged (#433): the share is
`modules/app-session-share`, its own module rather than a switch in
`app-platform-stack` (see 3.1). SS-3 deployed from `prod/2026.11.12-1`
(share, A record in `core-shared`, registration all live). SS-4: app v1.0.0
promoted to prod 2026-11-13 (run 43451567485). SS-5 in progress (3.3).

---

## 1. Recommendation in one paragraph

`app-platform-stack` gains an **opt-in session share**: one parameter in an
app unit gives it a premium NFS Azure Files account and share in the app's
own resource group, and registers the share on the domain's Container Apps
environment under the name the app already expects. In prod the account has
**no public network access and a private endpoint in the domain's `snet-pe`,
registered in the file zone the hub already resolves** (`core-shared`, which
the AVD units use today). That is the pattern just accepted for prod vaults
(`docs/plans/prod-vault-private-endpoint.md`) applied to one more resource
type. It changes no subnet, no firewall rule and no zone link, and touches
nothing outside the new account except one DNS record. The prod deploy
identity gets two narrow permissions through the hand-applied prod grant:
join the file zone (Network Joiner, as PV-1) and add storage registrations
to the domain's environment (a new, storage-only custom role, so it can't
change the environment itself). The three non-prod shares are then codified
as they are live.

## 2. What exists today (checked live 2026-11-12)

| Fact | Detail |
|---|---|
| Non-prod shares | `stpdfextractor{dev,qa,uat}sess` in `rg-pdf-extractor-<tier>`: `FileStorage`, `Premium_LRS`, HTTPS-only off (NFS requires it). Firewall: deny, allow only `snet-cae-<tier>` by **service endpoint**; no private endpoint. Share `sessions`: NFS, 100 GiB, `NoRootSquash`. Registered on `cae-fieldservices-<tier>-eastus2-001` (in `rg-fieldservices-<tier>`) as `pdf-extractor-<tier>-sessions`. Tagged `ManagedBy=pike-platform`, so the drift check misses them. |
| Prod environment | `cae-fieldservices-prod-eastus2-001` in `rg-fieldservices-prod`: workload profiles (Consumption only), external, infrastructure subnet `snet-apps` (`10.240.64.0/24`, delegated to `Microsoft.App/environments`, **no service endpoints**). |
| Prod VNet | `vnet-fieldservices-prod-eastus2-001`: `snet-apps`, `snet-pe` `10.240.65.0/25` (holds the vault endpoint, `10.240.65.4`), `snet-db`. DNS: hub firewall proxy `10.240.255.4`. |
| File zone the hub resolves | `privatelink.file.core.windows.net` in RG `core-shared`, subscription `b0581a21-…` (Microsoft Azure Enterprise). Linked to `vnet-hub`, `Pike-Network` and `vnet-it-infrastructure`; 24 record sets. Already used for endpoints by the AVD units (`workloads/*-avd/prod/*`). |
| Other file zones | One in `vNet-DevTest-EDW` (linked only to that VNet) and one Normalyze zone. Neither is resolved by the hub; not usable. |
| Prod deploy identity's rights in `rg-fieldservices-prod` | RBAC Grantor (Container Apps Contributor only, for the *app's* identity) and Network Joiner on the VNet (PV-1). **Nothing that can write the environment's storage registrations.** |
| Provider | `Microsoft.Storage` registered on Field Services - Prod. |
| Prod routing | Route table `rt-vnet-fieldservices-prod-eastus2-001` on all three subnets: `0.0.0.0/0` and `10.0.0.0/8` to the hub firewall `10.240.255.4`. All storage traffic from the apps goes through the firewall today. The VNet's own range is more specific than `10.0.0.0/8`, so `snet-apps` to `snet-pe` stays inside the VNet. |
| Prod environment redundancy | `zoneRedundant: true`: replicas run across availability zones. |

### 2.1 How the rest of the tenant does it (Resource Graph, 2026-11-12)

| Pattern | Count | Detail |
|---|---|---|
| File storage accounts with public access disabled and one private endpoint | 20 of 27 | All AVD profile shares (`Premium_ZRS`) and all department file shares (`rg-*-files`, `StandardV2_GZRS`/`ZRS`). This is the tenant's prod standard. |
| File private endpoints registered in the `core-shared` zone | 23 of 25 | The other two are EDW's, in EDW's own zones. |
| File storage reached by service endpoint | 3 | Only pdf-extractor's three non-prod session accounts. |
| Public file storage | 4 | `mesafilessecuredfolders`, `saquickbooksfilestore`, `testmigrationusa`, and none in Field Services. |
| NFS shares | 3 | Only pdf-extractor non-prod. No NFS share in the tenant uses a private endpoint yet. |
| Container Apps environment storage registrations | 10 on 47 environments | 3 NFS (pdf-extractor non-prod); 7 SMB with account keys (`cae-pikecademo-*`, `cae-it-support`, `aisoc-env`, `cae-kiranbase`). None is in this repo. |

What we reuse:

- **Network pattern:** the AVD and department-file accounts (private
  endpoint, public access off, record in `core-shared`). The session share
  follows them, not the non-prod service-endpoint setup.
- **Code:** `modules/storage-account` already wraps
  `avm/res/storage/storage-account:0.14.3` with a private endpoint and zone
  group. The session share uses the same AVM module and version (file
  service, NFS share, `service: 'file'` endpoint), so there is no
  hand-written storage resource and one AVM version to keep current. The
  AVD and `rg-*-files` units are adopted exports, not reusable modules.
- **Grant:** the prod grant's `privateDnsZoneIds` (PV-1) takes the
  `core-shared` file zone with no code change.
- **Not reused:** the SMB registrations use account keys, which the
  platform doesn't allow (`allowSharedKeyAccess: false` in
  `modules/storage-account`); NFS registrations need no key.

## 3. Design

### 3.1 In `app-platform-stack` (opt-in)

A new parameter, off by default, so no other app changes:

```bicep
@description('NFS session share for the app\'s replicas, registered on the domain\'s Container Apps environment as <appName>-<tier>-sessions. Empty name = none.')
param sessionShare sessionShareType = {}
```

When set, a submodule (`session-share.bicep`) creates:

| Resource | Where | Settings |
|---|---|---|
| Storage account `st<app><tier>sess` (the non-prod naming), through `avm/res/storage/storage-account:0.14.3` as `modules/storage-account` | app RG | `FileStorage`; prod `Premium_ZRS` (D5), non-prod `Premium_LRS` as live; HTTPS-only **off** (NFS can't use it), TLS 1.2, mandatory tags. Prod: public network access **Disabled**, shared key **off** (NFS and the registration don't use it). Non-prod: as live (deny, allow `snet-cae-<tier>` by service endpoint; shared key left as live). |
| Share `sessions` | in that account | NFS, 100 GiB (premium minimum), root squash per D4. |
| Private endpoint (prod) | domain `snet-pe` | `file` sub-resource; zone group in the hub-resolved file zone. |
| Environment storage `<app>-<tier>-sessions` | domain environment's RG (cross-RG module) | `nfsAzureFile`: server `<account>.file.core.windows.net`, share `/<account>/sessions`, ReadWrite. No account key involved. |

Prod requires the subnet and zone IDs, as for the vault (D4 of the vault
plan): the build fails rather than create a share nothing can mount.

**Changed in SS-2:** the submodule estimate was wrong. The AVM storage
module compiles to about 320 KB, and Bicep inlines a module even when its
condition is false, so a switch would take the stack past its 300 KB guard
and break `rg-mdm-dev`, which loops it about 20 times (the reason
`modules/app-database` is separate). The share is `modules/app-session-share`
instead, and the unit gets a `main.bicep` deploying both modules, as the
unittrack units do for their database. D2's substance holds: opt-in, account
in the app's resource group, one template per unit. The parameter above
became the module's own parameters, and prod's subnet and zone are required
by `@minLength(1)`.

### 3.2 Permissions (prod grant, applied by hand)

| Permission | Why | How |
|---|---|---|
| Network Joiner on the `core-shared` file zone | The endpoint's zone group writes its own A record | Add the zone to the instance's `privateDnsZoneIds` (PV-1 mechanism, no code change) |
| Network Joiner on the VNet | The endpoint joins `snet-pe` | Already granted (PV-1) |
| Write storage registrations on the environment | Register the share | **New custom role** `Pike IaC Deploy Environment Storage` (`Microsoft.App/managedEnvironments/read`, `.../storages/read`, `.../storages/write`, `.../storages/delete`), defined like Network Joiner, assigned on the environment only (D3) |

Storage account, share and endpoint are in the app RG, where the identity
is already Contributor.

### 3.3 Non-prod

Codify the three live accounts, shares and registrations as they are
(drift means codify live). The non-prod deploy identity needs the same
environment-storage role on each non-prod environment, through the non-prod
grant. Done after prod, in its own PR (D6).

**As built in SS-5 (2026-11-13):**

- `modules/app-session-share/nonprod.bicep`, its own entry point beside
  `main.bicep` rather than a branch in it, so prod keeps its required
  endpoint subnet and zone. Live settings: Premium_LRS, firewall deny with no
  bypass and only `snet-cae-<tier>` by service endpoint, no private endpoint,
  no diagnostics, infrastructure encryption off, SMB multichannel on.
- Two settings change on the first deploy, on each account. Neither touches
  the NFS mount: `minimumTlsVersion` TLS1_0 to TLS1_2 (the AVM module allows
  nothing lower), and shared key on to off, as prod (nothing can use the key
  on an NFS share; also clears PSRule's `Azure.Storage.LocalAuth` without a
  waiver).
- Each pdf-extractor non-prod unit gets a `main.bicep` deploying the stack
  and the share, as prod's does. What-if against live (2026-11-13): the two
  changes above per account plus AVM defaults shown as created from null; the
  stack's entries are the same noise main shows today.
- Grants: the non-prod grant takes `environmentStorageRoleGuid` and
  `managedEnvironmentName`, as the prod grant does. Each instance adds one
  assignment (Environment Storage on its environment). The VNet's Network
  Joiner already exists (unittrack's instances).
- `Pike IaC Deploy Network Joiner` gains
  `virtualNetworks/subnets/joinViaServiceEndpoint/action`: a storage account
  whose firewall allows a subnet by service endpoint is a linked access check
  on that subnet on every write. Applied by Joel, at mg-pikeroot, before the
  grants.

## 4. Rollout

| Step | What | Who | Done when |
|---|---|---|---|
| SS-1 | `modules/iac-deploy-environment-storage-role` (custom role definition, like Network Joiner) plus the prod grant's optional `environmentStorageRoleGuid` assigned on the domain's environment; pdf-extractor's instance adds it and the `core-shared` file zone. `pipeline-identity.tests.ps1` pins: storage registrations only, only on that environment. | PR; cloud lead applies the role definition, then the grant instance | Role defined; assignments live |
| SS-2 | `modules/app-session-share` (3.1, its own module). Tests: off by default; prod requires subnet and zone and emits one endpoint; account settings pinned; size guard. pdf-extractor prod bicepparam opts in. What-if: account, share, endpoint, zone group and environment storage created; vault unchanged. | PR | Merged |
| SS-3 | Next `prod/` tag; you approve. | pipeline | Share `Succeeded`; A record in `core-shared`; `pdf-extractor-prod-sessions` on the environment |
| SS-4 | App repo #40: mark ready, merge, tag `v*`, approve its prod deploy. | app repo; you approve | App answers on its prod URL; sign-in works across replicas |
| SS-5 | Non-prod: codify the three live shares (3.3) and the non-prod grant's role. What-if shows only TLS 1.2 and shared key off on each account (3.3). | PR; cloud lead updates Network Joiner, then applies the three grant instances, then merges | Drift gone |

## 5. Risks

1. **NFS needs HTTPS-only off.** Azure Files NFS doesn't use TLS, so the
   account can't require secure transfer, and PSRule's
   `Azure.Storage.SecureTransfer` fails. In prod the traffic never leaves
   private addresses (endpoint, peered VNet); the rule gets a scoped
   suppression with that reason. A SOC reviewer may ask; the answer is the
   network control plus no public access.
2. **Root squash.** The app runs as root because the non-prod share's files
   are root-owned. `NoRootSquash` matches that; `RootSquash` would map the
   app's root to `nobody` and break writes until the app runs as a set UID
   (D4).
3. **Environment storage is shared ground.** The registration lives on the
   domain's environment, which every Field Services prod app will use
   (only pdf-extractor today). The new
   role can add, change or remove any storage registration there (Azure has
   no finer scope), but not the environment itself or its apps. Names are
   `<app>-<tier>-sessions`, and module tests pin that a unit only writes
   its own name.
4. **NFS over a private endpoint is new here.** No NFS share in the tenant
   uses one yet (2.1); the 20 file endpoints are SMB. Azure supports NFS
   Azure Files through a private endpoint for Container Apps in a
   VNet-integrated, workload-profiles environment, which this is. SS-3 is
   the first real proof; if the mount fails, the fallback is a scoped
   service endpoint decision, brought back to you, not taken silently.
5. **Mount resolution.** The environment resolves `*.file.core.windows.net`
   through the hub DNS proxy, which is how the vault endpoint resolves
   today. If the mount fails, the first check is that the A record exists in
   `core-shared`.

## 6. Decisions (accepted 2026-11-12)

| # | Question | Decision (accepted by Joel, 2026-11-12) |
|---|---|---|
| D1 | How does prod reach the share? | **Private endpoint in `snet-pe`, record in the `core-shared` file zone**, as 20 of the tenant's 27 file accounts do (2.1). The alternative, a `Microsoft.Storage` service endpoint on `snet-apps`, changes the subnet every Field Services prod app shares: all their storage traffic would leave through the service endpoint instead of the firewall, which can break other apps whose storage accounts allow the firewall's address. The endpoint changes nothing for anyone else. |
| D2 | Where does it live? | **Opt-in in `app-platform-stack`**, account in the app's RG. A unit has one template, and the share belongs to one app. |
| D3 | How does the prod identity register the share on the environment? | **New storage-registration-only custom role on the environment.** The alternative, Container Apps Contributor, would let the pipeline change the environment and every app in it. |
| D4 | Root squash | **`NoRootSquash` now**, matching non-prod, so the app ships unchanged. Moving the app to a non-root user and `RootSquash` is an app-team follow-up. |
| D5 | Size and redundancy | **`Premium_ZRS`, 100 GiB for prod** (roughly $20 a month against $16 for LRS). The prod environment is zone-redundant; an LRS share lives in one zone, and if that zone goes down every replica's mount fails, so the app goes down even though the environment survived. ZRS also matches the tenant's AVD shares. Non-prod stays `Premium_LRS` as live. |
| D6 | Non-prod | **Codify the three live shares as they are**, after prod, in their own PR. No move to private endpoints. |

## 7. Out of scope

- Shares for anything other than Container Apps session data, SMB shares,
  and shares in `modules/app-storage` (still blob only).
- Linking the `core-shared` zone to any new VNet, or editing its other
  records.
- Changing `snet-apps`, the hub firewall or the environment itself.

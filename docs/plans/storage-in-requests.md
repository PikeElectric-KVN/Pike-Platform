# Storage in workload requests

**Status:** plan; D2–D4 accepted 2026-11-11, D1 and D5 open (section 6) · **Level of this doc:** L0 · **Date:** 2026-11-10

**Why now:** a team asking for Container Apps, a database and storage can
get the first two from a request today (Field Services). Storage is still
cloud-team work: `capabilities/storage/catalog.json` is `preview`, the
request schema has no `storage` section, and MDM's blob storage was written
into its unit by hand.

Nothing in this plan has been built, and no Azure change has been made.

---

## 1. Recommendation in one paragraph

A request gets an optional `storage` section that names containers and,
for each, which components read or write it:

```json
"storage": { "containers": [ { "name": "exports", "readwrite": ["api"], "read": ["worker"] } ] }
```

The containers live in the **domain's storage account for that tier**, one
account per domain and tier, as decided on 2026-11-03 for `modules/app-storage`.
The account belongs to a cloud-team unit. The request's own unit adds its
containers there, with container-scoped grants for its components' identities,
through a cross-resource-group module. This is the same pattern A4 uses for
Service Bus entities in the domain namespace (G1). The request never names the
account, the endpoint or the SKU: those come from the domain topology and the
catalog profile.

## 2. Verified facts (2026-11-10, repo and read-only Azure)

| # | Fact |
|---|---|
| S1 | `modules/app-storage` already does the hard part: an account per domain and tier, blob only, a private endpoint, no public access, Entra only, roles scoped to a container. Its comment lists what makes a domain "storage-ready": the blob zone linked to the VNet, the deploy grant allowing both data roles and joining the zone, and `Microsoft.Storage` registered. |
| S2 | The catalog (`capabilities/storage/catalog.json`) has `nonprod-standard` (ZRS, 7-day soft delete) and `prod-standard` (GZRS, versioning; still pending Joel's 2026-11-03 decision). |
| S3 | Field Services' non-prod VNet is `10.240.40.0/22` and is nearly full: three `/24` Container Apps subnets and three `/26` Postgres subnets. **The only free block is `10.240.43.192/26`.** It has **no private-endpoint subnet**. |
| S4 | The blob zone the hub uses is `privatelink.blob.core.windows.net` in **Pike-Network-Group (Microsoft Azure Enterprise subscription)**, not the hub's `rg-dns-privatelink`. MDM's VNet is linked to it from `rg-mdm-shared` (decided 2026-11-03). **Field Services' VNet is not linked.** |
| S5 | The workloads deploy identity already holds Network Joiner on that blob zone, principal-wide (`zone-instances/mdm-nonprod-rg-mdm-dev.bicepparam`). |
| S6 | **Only Field Services has a domain topology file** (`domains/field-services.json`). MDM has none, so MDM can't take requests of any kind until it has one (section 4, S-0). |

## 3. Request section and topology

- **Request** (`capabilities/storage/request-section.schema.json`, assembled
  into `request.schema.json` like messaging): `containers[]`, each with a
  `name` (lowercase, unique in the domain) and `read` / `readwrite` lists of
  component names. No SKU, network, key, SAS or public-access fields. File
  shares, queues, tables and SFTP stay escalations.
- **Topology** (`domains/<domain>.json`, per tier):
  `"storage": {"accountName": "...", "resourceGroupName": "..."}`. A tier
  without it makes a storage request `blocked` (cloud-team setup), the same
  rule as messaging and databases.
- **Grant:** the rendered grant instance gets, on the account's group, an RBAC
  Grantor conditioned to Storage Blob Data Reader and Contributor, plus
  Deployment Records. This is the same shape as `namespace-grants.bicep`
  for Service Bus. It never gets Contributor on the account.
- **Removing a container** from a request only stops managing it. The
  container and its data stay until the cloud team removes them, the same rule
  as messaging. `check_request` warns about this.

## 4. Build order (each its own PR, tests in the same PR)

| # | PR | Level | Applied by |
|---|---|---|---|
| **S-0** | `domains/mdm.json`: MDM's topology (tiers, environment, registry, workspace, Service Bus, Postgres, storage), so MDM can take requests. It is a consistency-tested description of what already exists, with no Azure change. | L0 | n/a |
| **S-1** | **Field Services storage-ready, non-prod.** (a) A private-endpoint subnet in `10.240.43.192/26` (D2). (b) Field Services' VNet linked to the Pike-Network-Group blob zone (D3). (c) An account per tier through `modules/app-storage` in a cloud-team unit (D4). (d) `storage` blocks in `domains/field-services.json`. | **L3: network**, plus a link in another subscription | Joel |
| **S-2** | The rendered grant gains the storage Grantor (conditioned to the two data roles) on the account's group, and the onboarding grant allows it. | **L3: RBAC** shape, rendered per request | Joel (onboarding grant), then the pipeline |
| **S-3** | **Engine: `storage` section.** Schema, render (containers and grants from the request's unit into the domain account), the `check_request` plan entry, `blocked` without a topology block, the detach warning, and `get_capabilities`. The catalog moves to `supported`. | L1 | pipeline |
| **S-4** | MDM onto the same path: its hand-written containers become request-driven when MDM's next app asks, or stay as they are (adopted, no change). | L1 | pipeline |

S-0 and S-3 are repo-only and can start now. S-1 and S-2 need your
decisions and your apply.

## 5. Risks

- **Field Services runs out of address space.** After S-1, its non-prod `/22`
  is full. The next network need (another tier, another delegated subnet)
  means a second address block, which is the new-domain plan's IP question
  (`docs/plans/new-domain-golden-path.md`, D1).
- **Shared account per tier:** one app's container-name mistake can't touch
  another app's data, because roles are per container. But the account's
  network and SKU settings are shared, so a request can't change them. That's
  intended.

## 6. Decisions for Joel

Joel accepted D2, D3 and D4 on 2026-11-11 ("Accept, write them"), then moved D4's accounts into `rg-fieldservices-shared` the same day ("Yes, use shared").

| # | Decision | Recommendation |
|---|---|---|
| D1 | One account per domain and tier for requests, as decided for `app-storage` on 2026-11-03 | Yes |
| D2 | Field Services private-endpoint subnet: a `/28` (or `/27`) inside the last free block, `10.240.43.192/26` | **Accepted 2026-11-11.** A `/28` `snet-pe-nonprod` at `10.240.43.192/28`, shared by the three tiers. `10.240.43.208/28` and `10.240.43.224/27` stay free. Built in S-1 |
| D3 | Link Field Services' VNet to the blob zone in Pike-Network-Group (a link created in the Microsoft Azure Enterprise subscription, outside FS and MDM) | **Accepted 2026-11-11.** The same as MDM's approved link, codified in `rg-fieldservices-shared`. Built in S-1 |
| D4 | Where Field Services' accounts live | **Accepted 2026-11-11, then changed the same day by Joel ("Yes, use shared"):** all three accounts, `stfieldsvc{dev,qa,uat}eastus2001`, live in `rg-fieldservices-shared`, next to the VNet and its private-endpoint subnet. The tier groups were the first answer, but their adopted units pin piketrack-api's exported image (GAPS #68), so deploying them would roll the app back. Keeping them out of the deploy path avoids that. Built in S-1 |
| D5 | Confirm `prod-standard`'s GZRS and blob-read logging (still pending from 2026-11-03) | Decide before the first prod request; it doesn't block non-prod |

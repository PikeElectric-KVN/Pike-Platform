# Private endpoints for prod app vaults

**Status:** done 2026-11-12 (PV-1 to PV-5); D1, D3, D4, D5 accepted and D2 declined (Joel, 2026-11-11; section 6) · **Level of this doc:** L0 · **Date:** 2026-11-11

**Why now:** the first prod release (`prod/2026.11.11-1`, pdf-extractor)
created `kv-pd-prod-3sqyfcb6x3n7s` with public network access disabled,
which `modules/app-platform-stack` does for every prod vault
(`publicNetworkAccess: tier == 'prod' ? 'Disabled' : 'Enabled'`). The module
creates no private endpoint, so nothing has a network path to the vault:

- nobody can seed the app's secrets (`seed-secrets.sh`), from a laptop or
  a pipeline;
- the prod Container App couldn't resolve its Key Vault references;
- the prod sign-in registration's client secret, which the runbook writes
  to this vault, can't be stored.

Non-prod vaults avoid this by allowing public access (Joel, 2026-10-03,
after the firewall-plus-bypass setting broke the first real app deploy).
The prod branch of that setting had never been deployed until now.

Nothing in this plan has been built, and no Azure change has been made.

---

## 1. Recommendation in one paragraph

Every prod vault from `app-platform-stack` gets a private endpoint in its
domain's prod private endpoint subnet, registered in **the
`privatelink.vaultcore.azure.net` zone the hub resolves from**. Prod vaults
stay `publicNetworkAccess: Disabled`. The module requires the subnet and
zone for `tier == 'prod'` and fails the build without them, so a prod vault
can't again be created with no way in. The endpoint comes from the AVM vault
module's own `privateEndpoints` parameter (already in `key-vault/vault:0.9.0`),
so the size-capped stack gains a parameter, not a module. The prod deploy
identity gets the two joins it needs (subnet and zone) through the prod
grant, applied by hand as today. Seeding runs from a laptop on Pike's
network, which already resolves and reaches private endpoints through the
hub.

Chosen for the least impact on the rest of the tenant: one endpoint in a
subnet Field Services already owns, one DNS name in the hub's zone, and one
narrow permission. No routes, firewall rules, VNet links or other domains'
networks change.

## 2. What exists today (checked live 2026-11-11)

| Fact | Detail |
|---|---|
| Apps' VNet | `vnet-fieldservices-prod-eastus2-001` (rg-fieldservices-prod, `10.240.64.0/23`). DNS server `10.240.255.4` (the hub firewall's DNS proxy, ADR-0005). Peered to `vnet-hub`, FullyInSync. |
| PE subnet | `snet-pe` `10.240.65.0/25` in that VNet: no delegation, no endpoints yet. |
| Endpoints in the prod sub | None. |
| The zone the hub resolves from | `privatelink.vaultcore.azure.net` in RG `vNet-DevTest-EDW`, subscription `b0581a21-…` (Microsoft Azure Enterprise; adopted unit `microsoft-azure-enterprise-prod-vnet-devtest-edw`). Linked to `vnet-hub`, `Pike-Network` and `vNet-DevTest-EDW`; 20 record sets, including EDW's prod vault. |
| Field Services' own zone | `privatelink.vaultcore.azure.net` in `rg-fieldservices-platform-prod`, linked only to the older `vnet-fieldservices-prod` (`10.20.0.0/16`), no records. A duplicate of the hub zone (GAPS #133); not usable here. |
| Laptop path | From Pike's network, `kv-edw-prod-eastus-002.vault.azure.net` resolves to `10.0.42.11` (its endpoint in the hub zone), and TCP 443 to it connects. |
| Permissions role | `Pike IaC Deploy Network Joiner` (subnet join and private DNS zone join only), assignable at `mg-pikeroot`. |
| Prod grant | `modules/iac-deploy-workloads-prod-rg-grant` says: "no VNet or DNS zone joins … a prod unit that needs one adds it here in its own reviewed PR." The non-prod grant already has `vnetName` and `privateDnsZoneIds` (`zone-join.bicep`). |
| Precedent | Field Services non-prod storage (#412, Joel's D3) registers endpoints in the zone the hub uses (Pike-Network-Group, Microsoft Azure Enterprise) and links its VNet to it with `modules/private-dns-zone-vnet-link`, applied by a cloud lead. |

## 3. Design

**Endpoint.** `app-platform-stack` gains two parameters:

- `keyVaultPrivateEndpointSubnetId`
- `keyVaultPrivateDnsZoneId`

For `tier == 'prod'` both are required: a `fail()` (or a module test pinning
every prod bicepparam) stops a build that leaves them empty. The vault
module call passes:

```bicep
privateEndpoints: tier == 'prod' ? [
  {
    subnetResourceId: keyVaultPrivateEndpointSubnetId
    privateDnsZoneGroup: { privateDnsZoneGroupConfigs: [ { privateDnsZoneResourceId: keyVaultPrivateDnsZoneId } ] }
    tags: mandatoryTags
  }
] : []
```

Non-prod is unchanged (`[]`, public access as today).

**Where values come from.** The domain topology, not the app team.
`domains/field-services.json` gains the prod PE subnet and vault zone IDs
next to its existing non-prod entries. The prod bicepparam for
`rg-pdf-extractor-prod` sets them now; generated prod units take them from
the domain file later.

**Permissions** (prod grant, new optional parameters mirroring the non-prod
module):

- Network Joiner on `vnet-fieldservices-prod-eastus2-001`, for the subnet join.
- Network Joiner on the hub vault zone, for the DNS zone group (cross-subscription, via `zone-join.bicep`).

Nothing else: no write to the VNet, subnet or zone.

**No spoke link** (D2 declined). The VNet sends all DNS to the hub, so a
link from the hub vault zone to `vnet-fieldservices-prod-eastus2-001` would
do nothing today and would add a change in another domain's zone. Add it
with `modules/private-dns-zone-vnet-link` only if the VNet ever stops using
hub DNS.

**Who applies what.**

| Change | Applied by |
|---|---|
| Endpoint (in the app's unit) | `deploy-prod.yml` on the next `prod/` tag, after approval |
| Grant additions | cloud lead, by hand (prod plan D2) |

## 4. Rollout

| Step | What | Who | Done when |
|---|---|---|---|
| PV-1 | `modules/iac-deploy-workloads-prod-rg-grant`: optional `vnetName`, `networkJoinerRoleGuid`, `privateDnsZoneIds`. pdf-extractor's instance sets them. `pipeline-identity.tests.ps1` pins: Network Joiner only, only on the named VNet and zones. | PR; cloud lead applies the instance | Role assignments live |
| PV-2 | `app-platform-stack` endpoint (section 3). Module tests: prod requires both IDs and emits one endpoint; non-prod emits none. `domains/field-services.json` prod entries. pdf-extractor prod bicepparam. What-if: one Create (the endpoint and its zone group), vault unchanged. | PR | Merged |
| PV-3 | Next `prod/` tag; you approve. | pipeline | Endpoint `Succeeded`; A record for `kv-pd-prod-3sqyfcb6x3n7s` in the hub zone |
| PV-4 | From a laptop on Pike's network: name resolves to `10.240.65.x`, TCP 443 connects. | anyone | Both pass, or the firewall gap is known (risk 1) |
| PV-5 | Seed: sign-in registration plus its generated secrets, then the Anthropic key by a person in the prod Secrets Officers group. | Claude, then a person | Secrets present; #40's values filled; #40 merged |

PV-2 merges after PV-1's grant is live, or the deploy fails at the subnet
join.

## 5. Risks

1. **Firewall path from on-prem to `10.240.65.0/25`.** EDW's endpoint
   (`10.0.x`) is reachable from Pike's network; the Field Services prod
   range may not have the same firewall rule. PV-4 finds out. Fallback:
   seed from a short-lived job inside the VNet, so values never leave Azure.
   No firewall rule is opened for this (D5).
2. **A record in another domain's zone.** The endpoint's zone group writes
   its record into a zone owned by Microsoft Azure Enterprise's adopted
   unit, the same as #412's blob records in Pike-Network-Group. Adoption
   units deploy incrementally, so a record outside their template isn't
   deleted. It does show in a future re-export of that unit; the record's
   owner is the endpoint (D3).
3. **Duplicate zone.** Field Services' own vault zone stays as is (no
   records, linked only to the old VNet). Consolidation is GAPS #133's
   later migration, not this plan.
4. **Container Apps and Key Vault references over a private endpoint.**
   This is Microsoft's supported pattern for a VNet-integrated environment
   (the 2026-10-03 failure was firewall rules with service bypass, not an
   endpoint). Verified for real when the app first deploys to prod.

## 6. Decisions (Joel, 2026-11-11)

Decided for the least impact on the rest of the tenant.

| # | Question | Decision |
|---|---|---|
| D1 | Which zone holds prod vault records? | **Accepted:** the hub-resolved zone in `vNet-DevTest-EDW` (Microsoft Azure Enterprise). It changes resolution of the one new vault name only. Field Services' own zone would have to be linked to the hub, which already links a zone of that name: that fails, or breaks every private vault lookup in the tenant. |
| D2 | Add the spoke link too? | **Declined:** no effect while the VNet uses hub DNS, and one less change in another domain's zone. Revisit only if the VNet stops using hub DNS. |
| D3 | A cross-domain grant and record in Microsoft Azure Enterprise's zone for Field Services? | **Accepted**, as for #412: a role assignment that only lets the deploy identity attach its own endpoints, and one record. No edit to that domain's unit files. |
| D4 | Required for every prod vault, or opt-in? | **Accepted:** required for `tier == 'prod'`. A prod vault with public access off and no endpoint is unusable. |
| D5 | Seeding path | **Accepted:** laptop on Pike's network first (PV-4). If the Field Services prod range is blocked, an in-VNet job; no firewall change. |

## 7. Out of scope

- Non-prod vaults (stay public, as decided 2026-10-03).
- Private endpoints for other prod resources (registry, storage).
- Consolidating duplicate private DNS zones (GAPS #133).
- The prod session share for pdf-extractor (#349), a separate capability.

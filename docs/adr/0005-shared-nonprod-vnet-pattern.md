# ADR-0005: Shared VNet-Per-Band Pattern for On-Prem-Connected Domains

**Status:** Accepted as the platform-wide standard, 2026-09-25 (Joel)
— for any domain subscription that needs on-prem connectivity via the
shared hub/ExpressRoute. Originated as a Field Services-specific fix;
formally adopted platform-wide the same day once PikeTrack's own
migration onto it was confirmed deployed and working. See `docs/adr/
0001-subscription-and-management-group-strategy.md`'s Rule 3 for the
short version; this ADR is the full technical detail.
**Date:** 2026-09-25
**Source:** Confirmed live, verbatim, by the peer session ("GitNexus DB
query") doing the actual `pike-trac-webservice` network work — all
values below are read live from Azure the same day, not assumed.

## Context

Field Services - Non-Prod originally ran one VNet per environment
tier (`vnet-fieldservices-dev-eastus2-001`, `-qa-`, `-uat-`). On
2026-09-25 these were replaced by a single shared non-prod VNet with
one delegated subnet per tier. This ADR records why, and exactly what
exists now, so `pike-platform`'s own docs/golden-paths don't go stale
against real infrastructure again the way `golden-paths/ai-agent-
factory/implement-request.sh`'s hardcoded values just did (`GAPS.md`
#58).

## Why consolidate

**Root cause of the earlier on-prem SQL connectivity failures was
Azure-side, not on-prem**: the hub `GatewaySubnet` return route (in
`rg-hub-network`) was a loose aggregate that didn't exactly match each
spoke's advertised prefix. The working reference spokes (`Pike Track -
Non-Prod`, the `ext` migration app) already used per-VNet exact-match
return routes. Fixing that — an exact `/22` route to the firewall —
restored connectivity with **zero on-prem changes**.

Given that fix, three separate per-tier VNets meant three spoke
peerings, three return routes, three firewall source entries, three
route tables, all needing to stay exactly aligned or on-prem access
breaks. Consolidating to one non-prod VNet grants on-prem reach
**once**, for the whole band, instead of per tier. A VNet-integrated
Container Apps environment still needs its own dedicated delegated
subnet — that requirement doesn't go away — but the subnets now share
one VNet instead of three.

**Live proof the fix worked**: dev/qa/uat `/health/ready` now all
return `200 Healthy` in ~0.2s (previously `503` with a ~15s SQL
prelogin timeout).

## The real network shape (non-prod), verified live 2026-09-25

**VNet**: `vnet-fieldservices-nonprod-eastus2-001`
- RG `rg-fieldservices-shared` · Subscription `Field Services -
  Non-Prod` (`03614ca2-2e7d-4eb7-b2ec-293e243f9dc3`) · `eastus2`
- Address space: `10.240.40.0/22` (only prefix) — fits cleanly inside
  Pike's real `10.240.0.0/16` hub-connected range (`GAPS.md` item 0)

Subnets (complete — all delegated to `Microsoft.App/environments`):
| Subnet | CIDR |
|---|---|
| `snet-cae-dev` | `10.240.40.0/24` |
| `snet-cae-qa` | `10.240.41.0/24` |
| `snet-cae-uat` | `10.240.42.0/24` |
| *(unallocated)* | `10.240.43.0/24` — free, no reservation |

DNS: custom `10.240.255.4` (hub Azure Firewall private IP).

Route table (`rt-vnet-fieldservices-nonprod-eastus2-001`, same RG) on
all three subnets, 3 UDRs:
- `udr-rfc1918-10-to-fw`: `10.0.0.0/8` → VirtualAppliance `10.240.255.4`
- `udr-default-to-fw`: `0.0.0.0/0` → VirtualAppliance `10.240.255.4`
- `udr-entra-to-internet`: `AzureActiveDirectory` service tag →
  Internet (bypass, so Entra auth doesn't hairpin through the firewall)

Peering (hub-and-spoke):
- Spoke→hub (`peer-to-hub`): Connected, `allowForwardedTraffic=true`,
  `allowGatewayTransit=false`, `useRemoteGateways=true` → `vnet-hub`
  (subscription `dd3b0df5-64b5-4957-91d9-460799751de0`,
  `rg-hub-network`).
- Hub→spoke: Connected, `fwd=false`, `gwTransit=true`, `useRemote=false`.

ExpressRoute / on-prem:
- Two circuits, `er-flex-clt4` + `er-flex-atl3`, `AzurePrivatePeering`,
  gateway `vng-hub-expressroute` in the hub. `10.240.40.0/22` is
  advertised to on-prem on **both** circuits (verified).
- On-prem SQL targets for PikeTrack: `10.1.2.17` (Timesheets DB),
  `10.1.2.20` — TCP 1433.
- Firewall (`fw-hub`, policy `pol-fw-hub`, private IP `10.240.255.4`):
  SQL allow is network rule `az-dmzsql` (collection
  `businessapps-hosts`, `DefaultNetworkRuleCollectionGroup`): src
  `[10.240.33.0/26, 10.240.40.0/22, 10.240.64.0/22]` → dst
  `[10.1.2.17, 10.1.2.20]` port 1433. Plus a blanket `default-lan`
  rule: `10.240.0.0/16` ↔ `10.0.0.0/8`, all ports. No `Deny` rules in
  path; default SNAT (no SNAT for RFC1918 destinations).

**Prod band** (for symmetry, same pattern, same fix applied the same
day): VNet `vnet-fieldservices-prod-eastus2-001` = `10.240.64.0/23` in
`rg-fieldservices-prod` (subscription `Field Services - Prod`,
`368a720d-0c06-465b-aefe-9d5645f77283`), advertised on both circuits,
covered by the same `az-dmzsql` (`10.240.64.0/22`) + `default-lan`
rules.

**Do not confuse with**: `vnet-fieldservices-prod` (note: no
`-eastus2-001` suffix), `10.20.0.0/16`, `rg-fieldservices-platform-prod`
— a *different*, already-in-use platform VNet (`pike-photo-prod` CAE,
`snet-postgres`, `snet-apim`, etc.), unrelated to the PikeTrack
shared-platform shape documented here.

## IaC source of truth (today)

`pike-trac-webservice` owns this, not `pike-platform`, as of
2026-09-25:
- `infra/network.bicep` — shared VNet + per-env delegated subnets +
  route table + spoke↔hub peering (hub side via
  `infra/modules/hubVnetPeer.bicep`). Outputs a tier→subnetId map.
- `infra/network.nonprod.bicepparam` — the concrete values above.
- `infra/environment.bicep` (+ `environment.{dev,qa,uat}.bicepparam`) —
  one Container Apps environment per subnet.

**Real, load-bearing caveat**: the hub-side `GatewaySubnet` return
route — the actual fix — lives in `rg-hub-network` (`Shared Services`)
and is **not captured in any repo's IaC**; it was applied via CLI. If
`pike-platform` ever codifies this networking, that per-spoke
exact-match return route must be captured on the hub side too, or it
silently drifts back to the broken state.

**Whether this IaC migrates into `pike-platform`'s own `modules/
network`** is consistent with the "shared per-domain layer ownership"
direction Joel already confirmed 2026-09-22 (`BACKLOG.md`/`GAPS.md`
#47), but the exact target and timing is **not yet confirmed** — treat
as still open, not settled by this ADR.

## Decision: adopted platform-wide, 2026-09-25 (Joel)

Elevated from "Field Services pattern" to **the required approach for
any domain subscription that needs on-prem connectivity** — confirmed
by Joel the same day PikeTrack's own migration onto this pattern was
verified deployed and working (real `/health/ready` checks passing,
no further networking issue on PikeTrack's side). This is now
`ADR-0001` Rule 3, not just a Field Services worked example.

The rationale that made this the right call generalizes cleanly: any
domain needing on-prem reach via the shared hub/ExpressRoute inherits
the same fragility from per-tier VNets (per-tier peerings, per-tier
hub return routes, all needing to stay exactly aligned) that caused
Field Services' real outages. One VNet per environment band fixes that
once, not per tier — there's no reason to expect a different domain's
on-prem connectivity to be less fragile under the old pattern.

Domains with no on-prem connectivity need at all don't need this
pattern imposed on them — see `ADR-0001` Rule 3's own scoping note.

## Real, immediate consequence for `pike-platform` (not yet fixed)

`golden-paths/ai-agent-factory/implement-request.sh` (and the real,
deployed `modules/ai-agent-factory-identity`'s implicit assumptions)
hardcode the now-deleted `vnet-fieldservices-dev-eastus2-001`/
`snet-db` — the AI Development Factory's database-provisioning path is
**currently broken** for real until this is fixed. Tracked as `GAPS.md`
#58's resolution, not fixed in this ADR: needs a real delegated
subnet for `Microsoft.DBforPostgreSQL/flexibleServers` (the free
`10.240.43.0/24` is the live candidate), but per the peer session's
own explicit caution, **adding a subnet to this shared VNet must go
through `pike-trac-webservice`'s own IaC first** — not something
`pike-platform` should do out-of-band, or it drifts exactly the way
this consolidation was trying to prevent. Separate, pending work from
this ADR's own adoption as a standard.

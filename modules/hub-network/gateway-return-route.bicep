// pike-platform :: modules/hub-network/gateway-return-route.bicep
//
// Codifies the on-prem SQL connectivity fix (docs/adr/0005-shared-
// nonprod-vnet-pattern.md, GAPS.md #58): each spoke VNet needing
// on-prem reach needs a GatewaySubnet return route on the hub whose
// prefix EXACTLY matches that VNet's own address space -- a loose
// aggregate causes a real SQL prelogin-timeout failure, confirmed live
// 2026-09-25 by the pike-trac-webservice team's own investigation.
//
// Deploys into the HUB subscription (Shared Services,
// dd3b0df5-64b5-4957-91d9-460799751de0), resource group
// rg-hub-network -- not any domain's own subscription. This is
// deliberately a single-route-per-deployment module, additive only:
// it adds ONE named child route resource to the existing
// rt-hub-gatewaysubnet route table via `existing` + `parent`, and
// NEVER redefines that route table's own `routes` array directly.
// Confirmed live, 2026-09-25: this route table already carries 34 real
// routes for essentially every domain in the tenant (Fleet, Boomi,
// Dynamics, RMT, PikeTrack, Field Services, AVD hosts, IT Security,
// and more) -- a template that set the parent resource's `routes`
// property directly would silently DELETE every route not listed,
// breaking on-prem connectivity tenant-wide. Per-route child resources
// are the only safe way to add one route without touching the others.
//
// Per the pike-trac-webservice migration map (PR #85): "ideally the
// same module that provisions a spoke also emits its hub return
// route" -- this module is that piece, called once per spoke that
// needs on-prem reach, not a one-off script.

targetScope = 'resourceGroup'

@description('Route name -- convention is the spoke VNet name itself, e.g. "vnet-fieldservices-nonprod" (matches the two real routes already live under this exact naming).')
param routeName string

@description('Exact address space of the spoke VNet this route is for. Must exactly match what is advertised on ExpressRoute, never a loose aggregate -- a loose aggregate is the real, confirmed root cause of a SQL prelogin-timeout failure (GAPS.md #58).')
param addressPrefix string

@description('Hub firewall private IP -- the next hop for every route in this table. Real, live value confirmed 2026-09-25.')
param firewallPrivateIp string = '10.240.255.4'

@description('The existing hub GatewaySubnet route table this route is added to. Real, live name -- never create a new one here.')
param routeTableName string = 'rt-hub-gatewaysubnet'

resource routeTable 'Microsoft.Network/routeTables@2023-09-01' existing = {
  name: routeTableName
}

resource route 'Microsoft.Network/routeTables/routes@2023-09-01' = {
  parent: routeTable
  name: routeName
  properties: {
    addressPrefix: addressPrefix
    nextHopType: 'VirtualAppliance'
    nextHopIpAddress: firewallPrivateIp
  }
}

output routeId string = route.id

// pike-platform :: landing-zone/exports.bicep
//
// The landing zone's shared IDs, for unit parameter files to import instead
// of copying them (GAPS #130). One source: platform/<band>.json, which the
// request engine and the MCP read too, and platform-mcp/tests/test_topology.py
// checks that every resource named there is declared by a unit in this repo.
// The resources themselves stay in their adopted units under
// workloads/shared-services/prod/ (rg-hub-network, rg-dns-privatelink,
// rg-platform-logs) and workloads/microsoft-azure-enterprise/prod/.
//
// In a .bicepparam:
//
//   import { landingZone } from '../../../../landing-zone/exports.bicep'
//   param hubVnetResourceId = landingZone.nonprod.hubVirtualNetworkId
//   param hubFirewallPrivateIp = landingZone.nonprod.hubFirewallPrivateIp
//   param postgresPrivateDnsZoneId = landingZone.nonprod.privateDnsZoneIds['privatelink.postgres.database.azure.com']
//
// A value changes here only by editing platform/<band>.json in a reviewed PR.

var bands = {
  nonprod: loadJsonContent('../platform/nonprod.json')
  prod: loadJsonContent('../platform/prod.json')
}

func resourceId(r object, type string) string =>
  '/subscriptions/${r.subscriptionId}/resourceGroups/${r.resourceGroupName}/providers/${type}/${r.name}'

func band(b object) object => {
  hubVirtualNetworkId: resourceId(b.hubVirtualNetwork, 'Microsoft.Network/virtualNetworks')
  hubFirewallId: resourceId(b.hubFirewall, 'Microsoft.Network/azureFirewalls')
  hubFirewallPrivateIp: b.hubFirewall.privateIpAddress
  logAnalyticsWorkspaceId: resourceId(b.logAnalyticsWorkspace, 'Microsoft.OperationalInsights/workspaces')
  privateDnsZoneIds: toObject(
    items(b.privateDnsZones.zones),
    z => z.key,
    z => '/subscriptions/${z.value.subscriptionId}/resourceGroups/${z.value.resourceGroupName}/providers/Microsoft.Network/privateDnsZones/${z.key}'
  )
}

@export()
@description('The landing zone per band: hub VNet and firewall, central workspace (ADR-0014) and the private DNS zone IDs the hub resolves from, keyed by zone name.')
var landingZone = {
  nonprod: band(bands.nonprod)
  prod: band(bands.prod)
}

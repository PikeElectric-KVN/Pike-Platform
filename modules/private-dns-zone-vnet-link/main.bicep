// pike-platform :: modules/private-dns-zone-vnet-link
// Links a spoke VNet to an existing private DNS zone, typically one of the
// hub's shared privatelink zones in Shared Services' rg-dns-privatelink.
// Deploy it scoped to the zone's resource group (a cross-subscription
// module call from the spoke's unit), the same way modules/network
// creates the hub side of its own peering: the spoke owns its link, in
// code, instead of someone adding it in the portal (Field Services' link
// was added by hand and only found as drift, 2026-10-29).
//
// No AVM module covers this: avm/res/network/private-dns-zone manages the
// whole zone, which belongs to the hub.
//
// The deploying identity needs Private DNS Zone Contributor (or Network
// Contributor) on the zone's resource group.
targetScope = 'resourceGroup'

@description('Name of the existing private DNS zone, e.g. privatelink.postgres.database.azure.com.')
param zoneName string

@description('Name of the link, e.g. link-vnet-mdm-nonprod.')
param linkName string

@description('Resource ID of the VNet to link.')
param virtualNetworkId string

@description('Auto-register VM records into the zone. Off for privatelink zones, which hold only service records.')
param registrationEnabled bool = false

@description('How the link resolves names the zone has no record for. Default fails them; NxDomainRedirect falls back to public DNS. Azure reports Default when it isn\'t set, so it is set explicitly to keep what-if clean.')
@allowed(['Default', 'NxDomainRedirect'])
param resolutionPolicy string = 'Default'

@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string

param costCenter string
param owner string
param applicationName string

@description('Adoption only: a hand-made link that has no tags today is declared as it is, untagged, instead of gaining tags (codify live first; tags come in the tag-remediation phase). Field Services\' Postgres link, 2026-11-10.')
param adoptUntagged bool = false

resource zone 'Microsoft.Network/privateDnsZones@2024-06-01' existing = {
  name: zoneName
}

resource link 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: zone
  name: linkName
  location: 'global'
  tags: adoptUntagged ? null : {
    CostCenter: costCenter
    Environment: environment
    Owner: owner
    Application: applicationName
    ManagedBy: 'pike-platform'
  }
  properties: {
    virtualNetwork: {
      id: virtualNetworkId
    }
    registrationEnabled: registrationEnabled
    resolutionPolicy: resolutionPolicy
  }
}

output linkId string = link.id

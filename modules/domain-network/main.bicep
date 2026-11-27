// pike-platform :: modules/domain-network
// A domain's shared spoke network for one band (ADR-0001 Rule 3, ADR-0005):
// one VNet with a subnet per tier, an NSG per subnet, the route table to the
// hub firewall, both sides of the hub peering (modules/network), and links
// to the private DNS zones the domain's services resolve through
// (modules/private-dns-zone-vnet-link). New-domain plan A-2, factored out of
// workloads/mdm/nonprod/rg-mdm-shared without changing what it deploys.
//
// Nested deployment names are fixed here ('network', 'dns-link-<zone>'),
// the same names rg-mdm-shared used before the move, so the deployments
// under them are unchanged too.
targetScope = 'resourceGroup'

@description('Domain slug, used in resource names.')
param workloadName string

@description('modules/network environment: it only allows dev/qa/uat/stg/prod, so dev names a shared non-prod VNet. Also the NSGs\' Environment tag.')
param environment string

@description('The VNet\'s address space: the domain\'s block for this band in platform/ipam/ipam.json.')
param addressPrefixes array

@description('One entry per subnet: { name, addressPrefix, delegation, privateEndpointNetworkPolicies?, serviceEndpoints? }. Each subnet\'s size is its addressPrefix. delegation is a service name (Microsoft.App/environments for a tier\'s Container Apps environment, Microsoft.DBforPostgreSQL/flexibleServers for a VNet-integrated Postgres) or null for a private endpoint subnet. It\'s required on every entry, not defaulted: an untyped array element missing the key fails at deploy time rather than falling back. Leave out privateEndpointNetworkPolicies or serviceEndpoints that are set live and a deploy removes them (modules/network passes every key through).')
param tierSubnets array

param logAnalyticsWorkspaceId string

@description('Resource ID of the hub VNet (vnet-hub, Shared Services subscription). The deploying identity needs Network Contributor on its resource group for the hub side of the peering.')
param hubVnetResourceId string

@description('Private IP of the hub Azure Firewall.')
param hubFirewallPrivateIp string

@description('Resource IDs of existing private DNS zones to link this VNet to, so services in it resolve private endpoints and VNet-integrated servers. The deploying identity needs Private DNS Zone Contributor on each zone\'s resource group.')
param privateDnsZoneIds string[] = []

@description('Name of this VNet\'s link in each zone.')
param privateDnsZoneLinkName string

param costCenter string
param owner string
param applicationName string

// NSG per tier subnet (Azure.VNET.UseNSGs), with one explicit rule
// (Azure.NSG.LateralTraversal): deny outbound management-protocol
// traffic (RDP/SSH/WinRM) to any destination -- these subnets only
// ever host Container Apps, which never need outbound management
// connections to arbitrary hosts, so this is a real restriction, not
// a no-op satisfying the rule on paper. Named nsg-<workloadName>-<tier>
// to match each subnet.
resource tierNsgs 'Microsoft.Network/networkSecurityGroups@2024-01-01' = [for tier in tierSubnets: {
  name: 'nsg-${workloadName}-${tier.name}'
  location: resourceGroup().location
  properties: {
    securityRules: [
      {
        name: 'deny-outbound-management'
        properties: {
          priority: 200
          direction: 'Outbound'
          access: 'Deny'
          protocol: '*'
          sourcePortRange: '*'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
          destinationPortRanges: ['22', '3389', '5985', '5986']
        }
      }
    ]
  }
  tags: {
    CostCenter: costCenter
    Environment: environment
    Owner: owner
    Application: applicationName
    ManagedBy: 'pike-platform'
  }
}]

var subnets = [for (tier, i) in tierSubnets: {
  name: tier.name
  addressPrefix: tier.addressPrefix
  networkSecurityGroupResourceId: tierNsgs[i].id
  delegation: tier.delegation
  privateEndpointNetworkPolicies: tier.?privateEndpointNetworkPolicies
  serviceEndpoints: tier.?serviceEndpoints
}]

module network '../network/main.bicep' = {
  name: 'network'
  params: {
    workloadName: workloadName
    environment: environment
    addressPrefixes: addressPrefixes
    subnets: subnets
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    hubVnetResourceId: hubVnetResourceId
    hubFirewallPrivateIp: hubFirewallPrivateIp
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

module privateDnsZoneLinks '../private-dns-zone-vnet-link/main.bicep' = [for zoneId in privateDnsZoneIds: {
  name: 'dns-link-${last(split(zoneId, '/'))}'
  scope: resourceGroup(split(zoneId, '/')[2], split(zoneId, '/')[4])
  params: {
    zoneName: last(split(zoneId, '/'))
    linkName: privateDnsZoneLinkName
    virtualNetworkId: network.outputs.vnetId
    environment: environment
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}]

output vnetId string = network.outputs.vnetId
output vnetName string = network.outputs.vnetName
output subnetIds object = network.outputs.subnetIds
output routeTableId string = network.outputs.routeTableId

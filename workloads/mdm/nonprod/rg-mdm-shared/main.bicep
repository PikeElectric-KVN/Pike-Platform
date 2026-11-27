// workloads/mdm/nonprod/rg-mdm-shared/main.bicep
// Shared resource group for the Master Data Platform Non-Prod
// subscription (MDM-Platform-Design.md §11 PR3). One unit per resource
// group (ADR-0007 decision 3), so the two shared components that live
// here are composed in one template, same pattern as
// workloads/acme-services/nonprod/rg-acme-services-shared:
//   - the shared non-prod VNet, one subnet per tier (ADR-0001 Rule 3,
//     ADR-0005), peered to the hub (MDM-Platform-Design.md §4 — follows
//     Field Services' full hub-peered model, not the leaner acme-
//     services shape, since this was an explicit decision to do this
//     cleanly from day one rather than repeat Field Services' own
//     split-across-repos gap, ADR-0005)
//   - the domain-scoped container registry (ADR-0004)
targetScope = 'resourceGroup'

@description('Domain slug, used in resource names.')
param workloadName string

@description('Network module environment. The module only allows dev/qa/uat/stg/prod, so dev names the shared non-prod VNet.')
param networkEnvironment string

@description('Registry module environment tier.')
@allowed(['non-prod', 'prod'])
param registryEnvironment string

param addressPrefixes array

@description('One entry per tier subnet: { name, addressPrefix, delegation, privateEndpointNetworkPolicies?, serviceEndpoints? }. modules/domain-network creates a default-rule NSG per entry and attaches it.')
param tierSubnets array
param logAnalyticsWorkspaceId string

@description('Resource ID of the hub VNet (vnet-hub, Shared Services subscription).')
param hubVnetResourceId string

@description('Private IP of the hub Azure Firewall.')
param hubFirewallPrivateIp string

@description('Principal IDs granted AcrPush (CI identities).')
param registryPushPrincipalIds array = []

@description('Principal IDs granted AcrPull (Container Apps environments).')
param registryPullPrincipalIds array = []

@description('Resource IDs of existing private DNS zones (normally the hub\'s, in Shared Services\' rg-dns-privatelink) to link this VNet to, so services in it resolve private endpoints and VNet-integrated servers. The deploying identity needs Private DNS Zone Contributor on each zone\'s resource group, as it needs Network Contributor on the hub for the peering.')
param privateDnsZoneIds string[] = []

@description('Name of this VNet\'s link in each zone.')
param privateDnsZoneLinkName string = 'link-vnet-${workloadName}-nonprod'

param costCenter string
param owner string
param applicationName string

// The shared non-prod network: VNet, tier subnets, an NSG per subnet, the
// route table to the hub firewall, both sides of the hub peering and the
// DNS zone links (new-domain plan A-2). Moved here from this file
// unchanged; the module keeps the nested deployment names this unit used
// ('network', 'dns-link-<zone>').
module domainNetwork '../../../../modules/domain-network/main.bicep' = {
  name: 'domain-network'
  params: {
    workloadName: workloadName
    environment: networkEnvironment
    addressPrefixes: addressPrefixes
    tierSubnets: tierSubnets
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    hubVnetResourceId: hubVnetResourceId
    hubFirewallPrivateIp: hubFirewallPrivateIp
    privateDnsZoneIds: privateDnsZoneIds
    privateDnsZoneLinkName: privateDnsZoneLinkName
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

// The band's registry (modules/domain-platform band.bicep, new-domain plan
// A-3). The module keeps the nested deployment name 'registry'.
module platform '../../../../modules/domain-platform/band.bicep' = {
  name: 'domain-platform'
  params: {
    workloadName: workloadName
    registryEnvironment: registryEnvironment
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    registryPushPrincipalIds: registryPushPrincipalIds
    registryPullPrincipalIds: registryPullPrincipalIds
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

output vnetId string = domainNetwork.outputs.vnetId
output subnetIds object = domainNetwork.outputs.subnetIds
output routeTableId string = domainNetwork.outputs.routeTableId
output registryLoginServer string = platform.outputs.registryLoginServer

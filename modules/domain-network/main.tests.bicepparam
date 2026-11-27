// PSRule validation fixture — not a real environment deployment config.
using 'main.bicep'

param workloadName = 'psrtest'
param environment = 'dev'
param addressPrefixes = ['10.0.0.0/22']
param tierSubnets = [
  { name: 'snet-cae-dev', addressPrefix: '10.0.0.0/24', delegation: 'Microsoft.App/environments', privateEndpointNetworkPolicies: 'Disabled' }
  { name: 'snet-postgres-dev', addressPrefix: '10.0.3.0/26', delegation: 'Microsoft.DBforPostgreSQL/flexibleServers', serviceEndpoints: ['Microsoft.Storage'] }
  { name: 'snet-pe-dev', addressPrefix: '10.0.3.192/28', delegation: null, privateEndpointNetworkPolicies: 'Disabled' }
]
param logAnalyticsWorkspaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.OperationalInsights/workspaces/law-psrule-test'
param hubVnetResourceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-hub-network-test/providers/Microsoft.Network/virtualNetworks/vnet-hub-test'
param hubFirewallPrivateIp = '10.0.255.4'
param privateDnsZoneIds = [
  '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-dns-test/providers/Microsoft.Network/privateDnsZones/privatelink.postgres.database.azure.com'
]
param privateDnsZoneLinkName = 'link-vnet-psrtest-nonprod'
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'

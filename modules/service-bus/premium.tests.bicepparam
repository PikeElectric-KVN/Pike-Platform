// PSRule validation fixture — not a real environment deployment config.
// Premium SKU with a private endpoint: public access defaults to Disabled.
using 'main.bicep'

param workloadName = 'psrtest'
param environment = 'prod'
param logAnalyticsWorkspaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.OperationalInsights/workspaces/law-psrule-test'
param skuName = 'Premium'
param capacity = 1
param zoneRedundant = true
param privateEndpointSubnetId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.Network/virtualNetworks/vnet-psrule-test/subnets/snet-pe-prod'
param privateDnsZoneId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.Network/privateDnsZones/privatelink.servicebus.windows.net'
param queues = [
  { name: 'orders', requiresSession: true }
]
param grants = [
  { scope: 'queue', queue: 'orders', principalId: '11111111-1111-1111-1111-111111111111', access: 'receive' }
]
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'

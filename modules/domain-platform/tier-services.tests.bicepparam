// PSRule validation fixture — not a real environment deployment config.
using 'tier-services.bicep'

param workloadName = 'psrtest'
param environment = 'dev'
param logAnalyticsWorkspaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-platform-logs/providers/Microsoft.OperationalInsights/workspaces/law-platform-nonprod'
param metricsPublisherPrincipalIds = ['00000000-0000-0000-0000-000000000001']
param serviceBusEnabled = true
param serviceBusQueues = [
  { name: 'work-items' }
]
param serviceBusGrants = [
  { scope: 'queue', queue: 'work-items', principalId: '00000000-0000-0000-0000-000000000001', access: 'send' }
]
param storageEnabled = true
param privateEndpointSubnetId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrtest-shared/providers/Microsoft.Network/virtualNetworks/vnet-psrtest-dev-eastus2-001/subnets/snet-pe-dev'
param blobPrivateDnsZoneId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-dns-test/providers/Microsoft.Network/privateDnsZones/privatelink.blob.core.windows.net'
param storageGrants = [
  { principalId: '00000000-0000-0000-0000-000000000001', containers: [{ name: 'exports', access: 'readwrite' }] }
]
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'

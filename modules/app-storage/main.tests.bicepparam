// PSRule validation fixture — not a real environment deployment config.
using 'main.bicep'

param workloadName = 'psrtest'
param environment = 'dev'
param logAnalyticsWorkspaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.OperationalInsights/workspaces/law-psrule-test'
param privateEndpointSubnetId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.Network/virtualNetworks/vnet-psrule-test/subnets/snet-pe-dev'
param privateDnsZoneId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.Network/privateDnsZones/privatelink.blob.core.windows.net'
param grants = [
  {
    principalId: '11111111-1111-1111-1111-111111111111'
    containers: [
      { name: 'exports', access: 'readwrite' }
    ]
  }
  {
    principalId: '22222222-2222-2222-2222-222222222222'
    containers: [
      { name: 'exports', access: 'read' }
      { name: 'archive', access: 'readwrite' }
    ]
  }
]
param retention = 'standard'
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'

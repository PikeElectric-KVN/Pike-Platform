// PSRule fixture: not a real environment deployment config. Nothing
// deploys a load balancer until a real backend exists (docs/plans/load-balancer.md LB6).
using 'main.bicep'

param workloadName = 'psrtest'
param environment = 'prod'
param subnetId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.Network/virtualNetworks/vnet-psrule-test/subnets/snet-vm-prod'
param rules = [
  {
    name: 'https'
    protocol: 'Tcp'
    frontendPort: 443
    backendPort: 443
    probe: { protocol: 'Https', requestPath: '/health' }
  }
]
param logAnalyticsWorkspaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.OperationalInsights/workspaces/law-psrule-test'
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'

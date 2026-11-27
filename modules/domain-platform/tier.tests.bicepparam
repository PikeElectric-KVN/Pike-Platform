// PSRule validation fixture — not a real environment deployment config.
// A new domain's shape (ADR-0014): the band's central workspace, no tier workspace.
using 'tier.bicep'

param workloadName = 'psrtest'
param environment = 'dev'
param subnetId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrtest-shared/providers/Microsoft.Network/virtualNetworks/vnet-psrtest-dev-eastus2-001/subnets/snet-cae-dev'
param logAnalyticsWorkspaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-platform-logs/providers/Microsoft.OperationalInsights/workspaces/law-platform-nonprod'
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'

// PSRule validation fixture — not a real environment deployment config.
// Synthetic values only; no real subscription, account, or environment referenced.
using 'main.bicep'

param appName = 'psrtest'
param tier = 'prod'
param logAnalyticsWorkspaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.OperationalInsights/workspaces/law-psrule-test'
param containerAppsEnvironmentName = 'cae-psrtest-prod-eastus2-001'
param containerAppsEnvironmentResourceGroupName = 'rg-psrule-shared'
param privateEndpointSubnetId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-shared/providers/Microsoft.Network/virtualNetworks/vnet-psrule-test/subnets/snet-pe'
param privateDnsZoneId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-dns/providers/Microsoft.Network/privateDnsZones/privatelink.file.core.windows.net'
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'

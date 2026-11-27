// PSRule validation fixture for the database catalog's prod-standard tier (G5) —
// not a real environment deployment config.
using 'main.bicep'

param workloadName = 'psrtest'
param environment = 'prod'
param logAnalyticsWorkspaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.OperationalInsights/workspaces/law-psrule-test'
param skuName = 'GP_Gen5_4'
param skuTier = 'GeneralPurpose'
param zoneRedundant = true
param backupStorageRedundancy = 'Geo'
param backupRetentionDays = 35
param entraAdminGroupId = '00000000-0000-0000-0000-000000000001'
param entraAdminGroupName = 'Azure - psrtest SQL Admins'
param privateEndpointSubnetId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.Network/virtualNetworks/vnet-psrule-test/subnets/private-endpoints'
param privateDnsZoneId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.Network/privateDnsZones/privatelink.database.windows.net'
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'

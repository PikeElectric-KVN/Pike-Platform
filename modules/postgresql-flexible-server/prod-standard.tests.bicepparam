// PSRule validation fixture for the database catalog's prod-standard tier (G5) —
// not a real environment deployment config.
using 'main.bicep'

param workloadName = 'psrtest'
param environment = 'prod'
param logAnalyticsWorkspaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.OperationalInsights/workspaces/law-psrule-test'
param skuName = 'Standard_D4ds_v5'
param tier = 'GeneralPurpose'
param highAvailability = 'ZoneRedundant'
param geoRedundantBackup = 'Enabled'
param backupRetentionDays = 35
param delegatedSubnetId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.Network/virtualNetworks/vnet-psrule-test/subnets/postgres-delegated'
param privateDnsZoneId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.Network/privateDnsZones/privatelink.postgres.database.azure.com'
param entraAdminGroupId = '00000000-0000-0000-0000-000000000001'
param entraAdminGroupName = 'Azure - psrtest Postgres Admins'
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'

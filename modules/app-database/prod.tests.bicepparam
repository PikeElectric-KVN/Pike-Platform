// PSRule validation fixture for modules/app-database in prod (F4): the
// catalog's prod-standard profile (zone-redundant HA, geo-redundant backup,
// 35-day restore), as a request-rendered prod unit passes it. Not a real
// environment deployment config. Synthetic values only.
using 'main.bicep'

param appName = 'psrtest'
param tier = 'prod'
param logAnalyticsWorkspaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.OperationalInsights/workspaces/law-psrule-test'
param githubOrg = 'PikeElectric'
param githubOrgId = '2332488'
param githubRepo = 'pike-trac-webservice'
param githubRepoId = '1299690910'
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'
param postgresDelegatedSubnetId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-shared/providers/Microsoft.Network/virtualNetworks/vnet-psrule-test/subnets/snet-db'
param postgresPrivateDnsZoneId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-dns/providers/Microsoft.Network/privateDnsZones/privatelink.postgres.database.azure.com'
param postgresSkuName = 'Standard_D4ds_v5'
param postgresTier = 'GeneralPurpose'
param postgresHighAvailability = 'ZoneRedundant'
param postgresGeoRedundantBackup = 'Enabled'
param postgresBackupRetentionDays = 35

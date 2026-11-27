// PSRule validation fixture for modules/app-database (plan P3) — not a real
// environment deployment config. Synthetic values only; no real
// subscription, subnet, zone, server or identity referenced.
using 'main.bicep'

param appName = 'psrtest'
param tier = 'dev'
param logAnalyticsWorkspaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.OperationalInsights/workspaces/law-psrule-test'
param githubOrg = 'PikeElectric'
param githubOrgId = '2332488'
param githubRepo = 'pike-trac-webservice'
param githubRepoId = '1299690910'
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'
param postgresDelegatedSubnetId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-shared/providers/Microsoft.Network/virtualNetworks/vnet-psrule-test/subnets/snet-postgres-dev'
param postgresPrivateDnsZoneId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-dns/providers/Microsoft.Network/privateDnsZones/privatelink.postgres.database.azure.com'

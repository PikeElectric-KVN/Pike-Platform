// PSRule validation fixture — not a real environment deployment config.
// Synthetic values only; no real subscription, vault, or identity referenced.
using 'main.bicep'

param appName = 'psrtest'
param tier = 'dev'
param logAnalyticsWorkspaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.OperationalInsights/workspaces/law-psrule-test'
param sharedAcrName = 'crpsrtestnonprodeastus2001'
param sharedAcrResourceGroupName = 'rg-psrule-shared'
param containerAppsEnvironmentName = 'cae-psrtest-dev-eastus2-001'
param containerAppsEnvironmentResourceGroupName = 'rg-psrule-shared'
param githubOrg = 'PikeElectric'
param githubOrgId = '2332488'
param githubRepo = 'pike-trac-webservice'
param githubRepoId = '1299690910'
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'

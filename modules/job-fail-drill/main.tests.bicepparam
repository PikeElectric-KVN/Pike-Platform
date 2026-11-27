// PSRule validation fixture, not a real deployment config.
using 'main.bicep'

param workloadName = 'mdm'
param containerAppsEnvironmentId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-mdm-dev/providers/Microsoft.App/managedEnvironments/cae-mdm-dev-eastus2-001'
param registryName = 'crmdmnonprodeastus2001'
param registryResourceGroupName = 'rg-mdm-shared'
param starterPrincipalIds = ['00000000-0000-0000-0000-000000000001']
param starterRoleGuid = '620058a8-7ec4-5a17-a934-4c18c3713864'
param costCenter = 'CC-MDM'
param owner = 'pike-master-data-team'
param applicationName = 'Master Data Platform'

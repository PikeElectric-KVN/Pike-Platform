// PSRule validation fixture — not a real environment deployment config.
using 'main.bicep'

param jobName = 'psrtest'
param environment = 'dev'
param containerAppsEnvironmentId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.App/managedEnvironments/cae-psrule-test'
param location = 'eastus2'
param actionGroupId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.Insights/actionGroups/ag-psrule-test'
param missedRunHours = 3
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'

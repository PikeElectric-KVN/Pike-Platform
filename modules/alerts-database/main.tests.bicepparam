// PSRule validation fixture — not a real environment deployment config.
using 'main.bicep'

param workloadName = 'psrtest'
param environment = 'dev'
param engine = 'sql-database'
param targetResourceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.Sql/servers/sql-psrtest/databases/psrtest-db'
param targetLocation = 'eastus2'
param actionGroupId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.Insights/actionGroups/ag-psrule-test'
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'

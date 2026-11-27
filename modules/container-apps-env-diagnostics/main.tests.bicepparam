// PSRule/what-if validation fixture — not a real environment deployment config.
using 'main.bicep'

param environmentName = 'cae-psrtest-dev-eastus2-001'
param workspaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.OperationalInsights/workspaces/law-psrule-test'

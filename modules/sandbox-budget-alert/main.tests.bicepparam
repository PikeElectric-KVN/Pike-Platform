// PSRule validation fixture — not a real environment deployment config.
using 'main.bicep'

param sandboxOwnerName = 'psrtest'
param budgetAmount = 200
param actionGroupId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.Insights/actionGroups/ag-psrule-test'

// PSRule validation fixture — not a real environment deployment config.
// Synthetic values only; no real namespace or action group referenced.
using 'main.bicep'

param namePrefix = 'psrtest-dev-eastus2-001'
param serviceBusNamespaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.ServiceBus/namespaces/sb-psrtest-dev-eastus2-001'
param actionGroupId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.Insights/actionGroups/ag-psrtest-dev'
param backlogOverrides = [
  { entity: 'psrtest-batch', threshold: 20000 }
]
param serviceAlerts = true
param tags = {
  CostCenter: 'CC-0000'
  Environment: 'dev'
  Owner: 'platform-team'
  Application: 'psrule-test'
  ManagedBy: 'pike-platform'
}

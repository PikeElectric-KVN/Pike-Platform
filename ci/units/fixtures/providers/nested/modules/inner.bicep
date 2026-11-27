resource sb 'Microsoft.ServiceBus/namespaces@2022-10-01-preview' = {
  name: 'sb-fixture-001'
  location: 'eastus2'
  sku: { name: 'Standard' }
}

// Extension resource: needs Microsoft.Insights, not Microsoft.ServiceBus.
resource diag 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'diag'
  scope: sb
  properties: {
    workspaceId: '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.OperationalInsights/workspaces/log'
    logs: [ { categoryGroup: 'allLogs', enabled: true } ]
  }
}

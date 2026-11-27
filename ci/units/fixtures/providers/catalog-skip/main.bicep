// Microsoft.OperationsManagement is check: false in required-providers.json
// (AVM log-analytics gallerySolutions). Microsoft.Authorization is always
// registered.
resource solution 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  name: 'SecurityInsights(log-fixture)'
  location: 'eastus2'
  properties: {
    workspaceResourceId: '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg/providers/Microsoft.OperationalInsights/workspaces/log'
  }
}

resource lock 'Microsoft.Authorization/locks@2020-05-01' = {
  name: 'lock'
  properties: { level: 'CanNotDelete' }
}

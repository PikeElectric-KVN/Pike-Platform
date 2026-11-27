resource cae 'Microsoft.App/managedEnvironments@2025-01-01' = {
  location: 'eastus2'
  name: 'cae-demo-dev'
}
resource log 'Microsoft.OperationalInsights/workspaces@2025-01-01' = {
  location: 'eastus2'
  name: 'log-demo-dev'
}

resource log 'Microsoft.OperationalInsights/workspaces@2025-01-01' = {
  location: 'eastus2'
  name: 'log-demo-prod'
}
resource vnet 'Microsoft.Network/virtualNetworks@2025-01-01' = {
  location: 'eastus2'
  name: 'vnet-demo-prod'
}

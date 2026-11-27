resource acr 'Microsoft.ContainerRegistry/registries@2025-01-01' = {
  location: 'eastus2'
  name: 'crdemononprod'
}
resource vnet 'Microsoft.Network/virtualNetworks@2025-01-01' = {
  location: 'eastus2'
  name: 'vnet-demo-nonprod'
}

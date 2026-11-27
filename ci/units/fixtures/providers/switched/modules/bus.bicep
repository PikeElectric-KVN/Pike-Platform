param name string

resource sb 'Microsoft.ServiceBus/namespaces@2022-10-01-preview' = {
  name: name
  location: 'eastus2'
  sku: { name: 'Standard' }
}

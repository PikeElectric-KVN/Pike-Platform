param name string

resource ns 'Microsoft.EventHub/namespaces@2024-01-01' = {
  name: name
  location: 'eastus2'
}

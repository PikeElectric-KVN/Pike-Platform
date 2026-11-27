targetScope = 'subscription'
param rgNames array
resource rgs 'Microsoft.Resources/resourceGroups@2024-03-01' = [for n in rgNames: {
  name: n
  location: 'eastus2'
}]

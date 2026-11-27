param vnetName string
param location string = resourceGroup().location
resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: vnetName
  location: location
  properties: { addressSpace: { addressPrefixes: ['10.0.0.0/24'] } }
}

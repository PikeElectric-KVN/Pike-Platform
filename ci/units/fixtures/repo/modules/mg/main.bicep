targetScope = 'tenant'
param mgName string
resource mg 'Microsoft.Management/managementGroups@2023-04-01' = {
  name: mgName
}

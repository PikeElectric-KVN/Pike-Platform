// Generic fixture resource for policy what-if testing (policies/policies.tests.ps1).
// Storage accounts are cheap to reason about and are matched by all four
// Deny-testable policy definitions (location, tags, public network access).
// Nothing here is ever actually deployed — see policies/policies.tests.ps1,
// which only ever runs `az deployment group what-if` against this template.
param location string = 'eastus2'
param tags object = {}
param publicNetworkAccess string = 'Disabled'
param uniqueSuffix string = 'default'

resource st 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: take('stpoltest${uniqueSuffix}', 24)
  location: location
  tags: tags
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    publicNetworkAccess: publicNetworkAccess
  }
}

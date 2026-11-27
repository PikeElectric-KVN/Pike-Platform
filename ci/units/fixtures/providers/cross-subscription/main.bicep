// Microsoft.Network only lands in another subscription (like a private DNS
// zone in the hub); Microsoft.KeyVault lands in the unit's own.
resource kv 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: 'kv-fixture-001'
  location: 'eastus2'
  properties: {
    tenantId: subscription().tenantId
    sku: { family: 'A', name: 'standard' }
  }
}

module hub 'modules/dns.bicep' = {
  name: 'hub-dns'
  scope: resourceGroup('11111111-1111-1111-1111-111111111111', 'rg-hub')
}

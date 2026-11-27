// Microsoft.Cdn isn't in required-providers.json: checked anyway.
resource cdn 'Microsoft.Cdn/profiles@2024-02-01' = {
  name: 'cdn-fixture-001'
  location: 'global'
  sku: { name: 'Standard_Microsoft' }
}

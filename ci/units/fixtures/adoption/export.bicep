resource stdemo 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: 'stdemo'
  location: 'eastus2'
  tags: {
    'cost-center': 'CC-1'
  }
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
  }
}

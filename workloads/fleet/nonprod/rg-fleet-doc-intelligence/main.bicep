// workloads/fleet/nonprod/rg-fleet-doc-intelligence/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-fleet-doc-intelligence' (415b82a0-fa70-44b9-855b-2b8478201756), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (1); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource csa_fw_invoicing_dev 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'FormRecognizer'
  location: 'eastus'
  name: 'csa-fw-invoicing-dev'
  properties: {
    allowProjectManagement: false
    customSubDomainName: 'pike-fw-invoicing-dev'
    disableLocalAuth: true
    dynamicThrottlingEnabled: false
    publicNetworkAccess: 'Enabled'
    restrictOutboundNetworkAccess: false
  }
  sku: {
    name: 'F0'
  }
}

resource safwinvoincingdev8e809e0 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'BlobStorage'
  location: 'eastus'
  name: 'safwinvoincingdev8e809e0'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    encryption: {
      keySource: 'Microsoft.Storage'
      services: {
        blob: {
          enabled: true
          keyType: 'Account'
        }
        file: {
          enabled: true
          keyType: 'Account'
        }
      }
    }
    minimumTlsVersion: 'TLS1_0'
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      resourceAccessRules: []
      virtualNetworkRules: []
    }
    publicNetworkAccess: 'Enabled'
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource safwinvoincingdev8e809e0_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: safwinvoincingdev8e809e0
  name: 'default'
  properties: {
    cors: {
      corsRules: [
        {
          allowedHeaders: [
            '*'
          ]
          allowedMethods: [
            'DELETE'
            'GET'
            'HEAD'
            'MERGE'
            'OPTIONS'
            'PATCH'
            'POST'
            'PUT'
          ]
          allowedOrigins: [
            'https://contentunderstanding.ai.azure.com'
          ]
          exposedHeaders: [
            '*'
          ]
          maxAgeInSeconds: 120
        }
        {
          allowedHeaders: [
            '*'
          ]
          allowedMethods: [
            'DELETE'
            'GET'
            'HEAD'
            'MERGE'
            'POST'
            'OPTIONS'
            'PUT'
            'PATCH'
          ]
          allowedOrigins: [
            'https://documentintelligence.ai.azure.com'
          ]
          exposedHeaders: [
            '*'
          ]
          maxAgeInSeconds: 120
        }
      ]
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource safwinvoincingdev8e809e0_default_fwinvoicing 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: safwinvoincingdev8e809e0_default
  name: 'fwinvoicing'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    safwinvoincingdev8e809e0
  ]
}

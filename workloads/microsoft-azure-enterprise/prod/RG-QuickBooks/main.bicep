// workloads/microsoft-azure-enterprise/prod/RG-QuickBooks/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'RG-QuickBooks' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource saquickbooksfilestore 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'FileStorage'
  location: 'eastus'
  name: 'saquickbooksfilestore'
  properties: {
    allowBlobPublicAccess: true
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
    largeFileSharesState: 'Enabled'
    minimumTlsVersion: 'TLS1_0'
    networkAcls: {
      bypass: 'None'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    application: 'QuickBase'
  }
}

resource saquickbooksfilestore_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: saquickbooksfilestore
  name: 'default'
  properties: {
    cors: {
      corsRules: [
        {
          allowedHeaders: [
            '*'
          ]
          allowedMethods: [
            'GET'
            'HEAD'
            'POST'
            'OPTIONS'
            'PUT'
          ]
          allowedOrigins: [
            '*'
          ]
          exposedHeaders: [
            '*'
          ]
          maxAgeInSeconds: 86400
        }
      ]
    }
    protocolSettings: {
      smb: {
        multichannel: {
          enabled: false
        }
      }
    }
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource saquickbooksfilestore_default_testfileforvalidation 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: saquickbooksfilestore_default
  name: 'testfileforvalidation'
  properties: {
    accessTier: 'Premium'
    enabledProtocols: 'SMB'
    fileSharePaidBursting: {
      paidBurstingEnabled: false
    }
    shareQuota: 1024
  }
  dependsOn: [
    saquickbooksfilestore
  ]
}

resource saquickbooksfilestore_default_xceldocumentsattachments 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: saquickbooksfilestore_default
  name: 'xceldocumentsattachments'
  properties: {
    accessTier: 'Premium'
    enabledProtocols: 'SMB'
    fileSharePaidBursting: {
      paidBurstingEnabled: false
    }
    shareQuota: 1024
  }
  dependsOn: [
    saquickbooksfilestore
  ]
}

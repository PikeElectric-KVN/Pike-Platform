// workloads/microsoft-azure-enterprise/prod/MigWiz/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'MigWiz' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (53); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   53  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (2 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource migwizonedrive 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'migwizonedrive'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: true
    allowCrossTenantReplication: true
    allowSharedKeyAccess: true
    defaultToOAuthAuthentication: false
    encryption: {
      keySource: 'Microsoft.Storage'
      requireInfrastructureEncryption: false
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
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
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

resource migwizonedrive_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: migwizonedrive
  name: 'default'
  properties: {
    changeFeed: {
      enabled: false
    }
    containerDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      days: 7
      enabled: true
    }
    isVersioningEnabled: false
    restorePolicy: {
      enabled: false
    }
    staticWebsite: {
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_migwizonedrive_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: migwizonedrive
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource migwizonedrive_default_source_b0b8161e_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b8161e-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b0b81630_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b81630-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b0b8163f_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b8163f-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b0b8164e_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b8164e-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b0b81654_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b81654-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b0b8165a_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b8165a-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b0b81663_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b81663-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b0b81668_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b81668-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b0b81670_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b81670-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b0b81675_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b81675-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b0b81681_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b81681-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b0b81689_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b81689-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b0b81691_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b81691-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b0b81697_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b81697-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b0b816a0_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b816a0-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b0b816a8_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b816a8-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b0b816bb_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b816bb-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b0b816c2_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b816c2-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b0b816c9_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b0b816c9-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb084_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb084-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb08b_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb08b-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb092_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb092-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb09e_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb09e-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb0a7_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb0a7-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb0ae_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb0ae-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb0b4_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb0b4-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb0c0_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb0c0-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb0cf_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb0cf-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb0e2_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb0e2-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb0e9_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb0e9-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb0f4_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb0f4-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb0f9_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb0f9-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb104_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb104-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb10c_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb10c-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb112_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb112-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb126_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb126-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb135_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb135-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb13a_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb13a-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb141_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb141-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb147_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb147-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb14f_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb14f-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb15e_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb15e-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb17a_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb17a-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb186_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb186-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb192_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb192-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb198_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb198-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb1a4_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb1a4-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb1b3_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb1b3-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb1ba_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb1ba-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb1c2_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb1c2-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb1c8_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb1c8-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb1cd_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb1cd-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_source_b6afb1d8_d910_11ec_a820_000d3af596cb_1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: migwizonedrive_default
  name: 'source-b6afb1d8-d910-11ec-a820-000d3af596cb-1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_queue_28214f9d_d7ff_11ec_a821_000d3af675aa_21 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'migwizonedrive/default/queue-28214f9d-d7ff-11ec-a821-000d3af675aa-21'
  properties: {
    metadata: {}
  }
  dependsOn: [
    migwizonedrive
  ]
}

resource migwizonedrive_default_queue_6af82d14_d084_11ec_a82f_000d3ac5e140_1 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'migwizonedrive/default/queue-6af82d14-d084-11ec-a82f-000d3ac5e140-1'
  properties: {
    metadata: {}
  }
  dependsOn: [
    migwizonedrive
  ]
}

// workloads/research-development/prod/rwitteman-synapse-sandbox/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rwitteman-synapse-sandbox' (2fa45aec-148d-4cf7-b03e-5447c5a84162), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (4); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   4  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (735 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  key-vault-key: key material is generated in the vault and can't be expressed in code (the export omits kty and keyOps, so the template wouldn't even round-trip), and declaring a key resource creates a new key version rather than describing the existing one
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   4  secret: secrets never belong in code; values are managed outside Git
//   4  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource rwsynsandboxkv 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'rwsynsandboxkv'
  properties: {
    accessPolicies: []
    enableRbacAuthorization: true
    enableSoftDelete: true
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: false
    networkAcls: {
      bypass: 'None'
      defaultAction: 'Allow'
      ipRules: []
      virtualNetworkRules: []
    }
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 7
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://rwsynsandboxkv.vault.azure.net/'
  }
}

resource rwitteman_graph 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  location: 'eastus'
  name: 'rwitteman-graph'
  properties: {
    assignmentRestrictions: {
      providers: []
    }
    isolationScope: 'None'
  }
}

resource law_rwitteman_synapse 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-rwitteman-synapse'
  properties: {
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
      legacy: 0
      searchVersion: 1
    }
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
    retentionInDays: 30
    sku: {
      name: 'pergb2018'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource rwittemansynapsesandbox 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'rwittemansynapsesandbox'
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
    isHnsEnabled: true
    minimumTlsVersion: 'TLS1_2'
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
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource rwsynapsesandbox 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'rwsynapsesandbox'
  properties: {
    accessTier: 'Hot'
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
    isHnsEnabled: true
    minimumTlsVersion: 'TLS1_2'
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
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource SQLAuditing_law_rwitteman_synapse 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'eastus'
  name: 'SQLAuditing[law-rwitteman-synapse]'
  plan: {
    name: 'SQLAuditing[law-rwitteman-synapse]'
    product: 'SQLAuditing'
    promotionCode: ''
    publisher: 'Microsoft'
    version: '1.0'
  }
  properties: {
    containedResources: [
      resourceId('Microsoft.OperationalInsights/workspaces/views', 'law-rwitteman-synapse', 'SQLSecurityInsights')
      resourceId('Microsoft.OperationalInsights/workspaces/views', 'law-rwitteman-synapse', 'SQLAccessToSensitiveData')
    ]
    referencedResources: []
    workspaceResourceId: law_rwitteman_synapse.id
  }
}

resource rwittemansynapsesandbox_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: rwittemansynapsesandbox
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
    staticWebsite: {
      enabled: false
    }
  }
  sku: {
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource rwsynapsesandbox_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: rwsynapsesandbox
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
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

resource Microsoft_Storage_storageAccounts_fileServices_rwittemansynapsesandbox_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: rwittemansynapsesandbox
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
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_rwsynapsesandbox_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: rwsynapsesandbox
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

resource rwittemansynapsesandbox_default_rwittemansynapse 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rwittemansynapsesandbox_default
  name: 'rwittemansynapse'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rwittemansynapsesandbox
  ]
}

resource rwsynapsesandbox_default_dataverse_rwittemansan_unq4cfb0b1a0dffed11a66d0022482cc 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rwsynapsesandbox_default
  name: 'dataverse-rwittemansan-unq4cfb0b1a0dffed11a66d0022482cc'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rwsynapsesandbox
  ]
}

resource rwsynapsesandbox_default_power_platform_dataflows 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rwsynapsesandbox_default
  name: 'power-platform-dataflows'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rwsynapsesandbox
  ]
}

resource rwsynapsesandbox_default_rwsynapsesandbox 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rwsynapsesandbox_default
  name: 'rwsynapsesandbox'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rwsynapsesandbox
  ]
}

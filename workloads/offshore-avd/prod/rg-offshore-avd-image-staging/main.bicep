// workloads/offshore-avd/prod/rg-offshore-avd-image-staging/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-offshore-avd-image-staging' (f504c438-d687-4ff1-9477-20f902726e3a), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (3); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   3  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource ytv3hs84sny91r0djpj58f50 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'ytv3hs84sny91r0djpj58f50'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    encryption: {
      keySource: 'Microsoft.Storage'
      requireInfrastructureEncryption: true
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
      bypass: 'None'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
  tags: {
    createdby: 'AzureVMImageBuilder'
    imageTemplateName: 'offshore-avd-template-prod'
    imageTemplateResourceGroupName: 'rg-offshore-avd-image'
    magicvalue: '0d819542a3774a2a8709401a7cd09eb8'
  }
}

resource ytv3hs84sny91r0djpj58f50_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: ytv3hs84sny91r0djpj58f50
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
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_ytv3hs84sny91r0djpj58f50_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: ytv3hs84sny91r0djpj58f50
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
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_queueServices_ytv3hs84sny91r0djpj58f50_default 'Microsoft.Storage/storageAccounts/queueServices@2026-04-01' = {
  parent: ytv3hs84sny91r0djpj58f50
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    // Live values (logging off); omitted by the export (adoption, 2026-09-28).
    logging: {
      delete: false
      read: false
      write: false
      version: '1.0'
      retentionPolicy: {
        enabled: false
      }
    }
  }
}

resource Microsoft_Storage_storageAccounts_tableServices_ytv3hs84sny91r0djpj58f50_default 'Microsoft.Storage/storageAccounts/tableServices@2026-04-01' = {
  parent: ytv3hs84sny91r0djpj58f50
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
  }
}

resource ytv3hs84sny91r0djpj58f50_default_packerlogs 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: ytv3hs84sny91r0djpj58f50_default
  name: 'packerlogs'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    ytv3hs84sny91r0djpj58f50
  ]
}

resource ytv3hs84sny91r0djpj58f50_default_shell 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: ytv3hs84sny91r0djpj58f50_default
  name: 'shell'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    ytv3hs84sny91r0djpj58f50
  ]
}

resource ytv3hs84sny91r0djpj58f50_default_vhds 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: ytv3hs84sny91r0djpj58f50_default
  name: 'vhds'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    ytv3hs84sny91r0djpj58f50
  ]
}

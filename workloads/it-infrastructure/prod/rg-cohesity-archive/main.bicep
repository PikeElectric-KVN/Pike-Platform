// workloads/it-infrastructure/prod/rg-cohesity-archive/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-cohesity-archive' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (3); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   3  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (2 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource pikecohesityc65twkcrze3x 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'pikecohesityc65twkcrze3x'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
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
    isHnsEnabled: false
    isSftpEnabled: false
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      bypass: 'None'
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

resource pikecohesityc65twkcrze3x_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikecohesityc65twkcrze3x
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

resource Microsoft_Storage_storageAccounts_fileServices_pikecohesityc65twkcrze3x_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikecohesityc65twkcrze3x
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

resource pikecohesityc65twkcrze3x_default_cohesity_archive 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikecohesityc65twkcrze3x_default
  name: 'cohesity-archive'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikecohesityc65twkcrze3x
  ]
}

resource pikecohesityc65twkcrze3x_default_cohesity_tiering 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikecohesityc65twkcrze3x_default
  name: 'cohesity-tiering'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikecohesityc65twkcrze3x
  ]
}

resource pikecohesityc65twkcrze3x_default_cohesity_tiering_ral3 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikecohesityc65twkcrze3x_default
  name: 'cohesity-tiering-ral3'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikecohesityc65twkcrze3x
  ]
}

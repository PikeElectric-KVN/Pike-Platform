// workloads/electriccode/prod/cloud-shell-storage-eastus/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'cloud-shell-storage-eastus' (7e8ce1e2-5b16-4b88-b2b4-b81f7712ee5f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (5); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   5  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (2 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource cs210032001d64175d2 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'cs210032001d64175d2'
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
  tags: {
    'ms-resource-usage': 'azure-cloud-shell'
  }
}

resource cs210032001d64175d2_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: cs210032001d64175d2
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
      enabled: true
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_cs210032001d64175d2_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: cs210032001d64175d2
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

resource cs210032001d64175d2_default_web 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: cs210032001d64175d2_default
  name: '$web'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    cs210032001d64175d2
  ]
}

resource cs210032001d64175d2_default_insights_logs_frontdooraccesslog 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: cs210032001d64175d2_default
  name: 'insights-logs-frontdooraccesslog'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    cs210032001d64175d2
  ]
}

resource cs210032001d64175d2_default_insights_logs_frontdoorhealthprobelog 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: cs210032001d64175d2_default
  name: 'insights-logs-frontdoorhealthprobelog'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    cs210032001d64175d2
  ]
}

resource cs210032001d64175d2_default_insights_metrics_pt1m 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: cs210032001d64175d2_default
  name: 'insights-metrics-pt1m'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    cs210032001d64175d2
  ]
}

resource cs210032001d64175d2_default_training_video 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: cs210032001d64175d2_default
  name: 'training-video'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    cs210032001d64175d2
  ]
}

resource cs210032001d64175d2_default_cs_kpatel_adm_pike_com_10032001d64175d2 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_cs210032001d64175d2_default
  name: 'cs-kpatel-adm-pike-com-10032001d64175d2'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 6
  }
  dependsOn: [
    cs210032001d64175d2
  ]
}

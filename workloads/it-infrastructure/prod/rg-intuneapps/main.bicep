// workloads/it-infrastructure/prod/rg-intuneapps/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-intuneapps' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (2); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   2  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (2 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource intunebuiltapplications 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'intunebuiltapplications'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    allowSharedKeyAccess: true
    defaultToOAuthAuthentication: false
    dnsEndpointType: 'Standard'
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
        queue: {
          enabled: true
          keyType: 'Account'
        }
        table: {
          enabled: true
          keyType: 'Account'
        }
      }
    }
    largeFileSharesState: 'Enabled'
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
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource intunebuiltapplications_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: intunebuiltapplications
  name: 'default'
  properties: {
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
    staticWebsite: {
      enabled: false
    }
  }
  sku: {
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_intunebuiltapplications_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: intunebuiltapplications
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

resource intunebuiltapplications_default_appdeployments 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: intunebuiltapplications_default
  name: 'appdeployments'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    intunebuiltapplications
  ]
}

resource intunebuiltapplications_default_network_watcher_logs 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: intunebuiltapplications_default
  name: 'network-watcher-logs'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    intunebuiltapplications
  ]
}

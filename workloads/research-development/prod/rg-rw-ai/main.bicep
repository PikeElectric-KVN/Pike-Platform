// workloads/research-development/prod/rg-rw-ai/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-rw-ai' (2fa45aec-148d-4cf7-b03e-5447c5a84162), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (1); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (5 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits
//   3  system-rai-policy: a Microsoft-defined Responsible AI policy (Microsoft.Default, Microsoft.DefaultV2, Microsoft.MAIDefault). Under Cognitive Services accounts Azure rejects the whole deployment if one is declared -- "This is system policy which can't be updated" -- and under Machine Learning workspace connections it reports them as resources to create, which an adoption unit must never do. Matched on any type ending /raiPolicies, because both paths exist. Custom policies do not start with Microsoft. and are kept

resource af_rw_testing 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'AIServices'
  location: 'eastus2'
  name: 'af-rw-testing'
  properties: {
    allowProjectManagement: true
    apiProperties: {}
    associatedProjects: [
      'proj-default'
    ]
    customSubDomainName: 'af-rw-testing'
    defaultProject: 'proj-default'
    networkAcls: {
      defaultAction: 'Allow'
      ipRules: []
      virtualNetworkRules: []
    }
    publicNetworkAccess: 'Enabled'
    storedCompletionsDisabled: false
  }
  sku: {
    name: 'S0'
  }
}

resource mfdi_rw_testing 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  kind: 'FormRecognizer'
  location: 'eastus2'
  name: 'mfdi-rw-testing'
  properties: {
    allowProjectManagement: false
    customSubDomainName: 'mfdi-rw-testing'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'F0'
  }
}

resource sarwcuaitesting 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus2'
  name: 'sarwcuaitesting'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    allowSharedKeyAccess: true
    defaultToOAuthAuthentication: false
    dnsEndpointType: 'Standard'
    dualStackEndpointPreference: {
      publishIpv6Endpoint: false
    }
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
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource af_rw_testing_Default 'Microsoft.CognitiveServices/accounts/defenderForAISettings@2026-05-15-preview' = {
  parent: af_rw_testing
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource af_rw_testing_gpt_4_1_255063 'Microsoft.CognitiveServices/accounts/deployments@2026-05-15-preview' = {
  parent: af_rw_testing
  name: 'gpt-4.1-255063'
  properties: {
    currentCapacity: 250
    deploymentState: 'Running'
    model: {
      format: 'OpenAI'
      name: 'gpt-4.1'
      version: '2025-04-14'
    }
    raiPolicyName: 'Microsoft.DefaultV2'
    versionUpgradeOption: 'OnceNewDefaultVersionAvailable'
  }
  sku: {
    capacity: 250
    name: 'GlobalStandard'
  }
}

resource af_rw_testing_gpt_4_1_mini_292041 'Microsoft.CognitiveServices/accounts/deployments@2026-05-15-preview' = {
  parent: af_rw_testing
  name: 'gpt-4.1-mini-292041'
  properties: {
    currentCapacity: 250
    deploymentState: 'Running'
    model: {
      format: 'OpenAI'
      name: 'gpt-4.1-mini'
      version: '2025-04-14'
    }
    raiPolicyName: 'Microsoft.DefaultV2'
    versionUpgradeOption: 'OnceNewDefaultVersionAvailable'
  }
  sku: {
    capacity: 250
    name: 'GlobalStandard'
  }
}

resource af_rw_testing_text_embedding_3_large_765105 'Microsoft.CognitiveServices/accounts/deployments@2026-05-15-preview' = {
  parent: af_rw_testing
  name: 'text-embedding-3-large-765105'
  properties: {
    currentCapacity: 250
    deploymentState: 'Running'
    model: {
      format: 'OpenAI'
      name: 'text-embedding-3-large'
      version: '1'
    }
    raiPolicyName: 'Microsoft.DefaultV2'
    versionUpgradeOption: 'NoAutoUpgrade'
  }
  sku: {
    capacity: 250
    name: 'GlobalStandard'
  }
}

resource af_rw_testing_proj_default 'Microsoft.CognitiveServices/accounts/projects@2026-05-15-preview' = {
  parent: af_rw_testing
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'AIServices'
  location: 'eastus2'
  name: 'proj-default'
  properties: {
    description: 'Default project created with the resource'
    displayName: 'proj-default'
  }
}

resource sarwcuaitesting_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sarwcuaitesting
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

resource Microsoft_Storage_storageAccounts_fileServices_sarwcuaitesting_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sarwcuaitesting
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

resource sarwcuaitesting_default_container 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sarwcuaitesting_default
  name: 'container'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sarwcuaitesting
  ]
}

// workloads/research-development/prod/rg-pb-testing/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-pb-testing' (2fa45aec-148d-4cf7-b03e-5447c5a84162), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (1); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (6 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  inline-duplicate: also declared inline in its parent; the inline form is kept
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits
//   3  system-rai-policy: a Microsoft-defined Responsible AI policy (Microsoft.Default, Microsoft.DefaultV2, Microsoft.MAIDefault). Under Cognitive Services accounts Azure rejects the whole deployment if one is declared -- "This is system policy which can't be updated" -- and under Machine Learning workspace connections it reports them as resources to create, which an adoption unit must never do. Matched on any type ending /raiPolicies, because both paths exist. Custom policies do not start with Microsoft. and are kept

resource pbinkley_7333_eastus2_resource 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'AIServices'
  location: 'eastus2'
  name: 'pbinkley-7333-eastus2-resource'
  properties: {
    allowProjectManagement: true
    apiProperties: {}
    associatedProjects: [
      'pbinkley-7333-eastus2'
    ]
    customSubDomainName: 'pbinkley-7333-eastus2-resource'
    defaultProject: 'pbinkley-7333-eastus2'
    disableLocalAuth: false
    networkAcls: {
      defaultAction: 'Allow'
      ipRules: []
      virtualNetworkRules: []
    }
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'S0'
  }
}

resource vnet_pb_testing 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus2'
  name: 'vnet-pb-testing'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.0.0/16'
      ]
    }
    enableDdosProtection: false
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-pb-testing', 'pb-testing-eus2-snet-data')
        name: 'pb-testing-eus2-snet-data'
        properties: {
          addressPrefix: '10.0.0.0/24'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus2'
                'centralus'
              ]
              service: 'Microsoft.Storage'
            }
          ]
        }
      }
    ]
    virtualNetworkPeerings: []
  }
}

resource pbinkley_7333_eastus2_resource_Default 'Microsoft.CognitiveServices/accounts/defenderForAISettings@2026-05-15-preview' = {
  parent: pbinkley_7333_eastus2_resource
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource pbinkley_7333_eastus2_resource_gpt_4_1_387652 'Microsoft.CognitiveServices/accounts/deployments@2026-05-15-preview' = {
  parent: pbinkley_7333_eastus2_resource
  name: 'gpt-4.1-387652'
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

resource pbinkley_7333_eastus2_resource_gpt_4_1_mini_339045 'Microsoft.CognitiveServices/accounts/deployments@2026-05-15-preview' = {
  parent: pbinkley_7333_eastus2_resource
  name: 'gpt-4.1-mini-339045'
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

resource pbinkley_7333_eastus2_resource_text_embedding_3_large_687110 'Microsoft.CognitiveServices/accounts/deployments@2026-05-15-preview' = {
  parent: pbinkley_7333_eastus2_resource
  name: 'text-embedding-3-large-687110'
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

resource pbinkley_7333_eastus2_resource_pbinkley_7333_eastus2 'Microsoft.CognitiveServices/accounts/projects@2026-05-15-preview' = {
  parent: pbinkley_7333_eastus2_resource
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'AIServices'
  location: 'eastus2'
  name: 'pbinkley-7333-eastus2'
  properties: {}
}

resource sapbtesting 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus2'
  name: 'sapbtesting'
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
      resourceAccessRules: []
      virtualNetworkRules: [
        {
          action: 'Allow'
          id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-pb-testing', 'pb-testing-eus2-snet-data')
        }
      ]
    }
    publicNetworkAccess: 'Enabled'
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
  dependsOn: []
}

resource sapbtesting_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sapbtesting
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
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_sapbtesting_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sapbtesting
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

resource sapbtesting_default_content_input 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sapbtesting_default
  name: 'content-input'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sapbtesting
  ]
}

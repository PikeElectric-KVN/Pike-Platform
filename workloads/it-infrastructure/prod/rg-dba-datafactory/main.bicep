// workloads/it-infrastructure/prod/rg-dba-datafactory/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-dba-datafactory' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (1); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (2 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource pikedfsaeastus 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'pikedfsaeastus'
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
      }
    }
    largeFileSharesState: 'Enabled'
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Deny'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    publicNetworkAccess: 'Disabled'
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource pike_dfsaeastus_blob_hub_pe 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pike-dfsaeastus-blob-hub-pe'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'pike-dfsaeastus-blob-hub-pe-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pike-dfsaeastus-blob-hub-pe',
          'pike-dfsaeastus-blob-hub-pe'
        )
        name: 'pike-dfsaeastus-blob-hub-pe'
        properties: {
          groupIds: [
            'blob'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-Approved'
            status: 'Approved'
          }
          privateLinkServiceId: pikedfsaeastus.id
        }
      }
    ]
    subnet: {
      id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure/subnets/storageAccounts'
      resourceGroup: 'rg-infrastructure-shared'
    }
  }
}

resource pike_dfsaeastus_blob_hub_pe_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pike_dfsaeastus_blob_hub_pe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink_blob_core_windows_net'
        properties: {
          privateDnsZoneId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-network-group/providers/Microsoft.Network/privateDnsZones/privatelink.blob.core.windows.net'
        }
      }
    ]
  }
}

resource pikedfsaeastus_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikedfsaeastus
  name: 'default'
  properties: {
    containerDeleteRetentionPolicy: {
      enabled: false
    }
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

resource Microsoft_Storage_storageAccounts_fileServices_pikedfsaeastus_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikedfsaeastus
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

resource pikedfsaeastus_pikedfsaeastus_a17d398c_bfe2_4684_89e0_fe971f3bad9e 'Microsoft.Storage/storageAccounts/privateEndpointConnections@2026-04-01' = {
  parent: pikedfsaeastus
  name: 'pikedfsaeastus.a17d398c-bfe2-4684-89e0-fe971f3bad9e'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionRequired: 'None'
      description: 'Auto-Approved'
      status: 'Approved'
    }
  }
}

resource pikedfsaeastus_pikedfsaeastus_ca9dfd92_5937_4f88_aef9_d38d5e72fc4e 'Microsoft.Storage/storageAccounts/privateEndpointConnections@2026-04-01' = {
  parent: pikedfsaeastus
  name: 'pikedfsaeastus.ca9dfd92-5937-4f88-aef9-d38d5e72fc4e'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionRequired: 'None'
      description: 'Requested by DataFactory:df-pike-dba, Name:pe_adf_cicd_staging'
      status: 'Approved'
    }
  }
}

resource pikedfsaeastus_default_crewaudit 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedfsaeastus_default
  name: 'crewaudit'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedfsaeastus
  ]
}

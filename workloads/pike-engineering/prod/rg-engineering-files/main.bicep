// workloads/pike-engineering/prod/rg-engineering-files/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-engineering-files' (6608dcae-39ef-4c90-9c34-6673f18bc746), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (32 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   3  inline-duplicate: also declared inline in its parent; the inline form is kept
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits
//   27  storage-sync-registered-server: an on-prem file server registered by the Azure File Sync agent, not created by ARM. Its properties are agent telemetry (lastHeartBeat, agentVersion, serverOSVersion) and the agent re-registers them, so they drift constantly. Same shape as arc-machine

resource vnet_engineering_files 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-engineering-files'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.209.0/27'
      ]
    }
    dhcpOptions: {
      dnsServers: [
        '10.240.255.4'
      ]
    }
    enableDdosProtection: false
    encryption: {
      enabled: false
      enforcement: 'AllowUnencrypted'
    }
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-engineering-files', 'afs')
        name: 'afs'
        properties: {
          addressPrefixes: [
            '10.240.209.16/28'
          ]
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-engineering-files', 'storage')
        name: 'storage'
        properties: {
          addressPrefixes: [
            '10.240.209.0/29'
          ]
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-engineering-files', 'vnet-hub')
        name: 'vnet-hub'
        properties: {
          allowForwardedTraffic: true
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          enableOnlyIPv6Peering: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.254.0/23'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
            resourceGroup: 'rg-hub-network'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.254.0/23'
            ]
          }
          useRemoteGateways: true
        }
      }
    ]
  }
}

resource sapikeengfiles0737ae46d0 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'FileStorage'
  location: 'eastus'
  name: 'sapikeengfiles0737ae46d0'
  properties: {
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    allowSharedKeyAccess: true
    azureFilesIdentityBasedAuthentication: {
      activeDirectoryProperties: {
        azureStorageSid: ' '
        domainGuid: 'a2f98510-f6ca-4f90-8a82-845fe1fb0ac6'
        domainName: 'pike.com'
        domainSid: ' '
        forestName: ' '
        netBiosDomainName: ' '
      }
      defaultSharePermission: 'StorageFileDataSmbShareContributor'
      directoryServiceOptions: 'AADKERB'
    }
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
    name: 'StandardV2_ZRS'
    tier: 'Standard'
  }
}

resource sapikeengfiles1041735b9a 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'FileStorage'
  location: 'eastus'
  name: 'sapikeengfiles1041735b9a'
  properties: {
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    allowSharedKeyAccess: true
    azureFilesIdentityBasedAuthentication: {
      activeDirectoryProperties: {
        azureStorageSid: ' '
        domainGuid: 'a2f98510-f6ca-4f90-8a82-845fe1fb0ac6'
        domainName: 'pike.com'
        domainSid: ' '
        forestName: ' '
        netBiosDomainName: ' '
      }
      defaultSharePermission: 'StorageFileDataSmbShareContributor'
      directoryServiceOptions: 'AADKERB'
    }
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
    name: 'StandardV2_GZRS'
    tier: 'Standard'
  }
}

resource sapikeengfiles2cc436cd22 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'FileStorage'
  location: 'eastus'
  name: 'sapikeengfiles2cc436cd22'
  properties: {
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    allowSharedKeyAccess: true
    azureFilesIdentityBasedAuthentication: {
      activeDirectoryProperties: {
        azureStorageSid: ' '
        domainGuid: 'a2f98510-f6ca-4f90-8a82-845fe1fb0ac6'
        domainName: 'pike.com'
        domainSid: ' '
        forestName: ' '
        netBiosDomainName: ' '
      }
      defaultSharePermission: 'StorageFileDataSmbShareContributor'
      directoryServiceOptions: 'AADKERB'
    }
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
    name: 'StandardV2_GZRS'
    tier: 'Standard'
  }
}

resource sapikeengfilesd02d9608bc 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'sapikeengfilesd02d9608bc'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    allowSharedKeyAccess: true
    azureFilesIdentityBasedAuthentication: {
      activeDirectoryProperties: {
        azureStorageSid: ' '
        domainGuid: 'a2f98510-f6ca-4f90-8a82-845fe1fb0ac6'
        domainName: 'pike.com'
        domainSid: ' '
        forestName: ' '
        netBiosDomainName: ' '
      }
      defaultSharePermission: 'StorageFileDataSmbShareContributor'
      directoryServiceOptions: 'AADKERB'
    }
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
    name: 'Standard_GZRS'
    tier: 'Standard'
  }
}

resource afs_engineering 'Microsoft.StorageSync/storageSyncServices@2022-09-01' = {
  identity: {
    type: 'SystemAssigned'
    userAssignedIdentities: {}
  }
  location: 'eastus'
  name: 'afs-engineering'
  properties: {
    incomingTrafficPolicy: 'AllowVirtualNetworksOnly'
    useIdentity: true
  }
}

resource afs_engineering_pe 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'afs-engineering-pe'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'afs-engineering-pe',
          'afs-engineering-pe'
        )
        name: 'afs-engineering-pe'
        properties: {
          groupIds: [
            'Afs'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            status: 'Approved'
          }
          privateLinkServiceId: afs_engineering.id
        }
      }
    ]
    subnet: {
      id: '/subscriptions/6608dcae-39ef-4c90-9c34-6673f18bc746/resourceGroups/rg-engineering-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-engineering/subnets/afs'
      resourceGroup: 'rg-engineering-infrastructure'
    }
  }
}

resource pe_sapikeengfiles0737ae46d0 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-sapikeengfiles0737ae46d0'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-sapikeengfiles0737ae46d0',
          'pe-sapikeengfiles0737ae46d0_d01e1836-6b4b-4f04-baae-61af74bfc016'
        )
        name: 'pe-sapikeengfiles0737ae46d0_d01e1836-6b4b-4f04-baae-61af74bfc016'
        properties: {
          groupIds: [
            'file'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-Approved'
            status: 'Approved'
          }
          privateLinkServiceId: sapikeengfiles0737ae46d0.id
        }
      }
    ]
    subnet: {
      id: '/subscriptions/6608dcae-39ef-4c90-9c34-6673f18bc746/resourceGroups/rg-engineering-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-engineering/subnets/storage'
      resourceGroup: 'rg-engineering-infrastructure'
    }
  }
}

resource sapikeengfilesd02d9608bc_pe 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'sapikeengfilesd02d9608bc-pe'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'sapikeengfilesd02d9608bc-pe',
          'sapikeengfilesd02d9608bc-pe_3df80349-8401-4ba1-8f06-8b6a18cde029'
        )
        name: 'sapikeengfilesd02d9608bc-pe_3df80349-8401-4ba1-8f06-8b6a18cde029'
        properties: {
          groupIds: [
            'file'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-Approved'
            status: 'Approved'
          }
          privateLinkServiceId: sapikeengfilesd02d9608bc.id
        }
      }
    ]
    subnet: {
      id: '/subscriptions/6608dcae-39ef-4c90-9c34-6673f18bc746/resourceGroups/rg-engineering-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-engineering/subnets/storage'
      resourceGroup: 'rg-engineering-infrastructure'
    }
  }
}

resource afs_engineering_pe_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: afs_engineering_pe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink_afs_azure_net'
        properties: {
          privateDnsZoneId: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-dns-privatelink/providers/Microsoft.Network/privateDnsZones/privatelink.afs.azure.net'
        }
      }
    ]
  }
}

resource pe_sapikeengfiles0737ae46d0_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_sapikeengfiles0737ae46d0
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink_file_core_windows_net'
        properties: {
          privateDnsZoneId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/core-shared/providers/Microsoft.Network/privateDnsZones/privatelink.file.core.windows.net'
        }
      }
    ]
  }
}

resource pe_sapikeengfiles1041735b9a_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_sapikeengfiles1041735b9a
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-file-core-windows-net'
        properties: {
          privateDnsZoneId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/core-shared/providers/Microsoft.Network/privateDnsZones/privatelink.file.core.windows.net'
        }
      }
    ]
  }
}

resource pe_sapikeengfiles2cc436cd22_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_sapikeengfiles2cc436cd22
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-file-core-windows-net'
        properties: {
          privateDnsZoneId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/core-shared/providers/Microsoft.Network/privateDnsZones/privatelink.file.core.windows.net'
        }
      }
    ]
  }
}

resource sapikeengfilesd02d9608bc_pe_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: sapikeengfilesd02d9608bc_pe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink_file_core_windows_net'
        properties: {
          privateDnsZoneId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/core-shared/providers/Microsoft.Network/privateDnsZones/privatelink.file.core.windows.net'
        }
      }
    ]
  }
}

resource sapikeengfilesd02d9608bc_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sapikeengfilesd02d9608bc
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
    name: 'Standard_GZRS'
    tier: 'Standard'
  }
}

resource sapikeengfiles0737ae46d0_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sapikeengfiles0737ae46d0
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {
        multichannel: {
          enabled: false
        }
      }
    }
    shareDeleteRetentionPolicy: {
      days: 14
      enabled: true
    }
  }
  sku: {
    name: 'StandardV2_ZRS'
    tier: 'Standard'
  }
}

resource sapikeengfiles1041735b9a_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sapikeengfiles1041735b9a
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {
        multichannel: {
          enabled: false
        }
      }
    }
    shareDeleteRetentionPolicy: {
      days: 14
      enabled: true
    }
  }
  sku: {
    name: 'StandardV2_GZRS'
    tier: 'Standard'
  }
}

resource sapikeengfiles2cc436cd22_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sapikeengfiles2cc436cd22
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {
        multichannel: {
          enabled: false
        }
      }
    }
    shareDeleteRetentionPolicy: {
      days: 14
      enabled: true
    }
  }
  sku: {
    name: 'StandardV2_GZRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_sapikeengfilesd02d9608bc_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sapikeengfilesd02d9608bc
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
    shareDeleteRetentionPolicy: {
      days: 14
      enabled: true
    }
  }
  sku: {
    name: 'Standard_GZRS'
    tier: 'Standard'
  }
}

resource sapikeengfiles0737ae46d0_sapikeengfiles0737ae46d0_5846ea13_cd99_4e5a_9cf2_c15848ce0cfe 'Microsoft.Storage/storageAccounts/privateEndpointConnections@2026-04-01' = {
  parent: sapikeengfiles0737ae46d0
  name: 'sapikeengfiles0737ae46d0.5846ea13-cd99-4e5a-9cf2-c15848ce0cfe'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionRequired: 'None'
      description: 'Auto-Approved'
      status: 'Approved'
    }
  }
}

resource sapikeengfiles1041735b9a_sapikeengfiles1041735b9a_0a2b972f_4bce_44eb_832c_9824e1a05c35 'Microsoft.Storage/storageAccounts/privateEndpointConnections@2026-04-01' = {
  parent: sapikeengfiles1041735b9a
  name: 'sapikeengfiles1041735b9a.0a2b972f-4bce-44eb-832c-9824e1a05c35'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionRequired: 'None'
      description: 'Auto-Approved'
      status: 'Approved'
    }
  }
}

resource sapikeengfiles2cc436cd22_sapikeengfiles2cc436cd22_7029b1f1_4b28_48c6_a68e_287d445aa11c 'Microsoft.Storage/storageAccounts/privateEndpointConnections@2026-04-01' = {
  parent: sapikeengfiles2cc436cd22
  name: 'sapikeengfiles2cc436cd22.7029b1f1-4b28-48c6-a68e-287d445aa11c'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionRequired: 'None'
      description: 'Auto-Approved'
      status: 'Approved'
    }
  }
}

resource sapikeengfilesd02d9608bc_sapikeengfilesd02d9608bc_78010d88_6b0f_44d6_b76d_100e5c722d84 'Microsoft.Storage/storageAccounts/privateEndpointConnections@2026-04-01' = {
  parent: sapikeengfilesd02d9608bc
  name: 'sapikeengfilesd02d9608bc.78010d88-6b0f-44d6-b76d-100e5c722d84'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionRequired: 'None'
      description: 'Auto-Approved'
      status: 'Approved'
    }
  }
}

resource afs_engineering_afs_engineering_pe_a78b88ed_ef47_4611_9eae_73f458136e83 'Microsoft.StorageSync/storageSyncServices/privateEndpointConnections@2022-09-01' = {
  parent: afs_engineering
  name: 'afs-engineering-pe.a78b88ed-ef47-4611-9eae-73f458136e83'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionsRequired: 'None'
      status: 'Approved'
    }
  }
}

resource afs_engineering_sg_add_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-add-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'b2587fbd-7927-471b-aaff-286857bb8f1b'
  }
}

resource afs_engineering_sg_add_users 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-add-users'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '851b80db-5eed-4d9a-ae72-6eafa322ce78'
  }
}

resource afs_engineering_sg_atl2_datagroup 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-atl2-datagroup'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '22a41924-739e-422b-b584-1d46dd0f98c4'
  }
}

resource afs_engineering_sg_atl2_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-atl2-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'b1dc0732-096d-4672-bd7b-0404c175701b'
  }
}

resource afs_engineering_sg_bla_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-bla-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '1f110d11-c325-4268-98ca-46a9783f1fdf'
  }
}

resource afs_engineering_sg_bur_files 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-bur-files'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '5a9e473a-34fa-45bf-bd98-92e5e7d59b3a'
  }
}

resource afs_engineering_sg_cadgroup 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-cadgroup'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '89718721-2da7-4290-86b6-c8e629e33540'
  }
}

resource afs_engineering_sg_char_data2 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-char-data2'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '9ccbec5b-e52a-4385-94b1-4a2aeada4270'
  }
}

resource afs_engineering_sg_char_sedscltfp01 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-char-sedscltfp01'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '34595cd9-b68c-491b-a5cf-bd955ae5349d'
  }
}

resource afs_engineering_sg_char_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-char-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '4234eac3-b507-46b7-bcbd-8d630455d2e3'
  }
}

resource afs_engineering_sg_cin_files 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-cin-files'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'ea372deb-23d3-4d9f-8fba-0c9139547bd2'
  }
}

resource afs_engineering_sg_cin_scanner 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-cin-scanner'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '9e4cc2d2-6c86-4765-b5ad-0a5b0f81e4c5'
  }
}

resource afs_engineering_sg_cin_users 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-cin-users'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '3bff1867-c97e-4598-bda0-dcc6a0553ed6'
  }
}

resource afs_engineering_sg_cle_files 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-cle-files'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '9a929317-9ad1-4ee9-ab56-63b82f74f1ee'
  }
}

resource afs_engineering_sg_cle_users 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-cle-users'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '02eb99a0-77dd-4066-a10c-1a78e7c0f5b6'
  }
}

resource afs_engineering_sg_col_media_library 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-col-media-library'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '19adeac1-1b84-40b5-9c53-458c6d1ba3a8'
  }
}

resource afs_engineering_sg_col_users 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-col-users'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'd8e1c42a-435d-4ea8-933e-78abeb3dbf43'
  }
}

resource afs_engineering_sg_div40 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-div40'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '244d53e1-6195-4088-b676-b0e3faabb22a'
  }
}

resource afs_engineering_sg_dul_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-dul-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'fb147d62-c098-4f73-ab1b-3a720eb7edf2'
  }
}

resource afs_engineering_sg_dul_users 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-dul-users'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'fe44db70-f992-4133-b3e0-84a46b28145e'
  }
}

resource afs_engineering_sg_flo_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-flo-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '5ee54332-9d17-43d8-a7c2-62758d95341d'
  }
}

resource afs_engineering_sg_ftl_files 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-ftl-files'
  properties: {
    syncGroupStatus: '-1'
    uniqueId: 'e1f861fb-5b01-4b98-8c2e-b4ff3126ae24'
  }
}

resource afs_engineering_sg_ftl_users 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-ftl-users'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '9a5f1d6d-68df-4d04-b7e9-72643bcb1b30'
  }
}

resource afs_engineering_sg_ftp 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-ftp'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '0d703d22-8692-4206-9100-c6751e177d40'
  }
}

resource afs_engineering_sg_gle_files 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-gle-files'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'a5541881-8300-4911-b13e-392c917511c7'
  }
}

resource afs_engineering_sg_gle_pst 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-gle-pst'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '952a9ed2-64d1-40c9-8f6a-1bc53dd9a988'
  }
}

resource afs_engineering_sg_gle_setup 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-gle-setup'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '8d808b5c-224d-48da-ae73-8902b83095fc'
  }
}

resource afs_engineering_sg_gle_users 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-gle-users'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'e9c3bcae-3bf5-4f98-959c-887b1d872b40'
  }
}

resource afs_engineering_sg_gre_files 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-gre-files'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'beb8d452-ef77-4367-855d-a88cd20ceab3'
  }
}

resource afs_engineering_sg_group30 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-group30'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '827fb1ff-2072-4f4f-ad5b-e58643b117d4'
  }
}

resource afs_engineering_sg_lak_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-lak-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '8273b26a-7706-4bc3-98b2-0f4ea0621f35'
  }
}

resource afs_engineering_sg_lak_uplv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-lak-uplv-file01'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'fb805f3a-2794-44e6-978e-a9ce7eb28026'
  }
}

resource afs_engineering_sg_lan_files 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-lan-files'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '367f01fc-29da-4241-a7cc-83406d73178b'
  }
}

resource afs_engineering_sg_lol_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-lol-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '1c976401-ac3c-41c2-97ce-35fe063548d9'
  }
}

resource afs_engineering_sg_lon_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-lon-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '452b0986-23fc-49b8-85d6-3fea873fb0c0'
  }
}

resource afs_engineering_sg_man_archive 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-man-archive'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'fed6db45-3c7e-4c9b-8a67-acdf91217883'
  }
}

resource afs_engineering_sg_man_company 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-man-company'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '013cdf01-8365-4b91-af43-6602b37e398f'
  }
}

resource afs_engineering_sg_man_files 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-man-files'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'f0e9fa4f-7ff0-498e-9624-7fb1923287ae'
  }
}

resource afs_engineering_sg_man_posting 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-man-posting'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'd28dce54-4e94-48dc-9d63-fd651000ba94'
  }
}

resource afs_engineering_sg_mountairymajorprojects 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-mountairymajorprojects'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '1f0d1fd4-1b0e-4b87-b2c4-ef45cfc0754b'
  }
}

resource afs_engineering_sg_norcross 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-norcross'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'b88fd6e3-7fec-4cb9-be50-eb00cf2b033e'
  }
}

resource afs_engineering_sg_pin_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-pin-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '7bffdae5-8fc2-4e03-9f57-be886ce6d395'
  }
}

resource afs_engineering_sg_pin_shares2 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-pin-shares2'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '47ea73ee-2abc-4d89-89c0-b82bb418a0ba'
  }
}

resource afs_engineering_sg_pin_users2 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-pin-users2'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '07db9656-fd77-402c-9f9f-e068e7ba722d'
  }
}

resource afs_engineering_sg_pitt_cutover 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-pitt-cutover'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '3e6718bf-39c5-4a50-be1e-9c8a7b3c5bfb'
  }
}

resource afs_engineering_sg_pitt_install 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-pitt-install'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '3613890a-1553-4029-b253-06220ad3e384'
  }
}

resource afs_engineering_sg_pitt_shared 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-pitt-shared'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '22290ad3-b86a-42c4-bf18-217b964ca7a2'
  }
}

resource afs_engineering_sg_pitt_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-pitt-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '2ef83556-9345-47f2-9d90-23d7948f6ef0'
  }
}

resource afs_engineering_sg_powergroup 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-powergroup'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '8c7f3777-698d-4b40-a0f2-943d1b9ee74b'
  }
}

resource afs_engineering_sg_roa_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-roa-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '98682c37-bce6-4b6b-a12d-778b2472ec84'
  }
}

resource afs_engineering_sg_sanr_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-sanr-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '934bc71e-61fd-492a-a42e-857cde2f00b9'
  }
}

resource afs_engineering_sg_tampa 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-tampa'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '0fc3ba16-09b9-4e79-91c9-b9a8c62b778b'
  }
}

resource afs_engineering_sg_ugs_historical 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-ugs-historical'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '29dbbba7-67c9-4c30-9f45-9187db6c29bd'
  }
}

resource afs_engineering_sg_ugs_ugs 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-ugs-ugs'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '66e311c2-5408-48e3-a53f-63b9e1568cd9'
  }
}

resource afs_engineering_sg_users 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-users'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '2692d51d-20f2-4b4e-849b-c34886fc2951'
  }
}

resource afs_engineering_sg_wil_files 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_engineering
  name: 'sg-wil-files'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '161f81d1-900a-42c2-9403-88595c6b543d'
  }
}

resource pe_sapikeengfiles1041735b9a 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-sapikeengfiles1041735b9a'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'pe-sapikeengfiles1041735b9a-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-sapikeengfiles1041735b9a',
          'pe-sapikeengfiles1041735b9a'
        )
        name: 'pe-sapikeengfiles1041735b9a'
        properties: {
          groupIds: [
            'file'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-Approved'
            status: 'Approved'
          }
          privateLinkServiceId: sapikeengfiles1041735b9a.id
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-engineering-files', 'storage')
    }
  }
}

resource pe_sapikeengfiles2cc436cd22 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-sapikeengfiles2cc436cd22'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'pe-sapikeengfiles2cc436cd22-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-sapikeengfiles2cc436cd22',
          'pe-sapikeengfiles2cc436cd22'
        )
        name: 'pe-sapikeengfiles2cc436cd22'
        properties: {
          groupIds: [
            'file'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-Approved'
            status: 'Approved'
          }
          privateLinkServiceId: sapikeengfiles2cc436cd22.id
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-engineering-files', 'storage')
    }
  }
}

resource sapikeengfiles0737ae46d0_default_add_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles0737ae46d0_default
  name: 'add-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 88
    provisionedIops: 1280
    shareQuota: 1400
  }
  dependsOn: [
    sapikeengfiles0737ae46d0
  ]
}

resource sapikeengfiles0737ae46d0_default_add_users 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles0737ae46d0_default
  name: 'add-users'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 64
    provisionedIops: 1040
    shareQuota: 200
  }
  dependsOn: [
    sapikeengfiles0737ae46d0
  ]
}

resource sapikeengfiles0737ae46d0_default_bla_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles0737ae46d0_default
  name: 'bla-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 163
    provisionedIops: 2024
    shareQuota: 5120
  }
  dependsOn: [
    sapikeengfiles0737ae46d0
  ]
}

resource sapikeengfiles0737ae46d0_default_bur_files 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles0737ae46d0_default
  name: 'bur-files'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 64
    provisionedIops: 1040
    shareQuota: 200
  }
  dependsOn: [
    sapikeengfiles0737ae46d0
  ]
}

resource sapikeengfiles0737ae46d0_default_char_data2 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles0737ae46d0_default
  name: 'char-data2'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 122
    provisionedIops: 1615
    shareQuota: 3072
  }
  dependsOn: [
    sapikeengfiles0737ae46d0
  ]
}

resource sapikeengfiles0737ae46d0_default_char_sedscltfp01 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles0737ae46d0_default
  name: 'char-sedscltfp01'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 470
    provisionedIops: 5096
    shareQuota: 20480
  }
  dependsOn: [
    sapikeengfiles0737ae46d0
  ]
}

resource sapikeengfiles0737ae46d0_default_char_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles0737ae46d0_default
  name: 'char-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 110
    provisionedIops: 1500
    shareQuota: 2500
  }
  dependsOn: [
    sapikeengfiles0737ae46d0
  ]
}

resource sapikeengfiles0737ae46d0_default_man_archive 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles0737ae46d0_default
  name: 'man-archive'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 81
    provisionedIops: 1205
    shareQuota: 1024
  }
  dependsOn: [
    sapikeengfiles0737ae46d0
  ]
}

resource sapikeengfiles0737ae46d0_default_man_company 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles0737ae46d0_default
  name: 'man-company'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 61
    provisionedIops: 1010
    shareQuota: 50
  }
  dependsOn: [
    sapikeengfiles0737ae46d0
  ]
}

resource sapikeengfiles0737ae46d0_default_man_files 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles0737ae46d0_default
  name: 'man-files'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 593
    provisionedIops: 6325
    shareQuota: 26624
  }
  dependsOn: [
    sapikeengfiles0737ae46d0
  ]
}

resource sapikeengfiles0737ae46d0_default_man_posting 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles0737ae46d0_default
  name: 'man-posting'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 64
    provisionedIops: 1040
    shareQuota: 200
  }
  dependsOn: [
    sapikeengfiles0737ae46d0
  ]
}

resource sapikeengfiles1041735b9a_default_cin_files 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'cin-files'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 96
    provisionedIops: 1360
    shareQuota: 1800
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_cin_scanner 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'cin-scanner'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_cin_users 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'cin-users'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_cle_files 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'cle-files'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_cle_users 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'cle-users'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_col_media_library 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'col-media-library'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 100
    provisionedIops: 1400
    shareQuota: 2000
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_col_users 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'col-users'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_dul_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'dul-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 74
    provisionedIops: 1140
    shareQuota: 700
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_dul_users 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'dul-users'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_flo_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'flo-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 70
    provisionedIops: 1100
    shareQuota: 500
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_ftl_files 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'ftl-files'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 104
    provisionedIops: 1440
    shareQuota: 2200
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_ftl_users 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'ftl-users'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_gle_files 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'gle-files'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 122
    provisionedIops: 1620
    shareQuota: 3100
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_gle_pst 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'gle-pst'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_gle_setup 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'gle-setup'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_gle_users 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'gle-users'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_gre_files 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'gre-files'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 108
    provisionedIops: 1480
    shareQuota: 2400
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_lak_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'lak-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 101
    provisionedIops: 1410
    shareQuota: 2048
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_lak_uplv_file01 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'lak-uplv-file01'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 146
    provisionedIops: 1852
    shareQuota: 4260
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_lan_files 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'lan-files'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_lol_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'lol-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 474
    provisionedIops: 5140
    shareQuota: 20700
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles1041735b9a_default_lon_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles1041735b9a_default
  name: 'lon-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 214
    provisionedIops: 2540
    shareQuota: 7700
  }
  dependsOn: [
    sapikeengfiles1041735b9a
  ]
}

resource sapikeengfiles2cc436cd22_default_pin_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles2cc436cd22_default
  name: 'pin-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 278
    provisionedIops: 3180
    shareQuota: 10900
  }
  dependsOn: [
    sapikeengfiles2cc436cd22
  ]
}

resource sapikeengfiles2cc436cd22_default_pin_shares2 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles2cc436cd22_default
  name: 'pin-shares2'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 176
    provisionedIops: 2160
    shareQuota: 5800
  }
  dependsOn: [
    sapikeengfiles2cc436cd22
  ]
}

resource sapikeengfiles2cc436cd22_default_pin_users2 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles2cc436cd22_default
  name: 'pin-users2'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeengfiles2cc436cd22
  ]
}

resource sapikeengfiles2cc436cd22_default_pitt_cutover 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles2cc436cd22_default
  name: 'pitt-cutover'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeengfiles2cc436cd22
  ]
}

resource sapikeengfiles2cc436cd22_default_pitt_install 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles2cc436cd22_default
  name: 'pitt-install'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeengfiles2cc436cd22
  ]
}

resource sapikeengfiles2cc436cd22_default_pitt_shared 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles2cc436cd22_default
  name: 'pitt-shared'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 126
    provisionedIops: 1660
    shareQuota: 3300
  }
  dependsOn: [
    sapikeengfiles2cc436cd22
  ]
}

resource sapikeengfiles2cc436cd22_default_pitt_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles2cc436cd22_default
  name: 'pitt-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 64
    provisionedIops: 1040
    shareQuota: 200
  }
  dependsOn: [
    sapikeengfiles2cc436cd22
  ]
}

resource sapikeengfiles2cc436cd22_default_roa_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles2cc436cd22_default
  name: 'roa-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 86
    provisionedIops: 1260
    shareQuota: 1300
  }
  dependsOn: [
    sapikeengfiles2cc436cd22
  ]
}

resource sapikeengfiles2cc436cd22_default_sanr_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles2cc436cd22_default
  name: 'sanr-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 74
    provisionedIops: 1140
    shareQuota: 700
  }
  dependsOn: [
    sapikeengfiles2cc436cd22
  ]
}

resource sapikeengfiles2cc436cd22_default_ugs_historical 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles2cc436cd22_default
  name: 'ugs-historical'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 224
    provisionedIops: 2639
    shareQuota: 8192
  }
  dependsOn: [
    sapikeengfiles2cc436cd22
  ]
}

resource sapikeengfiles2cc436cd22_default_ugs_ugs 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles2cc436cd22_default
  name: 'ugs-ugs'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 183
    provisionedIops: 2229
    shareQuota: 6144
  }
  dependsOn: [
    sapikeengfiles2cc436cd22
  ]
}

resource sapikeengfiles2cc436cd22_default_wil_files 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeengfiles2cc436cd22_default
  name: 'wil-files'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 104
    provisionedIops: 1440
    shareQuota: 2200
  }
  dependsOn: [
    sapikeengfiles2cc436cd22
  ]
}

resource sapikeengfilesd02d9608bc_default_atl2_datagroup 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_sapikeengfilesd02d9608bc_default
  name: 'atl2-datagroup'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    sapikeengfilesd02d9608bc
  ]
}

resource sapikeengfilesd02d9608bc_default_atl2_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_sapikeengfilesd02d9608bc_default
  name: 'atl2-shares'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    sapikeengfilesd02d9608bc
  ]
}

resource sapikeengfilesd02d9608bc_default_atl_cadgroup 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_sapikeengfilesd02d9608bc_default
  name: 'atl-cadgroup'
  properties: {
    accessTier: 'Hot'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    sapikeengfilesd02d9608bc
  ]
}

resource sapikeengfilesd02d9608bc_default_atl_div40 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_sapikeengfilesd02d9608bc_default
  name: 'atl-div40'
  properties: {
    accessTier: 'Hot'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    sapikeengfilesd02d9608bc
  ]
}

resource sapikeengfilesd02d9608bc_default_atl_ftp 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_sapikeengfilesd02d9608bc_default
  name: 'atl-ftp'
  properties: {
    accessTier: 'Hot'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    sapikeengfilesd02d9608bc
  ]
}

resource sapikeengfilesd02d9608bc_default_atl_group30 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_sapikeengfilesd02d9608bc_default
  name: 'atl-group30'
  properties: {
    accessTier: 'Hot'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    sapikeengfilesd02d9608bc
  ]
}

resource sapikeengfilesd02d9608bc_default_atl_norcross 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_sapikeengfilesd02d9608bc_default
  name: 'atl-norcross'
  properties: {
    accessTier: 'Hot'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    sapikeengfilesd02d9608bc
  ]
}

resource sapikeengfilesd02d9608bc_default_atl_powergroup 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_sapikeengfilesd02d9608bc_default
  name: 'atl-powergroup'
  properties: {
    accessTier: 'Hot'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    sapikeengfilesd02d9608bc
  ]
}

resource sapikeengfilesd02d9608bc_default_atl_tampa 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_sapikeengfilesd02d9608bc_default
  name: 'atl-tampa'
  properties: {
    accessTier: 'Hot'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    sapikeengfilesd02d9608bc
  ]
}

resource sapikeengfilesd02d9608bc_default_atl_users 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_sapikeengfilesd02d9608bc_default
  name: 'atl-users'
  properties: {
    accessTier: 'Hot'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    sapikeengfilesd02d9608bc
  ]
}

resource sapikeengfilesd02d9608bc_default_wst_mountairymajorprojects 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_sapikeengfilesd02d9608bc_default
  name: 'wst-mountairymajorprojects'
  properties: {
    accessTier: 'Hot'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    sapikeengfilesd02d9608bc
  ]
}

resource afs_engineering_sg_add_shares_ce_add_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_add_shares
  name: 'ce-add-shares'
  properties: {
    azureFileShareName: 'add-shares'
    friendlyName: 'add-shares'
    storageAccountResourceId: sapikeengfiles0737ae46d0.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_add_users_ce_add_users 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_add_users
  name: 'ce-add-users'
  properties: {
    azureFileShareName: 'add-users'
    friendlyName: 'add-users'
    storageAccountResourceId: sapikeengfiles0737ae46d0.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_atl2_datagroup_988275f2_6b00_4bf0_b1c8_adbaf1edb91b 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_atl2_datagroup
  name: '988275f2-6b00-4bf0-b1c8-adbaf1edb91b'
  properties: {
    azureFileShareName: 'atl2-datagroup'
    friendlyName: 'atl2-datagroup'
    storageAccountResourceId: sapikeengfilesd02d9608bc.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_atl2_shares_e7666a16_6e15_4d5b_b946_9417a59ba9ad 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_atl2_shares
  name: 'e7666a16-6e15-4d5b-b946-9417a59ba9ad'
  properties: {
    azureFileShareName: 'atl2-shares'
    friendlyName: 'atl2-shares'
    storageAccountResourceId: sapikeengfilesd02d9608bc.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_bla_shares_ce_bla_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_bla_shares
  name: 'ce-bla-shares'
  properties: {
    azureFileShareName: 'bla-shares'
    friendlyName: 'bla-shares'
    storageAccountResourceId: sapikeengfiles0737ae46d0.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_bur_files_ce_bur_files 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_bur_files
  name: 'ce-bur-files'
  properties: {
    azureFileShareName: 'bur-files'
    friendlyName: 'bur-files'
    storageAccountResourceId: sapikeengfiles0737ae46d0.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_cadgroup_sg_cadgroup 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_cadgroup
  name: 'sg-cadgroup'
  properties: {
    azureFileShareName: 'atl-cadgroup'
    friendlyName: 'atl-cadgroup'
    storageAccountResourceId: sapikeengfilesd02d9608bc.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_char_data2_4922aeaa_a07c_454a_a6b0_52068ab3898b 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_char_data2
  name: '4922aeaa-a07c-454a-a6b0-52068ab3898b'
  properties: {
    azureFileShareName: 'char-data2'
    friendlyName: 'char-data2'
    storageAccountResourceId: sapikeengfiles0737ae46d0.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_char_sedscltfp01_ce_char_sedscltfp01 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_char_sedscltfp01
  name: 'ce-char-sedscltfp01'
  properties: {
    azureFileShareName: 'char-sedscltfp01'
    friendlyName: 'char-sedscltfp01'
    storageAccountResourceId: sapikeengfiles0737ae46d0.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_char_shares_ce_char_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_char_shares
  name: 'ce-char-shares'
  properties: {
    azureFileShareName: 'char-shares'
    friendlyName: 'char-shares'
    storageAccountResourceId: sapikeengfiles0737ae46d0.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_cin_files_ce_cin_files 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_cin_files
  name: 'ce-cin-files'
  properties: {
    azureFileShareName: 'cin-files'
    friendlyName: 'cin-files'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_cin_scanner_63f3669e_d539_4536_9751_8fc131e70ffa 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_cin_scanner
  name: '63f3669e-d539-4536-9751-8fc131e70ffa'
  properties: {
    azureFileShareName: 'cin-scanner'
    friendlyName: 'cin-scanner'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_cin_users_ce_cin_users 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_cin_users
  name: 'ce-cin-users'
  properties: {
    azureFileShareName: 'cin-users'
    friendlyName: 'cin-users'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_cle_files_ce_cle_files 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_cle_files
  name: 'ce-cle-files'
  properties: {
    azureFileShareName: 'cle-files'
    friendlyName: 'cle-files'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_cle_users_ce_cle_users 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_cle_users
  name: 'ce-cle-users'
  properties: {
    azureFileShareName: 'cle-users'
    friendlyName: 'cle-users'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_col_media_library_ce_col_media_library 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_col_media_library
  name: 'ce-col-media-library'
  properties: {
    azureFileShareName: 'col-media-library'
    friendlyName: 'col-media-library'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_col_users_ce_col_users 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_col_users
  name: 'ce-col-users'
  properties: {
    azureFileShareName: 'col-users'
    friendlyName: 'col-users'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_div40_sg_div40 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_div40
  name: 'sg-div40'
  properties: {
    azureFileShareName: 'atl-div40'
    friendlyName: 'atl-div40'
    storageAccountResourceId: sapikeengfilesd02d9608bc.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_dul_shares_ce_dul_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_dul_shares
  name: 'ce-dul-shares'
  properties: {
    azureFileShareName: 'dul-shares'
    friendlyName: 'dul-shares'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_dul_users_ce_dul_users 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_dul_users
  name: 'ce-dul-users'
  properties: {
    azureFileShareName: 'dul-users'
    friendlyName: 'dul-users'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_flo_shares_ce_flo_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_flo_shares
  name: 'ce-flo-shares'
  properties: {
    azureFileShareName: 'flo-shares'
    friendlyName: 'flo-shares'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_ftl_files_ce_ftl_files 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_ftl_files
  name: 'ce-ftl-files'
  properties: {
    azureFileShareName: 'ftl-files'
    friendlyName: 'ftl-files'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_ftl_users_ce_ftl_users 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_ftl_users
  name: 'ce-ftl-users'
  properties: {
    azureFileShareName: 'ftl-users'
    friendlyName: 'ftl-users'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_ftp_sg_ftp 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_ftp
  name: 'sg-ftp'
  properties: {
    azureFileShareName: 'atl-ftp'
    friendlyName: 'atl-ftp'
    storageAccountResourceId: sapikeengfilesd02d9608bc.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_gle_files_ce_gle_files 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_gle_files
  name: 'ce-gle-files'
  properties: {
    azureFileShareName: 'gle-files'
    friendlyName: 'gle-files'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_gle_pst_ce_gle_pst 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_gle_pst
  name: 'ce-gle-pst'
  properties: {
    azureFileShareName: 'gle-pst'
    friendlyName: 'gle-pst'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_gle_setup_ce_gle_setup 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_gle_setup
  name: 'ce-gle-setup'
  properties: {
    azureFileShareName: 'gle-setup'
    friendlyName: 'gle-setup'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_gle_users_ce_gle_users 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_gle_users
  name: 'ce-gle-users'
  properties: {
    azureFileShareName: 'gle-users'
    friendlyName: 'gle-users'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_gre_files_ce_gre_files 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_gre_files
  name: 'ce-gre-files'
  properties: {
    azureFileShareName: 'gre-files'
    friendlyName: 'gre-files'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_group30_sg_group30 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_group30
  name: 'sg-group30'
  properties: {
    azureFileShareName: 'atl-group30'
    friendlyName: 'atl-group30'
    storageAccountResourceId: sapikeengfilesd02d9608bc.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_lak_shares_0c73fb82_be24_4d61_a88e_e3d7ffc2a7b0 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_lak_shares
  name: '0c73fb82-be24-4d61-a88e-e3d7ffc2a7b0'
  properties: {
    azureFileShareName: 'lak-shares'
    friendlyName: 'lak-shares'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_lak_uplv_file01_0b50eec9_32ca_4ebb_8ef7_fe60ce0be91a 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_lak_uplv_file01
  name: '0b50eec9-32ca-4ebb-8ef7-fe60ce0be91a'
  properties: {
    azureFileShareName: 'lak-uplv-file01'
    friendlyName: 'lak-uplv-file01'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_lan_files_ce_lan_files 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_lan_files
  name: 'ce-lan-files'
  properties: {
    azureFileShareName: 'lan-files'
    friendlyName: 'lan-files'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_lol_shares_ce_lol_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_lol_shares
  name: 'ce-lol-shares'
  properties: {
    azureFileShareName: 'lol-shares'
    friendlyName: 'lol-shares'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_lon_shares_ce_lon_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_lon_shares
  name: 'ce-lon-shares'
  properties: {
    azureFileShareName: 'lon-shares'
    friendlyName: 'lon-shares'
    storageAccountResourceId: sapikeengfiles1041735b9a.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_man_archive_ce_man_archive 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_man_archive
  name: 'ce-man-archive'
  properties: {
    azureFileShareName: 'man-archive'
    friendlyName: 'man-archive'
    storageAccountResourceId: sapikeengfiles0737ae46d0.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_man_company_ce_man_company 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_man_company
  name: 'ce-man-company'
  properties: {
    azureFileShareName: 'man-company'
    friendlyName: 'man-company'
    storageAccountResourceId: sapikeengfiles0737ae46d0.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_man_files_ce_man_files 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_man_files
  name: 'ce-man-files'
  properties: {
    azureFileShareName: 'man-files'
    friendlyName: 'man-files'
    storageAccountResourceId: sapikeengfiles0737ae46d0.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_man_posting_ce_man_posting 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_man_posting
  name: 'ce-man-posting'
  properties: {
    azureFileShareName: 'man-posting'
    friendlyName: 'man-posting'
    storageAccountResourceId: sapikeengfiles0737ae46d0.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_mountairymajorprojects_7e950ce0_15df_4844_935b_15c97c59771c 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_mountairymajorprojects
  name: '7e950ce0-15df-4844-935b-15c97c59771c'
  properties: {
    azureFileShareName: 'wst-mountairymajorprojects'
    friendlyName: 'wst-mountairymajorprojects'
    storageAccountResourceId: sapikeengfilesd02d9608bc.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_norcross_sg_norcross 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_norcross
  name: 'sg-norcross'
  properties: {
    azureFileShareName: 'atl-norcross'
    friendlyName: 'atl-norcross'
    storageAccountResourceId: sapikeengfilesd02d9608bc.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_pin_shares_ce_pin_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_pin_shares
  name: 'ce-pin-shares'
  properties: {
    azureFileShareName: 'pin-shares'
    friendlyName: 'pin-shares'
    storageAccountResourceId: sapikeengfiles2cc436cd22.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_pin_shares2_ce_pin_shares2 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_pin_shares2
  name: 'ce-pin-shares2'
  properties: {
    azureFileShareName: 'pin-shares2'
    friendlyName: 'pin-shares2'
    storageAccountResourceId: sapikeengfiles2cc436cd22.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_pin_users2_ce_pin_users2 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_pin_users2
  name: 'ce-pin-users2'
  properties: {
    azureFileShareName: 'pin-users2'
    friendlyName: 'pin-users2'
    storageAccountResourceId: sapikeengfiles2cc436cd22.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_pitt_cutover_ce_pitt_cutover 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_pitt_cutover
  name: 'ce-pitt-cutover'
  properties: {
    azureFileShareName: 'pitt-cutover'
    friendlyName: 'pitt-cutover'
    storageAccountResourceId: sapikeengfiles2cc436cd22.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_pitt_install_ce_pitt_install 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_pitt_install
  name: 'ce-pitt-install'
  properties: {
    azureFileShareName: 'pitt-install'
    friendlyName: 'pitt-install'
    storageAccountResourceId: sapikeengfiles2cc436cd22.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_pitt_shared_ce_pitt_shared 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_pitt_shared
  name: 'ce-pitt-shared'
  properties: {
    azureFileShareName: 'pitt-shared'
    friendlyName: 'pitt-shared'
    storageAccountResourceId: sapikeengfiles2cc436cd22.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_pitt_shares_ce_pitt_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_pitt_shares
  name: 'ce-pitt-shares'
  properties: {
    azureFileShareName: 'pitt-shares'
    friendlyName: 'pitt-shares'
    storageAccountResourceId: sapikeengfiles2cc436cd22.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_powergroup_sg_powergroup 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_powergroup
  name: 'sg-powergroup'
  properties: {
    azureFileShareName: 'atl-powergroup'
    friendlyName: 'atl-powergroup'
    storageAccountResourceId: sapikeengfilesd02d9608bc.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_roa_shares_ce_roa_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_roa_shares
  name: 'ce-roa-shares'
  properties: {
    azureFileShareName: 'roa-shares'
    friendlyName: 'roa-shares'
    storageAccountResourceId: sapikeengfiles2cc436cd22.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_sanr_shares_ce_sanr_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_sanr_shares
  name: 'ce-sanr-shares'
  properties: {
    azureFileShareName: 'sanr-shares'
    friendlyName: 'sanr-shares'
    storageAccountResourceId: sapikeengfiles2cc436cd22.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_tampa_sg_tampa 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_tampa
  name: 'sg-tampa'
  properties: {
    azureFileShareName: 'atl-tampa'
    friendlyName: 'atl-tampa'
    storageAccountResourceId: sapikeengfilesd02d9608bc.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_ugs_historical_245effb3_eb23_4dc8_8467_f97eac890295 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_ugs_historical
  name: '245effb3-eb23-4dc8-8467-f97eac890295'
  properties: {
    azureFileShareName: 'ugs-historical'
    friendlyName: 'ugs-historical'
    storageAccountResourceId: sapikeengfiles2cc436cd22.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_ugs_ugs_56aa6637_67c2_42b5_bdf4_5c94a9169045 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_ugs_ugs
  name: '56aa6637-67c2-42b5-bdf4-5c94a9169045'
  properties: {
    azureFileShareName: 'ugs-ugs'
    friendlyName: 'ugs-ugs'
    storageAccountResourceId: sapikeengfiles2cc436cd22.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_users_sg_users 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_users
  name: 'sg-users'
  properties: {
    azureFileShareName: 'atl-users'
    friendlyName: 'atl-users'
    storageAccountResourceId: sapikeengfilesd02d9608bc.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_wil_files_ce_wil_files 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_wil_files
  name: 'ce-wil-files'
  properties: {
    azureFileShareName: 'wil-files'
    friendlyName: 'wil-files'
    storageAccountResourceId: sapikeengfiles2cc436cd22.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_add_shares_addv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_add_shares
  name: 'addv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'ADDV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      'bb2bc328-f2c5-4950-87d2-4825bb8ae948'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_add_users_addv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_add_users
  name: 'addv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'ADDV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Users'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      'bb2bc328-f2c5-4950-87d2-4825bb8ae948'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_atl2_datagroup_6594fb5b_8adc_4ac7_b45d_34f6edaea29d 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_atl2_datagroup
  name: '6594fb5b-8adc-4ac7-b45d-34f6edaea29d'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'ATLV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\DataGroup'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      'a422dd01-8a96-4110-a6c4-2fd61ae33782'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_atl2_shares_048cb766_6a5b_4641_a645_2762c4137716 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_atl2_shares
  name: '048cb766-6a5b-4641-a645-2762c4137716'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'ATLV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'F:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      'a422dd01-8a96-4110-a6c4-2fd61ae33782'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_bla_shares_blav_file02 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_bla_shares
  name: 'blav-file02'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'BLAV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '2d622efa-388c-4867-a385-1f87298db8e4'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_bur_files_burv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_bur_files
  name: 'burv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'BURV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Files'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '7a08333a-9ea5-4d78-816c-423f5b2de8c8'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_cadgroup_ATLV_FILE22_pike_com 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_cadgroup
  name: 'ATLV-FILE22.pike.com'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'ATLV-FILE22.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'ServerAuthoritative'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'd:\\Shares\\CadGroup'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '00cd6838-de03-44f6-b63a-793874032040'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_char_data2_e9f34907_55da_4c60_8e1d_f2091553ac7b 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_char_data2
  name: 'e9f34907-55da-4c60-8e1d-f2091553ac7b'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'CHARV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'E:\\Shares\\Data2'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '14c38d5e-92cc-4b67-92ba-55ddafe1f305'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_char_sedscltfp01_72fec95b_f60d_4649_95fd_bf39aae06760 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_char_sedscltfp01
  name: '72fec95b-f60d-4649-95fd-bf39aae06760'
  properties: {
    cloudTiering: 'On'
    friendlyName: 'CHARV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'ServerAuthoritative'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\sedscltfp01'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '14c38d5e-92cc-4b67-92ba-55ddafe1f305'
    )
    tierFilesOlderThanDays: 0
    volumeFreeSpacePercent: 2
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_char_shares_charv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_char_shares
  name: 'charv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'CHARV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '14c38d5e-92cc-4b67-92ba-55ddafe1f305'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_cin_files_cinv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_cin_files
  name: 'cinv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'CINV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Files'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '44aa114f-62c2-483c-92e0-968054204f6c'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_cin_scanner_c08368a0_8ab1_487d_b3a6_ca9e77f89218 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_cin_scanner
  name: 'c08368a0-8ab1-487d-b3a6-ca9e77f89218'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'CINV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Scanner'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '44aa114f-62c2-483c-92e0-968054204f6c'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_cin_users_cinv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_cin_users
  name: 'cinv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'CINV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Users'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '44aa114f-62c2-483c-92e0-968054204f6c'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_cle_files_clev_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_cle_files
  name: 'clev-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'CLEV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Files'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '6d2e39b1-bf9d-4974-bbf9-c1cc10e847b5'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_cle_users_clev_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_cle_users
  name: 'clev-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'CLEV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Users'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '6d2e39b1-bf9d-4974-bbf9-c1cc10e847b5'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_col_media_library_colv_file02 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_col_media_library
  name: 'colv-file02'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'COLV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Media_Library'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '5f5b8c9d-89ef-4a00-a13d-bb907b87bd95'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_col_users_colv_file02 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_col_users
  name: 'colv-file02'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'COLV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Users'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '5f5b8c9d-89ef-4a00-a13d-bb907b87bd95'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_div40_ATLV_FILE22_pike_com 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_div40
  name: 'ATLV-FILE22.pike.com'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'ATLV-FILE22.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'ServerAuthoritative'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'd:\\Shares\\Div40'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '00cd6838-de03-44f6-b63a-793874032040'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_dul_shares_dulv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_dul_shares
  name: 'dulv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'DULV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '54b54992-af02-4c11-9301-cfade13db122'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_dul_users_dulv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_dul_users
  name: 'dulv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'DULV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Users'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '54b54992-af02-4c11-9301-cfade13db122'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_flo_shares_flov_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_flo_shares
  name: 'flov-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'FLOV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      'e79f86a5-33d1-4235-bf8c-d714942194fb'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_ftl_files_ftlv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_ftl_files
  name: 'ftlv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'FTLV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Files'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      'dd1c1107-2911-4302-aae2-b9412b5c4a28'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_ftl_users_ftlv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_ftl_users
  name: 'ftlv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'FTLV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Users'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      'dd1c1107-2911-4302-aae2-b9412b5c4a28'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_ftp_ATLV_FILE22_pike_com 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_ftp
  name: 'ATLV-FILE22.pike.com'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'ATLV-FILE22.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'd:\\Shares\\FTP'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '00cd6838-de03-44f6-b63a-793874032040'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_gle_files_glev_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_gle_files
  name: 'glev-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'GLEV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Files'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '32607c9f-ed4a-4803-9174-25aa46b3b0ea'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_gle_pst_glev_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_gle_pst
  name: 'glev-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'GLEV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\PST'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '32607c9f-ed4a-4803-9174-25aa46b3b0ea'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_gle_setup_glev_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_gle_setup
  name: 'glev-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'GLEV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'd:\\Shares\\Setup'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '32607c9f-ed4a-4803-9174-25aa46b3b0ea'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_gle_users_glev_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_gle_users
  name: 'glev-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'GLEV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Users'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '32607c9f-ed4a-4803-9174-25aa46b3b0ea'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_gre_files_grev_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_gre_files
  name: 'grev-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'GREV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Files'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      'c65da12c-5df2-4e7c-bf5a-679961877f73'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_group30_ATLV_FILE22_pike_com 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_group30
  name: 'ATLV-FILE22.pike.com'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'ATLV-FILE22.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'd:\\Shares\\Group 30'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '00cd6838-de03-44f6-b63a-793874032040'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_lak_shares_7085a1e3_1541_4b7c_acda_f22e6fecb162 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_lak_shares
  name: '7085a1e3-1541-4b7c-acda-f22e6fecb162'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'LAKV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '0a3bb664-91f0-4685-a80d-524f655bf3c4'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_lak_uplv_file01_75b32a22_d7ed_49fc_9730_f3185cc1cd9d 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_lak_uplv_file01
  name: '75b32a22-d7ed-49fc-9730-f3185cc1cd9d'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'LAKV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'E:\\shares\\uplv-file01'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '0a3bb664-91f0-4685-a80d-524f655bf3c4'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_lan_files_lanv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_lan_files
  name: 'lanv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'LANV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Files'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      'b7a8671d-48b9-4d85-b268-513687a2e916'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_lol_shares_lolv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_lol_shares
  name: 'lolv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'LOLV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '69dfb94e-6d89-4645-af60-137ee2edc7a7'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_lon_shares_lonv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_lon_shares
  name: 'lonv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'LONV-FILE22.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '81f33a57-1573-4fea-b06f-1d3d96a12fb8'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_man_archive_se_manv_file19 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_man_archive
  name: 'se-manv-file19'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'MANV-FILE19.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'd:\\Shares\\archive'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '2d4f2c16-0e5d-460f-9b42-66296243d9d5'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_man_company_se_manv_file19 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_man_company
  name: 'se-manv-file19'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'MANV-FILE19.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'd:\\Shares\\Company'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '2d4f2c16-0e5d-460f-9b42-66296243d9d5'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_man_files_se_manv_file19 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_man_files
  name: 'se-manv-file19'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'MANV-FILE19.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'd:\\Shares\\Files'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '2d4f2c16-0e5d-460f-9b42-66296243d9d5'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_man_posting_se_manv_file19 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_man_posting
  name: 'se-manv-file19'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'MANV-FILE19.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'd:\\Shares\\Posting'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '2d4f2c16-0e5d-460f-9b42-66296243d9d5'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_mountairymajorprojects_c58dd5c9_7268_4e9b_97a6_a595b393a1ef 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_mountairymajorprojects
  name: 'c58dd5c9-7268-4e9b-97a6-a595b393a1ef'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'WSTV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'ServerAuthoritative'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Mount Airy Major Projects'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '01ebfff0-e4ce-4838-a590-24ca2af19f39'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_norcross_ATLV_FILE22_pike_com 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_norcross
  name: 'ATLV-FILE22.pike.com'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'ATLV-FILE22.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Norcross'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '00cd6838-de03-44f6-b63a-793874032040'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_pin_shares_pinv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_pin_shares
  name: 'pinv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'PINV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      'fa3ebda0-c0e3-4623-a7fa-d7cd9cbe9289'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_pin_shares2_111df4c7_7f93_40f7_9040_fc972c4c6bdf 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_pin_shares2
  name: '111df4c7-7f93-40f7-9040-fc972c4c6bdf'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'PINV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '2fdd09ab-ff80-4a27-aa9e-d4a4539e18b6'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_pin_users2_pinv_file02 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_pin_users2
  name: 'pinv-file02'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'PINV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'C:\\Users'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '2fdd09ab-ff80-4a27-aa9e-d4a4539e18b6'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_pitt_cutover_pittv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_pitt_cutover
  name: 'pittv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'PITTV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\cutover'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      'cec6399f-e77d-4628-994a-d6fb531094cf'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_pitt_install_pittv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_pitt_install
  name: 'pittv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'PITTV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'd:\\install'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      'cec6399f-e77d-4628-994a-d6fb531094cf'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_pitt_shared_pittv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_pitt_shared
  name: 'pittv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'PITTV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shared'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      'cec6399f-e77d-4628-994a-d6fb531094cf'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_pitt_shares_pittv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_pitt_shares
  name: 'pittv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'PITTV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      'cec6399f-e77d-4628-994a-d6fb531094cf'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_powergroup_ATLV_FILE22_pike_com 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_powergroup
  name: 'ATLV-FILE22.pike.com'
  properties: {
    cloudTiering: 'On'
    friendlyName: 'ATLV-FILE22.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'd:\\Shares\\PowerGroup'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '00cd6838-de03-44f6-b63a-793874032040'
    )
    tierFilesOlderThanDays: 0
    volumeFreeSpacePercent: 2
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_roa_shares_roav_file02 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_roa_shares
  name: 'roav-file02'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'ROAV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'd:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      'd837817f-5ba0-4736-8e51-adc6fd2b4a31'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_sanr_shares_sanrv_file02 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_sanr_shares
  name: 'sanrv-file02'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'SANRV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '53e9c3ee-b224-48a4-aa1c-5c72c98ad628'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_tampa_ATLV_FILE22_pike_com 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_tampa
  name: 'ATLV-FILE22.pike.com'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'ATLV-FILE22.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'ServerAuthoritative'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'd:\\Shares\\Tampa'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '00cd6838-de03-44f6-b63a-793874032040'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_ugs_historical_22b0195c_5a02_4c8e_b04d_354d108c6106 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_ugs_historical
  name: '22b0195c-5a02-4c8e-b04d-354d108c6106'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'DCV-UGSFILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'F:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '84826885-26c0-40c3-8e32-73fde4c8f6fa'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_ugs_ugs_fdb0a222_6cb6_4879_9133_727b8aa6ea2d 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_ugs_ugs
  name: 'fdb0a222-6cb6-4879-9133-727b8aa6ea2d'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'DCV-UGSFILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Files'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '84826885-26c0-40c3-8e32-73fde4c8f6fa'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_users_ATLV_FILE22_pike_com 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_users
  name: 'ATLV-FILE22.pike.com'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'ATLV-FILE22.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Users'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      '00cd6838-de03-44f6-b63a-793874032040'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

resource afs_engineering_sg_wil_files_wilv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_engineering_sg_wil_files
  name: 'wilv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'WILV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Files'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-engineering',
      'b456bd5e-0206-4530-9edb-f4105c911dc4'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_engineering
  ]
}

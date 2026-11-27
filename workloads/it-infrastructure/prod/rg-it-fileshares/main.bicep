// workloads/it-infrastructure/prod/rg-it-fileshares/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-it-fileshares' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (3 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits
//   1  storage-sync-registered-server: an on-prem file server registered by the Azure File Sync agent, not created by ARM. Its properties are agent telemetry (lastHeartBeat, agentVersion, serverOSVersion) and the agent re-registers them, so they drift constantly. Same shape as arc-machine

resource saitfilesharesf613afb63e 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'saitfilesharesf613afb63e'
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
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource afs_it_fileshares 'Microsoft.StorageSync/storageSyncServices@2022-09-01' = {
  identity: {
    type: 'SystemAssigned'
    userAssignedIdentities: {}
  }
  location: 'eastus'
  name: 'afs-it-fileshares'
  properties: {
    incomingTrafficPolicy: 'AllowVirtualNetworksOnly'
    useIdentity: true
  }
}

resource afs_it_fileshares_pe 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'afs-it-fileshares-pe'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'afs-it-fileshares-pe',
          'afs-it-fileshares-pe'
        )
        name: 'afs-it-fileshares-pe'
        properties: {
          groupIds: [
            'Afs'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            status: 'Approved'
          }
          privateLinkServiceId: afs_it_fileshares.id
        }
      }
    ]
    subnet: {
      id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure/subnets/default'
      resourceGroup: 'rg-infrastructure-shared'
    }
  }
}

resource saitfilesharesf613afb63e_pe 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'saitfilesharesf613afb63e-pe'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'saitfilesharesf613afb63e-pe',
          'saitfilesharesf613afb63e-pe_eb33f647-9129-4b92-bde6-46a1b9e8d017'
        )
        name: 'saitfilesharesf613afb63e-pe_eb33f647-9129-4b92-bde6-46a1b9e8d017'
        properties: {
          groupIds: [
            'file'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-Approved'
            status: 'Approved'
          }
          privateLinkServiceId: saitfilesharesf613afb63e.id
        }
      }
    ]
    subnet: {
      id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure/subnets/storageAccounts'
      resourceGroup: 'rg-infrastructure-shared'
    }
  }
}

resource afs_it_fileshares_pe_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: afs_it_fileshares_pe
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

resource saitfilesharesf613afb63e_pe_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: saitfilesharesf613afb63e_pe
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

resource saitfilesharesf613afb63e_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: saitfilesharesf613afb63e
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

resource Microsoft_Storage_storageAccounts_fileServices_saitfilesharesf613afb63e_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: saitfilesharesf613afb63e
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
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource saitfilesharesf613afb63e_saitfilesharesf613afb63e_d4fad7b5_b25a_41c7_b725_e3451dd1bac1 'Microsoft.Storage/storageAccounts/privateEndpointConnections@2026-04-01' = {
  parent: saitfilesharesf613afb63e
  name: 'saitfilesharesf613afb63e.d4fad7b5-b25a-41c7-b725-e3451dd1bac1'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionRequired: 'None'
      description: 'Auto-Approved'
      status: 'Approved'
    }
  }
}

resource afs_it_fileshares_afs_it_fileshares_pe_42a1aa53_cae4_4168_9740_3f3c640c6314 'Microsoft.StorageSync/storageSyncServices/privateEndpointConnections@2022-09-01' = {
  parent: afs_it_fileshares
  name: 'afs-it-fileshares-pe.42a1aa53-cae4-4168-9740-3f3c640c6314'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionsRequired: 'None'
      status: 'Approved'
    }
  }
}

resource afs_it_fileshares_backups 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_it_fileshares
  name: 'backups'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'c9a38317-422a-4824-8a54-effb64592a49'
  }
}

resource afs_it_fileshares_files 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_it_fileshares
  name: 'files'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '40a0ff72-444e-4453-858c-295fe8525464'
  }
}

resource afs_it_fileshares_iso 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_it_fileshares
  name: 'iso'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'dec054bd-ddf1-4c79-832d-5ba4ed85c26e'
  }
}

resource afs_it_fileshares_IT_Setup 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_it_fileshares
  name: 'IT Setup'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'b7b06eb5-d5aa-46f4-99b6-472f8053d80d'
  }
}

resource saitfilesharesf613afb63e_default_backups 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_saitfilesharesf613afb63e_default
  name: 'backups'
  properties: {
    accessTier: 'Hot'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    saitfilesharesf613afb63e
  ]
}

resource saitfilesharesf613afb63e_default_files 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_saitfilesharesf613afb63e_default
  name: 'files'
  properties: {
    accessTier: 'Hot'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    saitfilesharesf613afb63e
  ]
}

resource saitfilesharesf613afb63e_default_iso 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_saitfilesharesf613afb63e_default
  name: 'iso'
  properties: {
    accessTier: 'Hot'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    saitfilesharesf613afb63e
  ]
}

resource saitfilesharesf613afb63e_default_setup 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_saitfilesharesf613afb63e_default
  name: 'setup'
  properties: {
    accessTier: 'Hot'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    saitfilesharesf613afb63e
  ]
}

resource afs_it_fileshares_backups_a30eb598_f476_4e63_9efe_1939f8e2e00f 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_it_fileshares_backups
  name: 'a30eb598-f476-4e63-9efe-1939f8e2e00f'
  properties: {
    azureFileShareName: 'backups'
    friendlyName: 'backups'
    storageAccountResourceId: saitfilesharesf613afb63e.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_it_fileshares
  ]
}

resource afs_it_fileshares_files_9bd62be6_2f16_42eb_b8ff_83346251c475 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_it_fileshares_files
  name: '9bd62be6-2f16-42eb-b8ff-83346251c475'
  properties: {
    azureFileShareName: 'files'
    friendlyName: 'files'
    storageAccountResourceId: saitfilesharesf613afb63e.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_it_fileshares
  ]
}

resource afs_it_fileshares_iso_5ce06ce1_61e7_4dd7_b372_139cb3c53780 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_it_fileshares_iso
  name: '5ce06ce1-61e7-4dd7-b372-139cb3c53780'
  properties: {
    azureFileShareName: 'iso'
    friendlyName: 'iso'
    storageAccountResourceId: saitfilesharesf613afb63e.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_it_fileshares
  ]
}

resource afs_it_fileshares_IT_Setup_f0b2b8e4_ffc4_4199_a969_dd72355ee6fb 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_it_fileshares_IT_Setup
  name: 'f0b2b8e4-ffc4-4199-a969-dd72355ee6fb'
  properties: {
    azureFileShareName: 'setup'
    friendlyName: 'setup'
    storageAccountResourceId: saitfilesharesf613afb63e.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_it_fileshares
  ]
}

resource afs_it_fileshares_backups_997e28d6_0ebd_4279_8233_510518cc0d16 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_it_fileshares_backups
  name: '997e28d6-0ebd-4279-8233-510518cc0d16'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'DCV-IT-FILE19.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'ServerAuthoritative'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Backups'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-it-fileshares',
      '52df4e11-0ea7-41f8-8621-e75e8d793bae'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_it_fileshares
  ]
}

resource afs_it_fileshares_files_f9e5d0de_a368_4713_b1b8_ae86c935d123 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_it_fileshares_files
  name: 'f9e5d0de-a368-4713-b1b8-ae86c935d123'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'DCV-IT-FILE19.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'ServerAuthoritative'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'F:\\Shares\\Files'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-it-fileshares',
      '52df4e11-0ea7-41f8-8621-e75e8d793bae'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_it_fileshares
  ]
}

resource afs_it_fileshares_iso_686a5f01_3076_49d2_915a_2df8d3fd135a 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_it_fileshares_iso
  name: '686a5f01-3076-49d2-915a-2df8d3fd135a'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'DCV-IT-FILE19.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'ServerAuthoritative'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\ISO'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-it-fileshares',
      '52df4e11-0ea7-41f8-8621-e75e8d793bae'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_it_fileshares
  ]
}

resource afs_it_fileshares_IT_Setup_a3d0207c_82d4_4217_9487_d78d674f93bf 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_it_fileshares_IT_Setup
  name: 'a3d0207c-82d4-4217-9487-d78d674f93bf'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'DCV-IT-FILE19.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'ServerAuthoritative'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\setup'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-it-fileshares',
      '52df4e11-0ea7-41f8-8621-e75e8d793bae'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_it_fileshares
  ]
}

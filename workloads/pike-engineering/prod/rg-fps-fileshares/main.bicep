// workloads/pike-engineering/prod/rg-fps-fileshares/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-fps-fileshares' (6608dcae-39ef-4c90-9c34-6673f18bc746), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (3 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits
//   1  storage-sync-registered-server: an on-prem file server registered by the Azure File Sync agent, not created by ARM. Its properties are agent telemetry (lastHeartBeat, agentVersion, serverOSVersion) and the agent re-registers them, so they drift constantly. Same shape as arc-machine

resource saengfpsb4167fb9c1cf4c36 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'saengfpsb4167fb9c1cf4c36'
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
    defaultToOAuthAuthentication: true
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

resource afs_fps_fileshares 'Microsoft.StorageSync/storageSyncServices@2022-09-01' = {
  identity: {
    type: 'SystemAssigned'
    userAssignedIdentities: {}
  }
  location: 'eastus'
  name: 'afs-fps-fileshares'
  properties: {
    incomingTrafficPolicy: 'AllowVirtualNetworksOnly'
    useIdentity: true
  }
}

resource afs_fps_fileshares_pe 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'afs-fps-fileshares-pe'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'afs-fps-fileshares-pe-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'afs-fps-fileshares-pe',
          'afs-fps-fileshares-pe'
        )
        name: 'afs-fps-fileshares-pe'
        properties: {
          groupIds: [
            'Afs'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            status: 'Approved'
          }
          privateLinkServiceId: afs_fps_fileshares.id
        }
      }
    ]
    subnet: {
      id: '/subscriptions/6608dcae-39ef-4c90-9c34-6673f18bc746/resourceGroups/rg-engineering-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-engineering/subnets/afs'
      resourceGroup: 'rg-engineering-infrastructure'
    }
  }
}

resource saengfpsb4167fb9c1cf4c36_file_pe 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'saengfpsb4167fb9c1cf4c36-file-pe'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'saengfpsb4167fb9c1cf4c36-file-pe-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'saengfpsb4167fb9c1cf4c36-file-pe',
          'saengfpsb4167fb9c1cf4c36-file-pe'
        )
        name: 'saengfpsb4167fb9c1cf4c36-file-pe'
        properties: {
          groupIds: [
            'file'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-Approved'
            status: 'Approved'
          }
          privateLinkServiceId: saengfpsb4167fb9c1cf4c36.id
        }
      }
    ]
    subnet: {
      id: '/subscriptions/6608dcae-39ef-4c90-9c34-6673f18bc746/resourceGroups/rg-engineering-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-engineering/subnets/storage'
      resourceGroup: 'rg-engineering-infrastructure'
    }
  }
}

resource afs_fps_fileshares_pe_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: afs_fps_fileshares_pe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-afs-azure-net'
        properties: {
          privateDnsZoneId: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-dns-privatelink/providers/Microsoft.Network/privateDnsZones/privatelink.afs.azure.net'
        }
      }
    ]
  }
}

resource saengfpsb4167fb9c1cf4c36_file_pe_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: saengfpsb4167fb9c1cf4c36_file_pe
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

resource saengfpsb4167fb9c1cf4c36_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: saengfpsb4167fb9c1cf4c36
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

resource Microsoft_Storage_storageAccounts_fileServices_saengfpsb4167fb9c1cf4c36_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: saengfpsb4167fb9c1cf4c36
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
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource saengfpsb4167fb9c1cf4c36_saengfpsb4167fb9c1cf4c36_c629b443_c849_43ab_8aa7_77ca8e6dc539 'Microsoft.Storage/storageAccounts/privateEndpointConnections@2026-04-01' = {
  parent: saengfpsb4167fb9c1cf4c36
  name: 'saengfpsb4167fb9c1cf4c36.c629b443-c849-43ab-8aa7-77ca8e6dc539'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionRequired: 'None'
      description: 'Auto-Approved'
      status: 'Approved'
    }
  }
}

resource afs_fps_fileshares_afs_fps_fileshares_pe_4f3d01c9_5a1a_4741_8a68_46c76daeeb27 'Microsoft.StorageSync/storageSyncServices/privateEndpointConnections@2022-09-01' = {
  parent: afs_fps_fileshares
  name: 'afs-fps-fileshares-pe.4f3d01c9-5a1a-4741-8a68-46c76daeeb27'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionsRequired: 'None'
      status: 'Approved'
    }
  }
}

resource afs_fps_fileshares_aep_apco_design_work 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_fps_fileshares
  name: 'aep-apco-design-work'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'b4ec54e7-ae43-413d-aa25-e8558b5310ce'
  }
}

resource afs_fps_fileshares_data6 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_fps_fileshares
  name: 'data6'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '76c9db48-6b18-4b50-b4ad-f3d73431e810'
  }
}

resource afs_fps_fileshares_risk_management 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_fps_fileshares
  name: 'risk-management'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'bcca7d73-b782-4474-bf07-0a266dcb7516'
  }
}

resource saengfpsb4167fb9c1cf4c36_default_aep_apco_design_work 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_saengfpsb4167fb9c1cf4c36_default
  name: 'aep-apco-design-work'
  properties: {
    accessTier: 'Hot'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    saengfpsb4167fb9c1cf4c36
  ]
}

resource saengfpsb4167fb9c1cf4c36_default_data6 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_saengfpsb4167fb9c1cf4c36_default
  name: 'data6'
  properties: {
    accessTier: 'Hot'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    saengfpsb4167fb9c1cf4c36
  ]
}

resource saengfpsb4167fb9c1cf4c36_default_risk_management 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_saengfpsb4167fb9c1cf4c36_default
  name: 'risk-management'
  properties: {
    accessTier: 'Hot'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    saengfpsb4167fb9c1cf4c36
  ]
}

resource afs_fps_fileshares_aep_apco_design_work_28790018_cc97_4e7d_a1cc_e48b5ac1709f 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_fps_fileshares_aep_apco_design_work
  name: '28790018-cc97-4e7d-a1cc-e48b5ac1709f'
  properties: {
    azureFileShareName: 'aep-apco-design-work'
    friendlyName: 'aep-apco-design-work'
    storageAccountResourceId: saengfpsb4167fb9c1cf4c36.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_fps_fileshares
  ]
}

resource afs_fps_fileshares_data6_b5883efb_e911_4499_b80f_16807595e17e 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_fps_fileshares_data6
  name: 'b5883efb-e911-4499-b80f-16807595e17e'
  properties: {
    azureFileShareName: 'data6'
    friendlyName: 'data6'
    storageAccountResourceId: saengfpsb4167fb9c1cf4c36.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_fps_fileshares
  ]
}

resource afs_fps_fileshares_risk_management_6bbe3536_b176_4c00_92b4_cd8d18db5d20 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_fps_fileshares_risk_management
  name: '6bbe3536-b176-4c00-92b4-cd8d18db5d20'
  properties: {
    azureFileShareName: 'risk-management'
    friendlyName: 'risk-management'
    storageAccountResourceId: saengfpsb4167fb9c1cf4c36.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_fps_fileshares
  ]
}

resource afs_fps_fileshares_aep_apco_design_work_5487da2a_74d0_44ed_be7a_1612bb9dc658 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_fps_fileshares_aep_apco_design_work
  name: '5487da2a-74d0-44ed-be7a-1612bb9dc658'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'CHARV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'ServerAuthoritative'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\AEP-APCO Design work'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-fps-fileshares',
      '5c598044-70c4-423b-8c17-f0daad413729'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_fps_fileshares
  ]
}

resource afs_fps_fileshares_data6_57b767e3_733e_49cb_ab2b_140caa5fa482 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_fps_fileshares_data6
  name: '57b767e3-733e-49cb-ab2b-140caa5fa482'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'CHARV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'ServerAuthoritative'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Data6'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-fps-fileshares',
      '5c598044-70c4-423b-8c17-f0daad413729'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_fps_fileshares
  ]
}

resource afs_fps_fileshares_risk_management_e4d983c5_f774_4c8f_890d_9719fd061f6a 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_fps_fileshares_risk_management
  name: 'e4d983c5-f774-4c8f-890d-9719fd061f6a'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'CHARV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Risk Management'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-fps-fileshares',
      '5c598044-70c4-423b-8c17-f0daad413729'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_fps_fileshares
  ]
}

// workloads/telecom-engineering/prod/rg-telecom-files/main.bicep
// DRAFT scaffolded 2026-09-29 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-telecom-files' (2d029d7a-47af-4a21-a27e-a7d916b17207), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (6 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   3  inline-duplicate: also declared inline in its parent; the inline form is kept
//   3  storage-sync-registered-server: an on-prem file server registered by the Azure File Sync agent, not created by ARM. Its properties are agent telemetry (lastHeartBeat, agentVersion, serverOSVersion) and the agent re-registers them, so they drift constantly. Same shape as arc-machine

resource vnet_telecom_files 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-telecom-files'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.202.0/27'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-telecom-files', 'storage')
        name: 'storage'
        properties: {
          addressPrefixes: [
            '10.240.202.0/29'
          ]
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-telecom-files', 'afs')
        name: 'afs'
        properties: {
          addressPrefixes: [
            '10.240.202.16/28'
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
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-telecom-files', 'vnet-hub')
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

resource sapiketelecomfiles9f9918 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'FileStorage'
  location: 'eastus'
  name: 'sapiketelecomfiles9f9918'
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

resource afs_telecom 'Microsoft.StorageSync/storageSyncServices@2022-09-01' = {
  identity: {
    type: 'SystemAssigned'
    userAssignedIdentities: {}
  }
  location: 'eastus'
  name: 'afs-telecom'
  properties: {
    incomingTrafficPolicy: 'AllowVirtualNetworksOnly'
    useIdentity: true
  }
}

resource pe_afs_telecom_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_afs_telecom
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

resource pe_sapiketelecomfiles9f9918_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_sapiketelecomfiles9f9918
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

resource sapiketelecomfiles9f9918_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sapiketelecomfiles9f9918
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

resource sapiketelecomfiles9f9918_sapiketelecomfiles9f9918_9bcec429_508f_4337_aeb0_ec70b8b5fc5f 'Microsoft.Storage/storageAccounts/privateEndpointConnections@2026-04-01' = {
  parent: sapiketelecomfiles9f9918
  name: 'sapiketelecomfiles9f9918.9bcec429-508f-4337-aeb0-ec70b8b5fc5f'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionRequired: 'None'
      description: 'Auto-Approved'
      status: 'Approved'
    }
  }
}

resource afs_telecom_pe_afs_telecom_2935de56_753c_4eeb_b59d_9fc8053b9ddc 'Microsoft.StorageSync/storageSyncServices/privateEndpointConnections@2022-09-01' = {
  parent: afs_telecom
  name: 'pe-afs-telecom.2935de56-753c-4eeb-b59d-9fc8053b9ddc'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionsRequired: 'None'
      status: 'Approved'
    }
  }
}

resource afs_telecom_sg_ext_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_telecom
  name: 'sg-ext-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'edc79419-d9df-4916-8b86-a730f12b5037'
  }
}

resource afs_telecom_sg_hol_files 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_telecom
  name: 'sg-hol-files'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'c47bc97e-077a-49b6-bcd7-7f62dbbcf20b'
  }
}

resource afs_telecom_sg_lit_users 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_telecom
  name: 'sg-lit-users'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'ccf99677-28d0-4c19-b8f1-cb12104673a7'
  }
}

resource pe_afs_telecom 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-afs-telecom'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'pe-afs-telecom-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-afs-telecom',
          'pe-afs-telecom'
        )
        name: 'pe-afs-telecom'
        properties: {
          groupIds: [
            'Afs'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            status: 'Approved'
          }
          privateLinkServiceId: afs_telecom.id
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-telecom-files', 'afs')
    }
  }
}

resource pe_sapiketelecomfiles9f9918 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-sapiketelecomfiles9f9918'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'pe-sapiketelecomfiles9f9918-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-sapiketelecomfiles9f9918',
          'pe-sapiketelecomfiles9f9918'
        )
        name: 'pe-sapiketelecomfiles9f9918'
        properties: {
          groupIds: [
            'file'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-Approved'
            status: 'Approved'
          }
          privateLinkServiceId: sapiketelecomfiles9f9918.id
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-telecom-files', 'storage')
    }
  }
}

resource sapiketelecomfiles9f9918_default_ext_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapiketelecomfiles9f9918_default
  name: 'ext-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapiketelecomfiles9f9918
  ]
}

resource sapiketelecomfiles9f9918_default_hol_files 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapiketelecomfiles9f9918_default
  name: 'hol-files'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 74
    provisionedIops: 1140
    shareQuota: 700
  }
  dependsOn: [
    sapiketelecomfiles9f9918
  ]
}

resource sapiketelecomfiles9f9918_default_lit_users 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapiketelecomfiles9f9918_default
  name: 'lit-users'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapiketelecomfiles9f9918
  ]
}

resource afs_telecom_sg_ext_shares_ce_ext_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_telecom_sg_ext_shares
  name: 'ce-ext-shares'
  properties: {
    azureFileShareName: 'ext-shares'
    friendlyName: 'ext-shares'
    storageAccountResourceId: sapiketelecomfiles9f9918.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_telecom
  ]
}

resource afs_telecom_sg_hol_files_ce_hol_files 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_telecom_sg_hol_files
  name: 'ce-hol-files'
  properties: {
    azureFileShareName: 'hol-files'
    friendlyName: 'hol-files'
    storageAccountResourceId: sapiketelecomfiles9f9918.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_telecom
  ]
}

resource afs_telecom_sg_lit_users_ce_lit_users 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_telecom_sg_lit_users
  name: 'ce-lit-users'
  properties: {
    azureFileShareName: 'lit-users'
    friendlyName: 'lit-users'
    storageAccountResourceId: sapiketelecomfiles9f9918.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_telecom
  ]
}

resource afs_telecom_sg_ext_shares_f42b2983_9414_4dd0_8b07_6cdab748adc7 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_telecom_sg_ext_shares
  name: 'f42b2983-9414-4dd0-8b07-6cdab748adc7'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'EXTV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-telecom',
      '1ddfaad0-249b-420d-a833-d09e09835714'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_telecom
  ]
}

resource afs_telecom_sg_hol_files_22c31996_2664_416d_9afe_a821e0629ed0 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_telecom_sg_hol_files
  name: '22c31996-2664-416d-9afe-a821e0629ed0'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'HOLV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Files'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-telecom',
      'c9927297-53ad-42be-8027-956e23413a9d'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_telecom
  ]
}

resource afs_telecom_sg_lit_users_7fee8bde_f1a3_44d8_bdaa_4eb43ded4a96 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_telecom_sg_lit_users
  name: '7fee8bde-f1a3-44d8-bdaa-4eb43ded4a96'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'LITV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Users'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-telecom',
      '0b99e0d4-6ccc-40a4-8600-281c5d0f4b1c'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_telecom
  ]
}

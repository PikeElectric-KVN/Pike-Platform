// workloads/power-contracting/prod/rg-powercontracting-files/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-powercontracting-files' (49521f20-7af0-4335-a130-05f0172def8e), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (4 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   3  inline-duplicate: also declared inline in its parent; the inline form is kept
//   1  storage-sync-registered-server: an on-prem file server registered by the Azure File Sync agent, not created by ARM. Its properties are agent telemetry (lastHeartBeat, agentVersion, serverOSVersion) and the agent re-registers them, so they drift constantly. Same shape as arc-machine

resource vnet_powercontracting_files 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-powercontracting-files'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.203.0/27'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-powercontracting-files', 'storage')
        name: 'storage'
        properties: {
          addressPrefixes: [
            '10.240.203.0/29'
          ]
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-powercontracting-files', 'afs')
        name: 'afs'
        properties: {
          addressPrefixes: [
            '10.240.203.16/28'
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
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-powercontracting-files',
          'vnet-hub'
        )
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

resource sapowercontractingb38412 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'FileStorage'
  location: 'eastus'
  name: 'sapowercontractingb38412'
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

resource afs_powercontracting 'Microsoft.StorageSync/storageSyncServices@2022-09-01' = {
  identity: {
    type: 'SystemAssigned'
    userAssignedIdentities: {}
  }
  location: 'eastus'
  name: 'afs-powercontracting'
  properties: {
    incomingTrafficPolicy: 'AllowAllTraffic'
    useIdentity: true
  }
}

resource pe_afs_powercontracting_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_afs_powercontracting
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

resource pe_sapowercontractingb38412_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_sapowercontractingb38412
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

resource sapowercontractingb38412_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sapowercontractingb38412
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

resource sapowercontractingb38412_sapowercontractingb38412_69c50fae_e745_4c54_8dd7_27d0248d6592 'Microsoft.Storage/storageAccounts/privateEndpointConnections@2026-04-01' = {
  parent: sapowercontractingb38412
  name: 'sapowercontractingb38412.69c50fae-e745-4c54-8dd7-27d0248d6592'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionRequired: 'None'
      description: 'Auto-Approved'
      status: 'Approved'
    }
  }
}

resource afs_powercontracting_pe_afs_powercontracting_cf9b40af_3c8d_44db_94aa_b6566cd85963 'Microsoft.StorageSync/storageSyncServices/privateEndpointConnections@2022-09-01' = {
  parent: afs_powercontracting
  name: 'pe-afs-powercontracting.cf9b40af-3c8d-44db-94aa-b6566cd85963'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionsRequired: 'None'
      status: 'Approved'
    }
  }
}

resource afs_powercontracting_sg_phx_qb_files 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_powercontracting
  name: 'sg-phx-qb-files'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '8172335b-6e08-4a39-a9e5-cc710e4a8d5c'
  }
}

resource afs_powercontracting_sg_phx_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_powercontracting
  name: 'sg-phx-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '883ca673-e814-4394-a0c0-7eafaf59e6a1'
  }
}

resource afs_powercontracting_sg_phx_users 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_powercontracting
  name: 'sg-phx-users'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'a1371231-08aa-4516-9596-a78213360297'
  }
}

resource pe_afs_powercontracting 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-afs-powercontracting'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'pe-afs-powercontracting-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-afs-powercontracting',
          'pe-afs-powercontracting'
        )
        name: 'pe-afs-powercontracting'
        properties: {
          groupIds: [
            'Afs'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            status: 'Approved'
          }
          privateLinkServiceId: afs_powercontracting.id
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-powercontracting-files', 'afs')
    }
  }
}

resource pe_sapowercontractingb38412 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-sapowercontractingb38412'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'pe-sapowercontractingb38412-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-sapowercontractingb38412',
          'pe-sapowercontractingb38412'
        )
        name: 'pe-sapowercontractingb38412'
        properties: {
          groupIds: [
            'file'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-Approved'
            status: 'Approved'
          }
          privateLinkServiceId: sapowercontractingb38412.id
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-powercontracting-files', 'storage')
    }
  }
}

resource sapowercontractingb38412_default_phx_qb_files 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapowercontractingb38412_default
  name: 'phx-qb-files'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapowercontractingb38412
  ]
}

resource sapowercontractingb38412_default_phx_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapowercontractingb38412_default
  name: 'phx-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 78
    provisionedIops: 1180
    shareQuota: 900
  }
  dependsOn: [
    sapowercontractingb38412
  ]
}

resource sapowercontractingb38412_default_phx_users 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapowercontractingb38412_default
  name: 'phx-users'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapowercontractingb38412
  ]
}

resource afs_powercontracting_sg_phx_qb_files_ce_phx_qb_files 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_powercontracting_sg_phx_qb_files
  name: 'ce-phx-qb-files'
  properties: {
    azureFileShareName: 'phx-qb-files'
    friendlyName: 'phx-qb-files'
    storageAccountResourceId: sapowercontractingb38412.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_powercontracting
  ]
}

resource afs_powercontracting_sg_phx_shares_ce_phx_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_powercontracting_sg_phx_shares
  name: 'ce-phx-shares'
  properties: {
    azureFileShareName: 'phx-shares'
    friendlyName: 'phx-shares'
    storageAccountResourceId: sapowercontractingb38412.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_powercontracting
  ]
}

resource afs_powercontracting_sg_phx_users_ce_phx_users 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_powercontracting_sg_phx_users
  name: 'ce-phx-users'
  properties: {
    azureFileShareName: 'phx-users'
    friendlyName: 'phx-users'
    storageAccountResourceId: sapowercontractingb38412.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_powercontracting
  ]
}

resource afs_powercontracting_sg_phx_qb_files_phxv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_powercontracting_sg_phx_qb_files
  name: 'phxv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'PHXV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\QB Files'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-powercontracting',
      'ffb127b1-ca57-48d9-a2d3-fdf6195709fa'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_powercontracting
  ]
}

resource afs_powercontracting_sg_phx_shares_phxv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_powercontracting_sg_phx_shares
  name: 'phxv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'PHXV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-powercontracting',
      'ffb127b1-ca57-48d9-a2d3-fdf6195709fa'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_powercontracting
  ]
}

resource afs_powercontracting_sg_phx_users_phxv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_powercontracting_sg_phx_users
  name: 'phxv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'PHXV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Users'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-powercontracting',
      'ffb127b1-ca57-48d9-a2d3-fdf6195709fa'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_powercontracting
  ]
}

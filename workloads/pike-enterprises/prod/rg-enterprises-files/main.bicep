// workloads/pike-enterprises/prod/rg-enterprises-files/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-enterprises-files' (edf911cc-5f55-424e-8b51-ca648884e6e3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (7 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   3  inline-duplicate: also declared inline in its parent; the inline form is kept
//   4  storage-sync-registered-server: an on-prem file server registered by the Azure File Sync agent, not created by ARM. Its properties are agent telemetry (lastHeartBeat, agentVersion, serverOSVersion) and the agent re-registers them, so they drift constantly. Same shape as arc-machine

resource vnet_enterprises_files 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-enterprises-files'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.204.0/27'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-enterprises-files', 'storage')
        name: 'storage'
        properties: {
          addressPrefixes: [
            '10.240.204.0/29'
          ]
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-enterprises-files', 'afs')
        name: 'afs'
        properties: {
          addressPrefixes: [
            '10.240.204.16/28'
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
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-enterprises-files', 'vnet-hub')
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

resource sapikeentfiles09ae2da590 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'FileStorage'
  location: 'eastus'
  name: 'sapikeentfiles09ae2da590'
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

resource afs_enterprises 'Microsoft.StorageSync/storageSyncServices@2022-09-01' = {
  identity: {
    type: 'SystemAssigned'
    userAssignedIdentities: {}
  }
  location: 'eastus'
  name: 'afs-enterprises'
  properties: {
    incomingTrafficPolicy: 'AllowAllTraffic'
    useIdentity: true
  }
}

resource pe_afs_enterprises_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_afs_enterprises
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

resource pe_sapikeentfiles09ae2da590_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_sapikeentfiles09ae2da590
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

resource sapikeentfiles09ae2da590_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sapikeentfiles09ae2da590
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

resource sapikeentfiles09ae2da590_sapikeentfiles09ae2da590_2d1cba00_a604_4da4_9b9b_331af8091bb5 'Microsoft.Storage/storageAccounts/privateEndpointConnections@2026-04-01' = {
  parent: sapikeentfiles09ae2da590
  name: 'sapikeentfiles09ae2da590.2d1cba00-a604-4da4-9b9b-331af8091bb5'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionRequired: 'None'
      description: 'Auto-Approved'
      status: 'Approved'
    }
  }
}

resource afs_enterprises_pe_afs_enterprises_640b8d95_4663_434a_b738_68c6b0bca0f6 'Microsoft.StorageSync/storageSyncServices/privateEndpointConnections@2022-09-01' = {
  parent: afs_enterprises
  name: 'pe-afs-enterprises.640b8d95-4663-434a-b738-68c6b0bca0f6'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionsRequired: 'None'
      status: 'Approved'
    }
  }
}

resource afs_enterprises_sg_dc_psfile_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_enterprises
  name: 'sg-dc-psfile-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'c31f7d2c-27c7-45e2-a452-6356a3daf6c1'
  }
}

resource afs_enterprises_sg_ftm_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_enterprises
  name: 'sg-ftm-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'd6234304-e514-47ff-b5dd-bcdc2a72fc40'
  }
}

resource afs_enterprises_sg_mta_backup 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_enterprises
  name: 'sg-mta-backup'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '4ffc92cd-cb36-416b-a6ae-93c4438f2450'
  }
}

resource afs_enterprises_sg_mta_bloom 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_enterprises
  name: 'sg-mta-bloom'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'e2713693-2198-482f-b1d7-899cc6eba6df'
  }
}

resource afs_enterprises_sg_mta_millennium 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_enterprises
  name: 'sg-mta-millennium'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '3f4a9d9c-7e96-48c8-897b-b3f2d2c01d38'
  }
}

resource afs_enterprises_sg_mta_panther 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_enterprises
  name: 'sg-mta-panther'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'cad6d858-7945-426d-bb4b-2a94f20e5731'
  }
}

resource afs_enterprises_sg_mta_pike_information_requests 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_enterprises
  name: 'sg-mta-pike-information-requests'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '4bff8203-e9a6-4bef-a826-dbe7b4139fb2'
  }
}

resource afs_enterprises_sg_mta_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_enterprises
  name: 'sg-mta-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '85f5c7f9-a5b8-4863-ac8f-2f2ef78edaa9'
  }
}

resource afs_enterprises_sg_mta_shares2 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_enterprises
  name: 'sg-mta-shares2'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '87af6c89-097d-4229-8c6e-34860a626469'
  }
}

resource afs_enterprises_sg_pbg_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_enterprises
  name: 'sg-pbg-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '3fe3509a-06ea-4d21-af95-67039212435f'
  }
}

resource afs_enterprises_sg_pbg_users 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_enterprises
  name: 'sg-pbg-users'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '90f9a699-863a-4381-b6eb-5419a79dacaa'
  }
}

resource afs_enterprises_sg_win_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_enterprises
  name: 'sg-win-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'a2df4f02-92dd-4928-b8ee-6b227a33fd9a'
  }
}

resource pe_afs_enterprises 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-afs-enterprises'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'pe-afs-enterprises-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-afs-enterprises',
          'pe-afs-enterprises'
        )
        name: 'pe-afs-enterprises'
        properties: {
          groupIds: [
            'Afs'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            status: 'Approved'
          }
          privateLinkServiceId: afs_enterprises.id
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-enterprises-files', 'afs')
    }
  }
}

resource pe_sapikeentfiles09ae2da590 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-sapikeentfiles09ae2da590'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'pe-sapikeentfiles09ae2da590-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-sapikeentfiles09ae2da590',
          'pe-sapikeentfiles09ae2da590'
        )
        name: 'pe-sapikeentfiles09ae2da590'
        properties: {
          groupIds: [
            'file'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-Approved'
            status: 'Approved'
          }
          privateLinkServiceId: sapikeentfiles09ae2da590.id
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-enterprises-files', 'storage')
    }
  }
}

resource sapikeentfiles09ae2da590_default_dc_psfile_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeentfiles09ae2da590_default
  name: 'dc-psfile-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 93
    provisionedIops: 1328
    shareQuota: 1638
  }
  dependsOn: [
    sapikeentfiles09ae2da590
  ]
}

resource sapikeentfiles09ae2da590_default_ftm_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeentfiles09ae2da590_default
  name: 'ftm-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 153
    provisionedIops: 1922
    shareQuota: 4608
  }
  dependsOn: [
    sapikeentfiles09ae2da590
  ]
}

resource sapikeentfiles09ae2da590_default_mta_bloom 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeentfiles09ae2da590_default
  name: 'mta-bloom'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeentfiles09ae2da590
  ]
}

resource sapikeentfiles09ae2da590_default_mta_millennium 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeentfiles09ae2da590_default
  name: 'mta-millennium'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeentfiles09ae2da590
  ]
}

resource sapikeentfiles09ae2da590_default_mta_panther 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeentfiles09ae2da590_default
  name: 'mta-panther'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeentfiles09ae2da590
  ]
}

resource sapikeentfiles09ae2da590_default_mta_pike_information_requests 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeentfiles09ae2da590_default
  name: 'mta-pike-information-requests'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeentfiles09ae2da590
  ]
}

resource sapikeentfiles09ae2da590_default_mta_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeentfiles09ae2da590_default
  name: 'mta-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 311
    provisionedIops: 3509
    shareQuota: 12544
  }
  dependsOn: [
    sapikeentfiles09ae2da590
  ]
}

resource sapikeentfiles09ae2da590_default_mta_shares2 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeentfiles09ae2da590_default
  name: 'mta-shares2'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 64
    provisionedIops: 1040
    shareQuota: 200
  }
  dependsOn: [
    sapikeentfiles09ae2da590
  ]
}

resource sapikeentfiles09ae2da590_default_pbg_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeentfiles09ae2da590_default
  name: 'pbg-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeentfiles09ae2da590
  ]
}

resource sapikeentfiles09ae2da590_default_pbg_users 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeentfiles09ae2da590_default
  name: 'pbg-users'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeentfiles09ae2da590
  ]
}

resource sapikeentfiles09ae2da590_default_win_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeentfiles09ae2da590_default
  name: 'win-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 357
    provisionedIops: 3970
    shareQuota: 14848
  }
  dependsOn: [
    sapikeentfiles09ae2da590
  ]
}

resource afs_enterprises_sg_dc_psfile_shares_8504037c_8a77_4af9_b5ac_26f41f6fea45 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_dc_psfile_shares
  name: '8504037c-8a77-4af9-b5ac-26f41f6fea45'
  properties: {
    azureFileShareName: 'dc-psfile-shares'
    friendlyName: 'dc-psfile-shares'
    storageAccountResourceId: sapikeentfiles09ae2da590.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_ftm_shares_30a77c3f_c764_4556_b719_e6b9c84476d1 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_ftm_shares
  name: '30a77c3f-c764-4556-b719-e6b9c84476d1'
  properties: {
    azureFileShareName: 'ftm-shares'
    friendlyName: 'ftm-shares'
    storageAccountResourceId: sapikeentfiles09ae2da590.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_mta_bloom_ce_mta_bloom 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_mta_bloom
  name: 'ce-mta-bloom'
  properties: {
    azureFileShareName: 'mta-bloom'
    friendlyName: 'mta-bloom'
    storageAccountResourceId: sapikeentfiles09ae2da590.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_mta_millennium_ce_mta_millennium 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_mta_millennium
  name: 'ce-mta-millennium'
  properties: {
    azureFileShareName: 'mta-millennium'
    friendlyName: 'mta-millennium'
    storageAccountResourceId: sapikeentfiles09ae2da590.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_mta_panther_ce_mta_panther 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_mta_panther
  name: 'ce-mta-panther'
  properties: {
    azureFileShareName: 'mta-panther'
    friendlyName: 'mta-panther'
    storageAccountResourceId: sapikeentfiles09ae2da590.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_mta_pike_information_requests_ce_mta_pike_information_requests 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_mta_pike_information_requests
  name: 'ce-mta-pike-information-requests'
  properties: {
    azureFileShareName: 'mta-pike-information-requests'
    friendlyName: 'mta-pike-information-requests'
    storageAccountResourceId: sapikeentfiles09ae2da590.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_mta_shares_09c635d7_afb4_4f14_9464_ce42471a631c 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_mta_shares
  name: '09c635d7-afb4-4f14-9464-ce42471a631c'
  properties: {
    azureFileShareName: 'mta-shares'
    friendlyName: 'mta-shares'
    storageAccountResourceId: sapikeentfiles09ae2da590.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_mta_shares2_ce_mta_shares2 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_mta_shares2
  name: 'ce-mta-shares2'
  properties: {
    azureFileShareName: 'mta-shares2'
    friendlyName: 'mta-shares2'
    storageAccountResourceId: sapikeentfiles09ae2da590.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_pbg_shares_ce_pbg_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_pbg_shares
  name: 'ce-pbg-shares'
  properties: {
    azureFileShareName: 'pbg-shares'
    friendlyName: 'pbg-shares'
    storageAccountResourceId: sapikeentfiles09ae2da590.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_pbg_users_ce_pbg_users 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_pbg_users
  name: 'ce-pbg-users'
  properties: {
    azureFileShareName: 'pbg-users'
    friendlyName: 'pbg-users'
    storageAccountResourceId: sapikeentfiles09ae2da590.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_win_shares_23344e51_116d_401a_a11a_f10c990c153a 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_win_shares
  name: '23344e51-116d-401a-a11a-f10c990c153a'
  properties: {
    azureFileShareName: 'win-shares'
    friendlyName: 'win-shares'
    storageAccountResourceId: sapikeentfiles09ae2da590.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_dc_psfile_shares_cf05643d_e5d6_4f58_a2c6_a560bde578a7 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_dc_psfile_shares
  name: 'cf05643d-e5d6-4f58-a2c6-a560bde578a7'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'DCV-PSFILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-enterprises',
      '1ba7268e-1363-4bf6-9b22-97d7a73164e8'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_ftm_shares_3e75101d_7e20_42dc_9cef_73afb6a27853 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_ftm_shares
  name: '3e75101d-7e20-42dc-9cef-73afb6a27853'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'FTMV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'd:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-enterprises',
      '2a974f66-9ddc-4bf0-98f3-66e966153c0c'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_mta_bloom_mtav_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_mta_bloom
  name: 'mtav-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'MTAV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Bloom'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-enterprises',
      '60a96c56-21c0-4e63-a48d-904684e2230e'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_mta_millennium_mtav_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_mta_millennium
  name: 'mtav-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'MTAV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Millennium'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-enterprises',
      '60a96c56-21c0-4e63-a48d-904684e2230e'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_mta_panther_mtav_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_mta_panther
  name: 'mtav-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'MTAV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Panther'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-enterprises',
      '60a96c56-21c0-4e63-a48d-904684e2230e'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_mta_pike_information_requests_mtav_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_mta_pike_information_requests
  name: 'mtav-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'MTAV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Zephyr'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-enterprises',
      '60a96c56-21c0-4e63-a48d-904684e2230e'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_mta_shares_9886006b_4d2a_4367_a921_925ac4f4e534 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_mta_shares
  name: '9886006b-4d2a-4367-a921-925ac4f4e534'
  properties: {
    cloudTiering: 'On'
    friendlyName: 'MTAV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'd:\\shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-enterprises',
      '60a96c56-21c0-4e63-a48d-904684e2230e'
    )
    tierFilesOlderThanDays: 0
    volumeFreeSpacePercent: 2
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_mta_shares2_mtav_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_mta_shares2
  name: 'mtav-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'MTAV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'd:\\shares2'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-enterprises',
      '60a96c56-21c0-4e63-a48d-904684e2230e'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_enterprises
  ]
}

resource afs_enterprises_sg_win_shares_c7197af8_9f52_480d_b143_26392d6393a3 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_enterprises_sg_win_shares
  name: 'c7197af8-9f52-480d-b143-26392d6393a3'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'WINV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-enterprises',
      '59451cf2-ffed-4c10-aba4-ba71901c4f58'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_enterprises
  ]
}

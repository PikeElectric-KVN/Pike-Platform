// workloads/pike-electric/prod/rg-electric-files/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-electric-files' (ff0eee08-880a-4093-8bad-8a49846fea02), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (8 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   4  inline-duplicate: also declared inline in its parent; the inline form is kept
//   4  storage-sync-registered-server: an on-prem file server registered by the Azure File Sync agent, not created by ARM. Its properties are agent telemetry (lastHeartBeat, agentVersion, serverOSVersion) and the agent re-registers them, so they drift constantly. Same shape as arc-machine

resource rt_vnet_electric_files 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'eastus'
  name: 'rt-vnet-electric-files'
  properties: {
    disableBgpRoutePropagation: false
    routes: [
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-vnet-electric-files', 'default')
        name: 'default'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
    ]
  }
}

resource sapikeelecfiles4c4e73515 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'FileStorage'
  location: 'eastus'
  name: 'sapikeelecfiles4c4e73515'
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

resource afs_electric 'Microsoft.StorageSync/storageSyncServices@2022-09-01' = {
  identity: {
    type: 'SystemAssigned'
    userAssignedIdentities: {}
  }
  location: 'eastus'
  name: 'afs-electric'
  properties: {
    incomingTrafficPolicy: 'AllowVirtualNetworksOnly'
    useIdentity: true
  }
}

resource pe_afs_electric_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_afs_electric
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

resource pe_sapikeelecfiles4c4e73515_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_sapikeelecfiles4c4e73515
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

resource vnet_electric_files 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-electric-files'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.201.0/27'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-electric-files', 'storage')
        name: 'storage'
        properties: {
          addressPrefixes: [
            '10.240.201.0/29'
          ]
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_vnet_electric_files.id
          }
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-electric-files', 'afs')
        name: 'afs'
        properties: {
          addressPrefixes: [
            '10.240.201.16/28'
          ]
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_vnet_electric_files.id
          }
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-electric-files', 'vnet-hub')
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

resource sapikeelecfiles4c4e73515_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515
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

resource sapikeelecfiles4c4e73515_sapikeelecfiles4c4e73515_0d118cba_2383_469a_b05b_ebdba16140d2 'Microsoft.Storage/storageAccounts/privateEndpointConnections@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515
  name: 'sapikeelecfiles4c4e73515.0d118cba-2383-469a-b05b-ebdba16140d2'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionRequired: 'None'
      description: 'Auto-Approved'
      status: 'Approved'
    }
  }
}

resource afs_electric_pe_afs_electric_6b014ac3_8e84_4c1c_b05a_8150c86c8f2f 'Microsoft.StorageSync/storageSyncServices/privateEndpointConnections@2022-09-01' = {
  parent: afs_electric
  name: 'pe-afs-electric.6b014ac3-8e84-4c1c-b05a-8150c86c8f2f'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionsRequired: 'None'
      status: 'Approved'
    }
  }
}

resource afs_electric_sg_cre_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-cre-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '8fb86f77-470f-4ca4-aa79-1e812b0a7cf4'
  }
}

resource afs_electric_sg_ftw_files 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-ftw-files'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'dd373119-895c-4c05-84ee-159499f0f917'
  }
}

resource afs_electric_sg_mga_dr 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-mga-dr'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'e4b186db-c271-4ea8-9b27-15aedd1d2c4a'
  }
}

resource afs_electric_sg_mga_install 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-mga-install'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'e9c32eeb-9a1d-4e0c-818c-ccddf9f96c66'
  }
}

resource afs_electric_sg_mga_msi 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-mga-msi'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'b20a9ef2-edca-4e7c-9f3e-5bd75acd2390'
  }
}

resource afs_electric_sg_mga_pp 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-mga-pp'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'cf5d7824-f792-405b-9b8b-2a867d172e06'
  }
}

resource afs_electric_sg_mga_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-mga-shares'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '9aab1673-b339-4281-a2da-e375939d188a'
  }
}

resource afs_electric_sg_tam_archive 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-tam-archive'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '98ca7ab3-b919-4916-83b1-303248ed725c'
  }
}

resource afs_electric_sg_tam_company 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-tam-company'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '3b31f91f-df2a-4a88-be5c-415f1608d432'
  }
}

resource afs_electric_sg_tam_dom 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-tam-dom'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'cc425605-c5b3-43d4-bf6d-a396d47a1f2a'
  }
}

resource afs_electric_sg_tam_ftp_site 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-tam-ftp-site'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '065e45eb-c850-4a87-9615-0a351c01f3da'
  }
}

resource afs_electric_sg_tam_misc_files 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-tam-misc-files'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '27193c48-62c2-4bc9-babd-91dd9dbfcff0'
  }
}

resource afs_electric_sg_tam_pec 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-tam-pec'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '8f59413f-ca5c-468c-b164-a6eddd867653'
  }
}

resource afs_electric_sg_tam_project 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-tam-project'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'f2c93e75-0913-49cf-9dd6-031484f2d02a'
  }
}

resource afs_electric_sg_tam_scans 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-tam-scans'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '052d9985-b9bd-4727-804d-5f7ff6da0a8a'
  }
}

resource afs_electric_sg_tam_standards 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-tam-standards'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '47a94f0b-a82f-46ab-a92c-a7ba46dbf0ef'
  }
}

resource afs_electric_sg_tam_tampavicky 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-tam-tampavicky'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '2459ff69-57c7-42d0-9476-0fadeeb7603c'
  }
}

resource afs_electric_sg_tam_users 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-tam-users'
  properties: {
    syncGroupStatus: '0'
    uniqueId: 'e8656a0f-1658-433a-ba32-ab11303860bf'
  }
}

resource afs_electric_sg_tam_z_drive 'Microsoft.StorageSync/storageSyncServices/syncGroups@2022-09-01' = {
  parent: afs_electric
  name: 'sg-tam-z-drive'
  properties: {
    syncGroupStatus: '0'
    uniqueId: '5c597302-9d85-4d4a-a3b2-c12873e11782'
  }
}

resource pe_afs_electric 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-afs-electric'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'pe-afs-electric-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-afs-electric',
          'pe-afs-electric'
        )
        name: 'pe-afs-electric'
        properties: {
          groupIds: [
            'Afs'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            status: 'Approved'
          }
          privateLinkServiceId: afs_electric.id
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-electric-files', 'afs')
    }
  }
}

resource pe_sapikeelecfiles4c4e73515 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-sapikeelecfiles4c4e73515'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'pe-sapikeelecfiles4c4e73515-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-sapikeelecfiles4c4e73515',
          'pe-sapikeelecfiles4c4e73515'
        )
        name: 'pe-sapikeelecfiles4c4e73515'
        properties: {
          groupIds: [
            'file'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-Approved'
            status: 'Approved'
          }
          privateLinkServiceId: sapikeelecfiles4c4e73515.id
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-electric-files', 'storage')
    }
  }
}

resource sapikeelecfiles4c4e73515_default_cre_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'cre-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 66
    provisionedIops: 1060
    shareQuota: 300
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource sapikeelecfiles4c4e73515_default_ftw_files 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'ftw-files'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 66
    provisionedIops: 1060
    shareQuota: 300
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource sapikeelecfiles4c4e73515_default_mga_dr 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'mga-dr'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource sapikeelecfiles4c4e73515_default_mga_install 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'mga-install'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource sapikeelecfiles4c4e73515_default_mga_msi 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'mga-msi'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource sapikeelecfiles4c4e73515_default_mga_pp 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'mga-pp'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource sapikeelecfiles4c4e73515_default_mga_shares 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'mga-shares'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 64
    provisionedIops: 1040
    shareQuota: 200
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource sapikeelecfiles4c4e73515_default_tam_archive 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'tam-archive'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 74
    provisionedIops: 1140
    shareQuota: 700
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource sapikeelecfiles4c4e73515_default_tam_company 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'tam-company'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource sapikeelecfiles4c4e73515_default_tam_dom 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'tam-dom'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 68
    provisionedIops: 1080
    shareQuota: 400
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource sapikeelecfiles4c4e73515_default_tam_ftp_site 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'tam-ftp-site'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 66
    provisionedIops: 1060
    shareQuota: 300
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource sapikeelecfiles4c4e73515_default_tam_misc_files 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'tam-misc-files'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 66
    provisionedIops: 1060
    shareQuota: 300
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource sapikeelecfiles4c4e73515_default_tam_pec 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'tam-pec'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 118
    provisionedIops: 1580
    shareQuota: 2900
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource sapikeelecfiles4c4e73515_default_tam_project 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'tam-project'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 80
    provisionedIops: 1200
    shareQuota: 1000
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource sapikeelecfiles4c4e73515_default_tam_scans 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'tam-scans'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource sapikeelecfiles4c4e73515_default_tam_standards 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'tam-standards'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource sapikeelecfiles4c4e73515_default_tam_tampavicky 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'tam-tampavicky'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 62
    provisionedIops: 1020
    shareQuota: 100
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource sapikeelecfiles4c4e73515_default_tam_users 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'tam-users'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 64
    provisionedIops: 1040
    shareQuota: 200
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource sapikeelecfiles4c4e73515_default_tam_z_drive 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sapikeelecfiles4c4e73515_default
  name: 'tam-z-drive'
  properties: {
    enabledProtocols: 'SMB'
    provisionedBandwidthMibps: 114
    provisionedIops: 1540
    shareQuota: 2700
  }
  dependsOn: [
    sapikeelecfiles4c4e73515
  ]
}

resource afs_electric_sg_cre_shares_ce_cre_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_cre_shares
  name: 'ce-cre-shares'
  properties: {
    azureFileShareName: 'cre-shares'
    friendlyName: 'cre-shares'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_ftw_files_ce_ftw_files 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_ftw_files
  name: 'ce-ftw-files'
  properties: {
    azureFileShareName: 'ftw-files'
    friendlyName: 'ftw-files'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_mga_dr_ce_mga_dr 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_mga_dr
  name: 'ce-mga-dr'
  properties: {
    azureFileShareName: 'mga-dr'
    friendlyName: 'mga-dr'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_mga_install_ce_mga_install 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_mga_install
  name: 'ce-mga-install'
  properties: {
    azureFileShareName: 'mga-install'
    friendlyName: 'mga-install'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_mga_msi_ce_mga_msi 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_mga_msi
  name: 'ce-mga-msi'
  properties: {
    azureFileShareName: 'mga-msi'
    friendlyName: 'mga-msi'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_mga_pp_ce_mga_pp 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_mga_pp
  name: 'ce-mga-pp'
  properties: {
    azureFileShareName: 'mga-pp'
    friendlyName: 'mga-pp'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_mga_shares_ce_mga_shares 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_mga_shares
  name: 'ce-mga-shares'
  properties: {
    azureFileShareName: 'mga-shares'
    friendlyName: 'mga-shares'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_archive_ce_tam_archive 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_archive
  name: 'ce-tam-archive'
  properties: {
    azureFileShareName: 'tam-archive'
    friendlyName: 'tam-archive'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_company_ce_tam_company 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_company
  name: 'ce-tam-company'
  properties: {
    azureFileShareName: 'tam-company'
    friendlyName: 'tam-company'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_dom_ce_tam_dom 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_dom
  name: 'ce-tam-dom'
  properties: {
    azureFileShareName: 'tam-dom'
    friendlyName: 'tam-dom'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_ftp_site_9980e782_2fdb_4c2f_a23f_068e1844b4c5 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_ftp_site
  name: '9980e782-2fdb-4c2f-a23f-068e1844b4c5'
  properties: {
    azureFileShareName: 'tam-ftp-site'
    friendlyName: 'tam-ftp-site'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_misc_files_ce_tam_misc_files 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_misc_files
  name: 'ce-tam-misc-files'
  properties: {
    azureFileShareName: 'tam-misc-files'
    friendlyName: 'tam-misc-files'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_pec_ce_tam_pec 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_pec
  name: 'ce-tam-pec'
  properties: {
    azureFileShareName: 'tam-pec'
    friendlyName: 'tam-pec'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_project_ce_tam_project 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_project
  name: 'ce-tam-project'
  properties: {
    azureFileShareName: 'tam-project'
    friendlyName: 'tam-project'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_scans_ce_tam_scans 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_scans
  name: 'ce-tam-scans'
  properties: {
    azureFileShareName: 'tam-scans'
    friendlyName: 'tam-scans'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_standards_ce_tam_standards 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_standards
  name: 'ce-tam-standards'
  properties: {
    azureFileShareName: 'tam-standards'
    friendlyName: 'tam-standards'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_tampavicky_ce_tam_tampavicky 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_tampavicky
  name: 'ce-tam-tampavicky'
  properties: {
    azureFileShareName: 'tam-tampavicky'
    friendlyName: 'tam-tampavicky'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_users_ce_tam_users 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_users
  name: 'ce-tam-users'
  properties: {
    azureFileShareName: 'tam-users'
    friendlyName: 'tam-users'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_z_drive_ce_tam_z_drive 'Microsoft.StorageSync/storageSyncServices/syncGroups/cloudEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_z_drive
  name: 'ce-tam-z-drive'
  properties: {
    azureFileShareName: 'tam-z-drive'
    friendlyName: 'tam-z-drive'
    storageAccountResourceId: sapikeelecfiles4c4e73515.id
    storageAccountTenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_cre_shares_crev_file02 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_cre_shares
  name: 'crev-file02'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'CREV-FILE02.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '1ac66601-9794-4d37-b8f5-58367bec6d33'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_ftw_files_ftwv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_ftw_files
  name: 'ftwv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'FTWV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares\\Files'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '1756e5ba-dad4-4af6-86ab-0d55ccba2ee2'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_mga_dr_mgav_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_mga_dr
  name: 'mgav-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'MGAV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\DR'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '2655209f-4013-4e84-b0a5-7d75ea961630'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_mga_install_mgav_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_mga_install
  name: 'mgav-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'MGAV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'd:\\install'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '2655209f-4013-4e84-b0a5-7d75ea961630'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_mga_msi_mgav_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_mga_msi
  name: 'mgav-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'MGAV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\MSI'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '2655209f-4013-4e84-b0a5-7d75ea961630'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_mga_pp_mgav_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_mga_pp
  name: 'mgav-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'MGAV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\pp'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '2655209f-4013-4e84-b0a5-7d75ea961630'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_mga_shares_mgav_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_mga_shares
  name: 'mgav-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'MGAV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'D:\\Shares'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '2655209f-4013-4e84-b0a5-7d75ea961630'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_archive_tamv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_archive
  name: 'tamv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'TAMV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'F:\\archive'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '84f68b26-3670-468b-84f5-a29228d34272'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_company_tamv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_company
  name: 'tamv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'TAMV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'F:\\Company'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '84f68b26-3670-468b-84f5-a29228d34272'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_dom_tamv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_dom
  name: 'tamv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'TAMV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'F:\\dom'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '84f68b26-3670-468b-84f5-a29228d34272'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_ftp_site_8aa5b8e9_7eec_48f8_b460_c52940bae470 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_ftp_site
  name: '8aa5b8e9-7eec-48f8-b460-c52940bae470'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'TAMV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'F:\\FTP Site'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '84f68b26-3670-468b-84f5-a29228d34272'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_misc_files_tamv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_misc_files
  name: 'tamv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'TAMV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'F:\\misc_files'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '84f68b26-3670-468b-84f5-a29228d34272'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_pec_tamv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_pec
  name: 'tamv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'TAMV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'F:\\pec'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '84f68b26-3670-468b-84f5-a29228d34272'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_project_tamv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_project
  name: 'tamv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'TAMV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'F:\\Project'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '84f68b26-3670-468b-84f5-a29228d34272'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_scans_tamv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_scans
  name: 'tamv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'TAMV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'F:\\SCANS'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '84f68b26-3670-468b-84f5-a29228d34272'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_standards_tamv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_standards
  name: 'tamv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'TAMV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'F:\\Standards'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '84f68b26-3670-468b-84f5-a29228d34272'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_tampavicky_tamv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_tampavicky
  name: 'tamv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'TAMV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'F:\\Shares\\TampaVicky'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '84f68b26-3670-468b-84f5-a29228d34272'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_users_tamv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_users
  name: 'tamv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'TAMV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'F:\\users'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '84f68b26-3670-468b-84f5-a29228d34272'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

resource afs_electric_sg_tam_z_drive_tamv_file01 'Microsoft.StorageSync/storageSyncServices/syncGroups/serverEndpoints@2022-09-01' = {
  parent: afs_electric_sg_tam_z_drive
  name: 'tamv-file01'
  properties: {
    cloudTiering: 'Off'
    friendlyName: 'TAMV-FILE01.pike.com'
    initialDownloadPolicy: 'NamespaceThenModifiedFiles'
    initialUploadPolicy: 'Merge'
    localCacheMode: 'UpdateLocallyCachedFiles'
    serverLocalPath: 'F:\\trserver\\Z-DRIVE'
    serverResourceId: resourceId(
      'Microsoft.StorageSync/storageSyncServices/registeredServers',
      'afs-electric',
      '84f68b26-3670-468b-84f5-a29228d34272'
    )
    volumeFreeSpacePercent: 20
  }
  dependsOn: [
    afs_electric
  ]
}

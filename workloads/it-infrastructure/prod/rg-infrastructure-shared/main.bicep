// workloads/it-infrastructure/prod/rg-infrastructure-shared/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-infrastructure-shared' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (2); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Network/publicIPAddresses properties.natGateway
//   1  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (12 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   10  inline-duplicate: also declared inline in its parent; the inline form is kept
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource nsg_vnet_it_infrastructure_default 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'nsg-vnet-it-infrastructure-default'
  properties: {
    securityRules: []
  }
}

resource rt_vnet_it_infra 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'eastus'
  name: 'rt-vnet-it-infra'
  properties: {
    disableBgpRoutePropagation: true
    routes: [
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-vnet-it-infra', 'hub-firewall')
        name: 'hub-firewall'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
    ]
  }
}

resource pikeimagessa 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'pikeimagessa'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: true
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
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    publicNetworkAccess: 'Enabled'
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource infrastructure_ngw 'Microsoft.Network/natGateways@2025-07-01' = {
  location: 'eastus'
  name: 'infrastructure-ngw'
  properties: {
    idleTimeoutInMinutes: 4
    publicIpAddresses: [
      {
        id: infrastructure_ngw_pip.id
      }
    ]
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource pe_ftknox_blob 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-ftknox-blob'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'pe-ftknox-blob-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/manualPrivateLinkServiceConnections',
          'pe-ftknox-blob',
          'pe-ftknox-blob'
        )
        name: 'pe-ftknox-blob'
        properties: {
          groupIds: [
            'blob'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            status: 'Approved'
          }
          privateLinkServiceId: '/subscriptions/a4f4fc11-e125-4337-b2b4-7b593c105d67/resourceGroups/helios-production-fortknox-rg-01/providers/Microsoft.Storage/storageAccounts/e86d142533aa40b178164d2f'
        }
      }
    ]
    privateLinkServiceConnections: []
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-it-infrastructure', 'storageAccounts')
    }
  }
  dependsOn: []
}

resource pe_ftknox_kv 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-ftknox-kv'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'pe-ftknox-kv-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/manualPrivateLinkServiceConnections',
          'pe-ftknox-kv',
          'pe-ftknox-kv'
        )
        name: 'pe-ftknox-kv'
        properties: {
          groupIds: [
            'vault'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'COSDN-58441'
            status: 'Approved'
          }
          privateLinkServiceId: '/subscriptions/a4f4fc11-e125-4337-b2b4-7b593c105d67/resourceGroups/helios-production-fortknox-rg-01/providers/Microsoft.KeyVault/vaults/vault-1u0z7fwjn2mpmtyq4w'
        }
      }
    ]
    privateLinkServiceConnections: []
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-it-infrastructure', 'storageAccounts')
    }
  }
  dependsOn: []
}

resource pe_ftknox_blob_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_ftknox_blob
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

resource pe_ftknox_kv_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_ftknox_kv
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink_vaultcore_azure_net'
        properties: {
          privateDnsZoneId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vnet-devtest-edw/providers/Microsoft.Network/privateDnsZones/privatelink.vaultcore.azure.net'
        }
      }
    ]
  }
}

resource infrastructure_ngw_pip 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'infrastructure-ngw-pip'
  properties: {
    ddosSettings: {
      protectionMode: 'VirtualNetworkInherited'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '52.186.123.141'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  dependsOn: []
}

resource pikeimagessa_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikeimagessa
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

resource Microsoft_Storage_storageAccounts_fileServices_pikeimagessa_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikeimagessa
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

resource pikeimagessa_default_itdesktopbackground 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeimagessa_default
  name: 'itdesktopbackground'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Blob'
  }
  dependsOn: [
    pikeimagessa
  ]
}

resource vnet_it_infrastructure 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-it-infrastructure'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.0.0/27'
        '10.240.0.32/27'
        '10.240.0.64/27'
        '10.240.0.96/27'
        '10.240.2.0/27'
      ]
    }
    dhcpOptions: {
      dnsServers: [
        '10.240.255.4'
      ]
    }
    enableDdosProtection: false
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-it-infrastructure', 'default')
        name: 'default'
        properties: {
          addressPrefix: '10.240.0.0/27'
          delegations: []
          natGateway: {
            id: infrastructure_ngw.id
          }
          networkSecurityGroup: {
            id: nsg_vnet_it_infrastructure_default.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_vnet_it_infra.id
          }
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-it-infrastructure', 'storageAccounts')
        name: 'storageAccounts'
        properties: {
          addressPrefix: '10.240.0.32/28'
          delegations: []
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-it-infrastructure', 'snet-license')
        name: 'snet-license'
        properties: {
          addressPrefix: '10.240.0.64/27'
          defaultOutboundAccess: false
          delegations: []
          networkSecurityGroup: {
            id: nsg_vnet_it_infrastructure_default.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_vnet_it_infra.id
          }
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-it-infrastructure', 'snet-identity')
        name: 'snet-identity'
        properties: {
          addressPrefix: '10.240.0.48/28'
          defaultOutboundAccess: false
          delegations: []
          networkSecurityGroup: {
            id: nsg_vnet_it_infrastructure_default.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_vnet_it_infra.id
          }
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-it-infrastructure', 'snet-sql')
        name: 'snet-sql'
        properties: {
          addressPrefix: '10.240.0.96/27'
          defaultOutboundAccess: false
          delegations: []
          networkSecurityGroup: {
            id: nsg_vnet_it_infrastructure_default.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_vnet_it_infra.id
          }
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-it-infrastructure', 'snet-file-print')
        name: 'snet-file-print'
        properties: {
          addressPrefix: '10.240.2.0/27'
          defaultOutboundAccess: false
          delegations: []
          networkSecurityGroup: {
            id: nsg_vnet_it_infrastructure_default.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_vnet_it_infra.id
          }
        }
      }
    ]
    summarizedGatewayPrefixes: {
      addressPrefixes: []
    }
    virtualNetworkPeerings: [
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-it-infrastructure',
          'vnet-it-infrastructure-pike-network'
        )
        name: 'vnet-it-infrastructure-pike-network'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.40.0.0/16'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network'
            resourceGroup: 'Pike-Network-Group'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.40.0.0/16'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-it-infrastructure',
          'it-infrastructure-offshore'
        )
        name: 'it-infrastructure-offshore'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.100.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/f504c438-d687-4ff1-9477-20f902726e3a/resourceGroups/rg-offshore-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-offshore-avd'
            resourceGroup: 'rg-offshore-avd-infrastructure'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.100.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-it-infrastructure', 'hub')
        name: 'hub'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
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

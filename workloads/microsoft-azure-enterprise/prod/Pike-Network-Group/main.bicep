// workloads/microsoft-azure-enterprise/prod/Pike-Network-Group/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Pike-Network-Group' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (63 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  dns-soa: SOA record is created automatically with the zone
//   61  inline-duplicate: also declared inline in its parent; the inline form is kept

resource privatelink_azuresynapse_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.azuresynapse.net'
  properties: {}
}

resource privatelink_blob_core_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.blob.core.windows.net'
  properties: {}
}

resource rt_sql_dmzsqlinstdev 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'eastus'
  name: 'rt-sql-dmzsqlinstdev'
  properties: {
    disableBgpRoutePropagation: false
    routes: [
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_0')
        name: 'SqlManagement_0'
        properties: {
          addressPrefix: '65.55.188.0/24'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_1')
        name: 'SqlManagement_1'
        properties: {
          addressPrefix: '207.68.190.32/27'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_2')
        name: 'SqlManagement_2'
        properties: {
          addressPrefix: '13.106.78.32/27'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_3')
        name: 'SqlManagement_3'
        properties: {
          addressPrefix: '13.106.174.32/27'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_4')
        name: 'SqlManagement_4'
        properties: {
          addressPrefix: '13.106.4.96/27'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_5')
        name: 'SqlManagement_5'
        properties: {
          addressPrefix: '104.214.108.80/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_6')
        name: 'SqlManagement_6'
        properties: {
          addressPrefix: '52.179.184.76/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_7')
        name: 'SqlManagement_7'
        properties: {
          addressPrefix: '52.187.116.202/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_8')
        name: 'SqlManagement_8'
        properties: {
          addressPrefix: '52.177.202.6/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_9')
        name: 'SqlManagement_9'
        properties: {
          addressPrefix: '191.238.6.43/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_10')
        name: 'SqlManagement_10'
        properties: {
          addressPrefix: '40.121.158.30/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_11')
        name: 'SqlManagement_11'
        properties: {
          addressPrefix: '40.79.153.12/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_12')
        name: 'SqlManagement_12'
        properties: {
          addressPrefix: '40.71.10.224/27'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_13')
        name: 'SqlManagement_13'
        properties: {
          addressPrefix: '40.78.226.224/27'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_14')
        name: 'SqlManagement_14'
        properties: {
          addressPrefix: '40.79.154.0/27'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_15')
        name: 'SqlManagement_15'
        properties: {
          addressPrefix: '40.79.154.224/27'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_16')
        name: 'SqlManagement_16'
        properties: {
          addressPrefix: '13.64.155.40/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_17')
        name: 'SqlManagement_17'
        properties: {
          addressPrefix: '40.71.215.148/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_18')
        name: 'SqlManagement_18'
        properties: {
          addressPrefix: '23.96.103.225/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-sql-dmzsqlinstdev', 'SqlManagement_19')
        name: 'SqlManagement_19'
        properties: {
          addressPrefix: '52.170.92.194/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rt-sql-dmzsqlinstdev',
          'Microsoft.Sql-managedInstances_UseOnly_subnet-10-40-160-0-21-to-vnetlocal'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_subnet-10-40-160-0-21-to-vnetlocal'
        properties: {
          addressPrefix: '10.40.160.0/21'
          nextHopType: 'VnetLocal'
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rt-sql-dmzsqlinstdev',
          'Microsoft.Sql-managedInstances_UseOnly_mi-AzureActiveDirectory'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-AzureActiveDirectory'
        properties: {
          addressPrefix: 'AzureActiveDirectory'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rt-sql-dmzsqlinstdev',
          'Microsoft.Sql-managedInstances_UseOnly_mi-Storage.eastus'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-Storage.eastus'
        properties: {
          addressPrefix: 'Storage.eastus'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rt-sql-dmzsqlinstdev',
          'Microsoft.Sql-managedInstances_UseOnly_mi-Storage.westus'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-Storage.westus'
        properties: {
          addressPrefix: 'Storage.westus'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rt-sql-dmzsqlinstdev',
          'Microsoft.Sql-managedInstances_UseOnly_mi-OneDsCollector'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-OneDsCollector'
        properties: {
          addressPrefix: 'OneDsCollector'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rt-sql-dmzsqlinstdev',
          'Microsoft.Sql-managedInstances_UseOnly_optional-AzureCloud.eastus'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_optional-AzureCloud.eastus'
        properties: {
          addressPrefix: 'AzureCloud.eastus'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rt-sql-dmzsqlinstdev',
          'Microsoft.Sql-managedInstances_UseOnly_optional-AzureCloud.westus'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_optional-AzureCloud.westus'
        properties: {
          addressPrefix: 'AzureCloud.westus'
          nextHopType: 'Internet'
        }
      }
    ]
  }
}

resource VirtualClusterd4145660_78f3_4583_83e9_47e69dda9d7c 'Microsoft.Sql/virtualClusters@2025-02-01-preview' = {
  location: 'eastus'
  name: 'VirtualClusterd4145660-78f3-4583-83e9-47e69dda9d7c'
  properties: {
    version: '2.0'
  }
}

resource conn_pikenetwork_flex_atl3 'Microsoft.Network/connections@2025-07-01' = {
  location: 'eastus'
  name: 'conn-pikenetwork-flex-atl3'
  properties: {
    authenticationType: 'PSK'
    authorizationKey: '*****************'
    connectionMode: 'Default'
    connectionType: 'ExpressRoute'
    dpdTimeoutSeconds: 0
    enableBgp: false
    enablePrivateLinkFastPath: false
    expressRouteGatewayBypass: false
    gatewayCustomBgpIpAddresses: []
    ipsecPolicies: []
    peer: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/expressRouteCircuits/er-flex-atl3'
      resourceGroup: 'rg-hub-network'
    }
    routingConfiguration: {}
    routingWeight: 0
    trafficSelectorPolicies: []
    tunnelProperties: []
    useLocalAzureIpAddress: false
    usePolicyBasedTrafficSelectors: false
    virtualNetworkGateway1: {
      id: vng_pikenetwork_expressroute.id
      properties: {}
    }
  }
}

resource conn_pikenetwork_flex_clt4 'Microsoft.Network/connections@2025-07-01' = {
  location: 'eastus'
  name: 'conn-pikenetwork-flex-clt4'
  properties: {
    authenticationType: 'PSK'
    authorizationKey: '*****************'
    connectionMode: 'Default'
    connectionType: 'ExpressRoute'
    dpdTimeoutSeconds: 0
    enableBgp: false
    enablePrivateLinkFastPath: false
    expressRouteGatewayBypass: false
    gatewayCustomBgpIpAddresses: []
    ipsecPolicies: []
    peer: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/expressRouteCircuits/er-flex-clt4'
      resourceGroup: 'rg-hub-network'
    }
    routingConfiguration: {}
    routingWeight: 0
    trafficSelectorPolicies: []
    tunnelProperties: []
    useLocalAzureIpAddress: false
    usePolicyBasedTrafficSelectors: false
    virtualNetworkGateway1: {
      id: vng_pikenetwork_expressroute.id
      properties: {}
    }
  }
}

resource privatelink_azuresynapse_net_edwqa_web 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_azuresynapse_net
  name: 'edwqa-web'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.35.10'
      }
    ]
    ttl: 10
  }
}

resource privatelink_blob_core_windows_net_e86d142533aa40b178164d2f 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  name: 'e86d142533aa40b178164d2f'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.0.39'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-ftknox-blob with resource guid d363e588-2d27-4298-8287-112844268c91'
    }
    ttl: 10
  }
}

resource privatelink_blob_core_windows_net_imagevmstorage 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  name: 'imagevmstorage'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.43.5'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_blob_core_windows_net_liftandshiftprojstagusa 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  name: 'liftandshiftprojstagusa'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.253.14'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-liftandshiftprojstagusa-blob with resource guid ea0b10a4-dc59-4a53-8148-b30f16aa6c57'
    }
    ttl: 10
  }
}

resource privatelink_blob_core_windows_net_pestedwqablob 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  name: 'pestedwqablob'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.35.5'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_blob_core_windows_net_pikedfsaeastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  name: 'pikedfsaeastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.0.37'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pike-dfsaeastus-blob-hub-pe with resource guid bda520f7-05fa-4535-80a3-9f3b6d5d85cc'
    }
    ttl: 10
  }
}

resource privatelink_blob_core_windows_net_pikedmzsqldevwitness 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  name: 'pikedmzsqldevwitness'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.0.36'
      }
    ]
    metadata: {
      creator: 'created by private endpoint dmzsqldevcloudwintess-blob-pe with resource guid 8d1ac586-7b2f-4dfd-9d84-bcebe330a537'
    }
    ttl: 10
  }
}

resource privatelink_blob_core_windows_net_pikeedwdevteststorage 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  name: 'pikeedwdevteststorage'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.32.4'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_blob_core_windows_net_projliftandshift3806usa 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  name: 'projliftandshift3806usa'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.253.5'
      }
    ]
    metadata: {
      creator: 'created by private endpoint projliftandshift3806usa2009pe with resource guid 0b0c3275-a416-4002-89b8-94fb8e5520e0'
    }
    ttl: 10
  }
}

resource privatelink_blob_core_windows_net_saavdsqa 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  name: 'saavdsqa'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.40.28.9'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_blob_core_windows_net_stedwprodeastus01 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  name: 'stedwprodeastus01'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.42.4'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_blob_core_windows_net_stedwqaeastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  name: 'stedwqaeastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.35.4'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_blob_core_windows_net_stedwuateast001 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  name: 'stedwuateast001'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.40.4'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_azuresynapse_net_hub 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_azuresynapse_net
  location: 'global'
  name: 'hub'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource privatelink_blob_core_windows_net_hub 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  location: 'global'
  name: 'hub'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource e41f87a2_mi_081bd33b_6183_4013_8065_e4ee9632a0d9 'Microsoft.Network/serviceEndpointPolicies@2025-07-01' = {
  kind: 'Internal'
  location: 'eastus'
  name: '_e41f87a2_mi_081bd33b-6183-4013-8065-e4ee9632a0d9'
  properties: {
    contextualServiceEndpointPolicies: [
      {
        id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','Pike-Network','DMZ-Data-UAT')}/contextualServiceEndpointPolicies/ManagedInstanceContextualPolicy'
      }
    ]
    serviceAlias: '/services/Azure/ManagedInstance'
    serviceEndpointPolicyDefinitions: []
  }
  dependsOn: []
}

resource e41f87a2_mi_081bd33b_6183_4013_8065_e4ee9632a0d9_ManagedInstanceStorageResources 'Microsoft.Network/serviceEndpointPolicies/serviceEndpointPolicyDefinitions@2025-07-01' = {
  parent: e41f87a2_mi_081bd33b_6183_4013_8065_e4ee9632a0d9
  name: 'ManagedInstanceStorageResources'
  properties: {
    service: 'Microsoft.Storage'
    serviceResources: [
      '/subscriptions/b4182e7a-2dc1-4908-be94-234cc0f7bdad/resourceGroups/Default-Storage-EastUS/providers/Microsoft.Storage/storageAccounts/wasdprodeus1aprsmi14324'
      '/subscriptions/2bef053e-b6bb-448b-9082-0cd57b7bf35a/resourceGroups/Default-Storage-EastUS/providers/Microsoft.Storage/storageAccounts/wasdprodeus1abakmi15093'
      '/subscriptions/fa69b8f2-dd51-4355-8098-257411ce88f7/resourceGroups/Default-Storage-EastUS/providers/Microsoft.Storage/storageAccounts/wasdprodeus1atlmmi14971'
    ]
  }
}

resource vng_pikenetwork_expressroute 'Microsoft.Network/virtualNetworkGateways@2025-07-01' = {
  location: 'eastus'
  name: 'vng-pikenetwork-expressroute'
  properties: {
    activeActive: false
    adminState: 'Enabled'
    allowRemoteVnetTraffic: true
    allowVirtualWanTraffic: true
    disableIPSecReplayProtection: false
    enableBgp: false
    enableBgpRouteTranslationForNat: false
    enableHighBandwidthVpnGateway: false
    enablePrivateIpAddress: false
    gatewayType: 'ExpressRoute'
    ipConfigurations: [
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworkGateways/ipConfigurations',
          'vng-pikenetwork-expressroute',
          'default'
        )
        name: 'default'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'GatewaySubnet')
          }
        }
      }
    ]
    natRules: []
    sku: {
      name: 'ErGw1AZ'
      tier: 'ErGw1AZ'
    }
    virtualNetworkGatewayMigrationStatus: {
      phase: 'None'
      state: 'None'
    }
    virtualNetworkGatewayPolicyGroups: []
    vpnGatewayGeneration: 'None'
    vpnType: 'PolicyBased'
  }
  tags: {
    CreatedBy: 'GatewaySKUMigration'
  }
  dependsOn: []
}

resource Pike_Network 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'Pike-Network'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.40.0.0/16'
      ]
    }
    dhcpOptions: {
      dnsServers: [
        '10.240.252.4'
        '10.240.252.5'
        '10.50.10.10'
      ]
    }
    enableDdosProtection: false
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'Production')
        name: 'Production'
        properties: {
          addressPrefix: '10.40.8.0/21'
          delegations: []
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
            resourceGroup: 'NSG-Production'
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'GatewaySubnet')
        name: 'GatewaySubnet'
        properties: {
          addressPrefix: '10.40.6.0/27'
          delegations: []
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'SQLStage')
        name: 'SQLStage'
        properties: {
          addressPrefix: '10.40.4.0/24'
          delegations: []
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-SQL-Staging/providers/Microsoft.Network/networkSecurityGroups/NSG-SQL-Staging'
            resourceGroup: 'NSG-SQL-Staging'
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'SQLProduction')
        name: 'SQLProduction'
        properties: {
          addressPrefix: '10.40.5.0/24'
          delegations: []
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-SQL-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-SQL-Production'
            resourceGroup: 'NSG-SQL-Production'
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'Development')
        name: 'Development'
        properties: {
          addressPrefix: '10.40.16.0/22'
          delegations: []
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
            resourceGroup: 'NSG-Development'
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'Stage')
        name: 'Stage'
        properties: {
          addressPrefix: '10.40.20.0/22'
          delegations: []
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Stage/providers/Microsoft.Network/networkSecurityGroups/NSG-Stage'
            resourceGroup: 'NSG-Stage'
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'PerimeterDev')
        name: 'PerimeterDev'
        properties: {
          addressPrefix: '10.40.25.0/24'
          delegations: []
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-PerimeterDev/providers/Microsoft.Network/networkSecurityGroups/NSG-PerimeterDev'
            resourceGroup: 'NSG-PerimeterDev'
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'PerimeterStage')
        name: 'PerimeterStage'
        properties: {
          addressPrefix: '10.40.26.0/24'
          delegations: []
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-PerimeterStage/providers/Microsoft.Network/networkSecurityGroups/NSG-PerimeterStage'
            resourceGroup: 'NSG-PerimeterStage'
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'Perimeter1')
        name: 'Perimeter1'
        properties: {
          addressPrefix: '10.40.0.0/24'
          delegations: []
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'DMZ-Data')
        name: 'DMZ-Data'
        properties: {
          addressPrefix: '10.40.88.0/21'
          delegations: []
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Production/providers/Microsoft.Network/networkSecurityGroups/NSG-DMZ-PROD'
            resourceGroup: 'Production'
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'DMZ-App-Dev')
        name: 'DMZ-App-Dev'
        properties: {
          addressPrefix: '10.40.208.0/21'
          delegations: []
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Development/providers/Microsoft.Network/networkSecurityGroups/NSG-DMZ-DEV'
            resourceGroup: 'Development'
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'DMZ-Data-Dev')
        name: 'DMZ-Data-Dev'
        properties: {
          addressPrefix: '10.40.232.0/21'
          delegations: []
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Development/providers/Microsoft.Network/networkSecurityGroups/NSG-DMZ-DEV'
            resourceGroup: 'Development'
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'DMZ-App-UAT')
        name: 'DMZ-App-UAT'
        properties: {
          addressPrefix: '10.40.136.0/21'
          delegations: []
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/UAT/providers/Microsoft.Network/networkSecurityGroups/NSG-DMZ-UAT'
            resourceGroup: 'UAT'
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'Dev')
        name: 'Dev'
        properties: {
          addressPrefix: '10.40.184.0/21'
          delegations: []
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Production/providers/Microsoft.Network/networkSecurityGroups/NSG-LAN'
            resourceGroup: 'Production'
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'UAT')
        name: 'UAT'
        properties: {
          addressPrefix: '10.40.112.0/21'
          delegations: []
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Production/providers/Microsoft.Network/networkSecurityGroups/NSG-LAN'
            resourceGroup: 'Production'
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'Prod')
        name: 'Prod'
        properties: {
          addressPrefix: '10.40.40.0/21'
          delegations: []
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Production/providers/Microsoft.Network/networkSecurityGroups/NSG-LAN'
            resourceGroup: 'Production'
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'Pike-AVDS-svnet')
        name: 'Pike-AVDS-svnet'
        properties: {
          addressPrefix: '10.40.28.0/22'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'PikeStormSNET')
        name: 'PikeStormSNET'
        properties: {
          addressPrefix: '10.40.7.0/24'
          delegations: []
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-PerimeterProd/providers/Microsoft.Network/networkSecurityGroups/NSG-PerimeterProd'
            resourceGroup: 'NSG-PerimeterProd'
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'PikeStormSNETv2')
        name: 'PikeStormSNETv2'
        properties: {
          addressPrefix: '10.40.24.0/24'
          delegations: []
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-PerimeterProd/providers/Microsoft.Network/networkSecurityGroups/NSG-PikeStorm'
            resourceGroup: 'NSG-PerimeterProd'
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'DMZ-Data-UAT')
        name: 'DMZ-Data-UAT'
        properties: {
          addressPrefix: '10.40.160.0/21'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','Pike-Network','DMZ-Data-UAT')}/delegations/dlg-sql-dmzsqlinstdev'
              name: 'dlg-sql-dmzsqlinstdev'
              properties: {
                serviceName: 'Microsoft.Sql/managedInstances'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/UAT/providers/Microsoft.Network/networkSecurityGroups/NSG-DMZ-UAT'
            resourceGroup: 'UAT'
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_sql_dmzsqlinstdev.id
          }
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'DNSResolver')
        name: 'DNSResolver'
        properties: {
          addressPrefix: '10.40.6.32/28'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','Pike-Network','DNSResolver')}/delegations/Microsoft.Network.dnsResolvers'
              name: 'Microsoft.Network.dnsResolvers'
              properties: {
                serviceName: 'Microsoft.Network/dnsResolvers'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'DNSResolverOutbound')
        name: 'DNSResolverOutbound'
        properties: {
          addressPrefix: '10.40.6.48/28'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','Pike-Network','DNSResolverOutbound')}/delegations/Microsoft.Network.dnsResolvers'
              name: 'Microsoft.Network.dnsResolvers'
              properties: {
                serviceName: 'Microsoft.Network/dnsResolvers'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'DMZ-App')
        name: 'DMZ-App'
        properties: {
          addressPrefix: '10.40.64.0/21'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','Pike-Network','DMZ-App')}/delegations/delegation'
              name: 'delegation'
              properties: {
                serviceName: 'Microsoft.Web/serverfarms'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Production/providers/Microsoft.Network/networkSecurityGroups/NSG-DMZ-PROD'
            resourceGroup: 'Production'
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'DataGateways')
        name: 'DataGateways'
        properties: {
          addressPrefix: '10.40.27.0/26'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','Pike-Network','DataGateways')}/delegations/Microsoft.PowerPlatform.vnetaccesslinks'
              name: 'Microsoft.PowerPlatform.vnetaccesslinks'
              properties: {
                serviceName: 'Microsoft.PowerPlatform/vnetaccesslinks'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: []
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'PerimeterProd')
        name: 'PerimeterProd'
        properties: {
          addressPrefix: '10.40.1.0/24'
          delegations: []
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-PerimeterProd/providers/Microsoft.Network/networkSecurityGroups/NSG-PerimeterProd'
            resourceGroup: 'NSG-PerimeterProd'
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Pike-Network', 'DMZ')
        name: 'DMZ'
        properties: {
          addressPrefix: '10.40.2.0/23'
          delegations: []
          networkSecurityGroup: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-DMZ1/providers/Microsoft.Network/networkSecurityGroups/NSG-DMZ1'
            resourceGroup: 'NSG-DMZ1'
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
            {
              locations: [
                'eastus'
              ]
              service: 'Microsoft.Sql'
            }
          ]
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'Pike-Network',
          'pike-network-to-edwdevsqlmi'
        )
        name: 'pike-network-to-edwdevsqlmi'
        properties: {
          allowForwardedTraffic: true
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Disconnected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.0.64.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/edw-sql-mi/providers/Microsoft.Network/virtualNetworks/vnet-edwdevsqlmi'
            resourceGroup: 'edw-sql-mi'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.0.64.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'Pike-Network',
          'Pike-Network-vnet-edwsqlmiqa'
        )
        name: 'Pike-Network-vnet-edwsqlmiqa'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Disconnected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.0.65.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edwsqlmiqa/providers/Microsoft.Network/virtualNetworks/vnet-edwsqlmiqa'
            resourceGroup: 'rg-edwsqlmiqa'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.0.65.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'Pike-Network',
          'Pike-Network-vnet-edwsqlmiuat'
        )
        name: 'Pike-Network-vnet-edwsqlmiuat'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Disconnected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.0.66.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edwsqlmiuat/providers/Microsoft.Network/virtualNetworks/vnet-edwsqlmiuat'
            resourceGroup: 'rg-edwsqlmiuat'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.0.66.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'Pike-Network',
          'pike-network-vnet-it-infrastructure'
        )
        name: 'pike-network-vnet-it-infrastructure'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.0.0/27'
              '10.240.0.32/27'
              '10.240.0.64/27'
              '10.240.0.96/27'
              '10.240.2.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure'
            resourceGroup: 'rg-infrastructure-shared'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.0.0/27'
              '10.240.0.32/27'
              '10.240.0.64/27'
              '10.240.0.96/27'
              '10.240.2.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'Pike-Network',
          'Pike-Network-vnet-edwsqlmiprod'
        )
        name: 'Pike-Network-vnet-edwsqlmiprod'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Disconnected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.0.67.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/edwsqlmiprod/providers/Microsoft.Network/virtualNetworks/vnet-edwsqlmiprod'
            resourceGroup: 'edwsqlmiprod'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.0.67.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'Pike-Network',
          'pike-network-offshore'
        )
        name: 'pike-network-offshore'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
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
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'Pike-Network', 'dynamicslogicapps')
        name: 'dynamicslogicapps'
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
              '10.240.220.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/adb5ae00-1d28-405c-a89e-118ce5fd5d21/resourceGroups/rg-logicapps-synapse/providers/Microsoft.Network/virtualNetworks/vnet-dynamics-la'
            resourceGroup: 'rg-logicapps-synapse'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.220.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'Pike-Network', 'vnet-hub')
        name: 'vnet-hub'
        properties: {
          allowForwardedTraffic: true
          allowGatewayTransit: true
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
          useRemoteGateways: false
        }
      }
    ]
  }
  tags: {
    application: 'Azure Core Monitoring'
  }
}

resource privatelink_azuresynapse_net_virtualnetworklinksynapse 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_azuresynapse_net
  location: 'global'
  name: 'virtualnetworklinksynapse'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: Pike_Network.id
    }
  }
}

resource privatelink_blob_core_windows_net_6jqixufi63y4e 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  location: 'global'
  name: '6jqixufi63y4e'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: Pike_Network.id
    }
  }
}

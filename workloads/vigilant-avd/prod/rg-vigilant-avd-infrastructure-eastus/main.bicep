// workloads/vigilant-avd/prod/rg-vigilant-avd-infrastructure-eastus/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-vigilant-avd-infrastructure-eastus' (0ba0a302-a202-40f5-99d6-88c944033141), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (2); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Network/privateEndpoints properties.privateLinkServiceConnections[].id
//   1  Microsoft.Network/publicIPAddresses properties.natGateway
//
// Curated out of the export (7 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   7  inline-duplicate: also declared inline in its parent; the inline form is kept

resource rt_vigilant_avd_eastus 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'eastus'
  name: 'rt-vigilant-avd-eastus'
  properties: {
    disableBgpRoutePropagation: true
    routes: [
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-vigilant-avd-eastus', 'azfirewall')
        name: 'azfirewall'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-vigilant-avd-eastus', 'localsubnet')
        name: 'localsubnet'
        properties: {
          addressPrefix: '10.240.108.0/24'
          nextHopType: 'VnetLocal'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-vigilant-avd-eastus', 'avdservices')
        name: 'avdservices'
        properties: {
          addressPrefix: 'WindowsVirtualDesktop'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-vigilant-avd-eastus', 'avd-stun-turn-old')
        name: 'avd-stun-turn-old'
        properties: {
          addressPrefix: '20.202.0.0/16'
          nextHopType: 'Internet'
        }
      }
    ]
  }
}

resource savigilantavdeastusftblc 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'FileStorage'
  location: 'eastus'
  name: 'savigilantavdeastusftblc'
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
    name: 'Premium_ZRS'
    tier: 'Premium'
  }
}

resource ngw_vigilant_avd_eastus 'Microsoft.Network/natGateways@2025-07-01' = {
  location: 'eastus'
  name: 'ngw-vigilant-avd-eastus'
  properties: {
    idleTimeoutInMinutes: 4
    publicIpAddresses: [
      {
        id: pip_ngw_vigilant_avd_eastus.id
      }
    ]
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource savigilantavdeastusftblc_privateendpoint_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: savigilantavdeastusftblc_privateendpoint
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

resource pip_ngw_vigilant_avd_eastus 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'pip-ngw-vigilant-avd-eastus'
  properties: {
    ddosSettings: {
      protectionMode: 'VirtualNetworkInherited'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '172.191.113.132'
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

resource savigilantavdeastusftblc_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: savigilantavdeastusftblc
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {
        multichannel: {
          enabled: true
        }
      }
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Premium_ZRS'
    tier: 'Premium'
  }
}

resource savigilantavdeastusftblc_savigilantavdeastusftblc_b98c1aa9_2c27_4add_a27b_88920b9e90a0 'Microsoft.Storage/storageAccounts/privateEndpointConnections@2026-04-01' = {
  parent: savigilantavdeastusftblc
  name: 'savigilantavdeastusftblc.b98c1aa9-2c27-4add-a27b-88920b9e90a0'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionRequired: 'None'
      description: 'Auto-Approved'
      status: 'Approved'
    }
  }
}

resource savigilantavdeastusftblc_privateendpoint 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'savigilantavdeastusftblc-privateendpoint'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'savigilantavdeastusftblc-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        name: 'savigilantavdeastusftblc-privateendpoint'
        properties: {
          groupIds: [
            'file'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-Approved'
            status: 'Approved'
          }
          privateLinkServiceId: savigilantavdeastusftblc.id
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-vigilant-avd-eastus', 'storage')
    }
  }
}

resource vnet_vigilant_avd_eastus 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-vigilant-avd-eastus'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.108.0/24'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-vigilant-avd-eastus', 'storage')
        name: 'storage'
        properties: {
          addressPrefix: '10.240.108.248/29'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-vigilant-avd-eastus', 'hosts')
        name: 'hosts'
        properties: {
          addressPrefix: '10.240.108.0/25'
          delegations: []
          natGateway: {
            id: ngw_vigilant_avd_eastus.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_vigilant_avd_eastus.id
          }
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-vigilant-avd-eastus',
          'vnet-vigilant-avd-eastus-to-hub'
        )
        name: 'vnet-vigilant-avd-eastus-to-hub'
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

resource savigilantavdeastusftblc_default_fsl_profile 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: savigilantavdeastusftblc_default
  name: 'fsl-profile'
  properties: {
    accessTier: 'Premium'
    enabledProtocols: 'SMB'
    fileSharePaidBursting: {
      paidBurstingEnabled: false
    }
    shareQuota: 512
  }
  dependsOn: [
    savigilantavdeastusftblc
  ]
}

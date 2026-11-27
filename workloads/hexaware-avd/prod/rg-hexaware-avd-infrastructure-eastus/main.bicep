// workloads/hexaware-avd/prod/rg-hexaware-avd-infrastructure-eastus/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-hexaware-avd-infrastructure-eastus' (9e9fee84-0d2e-418e-b70d-44b491a4ee7b), in mode: adoption. Exports are a starting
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

resource rt_hexaware_avd_eastus 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'eastus'
  name: 'rt-hexaware-avd-eastus'
  properties: {
    disableBgpRoutePropagation: true
    routes: [
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hexaware-avd-eastus', 'azfirewall')
        name: 'azfirewall'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hexaware-avd-eastus', 'localsubnet')
        name: 'localsubnet'
        properties: {
          addressPrefix: '10.240.104.0/24'
          nextHopType: 'VnetLocal'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hexaware-avd-eastus', 'avdservices')
        name: 'avdservices'
        properties: {
          addressPrefix: 'WindowsVirtualDesktop'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hexaware-avd-eastus', 'avd-stun-turn-old')
        name: 'avd-stun-turn-old'
        properties: {
          addressPrefix: '20.202.0.0/16'
          nextHopType: 'Internet'
        }
      }
    ]
  }
}

resource sahexawareavdeastusjib7s 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'FileStorage'
  location: 'eastus'
  name: 'sahexawareavdeastusjib7s'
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

resource ngw_hexaware_avd_eastus 'Microsoft.Network/natGateways@2025-07-01' = {
  location: 'eastus'
  name: 'ngw-hexaware-avd-eastus'
  properties: {
    idleTimeoutInMinutes: 4
    publicIpAddresses: [
      {
        id: pip_ngw_hexaware_avd_eastus.id
      }
    ]
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource sahexawareavdeastusjib7s_privateendpoint_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: sahexawareavdeastusjib7s_privateendpoint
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

resource pip_ngw_hexaware_avd_eastus 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'pip-ngw-hexaware-avd-eastus'
  properties: {
    ddosSettings: {
      protectionMode: 'VirtualNetworkInherited'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '20.169.152.22'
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

resource sahexawareavdeastusjib7s_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sahexawareavdeastusjib7s
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {
        authenticationMethods: 'NTLMv2;Kerberos;'
        channelEncryption: 'AES-128-CCM;AES-128-GCM;AES-256-GCM;'
        kerberosTicketEncryption: 'RC4-HMAC;AES-256;'
        multichannel: {
          enabled: true
        }
        versions: 'SMB2.1;SMB3.0;SMB3.1.1;'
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

resource sahexawareavdeastusjib7s_sahexawareavdeastusjib7s_9ea0bb63_f582_408f_8626_4cd127cabb7e 'Microsoft.Storage/storageAccounts/privateEndpointConnections@2026-04-01' = {
  parent: sahexawareavdeastusjib7s
  name: 'sahexawareavdeastusjib7s.9ea0bb63-f582-408f-8626-4cd127cabb7e'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionRequired: 'None'
      description: 'Auto-Approved'
      status: 'Approved'
    }
  }
}

resource sahexawareavdeastusjib7s_privateendpoint 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'sahexawareavdeastusjib7s-privateendpoint'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'sahexawareavdeastusjib7s-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        name: 'sahexawareavdeastusjib7s-privateendpoint'
        properties: {
          groupIds: [
            'file'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-Approved'
            status: 'Approved'
          }
          privateLinkServiceId: sahexawareavdeastusjib7s.id
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-hexaware-avd-eastus', 'storage')
    }
  }
}

resource vnet_hexaware_avd_eastus 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-hexaware-avd-eastus'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.104.0/24'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-hexaware-avd-eastus', 'hosts')
        name: 'hosts'
        properties: {
          addressPrefix: '10.240.104.0/25'
          delegations: []
          natGateway: {
            id: ngw_hexaware_avd_eastus.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_hexaware_avd_eastus.id
          }
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-hexaware-avd-eastus', 'storage')
        name: 'storage'
        properties: {
          addressPrefix: '10.240.104.248/29'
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
          'vnet-hexaware-avd-eastus',
          'vnet-hexaware-avd-eastus-to-hub'
        )
        name: 'vnet-hexaware-avd-eastus-to-hub'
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

resource sahexawareavdeastusjib7s_default_fsl_profile 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sahexawareavdeastusjib7s_default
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
    sahexawareavdeastusjib7s
  ]
}

// workloads/hexaware-avd/prod/rg-hexaware-avd-infrastructure-centralindia/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-hexaware-avd-infrastructure-centralindia' (9e9fee84-0d2e-418e-b70d-44b491a4ee7b), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (2); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Network/privateEndpoints properties.privateLinkServiceConnections[].id
//   1  Microsoft.Network/publicIPAddresses properties.natGateway
//
// Curated out of the export (8 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   8  inline-duplicate: also declared inline in its parent; the inline form is kept

resource rt_hexaware_avd_centralindia 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'centralindia'
  name: 'rt-hexaware-avd-centralindia'
  properties: {
    disableBgpRoutePropagation: true
    routes: [
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hexaware-avd-centralindia', 'azfirewall')
        name: 'azfirewall'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hexaware-avd-centralindia', 'localsubnet')
        name: 'localsubnet'
        properties: {
          addressPrefix: '10.240.105.0/24'
          nextHopType: 'VnetLocal'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hexaware-avd-centralindia', 'avdservices')
        name: 'avdservices'
        properties: {
          addressPrefix: 'WindowsVirtualDesktop'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hexaware-avd-centralindia', 'avd-stun-turn-old')
        name: 'avd-stun-turn-old'
        properties: {
          addressPrefix: '20.202.0.0/16'
          nextHopType: 'Internet'
        }
      }
    ]
  }
}

resource sahexawareavdcentralindi 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'FileStorage'
  location: 'centralindia'
  name: 'sahexawareavdcentralindi'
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

resource ngw_hexaware_avd_centralindia 'Microsoft.Network/natGateways@2025-07-01' = {
  location: 'centralindia'
  name: 'ngw-hexaware-avd-centralindia'
  properties: {
    idleTimeoutInMinutes: 4
    publicIpAddresses: [
      {
        id: pip_ngw_hexaware_avd_centralindia.id
      }
    ]
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource sahexawareavdcentralindi_privateendpoint_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: sahexawareavdcentralindi_privateendpoint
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

resource pip_ngw_hexaware_avd_centralindia 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'centralindia'
  name: 'pip-ngw-hexaware-avd-centralindia'
  properties: {
    ddosSettings: {
      protectionMode: 'VirtualNetworkInherited'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '74.225.237.198'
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

resource sahexawareavdcentralindi_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sahexawareavdcentralindi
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

resource sahexawareavdcentralindi_sahexawareavdcentralindi_467d4da6_7ef6_4bb0_a114_1f353b073bcf 'Microsoft.Storage/storageAccounts/privateEndpointConnections@2026-04-01' = {
  parent: sahexawareavdcentralindi
  name: 'sahexawareavdcentralindi.467d4da6-7ef6-4bb0-a114-1f353b073bcf'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionRequired: 'None'
      description: 'Auto-Approved'
      status: 'Approved'
    }
  }
}

resource sahexawareavdcentralindi_privateendpoint 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'centralindia'
  name: 'sahexawareavdcentralindi-privateendpoint'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'sahexawareavdcentralindi-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        name: 'sahexawareavdcentralindi-privateendpoint'
        properties: {
          groupIds: [
            'file'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-Approved'
            status: 'Approved'
          }
          privateLinkServiceId: sahexawareavdcentralindi.id
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-hexaware-avd-centralindia', 'storage')
    }
  }
}

resource vnet_hexaware_avd_centralindia 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'centralindia'
  name: 'vnet-hexaware-avd-centralindia'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.105.0/24'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-hexaware-avd-centralindia', 'storage')
        name: 'storage'
        properties: {
          addressPrefix: '10.240.105.248/29'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-hexaware-avd-centralindia', 'hosts')
        name: 'hosts'
        properties: {
          addressPrefix: '10.240.105.0/25'
          delegations: []
          natGateway: {
            id: ngw_hexaware_avd_centralindia.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_hexaware_avd_centralindia.id
          }
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-hexaware-avd-centralindia', 'host')
        name: 'host'
        properties: {
          addressPrefix: '10.240.105.128/26'
          delegations: []
          natGateway: {
            id: ngw_hexaware_avd_centralindia.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_hexaware_avd_centralindia.id
          }
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hexaware-avd-centralindia',
          'vnet-hexaware-avd-centralindia-to-hub'
        )
        name: 'vnet-hexaware-avd-centralindia-to-hub'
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

resource sahexawareavdcentralindi_default_fsl_profile 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: sahexawareavdcentralindi_default
  name: 'fsl-profile'
  properties: {
    accessTier: 'Premium'
    enabledProtocols: 'SMB'
    fileSharePaidBursting: {
      paidBurstingEnabled: false
    }
    shareQuota: 3500
  }
  dependsOn: [
    sahexawareavdcentralindi
  ]
}

// workloads/pike-it-security/prod/rg-itsec-infrastructure/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-itsec-infrastructure' (d6d77122-e24c-4324-872c-ef9856238764), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (9 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   8  inline-duplicate: also declared inline in its parent; the inline form is kept
//   1  secret: secrets never belong in code; values are managed outside Git

resource azuv_sec_pp_lnx_snap 'Microsoft.Compute/snapshots@2026-03-02' = {
  location: 'eastus'
  name: 'azuv-sec-pp-lnx-snap'
  properties: {
    creationData: {
      createOption: 'Copy'
      sourceResourceId: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/RG-ITSEC-INFRASTRUCTURE/providers/Microsoft.Compute/disks/azuv-sec-pp-lnx_OsDisk_1_52a7abc84ba7499ba27bbb24072ced63'
    }
    dataAccessAuthMode: 'None'
    diskSizeGB: 64
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    hyperVGeneration: 'V2'
    incremental: true
    networkAccessPolicy: 'AllowAll'
    osType: 'Linux'
    publicNetworkAccess: 'Enabled'
    securityProfile: {
      securityType: 'TrustedLaunch'
    }
    supportedCapabilities: {
      acceleratedNetwork: true
      architecture: 'x64'
      diskControllerTypes: 'SCSI, NVMe'
    }
    supportsHibernation: true
  }
  sku: {
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource kv_itsec_112a5d1586b4403 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-itsec-112a5d1586b4403'
  properties: {
    accessPolicies: []
    enablePurgeProtection: true
    enableRbacAuthorization: true
    enableSoftDelete: true
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: false
    networkAcls: {
      bypass: 'None'
      defaultAction: 'Deny'
      ipRules: []
      virtualNetworkRules: []
    }
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Disabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kv-itsec-112a5d1586b4403.vault.azure.net/'
  }
}

resource azuv_sec_pp_lnx_nsg 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'azuv-sec-pp-lnx-nsg'
  properties: {
    securityRules: [
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'azuv-sec-pp-lnx-nsg', 'SSH')
        name: 'SSH'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '22'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 300
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'azuv-sec-pp-lnx-nsg', 'HTTPS')
        name: 'HTTPS'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 320
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
  tags: {
    'used by': 'security team'
  }
}

resource rt_itsec 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'eastus'
  name: 'rt-itsec'
  properties: {
    disableBgpRoutePropagation: true
    routes: [
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-itsec', 'fw-hub')
        name: 'fw-hub'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
    ]
  }
}

resource kv_itsec_112a5d1586b4403_kv_itsec_112a5d1586b4403_pe 'Microsoft.KeyVault/vaults/privateEndpointConnections@2026-03-01-preview' = {
  parent: kv_itsec_112a5d1586b4403
  location: 'eastus'
  name: 'kv-itsec-112a5d1586b4403-pe'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionsRequired: 'None'
      status: 'Approved'
    }
  }
}

resource kv_itsec_112a5d1586b4403_pe_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: kv_itsec_112a5d1586b4403_pe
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

resource vnet_itsec 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-itsec'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.10.0/24'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-itsec', 'pe')
        name: 'pe'
        properties: {
          addressPrefixes: [
            '10.240.10.16/28'
          ]
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-itsec', 'default')
        name: 'default'
        properties: {
          addressPrefixes: [
            '10.240.10.128/28'
          ]
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_itsec.id
          }
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-itsec', 'syslog')
        name: 'syslog'
        properties: {
          addressPrefixes: [
            '10.240.10.0/28'
          ]
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_itsec.id
          }
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-itsec', 'normalyze-vm')
        name: 'normalyze-vm'
        properties: {
          addressPrefixes: [
            '10.240.10.192/26'
          ]
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_itsec.id
          }
          serviceEndpoints: [
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.Storage.Global'
            }
          ]
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-itsec', 'vnet-hub')
        name: 'vnet-hub'
        properties: {
          allowForwardedTraffic: true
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
  tags: {
    used_by: 'normalyze-k08ktmn0xvzwptf85v06'
  }
}

resource kv_itsec_112a5d1586b4403_pe 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'kv-itsec-112a5d1586b4403-pe'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'kv-itsec-112a5d1586b4403-pe-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'kv-itsec-112a5d1586b4403-pe',
          'kv-itsec-112a5d1586b4403-pe'
        )
        name: 'kv-itsec-112a5d1586b4403-pe'
        properties: {
          groupIds: [
            'vault'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            status: 'Approved'
          }
          privateLinkServiceId: kv_itsec_112a5d1586b4403.id
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-itsec', 'pe')
    }
  }
}

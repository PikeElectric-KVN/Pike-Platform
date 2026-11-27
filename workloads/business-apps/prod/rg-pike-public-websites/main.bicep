// workloads/business-apps/prod/rg-pike-public-websites/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-pike-public-websites' (87f4a1d8-571b-4676-b2c8-42b7c0d75cf5), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (1); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (12 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   10  inline-duplicate: also declared inline in its parent; the inline form is kept
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource nsg_vnet_pubweb 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'nsg-vnet-pubweb'
  properties: {
    securityRules: [
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-pubweb',
          'AzureLoadBalancer-HTTP'
        )
        name: 'AzureLoadBalancer-HTTP'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '80'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 100
          protocol: 'TCP'
          sourceAddressPrefix: 'AzureLoadBalancer'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-pubweb',
          'AzureLoadBalancer-HTTPS'
        )
        name: 'AzureLoadBalancer-HTTPS'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 110
          protocol: 'TCP'
          sourceAddressPrefix: 'AzureLoadBalancer'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'nsg-vnet-pubweb', 'Allow-HTTP-Inbound')
        name: 'Allow-HTTP-Inbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '80'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1000
          protocol: 'TCP'
          sourceAddressPrefixes: [
            '199.83.128.0/21'
            '198.143.32.0/19'
            '149.126.72.0/21'
            '103.28.248.0/22'
            '45.64.64.0/22'
            '185.11.124.0/22'
            '192.230.64.0/18'
            '107.154.0.0/16'
            '45.60.0.0/16'
            '45.223.0.0/16'
            '131.125.128.0/17'
          ]
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-pubweb',
          'Allow-HTTPS-Inbound'
        )
        name: 'Allow-HTTPS-Inbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1010
          protocol: 'TCP'
          sourceAddressPrefixes: [
            '199.83.128.0/21'
            '198.143.32.0/19'
            '149.126.72.0/21'
            '103.28.248.0/22'
            '45.64.64.0/22'
            '185.11.124.0/22'
            '192.230.64.0/18'
            '107.154.0.0/16'
            '45.60.0.0/16'
            '45.223.0.0/16'
            '131.125.128.0/17'
          ]
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-pubweb',
          'HRCoverSheet.powerllc.com-HTTP'
        )
        name: 'HRCoverSheet.powerllc.com-HTTP'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.240.50.5'
          destinationAddressPrefixes: []
          destinationPortRange: '80'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1020
          protocol: 'TCP'
          sourceAddressPrefix: '10.0.0.0/8'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-pubweb',
          'HRCoverSheet.powerllc.com-HTTPS'
        )
        name: 'HRCoverSheet.powerllc.com-HTTPS'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.240.50.5'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1030
          protocol: 'TCP'
          sourceAddressPrefix: '10.0.0.0/8'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
}

resource pip_lb_pubweb 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'pip-lb-pubweb'
  properties: {
    ddosSettings: {
      protectionMode: 'VirtualNetworkInherited'
    }
    dnsSettings: {
      domainNameLabel: 'pikeweb-az-public'
      domainNameLabelScope: 'TenantReuse'
      fqdn: 'pikeweb-az-public.a2ebejgma0f3ekc6.eastus.sysgen.cloudapp.azure.com'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '20.241.233.112'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  zones: [
    '1'
    '2'
    '3'
  ]
}

resource rt_vnet_pubweb 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'eastus'
  name: 'rt-vnet-pubweb'
  properties: {
    disableBgpRoutePropagation: true
    routes: [
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-vnet-pubweb', 'pike-internal')
        name: 'pike-internal'
        properties: {
          addressPrefix: '10.0.0.0/8'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
    ]
  }
}

resource azuv_pubweb 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'azuv-pubweb'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_E4ads_v5'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: nic_azuv_pubweb.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'azuv-pubweb'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'ImageDefault'
          patchMode: 'AutomaticByOS'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      encryptionAtHost: true
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: false
        vTpmEnabled: false
      }
    }
    storageProfile: {
      dataDisks: [
        {
          caching: 'ReadOnly'
          createOption: 'Empty'
          deleteOption: 'Detach'
          diskSizeGB: 150
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'azuv-pubweb-datadisk1')
            storageAccountType: 'Premium_ZRS'
          }
          name: 'azuv-pubweb-datadisk1'
          toBeDetached: false
        }
        {
          caching: 'None'
          createOption: 'Empty'
          deleteOption: 'Detach'
          diskSizeGB: 100
          lun: 1
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'azuv-pubweb-datadisk2')
            storageAccountType: 'Premium_ZRS'
          }
          name: 'azuv-pubweb-datadisk2'
          toBeDetached: false
        }
        {
          caching: 'None'
          createOption: 'Empty'
          deleteOption: 'Detach'
          diskSizeGB: 512
          lun: 2
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'azuv-pubweb-datadisk3')
            storageAccountType: 'Premium_ZRS'
          }
          name: 'azuv-pubweb-datadisk3'
          toBeDetached: false
        }
      ]
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'sql2025-ws2025'
        publisher: 'MicrosoftSQLServer'
        sku: 'standard-gen2'
        version: '17.0.251108'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Detach'
        diskSizeGB: 128
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'azuv-pubweb_OsDisk_1_655623bfdd1c429186931c34652f51f6')
          storageAccountType: 'Premium_ZRS'
        }
        name: 'azuv-pubweb_OsDisk_1_655623bfdd1c429186931c34652f51f6'
        osType: 'Windows'
      }
    }
  }
}

resource lb_pubweb 'Microsoft.Network/loadBalancers@2025-07-01' = {
  location: 'eastus'
  name: 'lb-pubweb'
  properties: {
    backendAddressPools: [
      {
        id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'lb-pubweb', 'BackendPool')
        name: 'BackendPool'
        properties: {
          loadBalancerBackendAddresses: [
            {
              name: 'rg-pike-public-websites_nic-azuv-pubwebipconfig1'
              properties: {}
            }
          ]
        }
      }
    ]
    frontendIPConfigurations: [
      {
        id: resourceId('Microsoft.Network/loadBalancers/frontendIPConfigurations', 'lb-pubweb', 'LoadBalancerFrontEnd')
        name: 'LoadBalancerFrontEnd'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: pip_lb_pubweb.id
          }
        }
      }
    ]
    inboundNatPools: []
    inboundNatRules: []
    loadBalancingRules: [
      {
        id: resourceId('Microsoft.Network/loadBalancers/loadBalancingRules', 'lb-pubweb', 'HTTPRule')
        name: 'HTTPRule'
        properties: {
          backendAddressPool: {
            id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'lb-pubweb', 'BackendPool')
          }
          backendAddressPools: [
            {
              id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'lb-pubweb', 'BackendPool')
            }
          ]
          backendPort: 80
          allowBackendPortConflict: false
          disableConnectionTracking: false
          disableOutboundSnat: true
          enableConnectionTracking: false
          enableDestinationServiceEndpoint: false
          enableFloatingIP: false
          enableTcpReset: false
          frontendIPConfiguration: {
            id: resourceId(
              'Microsoft.Network/loadBalancers/frontendIPConfigurations',
              'lb-pubweb',
              'LoadBalancerFrontEnd'
            )
          }
          frontendPort: 80
          idleTimeoutInMinutes: 4
          loadDistribution: 'Default'
          probe: {
            id: resourceId('Microsoft.Network/loadBalancers/probes', 'lb-pubweb', 'HttpProbe')
          }
          protocol: 'Tcp'
        }
      }
      {
        id: resourceId('Microsoft.Network/loadBalancers/loadBalancingRules', 'lb-pubweb', 'HTTPSRule')
        name: 'HTTPSRule'
        properties: {
          backendAddressPool: {
            id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'lb-pubweb', 'BackendPool')
          }
          backendAddressPools: [
            {
              id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'lb-pubweb', 'BackendPool')
            }
          ]
          backendPort: 443
          allowBackendPortConflict: false
          disableConnectionTracking: false
          disableOutboundSnat: true
          enableConnectionTracking: false
          enableDestinationServiceEndpoint: false
          enableFloatingIP: false
          enableTcpReset: false
          frontendIPConfiguration: {
            id: resourceId(
              'Microsoft.Network/loadBalancers/frontendIPConfigurations',
              'lb-pubweb',
              'LoadBalancerFrontEnd'
            )
          }
          frontendPort: 443
          idleTimeoutInMinutes: 30
          loadDistribution: 'Default'
          probe: {
            id: resourceId('Microsoft.Network/loadBalancers/probes', 'lb-pubweb', 'HttpsProbe')
          }
          protocol: 'Tcp'
        }
      }
    ]
    outboundRules: [
      {
        id: resourceId('Microsoft.Network/loadBalancers/outboundRules', 'lb-pubweb', 'OutboundDefault')
        name: 'OutboundDefault'
        properties: {
          allocatedOutboundPorts: 21328
          allocationPolicy: {
            onDemandAllocation: false
            portReuse: 'FirstAvailable'
          }
          backendAddressPool: {
            id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'lb-pubweb', 'BackendPool')
          }
          enableTcpReset: true
          frontendIPConfigurations: [
            {
              id: resourceId(
                'Microsoft.Network/loadBalancers/frontendIPConfigurations',
                'lb-pubweb',
                'LoadBalancerFrontEnd'
              )
            }
          ]
          idleTimeoutInMinutes: 15
          protocol: 'All'
        }
      }
    ]
    probes: [
      {
        id: resourceId('Microsoft.Network/loadBalancers/probes', 'lb-pubweb', 'HttpProbe')
        name: 'HttpProbe'
        properties: {
          intervalInSeconds: 15
          noHealthyBackendsBehavior: 'AllProbedDown'
          numberOfProbes: 2
          port: 80
          probeThreshold: 1
          protocol: 'Http'
          requestPath: '/'
        }
      }
      {
        id: resourceId('Microsoft.Network/loadBalancers/probes', 'lb-pubweb', 'HttpsProbe')
        name: 'HttpsProbe'
        properties: {
          intervalInSeconds: 15
          noHealthyBackendsBehavior: 'AllProbedDown'
          numberOfProbes: 2
          port: 443
          probeThreshold: 1
          protocol: 'Https'
          requestPath: '/'
        }
      }
    ]
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource Microsoft_SqlVirtualMachine_sqlVirtualMachines_azuv_pubweb 'Microsoft.SqlVirtualMachine/sqlVirtualMachines@2023-10-01' = {
  location: 'eastus'
  name: 'azuv-pubweb'
  properties: {
    enableAutomaticUpgrade: true
    leastPrivilegeMode: 'NotSet'
    sqlImageOffer: 'SQL2025-WS2025'
    sqlImageSku: 'Standard'
    sqlManagement: 'LightWeight'
    sqlServerLicenseType: 'PAYG'
    virtualMachineResourceId: azuv_pubweb.id
  }
}

resource sapikepubweb6fd4fb7c0a2 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'sapikepubweb6fd4fb7c0a2'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    allowSharedKeyAccess: true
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
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Deny'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: [
        {
          action: 'Allow'
          id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-pubweb', 'hosts')
        }
      ]
    }
    publicNetworkAccess: 'Enabled'
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
  dependsOn: []
}

resource sapikepubweb6fd4fb7c0a2_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sapikepubweb6fd4fb7c0a2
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
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_sapikepubweb6fd4fb7c0a2_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sapikepubweb6fd4fb7c0a2
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {
        encryptionInTransit: {
          required: true
        }
      }
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource nic_azuv_pubweb 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-azuv-pubweb'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: true
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'nic-azuv-pubweb', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          loadBalancerBackendAddressPools: [
            {
              id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'lb-pubweb', 'BackendPool')
            }
          ]
          primary: true
          privateIPAddress: '10.240.50.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-pubweb', 'hosts')
          }
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkInterfaces/ipConfigurations',
          'nic-azuv-pubweb',
          'hrcoversheet-powerllc'
        )
        name: 'hrcoversheet-powerllc'
        properties: {
          primary: false
          privateIPAddress: '10.240.50.5'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-pubweb', 'hosts')
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  dependsOn: []
}

resource vnet_pubweb 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-pubweb'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.50.0/27'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-pubweb', 'hosts')
        name: 'hosts'
        properties: {
          addressPrefix: '10.240.50.0/27'
          delegations: []
          networkSecurityGroup: {
            id: nsg_vnet_pubweb.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_vnet_pubweb.id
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
          ]
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-pubweb', 'hub')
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

resource sapikepubweb6fd4fb7c0a2_default_docs 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sapikepubweb6fd4fb7c0a2_default
  name: 'docs'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sapikepubweb6fd4fb7c0a2
  ]
}

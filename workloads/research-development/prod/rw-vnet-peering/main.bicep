// workloads/research-development/prod/rw-vnet-peering/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rw-vnet-peering' (2fa45aec-148d-4cf7-b03e-5447c5a84162), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (16 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   14  inline-duplicate: also declared inline in its parent; the inline form is kept
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource rwitt_forti_nsg 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'rwitt-forti-nsg'
  properties: {
    securityRules: [
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'rwitt-forti-nsg', 'AllowAllInbound')
        name: 'AllowAllInbound'
        properties: {
          access: 'Allow'
          description: 'Allow all in'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 100
          protocol: '*'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'rwitt-forti-nsg', 'AllowAllOutbound')
        name: 'AllowAllOutbound'
        properties: {
          access: 'Allow'
          description: 'Allow all out'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 105
          protocol: '*'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
  tags: {
    provider: '6EB3B02F-50E5-4A3E-8CB8-2E12925831VM'
    publisher: 'Fortinet'
    template: 'A-Single-VM'
  }
}

resource pip_rwitt_forti_vnet_1_vpn 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'pip-rwitt-forti-vnet-1-vpn'
  properties: {
    ddosSettings: {
      protectionMode: 'VirtualNetworkInherited'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '52.188.9.18'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource rwitt_forti_fgt_pip 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'rwitt-forti-fgt-pip'
  properties: {
    ddosSettings: {
      protectionMode: 'VirtualNetworkInherited'
    }
    dnsSettings: {
      domainNameLabel: 'rwitt-forti-fgt-kle4flvea3yju'
      fqdn: 'rwitt-forti-fgt-kle4flvea3yju.eastus.cloudapp.azure.com'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '20.121.196.172'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  tags: {
    provider: '6EB3B02F-50E5-4A3E-8CB8-2E12925831VM'
    publisher: 'Fortinet'
    template: 'A-Single-VM'
  }
}

resource rt_vnet1 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'eastus'
  name: 'rt-vnet1'
  properties: {
    disableBgpRoutePropagation: false
    routes: [
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-vnet1', 'fw-hub')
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

resource rwitt_forti_routetable_protectedsubnet 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'eastus'
  name: 'rwitt-forti-routetable-protectedsubnet'
  properties: {
    disableBgpRoutePropagation: false
    routes: [
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rwitt-forti-routetable-protectedsubnet',
          'VirtualNetwork'
        )
        name: 'VirtualNetwork'
        properties: {
          addressPrefix: '172.16.4.0/22'
          nextHopIpAddress: '172.16.4.68'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rwitt-forti-routetable-protectedsubnet', 'Subnet')
        name: 'Subnet'
        properties: {
          addressPrefix: '172.16.5.0/24'
          nextHopType: 'VnetLocal'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rwitt-forti-routetable-protectedsubnet', 'Default')
        name: 'Default'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopIpAddress: '172.16.4.68'
          nextHopType: 'VirtualAppliance'
        }
      }
    ]
  }
  tags: {
    provider: '6EB3B02F-50E5-4A3E-8CB8-2E12925831VM'
    publisher: 'Fortinet'
    template: 'A-Single-VM'
  }
}

resource researwvnevm2080613240 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'researwvnevm2080613240'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    encryption: {
      keySource: 'Microsoft.Storage'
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
    minimumTlsVersion: 'TLS1_0'
    networkAcls: {
      bypass: 'None'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_GRS'
    tier: 'Standard'
  }
}

resource rw_test_vm 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  location: 'eastus'
  name: 'rw-test-vm'
  properties: {
    additionalCapabilities: {
      hibernationEnabled: false
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: rw_test_vm656.id
          properties: {
            deleteOption: 'Detach'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'rwitteman'
      allowExtensionOperations: true
      computerName: 'rw-test-vm'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: false
            rebootSetting: 'IfRequired'
          }
          enableHotpatching: true
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    storageProfile: {
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2022-datacenter-azure-edition-hotpatch'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'rw-test-vm_OsDisk_1_f8464c790de844a3970b5decefe27696')
        }
        name: 'rw-test-vm_OsDisk_1_f8464c790de844a3970b5decefe27696'
        osType: 'Windows'
      }
    }
  }
}

resource nic_2012r2 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-2012r2'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'nic-2012r2', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.0.0.5'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet1', 'default')
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  dependsOn: []
}

resource rw_test_vm656 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'rw-test-vm656'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'rw-test-vm656', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.0.0.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet1', 'default')
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  dependsOn: []
}

resource rwitt_forti_vnet 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'rwitt-forti-vnet'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '172.16.0.0/22'
      ]
    }
    enableDdosProtection: false
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'rwitt-forti-vnet', 'externalsubnet')
        name: 'externalsubnet'
        properties: {
          addressPrefix: '172.16.0.0/26'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'rwitt-forti-vnet', 'internalsubnet')
        name: 'internalsubnet'
        properties: {
          addressPrefix: '172.16.0.64/26'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'rwitt-forti-vnet', 'protectedsubnet')
        name: 'protectedsubnet'
        properties: {
          addressPrefix: '172.16.1.0/24'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rwitt_forti_routetable_protectedsubnet.id
          }
        }
      }
    ]
    virtualNetworkPeerings: []
  }
  tags: {
    provider: '6EB3B02F-50E5-4A3E-8CB8-2E12925831VM'
    publisher: 'Fortinet'
    template: 'A-Single-VM'
  }
}

resource rwitt_forti_vnet_1 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'rwitt-forti-vnet-1'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '172.16.4.0/22'
      ]
    }
    enableDdosProtection: false
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'rwitt-forti-vnet-1', 'externalsubnet')
        name: 'externalsubnet'
        properties: {
          addressPrefix: '172.16.4.0/26'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'rwitt-forti-vnet-1', 'internalsubnet')
        name: 'internalsubnet'
        properties: {
          addressPrefix: '172.16.4.64/26'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'rwitt-forti-vnet-1', 'protectedsubnet')
        name: 'protectedsubnet'
        properties: {
          addressPrefix: '172.16.5.0/24'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rwitt_forti_routetable_protectedsubnet.id
          }
        }
      }
    ]
    virtualNetworkPeerings: []
  }
  tags: {
    provider: '6EB3B02F-50E5-4A3E-8CB8-2E12925831VM'
    publisher: 'Fortinet'
    template: 'A-Single-VM'
  }
}

resource vnet1 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet1'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.0.0/16'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet1', 'default')
        name: 'default'
        properties: {
          addressPrefix: '10.0.0.0/24'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_vnet1.id
          }
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet1', 'vnet1-vnet2')
        name: 'vnet1-vnet2'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Initiated'
          peeringSyncLevel: 'RemoteNotInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.10.0.0/16'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/rw-vnet-peering/providers/Microsoft.Network/virtualNetworks/vnet2'
            resourceGroup: 'rw-vnet-peering'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.10.0.0/16'
            ]
          }
          useRemoteGateways: false
        }
      }
    ]
  }
}

resource researwvnevm2080613240_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: researwvnevm2080613240
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
    staticWebsite: {
      enabled: false
    }
  }
  sku: {
    name: 'Standard_GRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_researwvnevm2080613240_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: researwvnevm2080613240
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
    name: 'Standard_GRS'
    tier: 'Standard'
  }
}

resource rwitt_forti_fgt 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'rwitt-forti-fgt'
  plan: {
    name: 'fortinet_fg-vm_payg_2023'
    product: 'fortinet_fortigate-vm_v5'
    publisher: 'fortinet'
  }
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_F4s_v2'
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: rwitt_forti_fgt_nic1.id
          properties: {
            primary: true
          }
        }
        {
          id: rwitt_forti_fgt_nic2.id
          properties: {
            primary: false
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'robwitteman'
      allowExtensionOperations: true
      computerName: 'rwitt-forti-fgt'
      linuxConfiguration: {
        disablePasswordAuthentication: false
        patchSettings: {
          assessmentMode: 'ImageDefault'
          patchMode: 'ImageDefault'
        }
        provisionVMAgent: true
      }
      requireGuestProvisionSignal: true
      secrets: []
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: [
        {
          caching: 'None'
          createOption: 'Empty'
          deleteOption: 'Detach'
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'rwitt-forti-fgt_disk2_bb7c81adb7684018a5066158af26cab2')
          }
          name: 'rwitt-forti-fgt_disk2_bb7c81adb7684018a5066158af26cab2'
          toBeDetached: false
        }
      ]
      imageReference: {
        offer: 'fortinet_fortigate-vm_v5'
        publisher: 'fortinet'
        sku: 'fortinet_fg-vm_payg_2023'
        version: '7.4.8'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Detach'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'rwitt-forti-fgt_OsDisk_1_8850ce13e189435eb28025291065e5ea')
        }
        name: 'rwitt-forti-fgt_OsDisk_1_8850ce13e189435eb28025291065e5ea'
        osType: 'Linux'
      }
    }
  }
  tags: {
    provider: '6EB3B02F-50E5-4A3E-8CB8-2E12925831VM'
    publisher: 'Fortinet'
    template: 'A-Single-VM'
  }
}

resource rwitt_forti_fgt_nic2 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'rwitt-forti-fgt-nic2'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: true
    enableIPForwarding: true
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'rwitt-forti-fgt-nic2', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '172.16.4.68'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'rwitt-forti-vnet-1', 'internalsubnet')
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: rwitt_forti_nsg.id
    }
    nicType: 'Standard'
  }
  tags: {
    fastpathenabled: 'false'
    provider: '6EB3B02F-50E5-4A3E-8CB8-2E12925831VM'
    publisher: 'Fortinet'
    template: 'A-Single-VM'
  }
}

resource rwitt_forti_fgt_nic1 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'rwitt-forti-fgt-nic1'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: true
    enableIPForwarding: true
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'rwitt-forti-fgt-nic1', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '172.16.4.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          publicIPAddress: {
            id: rwitt_forti_fgt_pip.id
          }
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'rwitt-forti-vnet-1', 'externalsubnet')
          }
        }
      }
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'rwitt-forti-fgt-nic1', 'vpn')
        name: 'vpn'
        properties: {
          primary: false
          privateIPAddress: '172.16.4.5'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          publicIPAddress: {
            id: pip_rwitt_forti_vnet_1_vpn.id
          }
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'rwitt-forti-vnet-1', 'externalsubnet')
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: rwitt_forti_nsg.id
    }
    nicType: 'Standard'
  }
  tags: {
    fastpathenabled: 'false'
    provider: '6EB3B02F-50E5-4A3E-8CB8-2E12925831VM'
    publisher: 'Fortinet'
    template: 'A-Single-VM'
  }
}

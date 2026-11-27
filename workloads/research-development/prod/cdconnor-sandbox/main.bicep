// workloads/research-development/prod/cdconnor-sandbox/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'cdconnor-sandbox' (2fa45aec-148d-4cf7-b03e-5447c5a84162), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (3 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   3  inline-duplicate: also declared inline in its parent; the inline form is kept

resource cc_test_vm1_nsg 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'cc-test-vm1-nsg'
  properties: {
    securityRules: [
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'cc-test-vm1-nsg', 'AllowAnyRDPInbound')
        name: 'AllowAnyRDPInbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 100
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
}

resource cc_test_vm2_nsg 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'cc-test-vm2-nsg'
  properties: {
    securityRules: []
  }
  tags: {
    Environment: 'R&D'
  }
}

resource cc_test_vm1_vnet 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'cc-test-vm1-vnet'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.58.0/24'
        '10.0.59.0/24'
      ]
    }
    dhcpOptions: {
      dnsServers: [
        '10.40.8.10'
        '10.50.10.10'
        '10.50.10.11'
      ]
    }
    enableDdosProtection: false
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'cc-test-vm1-vnet', 'cc-test-vnet')
        name: 'cc-test-vnet'
        properties: {
          addressPrefix: '10.0.58.0/24'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: []
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'cc-test-vm1-vnet', 'AzureBastionSubnet')
        name: 'AzureBastionSubnet'
        properties: {
          addressPrefix: '10.0.59.0/24'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: []
        }
      }
    ]
    virtualNetworkPeerings: []
  }
}

resource cc_test_vm1 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  location: 'eastus'
  name: 'cc-test-vm1'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_B2ms'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: cc_test_vm1578.id
          properties: {
            deleteOption: 'Delete'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'ccadmin'
      allowExtensionOperations: true
      computerName: 'cc-test-vm1'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: false
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          enableHotpatching: false
          patchMode: 'Manual'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: [
        {
          caching: 'None'
          createOption: 'Attach'
          deleteOption: 'Delete'
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'cc-test-vm1_DataDisk_0')
          }
          name: 'cc-test-vm1_DataDisk_0'
          toBeDetached: false
          writeAcceleratorEnabled: false
        }
      ]
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2019-datacenter-core-g2'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'cc-test-vm1_OsDisk_1_542af4fd2ab54efd95595df7542ca66e')
        }
        name: 'cc-test-vm1_OsDisk_1_542af4fd2ab54efd95595df7542ca66e'
        osType: 'Windows'
      }
    }
  }
}

resource cc_test_vm2 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  location: 'eastus'
  name: 'cc-test-vm2'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_B2ms'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: cc_test_vm2534.id
          properties: {
            deleteOption: 'Delete'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'ccadmin'
      allowExtensionOperations: true
      computerName: 'cc-test-vm2'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: false
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          enableHotpatching: false
          patchMode: 'Manual'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: [
        {
          caching: 'None'
          createOption: 'Attach'
          deleteOption: 'Delete'
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'cc-test-vm2_DataDisk_0')
          }
          name: 'cc-test-vm2_DataDisk_0'
          toBeDetached: false
          writeAcceleratorEnabled: false
        }
      ]
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2019-datacenter-gensecond'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'cc-test-vm2_disk1_92aec76af6dd49d99b110e0dba12eb08')
        }
        name: 'cc-test-vm2_disk1_92aec76af6dd49d99b110e0dba12eb08'
        osType: 'Windows'
      }
    }
  }
  tags: {
    Environment: 'R&D'
  }
}

resource shutdown_computevm_cc_test_vm1 'microsoft.devtestlab/schedules@2018-09-15' = {
  location: 'eastus'
  name: 'shutdown-computevm-cc-test-vm1'
  properties: {
    dailyRecurrence: {
      time: '1900'
    }
    notificationSettings: {
      emailRecipient: 'cdconnor@pike.com'
      notificationLocale: 'en'
      status: 'Enabled'
      timeInMinutes: 30
    }
    status: 'Enabled'
    targetResourceId: cc_test_vm1.id
    taskType: 'ComputeVmShutdownTask'
    timeZoneId: 'Eastern Standard Time'
  }
}

resource shutdown_computevm_cc_test_vm2 'microsoft.devtestlab/schedules@2018-09-15' = {
  location: 'eastus'
  name: 'shutdown-computevm-cc-test-vm2'
  properties: {
    dailyRecurrence: {
      time: '1900'
    }
    notificationSettings: {
      emailRecipient: 'cdconnor@pike.com'
      notificationLocale: 'en'
      status: 'Enabled'
      timeInMinutes: 30
    }
    status: 'Enabled'
    targetResourceId: cc_test_vm2.id
    taskType: 'ComputeVmShutdownTask'
    timeZoneId: 'Eastern Standard Time'
  }
  tags: {
    Environment: 'R&D'
  }
}

resource cc_test_vm1578 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'cc-test-vm1578'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'cc-test-vm1578', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.0.58.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'cc-test-vm1-vnet', 'cc-test-vnet')
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: cc_test_vm1_nsg.id
    }
    nicType: 'Standard'
  }
}

resource cc_test_vm2534 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'cc-test-vm2534'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'cc-test-vm2534', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.0.58.5'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'cc-test-vm1-vnet', 'cc-test-vnet')
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: cc_test_vm2_nsg.id
    }
    nicType: 'Standard'
  }
  tags: {
    Environment: 'R&D'
  }
}

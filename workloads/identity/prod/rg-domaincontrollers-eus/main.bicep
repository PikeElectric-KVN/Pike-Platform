// workloads/identity/prod/rg-domaincontrollers-eus/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-domaincontrollers-eus' (3b8c423e-b7fe-411a-8b1b-99bb3275219b), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource nic_eus_dc01 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-eus-dc01'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'nic-eus-dc01', 'ipconfig01')
        name: 'ipconfig01'
        properties: {
          primary: true
          privateIPAddress: '10.240.252.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/3b8c423e-b7fe-411a-8b1b-99bb3275219b/resourceGroups/rg-infrastructure-eus/providers/Microsoft.Network/virtualNetworks/vnet-identity-eus/subnets/snet-dc'
            resourceGroup: 'rg-infrastructure-eus'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  tags: {
    application: 'domain-controller'
    aum: 'prod'
  }
}

resource nic_eus_dc02 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-eus-dc02'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'nic-eus-dc02', 'ipconfig01')
        name: 'ipconfig01'
        properties: {
          primary: true
          privateIPAddress: '10.240.252.5'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/3b8c423e-b7fe-411a-8b1b-99bb3275219b/resourceGroups/rg-infrastructure-eus/providers/Microsoft.Network/virtualNetworks/vnet-identity-eus/subnets/snet-dc'
            resourceGroup: 'rg-infrastructure-eus'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  tags: {
    application: 'domain-controller'
    aum: 'prod'
  }
}

resource eus_dc01 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  location: 'eastus'
  name: 'eus-dc01'
  properties: {
    additionalCapabilities: {
      hibernationEnabled: false
      ultraSSDEnabled: false
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D4as_v7'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: nic_eus_dc01.id
          properties: {
            deleteOption: 'Delete'
            primary: true
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'eus-dc01'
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
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    storageProfile: {
      dataDisks: [
        {
          caching: 'None'
          createOption: 'Attach'
          deleteOption: 'Delete'
          diskSizeGB: 127
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'disk-eus-dc01-data')
            storageAccountType: 'Premium_ZRS'
          }
          name: 'disk-eus-dc01-data'
          toBeDetached: false
        }
      ]
      diskControllerType: 'NVMe'
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2025-datacenter-g2'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadOnly'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'disk-eus-dc01-os')
          storageAccountType: 'Premium_ZRS'
        }
        name: 'disk-eus-dc01-os'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'domain-controller'
    aum: 'prod'
  }
  zones: [
    '1'
  ]
}

resource eus_dc02 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  location: 'eastus'
  name: 'eus-dc02'
  properties: {
    additionalCapabilities: {
      hibernationEnabled: false
      ultraSSDEnabled: false
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D4as_v7'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: nic_eus_dc02.id
          properties: {
            deleteOption: 'Delete'
            primary: true
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'eus-dc02'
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
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    storageProfile: {
      dataDisks: [
        {
          caching: 'None'
          createOption: 'Attach'
          deleteOption: 'Delete'
          diskSizeGB: 127
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'disk-eus-dc02-data')
            storageAccountType: 'Premium_ZRS'
          }
          name: 'disk-eus-dc02-data'
          toBeDetached: false
        }
      ]
      diskControllerType: 'NVMe'
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2025-datacenter-g2'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadOnly'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'disk-eus-dc02-os')
          storageAccountType: 'Premium_ZRS'
        }
        name: 'disk-eus-dc02-os'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'domain-controller'
    aum: 'prod'
  }
  zones: [
    '2'
  ]
}

// workloads/it-infrastructure/prod/rg-infra-utility/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-infra-utility' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource nic_DCV_EAIP01_00 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-EAIP01-00'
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
        id: resourceId(
          'Microsoft.Network/networkInterfaces/ipConfigurations',
          'nic-DCV-EAIP01-00',
          'nic-DCV-EAIP01-00-ipConfig'
        )
        name: 'nic-DCV-EAIP01-00-ipConfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.0.20'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure/subnets/default'
            resourceGroup: 'rg-infrastructure-shared'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  tags: {
    'Migrate Project': 'proj-lift-and-shift'
  }
}

resource nic_DCV_IT_FILE19_00 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-IT-FILE19-00'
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
        id: resourceId(
          'Microsoft.Network/networkInterfaces/ipConfigurations',
          'nic-DCV-IT-FILE19-00',
          'nic-DCV-IT-FILE19-00-ipConfig'
        )
        name: 'nic-DCV-IT-FILE19-00-ipConfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.0.17'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure/subnets/default'
            resourceGroup: 'rg-infrastructure-shared'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  tags: {
    'Migrate Project': 'proj-lift-and-shift'
  }
}

resource nic_DCV_KMS01_00 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-KMS01-00'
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
        id: resourceId(
          'Microsoft.Network/networkInterfaces/ipConfigurations',
          'nic-DCV-KMS01-00',
          'nic-DCV-KMS01-00-ipConfig'
        )
        name: 'nic-DCV-KMS01-00-ipConfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.0.18'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure/subnets/default'
            resourceGroup: 'rg-infrastructure-shared'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  tags: {
    'Migrate Project': 'proj-lift-and-shift'
  }
}

resource DCV_EAIP01 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-EAIP01'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_F4s_v2'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: nic_DCV_EAIP01_00.id
          properties: {
            primary: true
          }
        }
      ]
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
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'Attach'
        deleteOption: 'Detach'
        diskSizeGB: 128
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-EAIP01-OSdisk-00')
          storageAccountType: 'StandardSSD_LRS'
        }
        name: 'DCV-EAIP01-OSdisk-00'
        osType: 'Windows'
      }
    }
  }
  tags: {
    'Migrate Project': 'proj-lift-and-shift'
    application: 'Ekahau AI Pro'
    aum: 'prod'
    businesscriticality: 'Medium'
    businessunit: 'Pike Corp Business Unit'
    costcenter: '4342 - Infrastructure - IT'
    environment: 'Prod'
    owner: 'Systems Team'
    region: 'EastUs'
    resourcetype: 'Dedicated'
  }
}

resource DCV_IT_FILE19 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-IT-FILE19'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_F4s_v2'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: nic_DCV_IT_FILE19_00.id
          properties: {
            primary: true
          }
        }
      ]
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
          deleteOption: 'Detach'
          diskSizeGB: 2868
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-IT-FILE19-datadisk-01')
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-IT-FILE19-datadisk-01'
          toBeDetached: false
        }
        {
          caching: 'None'
          createOption: 'Attach'
          deleteOption: 'Detach'
          diskSizeGB: 128
          lun: 1
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-IT-FILE19-datadisk-02')
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-IT-FILE19-datadisk-02'
          toBeDetached: false
        }
      ]
      diskControllerType: 'SCSI'
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'Attach'
        deleteOption: 'Detach'
        diskSizeGB: 80
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-IT-FILE19-OSdisk-00')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-IT-FILE19-OSdisk-00'
        osType: 'Windows'
      }
    }
  }
  tags: {
    'Migrate Project': 'proj-lift-and-shift'
    application: 'File Server'
    aum: 'prod'
    businesscriticality: 'Medium'
    businessunit: 'Pike Corp Business Unit'
    costcenter: '4343 - Infrastructure - IT'
    environment: 'Prod'
    owner: 'Systems Team'
    region: 'EastUs'
    resourcetype: 'Dedicated'
  }
}

resource DCV_KMS01 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-KMS01'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_F2s_v2'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: nic_DCV_KMS01_00.id
          properties: {
            primary: true
          }
        }
      ]
    }
    osProfile: {
      windowsConfiguration: {
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'Attach'
        deleteOption: 'Detach'
        diskSizeGB: 256
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-KMS01-OSdisk-00')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-KMS01-OSdisk-00'
        osType: 'Windows'
      }
    }
  }
  tags: {
    'Migrate Project': 'proj-lift-and-shift'
    application: 'Key Management Server'
    aum: 'prod'
    businesscriticality: 'Medium'
    businessunit: 'Pike Corp Business Unit'
    costcenter: '4344 - Infrastructure - IT'
    environment: 'Prod'
    owner: 'Systems Team'
    region: 'EastUs'
    resourcetype: 'Dedicated'
  }
}

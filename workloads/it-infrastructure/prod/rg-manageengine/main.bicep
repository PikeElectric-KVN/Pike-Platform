// workloads/it-infrastructure/prod/rg-manageengine/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-manageengine' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource nic_DCV_ADManager_00 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-ADManager-00'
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
          'nic-DCV-ADManager-00',
          'nic-DCV-ADManager-00-ipConfig'
        )
        name: 'nic-DCV-ADManager-00-ipConfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.0.21'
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

resource nic_DCV_ADSelfService_00 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-ADSelfService-00'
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
          'nic-DCV-ADSelfService-00',
          'nic-DCV-ADSelfService-00-ipConfig'
        )
        name: 'nic-DCV-ADSelfService-00-ipConfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.0.19'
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

resource DCV_ADManager 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-ADManager'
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
          id: nic_DCV_ADManager_00.id
          properties: {
            primary: true
          }
        }
      ]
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
          id: resourceId('Microsoft.Compute/disks', 'DCV-ADManager-OSdisk-00')
          storageAccountType: 'StandardSSD_LRS'
        }
        name: 'DCV-ADManager-OSdisk-00'
        osType: 'Windows'
      }
    }
  }
  tags: {
    'Migrate Project': 'proj-lift-and-shift'
    application: 'ManageEngine AD Manager'
    aum: 'prod'
    businesscriticality: 'Medium'
    businessunit: 'Pike Corp Business Unit'
    costcenter: '4340 - Infrastructure - IT'
    environment: 'Prod'
    owner: 'Systems Team'
    region: 'EastUs'
    resourcetype: 'Dedicated'
  }
}

resource DCV_ADSelfService 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-ADSelfService'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D4as_v5'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: nic_DCV_ADSelfService_00.id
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
        diskSizeGB: 128
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-ADSelfService-OSdisk-00')
          storageAccountType: 'StandardSSD_LRS'
        }
        name: 'DCV-ADSelfService-OSdisk-00'
        osType: 'Windows'
      }
    }
  }
  tags: {
    'Migrate Project': 'proj-lift-and-shift'
    application: 'ManageEngine AD Self Service'
    aum: 'prod'
    businesscriticality: 'Medium'
    businessunit: 'Pike Corp Business Unit'
    costcenter: '4341 - Infrastructure - IT'
    environment: 'Prod'
    owner: 'Systems Team'
    region: 'EastUs'
    resourcetype: 'Dedicated'
  }
}

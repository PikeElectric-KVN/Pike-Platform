// workloads/pike-it-security/prod/rg-nessus/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-nessus' (d6d77122-e24c-4324-872c-ef9856238764), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource nic_DCV_NESSUS01_00 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-NESSUS01-00'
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
          'nic-DCV-NESSUS01-00',
          'nic-DCV-NESSUS01-00-ipConfig'
        )
        name: 'nic-DCV-NESSUS01-00-ipConfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.10.136'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-itsec/subnets/default'
            resourceGroup: 'rg-itsec-infrastructure'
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

resource nic_DCV_NESSUS02_00 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-NESSUS02-00'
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
          'nic-DCV-NESSUS02-00',
          'nic-DCV-NESSUS02-00-ipConfig'
        )
        name: 'nic-DCV-NESSUS02-00-ipConfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.10.133'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-itsec/subnets/default'
            resourceGroup: 'rg-itsec-infrastructure'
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

resource DCV_NESSUS01 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-NESSUS01'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D8as_v5'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: nic_DCV_NESSUS01_00.id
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
        diskSizeGB: 256
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-NESSUS01-OSdisk-00')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-NESSUS01-OSdisk-00'
        osType: 'Windows'
      }
    }
  }
  tags: {
    'Migrate Project': 'proj-lift-and-shift'
    application: 'Nessus'
    aum: 'prod-friday'
    businesscriticality: 'Medium'
    businessunit: 'Pike Corp Business Unit'
    costcenter: '4335 - Security and Compliance - IT'
    environment: 'Prod'
    owner: 'Security Team'
    region: 'EastUs'
    resourcetype: 'Dedicated'
  }
}

resource DCV_NESSUS02 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-NESSUS02'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D8as_v5'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: nic_DCV_NESSUS02_00.id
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
        diskSizeGB: 256
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-NESSUS02-OSdisk-00')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-NESSUS02-OSdisk-00'
        osType: 'Windows'
      }
    }
  }
  tags: {
    'Migrate Project': 'proj-lift-and-shift'
    application: 'Nessus'
    aum: 'prod-friday'
    businesscriticality: 'Medium'
    businessunit: 'Pike Corp Business Unit'
    costcenter: '4336 - Security and Compliance - IT'
    environment: 'Prod'
    owner: 'Security Team'
    region: 'EastUs'
    resourcetype: 'Dedicated'
  }
}

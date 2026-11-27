// workloads/it-infrastructure/prod/rg-infra/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-infra' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (2 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  asr-seed-disk: Azure Site Recovery seed disk (asrseeddisk-*) from the Azure Migrate replication; Azure-managed runtime state, created and deleted by Server Migration Service. Removed here after replication deleted it live (2026-10-29)

resource asrseeddisk_DCV_CA_E_DCV_CA_E_ef670ac3_0d3d_432a_9ba7_a5aca4ff3268 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_CA_E-DCV_CA_E-ef670ac3-0d3d-432a-9ba7-a5aca4ff3268'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 110
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P10'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-84e683a6-bdb4-5dc5-8c3d-744d8d5980e1': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_CA_W_DCV_CA_W_88c5c53c_0b1f_4ac6_981f_ddb6ae0942b1 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_CA_W-DCV_CA_W-88c5c53c-0b1f-4ac6-981f-ddb6ae0942b1'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 110
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P10'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-86024cf6-5ab3-5442-afab-3055554d2253': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_CA_W_DCV_CA_W_b60d0c43_dcbd_4dbc_9bd3_7ba73f3c5292 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_CA_W-DCV_CA_W-b60d0c43-dcbd-4dbc-9bd3-7ba73f3c5292'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 100
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P10'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-86024cf6-5ab3-5442-afab-3055554d2253': 'This resource is in use by Server Migration Service.'
  }
}

resource nic_DCV_ADConnect_00 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-ADConnect-00'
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
          'nic-DCV-ADConnect-00',
          'nic-DCV-ADConnect-00-ipConfig'
        )
        name: 'nic-DCV-ADConnect-00-ipConfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.0.22'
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
}

resource nic_DCV_INTUNEODJ01_00 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-INTUNEODJ01-00'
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
          'nic-DCV-INTUNEODJ01-00',
          'nic-DCV-INTUNEODJ01-00-ipConfig'
        )
        name: 'nic-DCV-INTUNEODJ01-00-ipConfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.0.23'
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
}

resource nic_DCV_INTUNEODJ02_00 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-INTUNEODJ02-00'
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
          'nic-DCV-INTUNEODJ02-00',
          'nic-DCV-INTUNEODJ02-00-ipConfig'
        )
        name: 'nic-DCV-INTUNEODJ02-00-ipConfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.0.24'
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
}

resource nic_DCV_LIC_RDS_00 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-LIC-RDS-00'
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
          'nic-DCV-LIC-RDS-00',
          'nic-DCV-LIC-RDS-00-ipConfig'
        )
        name: 'nic-DCV-LIC-RDS-00-ipConfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.0.25'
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
}

resource nic_DCV_LIC_RDS2K19_00 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-LIC-RDS2K19-00'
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
          'nic-DCV-LIC-RDS2K19-00',
          'nic-DCV-LIC-RDS2K19-00-ipConfig'
        )
        name: 'nic-DCV-LIC-RDS2K19-00-ipConfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.0.26'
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
}

resource DCV_ADConnect 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-ADConnect'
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
          id: nic_DCV_ADConnect_00.id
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
        diskSizeGB: 512
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-ADConnect-OSdisk-00')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-ADConnect-OSdisk-00'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'Microsoft Entra Connect'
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

resource DCV_INTUNEODJ01 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-INTUNEODJ01'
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
          id: nic_DCV_INTUNEODJ01_00.id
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
          id: resourceId('Microsoft.Compute/disks', 'DCV-INTUNEODJ01-OSdisk-00')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-INTUNEODJ01-OSdisk-00'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'Intune'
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

resource DCV_INTUNEODJ02 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-INTUNEODJ02'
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
          id: nic_DCV_INTUNEODJ02_00.id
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
          id: resourceId('Microsoft.Compute/disks', 'DCV-INTUNEODJ02-OSdisk-00')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-INTUNEODJ02-OSdisk-00'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'Intune'
    aum: 'prod-saturday'
    businesscriticality: 'Medium'
    businessunit: 'Pike Corp Business Unit'
    costcenter: '4340 - Infrastructure - IT'
    environment: 'Prod'
    owner: 'Systems Team'
    region: 'EastUs'
    resourcetype: 'Dedicated'
  }
}

resource DCV_LIC_RDS 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-LIC-RDS'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D4as_v4'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: nic_DCV_LIC_RDS_00.id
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
        diskSizeGB: 128
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-LIC-RDS-OSdisk-00')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-LIC-RDS-OSdisk-00'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'Remote Desktop Licensening Server'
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

resource DCV_LIC_RDS2K19 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-LIC-RDS2K19'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2as_v5'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: nic_DCV_LIC_RDS2K19_00.id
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
        diskSizeGB: 128
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-LIC-RDS2K19-OSdisk-00')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-LIC-RDS2K19-OSdisk-00'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'Remote Desktop Licensening Server'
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

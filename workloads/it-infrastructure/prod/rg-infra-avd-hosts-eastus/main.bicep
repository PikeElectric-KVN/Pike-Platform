// workloads/it-infrastructure/prod/rg-infra-avd-hosts-eastus/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-infra-avd-hosts-eastus' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (1); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (2 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource avd_infra_0_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-infra-0-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-infra-0-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.1.8'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-infra-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-infra-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_infra_10_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-infra-10-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-infra-10-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.1.13'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-infra-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-infra-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_infra_11_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-infra-11-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-infra-11-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.1.14'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-infra-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-infra-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_infra_12_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-infra-12-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-infra-12-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.1.16'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-infra-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-infra-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_infra_13_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-infra-13-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-infra-13-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.1.17'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-infra-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-infra-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_infra_1_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-infra-1-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-infra-1-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.1.5'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-infra-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-infra-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_infra_2_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-infra-2-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-infra-2-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.1.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-infra-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-infra-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_infra_3_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-infra-3-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-infra-3-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.1.6'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-infra-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-infra-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_infra_4_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-infra-4-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-infra-4-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.1.9'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-infra-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-infra-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_infra_5_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-infra-5-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-infra-5-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.1.10'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-infra-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-infra-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_infra_6_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-infra-6-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-infra-6-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.1.11'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-infra-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-infra-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_infra_7_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-infra-7-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-infra-7-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.1.7'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-infra-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-infra-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_infra_8_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-infra-8-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-infra-8-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.1.15'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-infra-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-infra-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_infra_9_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-infra-9-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-infra-9-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.1.12'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-infra-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-infra-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource itinrginfavd101509360 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'itinrginfavd101509360'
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

resource avd_infra_0 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-infra-0'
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
      vmSize: 'Standard_D4as_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_infra_0_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-infra-0'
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
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'windows-11'
        publisher: 'microsoftwindowsdesktop'
        sku: 'win11-23h2-ent'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Detach'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'avd-infra-0_OsDisk_1_a802e73d239948308457dbaa6b7520d5')
        }
        name: 'avd-infra-0_OsDisk_1_a802e73d239948308457dbaa6b7520d5'
        osType: 'Windows'
      }
    }
  }
}

resource avd_infra_1 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-infra-1'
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
      vmSize: 'Standard_D8as_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_infra_1_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-infra-1'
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
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'windows-11'
        publisher: 'microsoftwindowsdesktop'
        sku: 'win11-23h2-ent'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Detach'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'avd-infra-1_OsDisk_1_19e764f7a44e409d90dfad7934048df5')
        }
        name: 'avd-infra-1_OsDisk_1_19e764f7a44e409d90dfad7934048df5'
        osType: 'Windows'
      }
    }
  }
}

resource avd_infra_10 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-infra-10'
  properties: {
    additionalCapabilities: {
      hibernationEnabled: true
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D8as_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_infra_10_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-infra-10'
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
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'windows-11'
        publisher: 'microsoftwindowsdesktop'
        sku: 'win11-23h2-ent'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Detach'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'avd-infra-10_OsDisk_1_54e601abb9524923a4f477c86ce49da6')
        }
        name: 'avd-infra-10_OsDisk_1_54e601abb9524923a4f477c86ce49da6'
        osType: 'Windows'
      }
    }
  }
}

resource avd_infra_11 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-infra-11'
  properties: {
    additionalCapabilities: {
      hibernationEnabled: true
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D8as_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_infra_11_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-infra-11'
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
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'windows-11'
        publisher: 'microsoftwindowsdesktop'
        sku: 'win11-23h2-ent'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Detach'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'avd-infra-11_OsDisk_1_0bfb60ef7bb04677bfe23748b495a439')
        }
        name: 'avd-infra-11_OsDisk_1_0bfb60ef7bb04677bfe23748b495a439'
        osType: 'Windows'
      }
    }
  }
}

resource avd_infra_12 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-infra-12'
  properties: {
    additionalCapabilities: {
      hibernationEnabled: true
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D8as_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_infra_12_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-infra-12'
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
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'windows-11'
        publisher: 'microsoftwindowsdesktop'
        sku: 'win11-23h2-ent'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Detach'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'avd-infra-12_OsDisk_1_8564e141ac684a5094c133bbb16158de')
        }
        name: 'avd-infra-12_OsDisk_1_8564e141ac684a5094c133bbb16158de'
        osType: 'Windows'
      }
    }
  }
}

resource avd_infra_13 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-infra-13'
  properties: {
    additionalCapabilities: {
      hibernationEnabled: true
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D8as_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_infra_13_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-infra-13'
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
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'windows-11'
        publisher: 'microsoftwindowsdesktop'
        sku: 'win11-23h2-ent'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Detach'
        diskSizeGB: 256
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'avd-infra-13_OsDisk_1_919efaad5e51432fbd2f5ba003f624fa')
          storageAccountType: 'Premium_LRS'
        }
        name: 'avd-infra-13_OsDisk_1_919efaad5e51432fbd2f5ba003f624fa'
        osType: 'Windows'
      }
    }
  }
}

resource avd_infra_2 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-infra-2'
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
      vmSize: 'Standard_D8as_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_infra_2_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-infra-2'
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
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'windows-11'
        publisher: 'microsoftwindowsdesktop'
        sku: 'win11-23h2-ent'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Detach'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'avd-infra-2_OsDisk_1_8593d5a891074fd6866e42781b02100f')
          storageAccountType: 'Premium_LRS'
        }
        name: 'avd-infra-2_OsDisk_1_8593d5a891074fd6866e42781b02100f'
        osType: 'Windows'
      }
    }
  }
}

resource avd_infra_3 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-infra-3'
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
      vmSize: 'Standard_D8as_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_infra_3_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-infra-3'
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
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'windows-11'
        publisher: 'microsoftwindowsdesktop'
        sku: 'win11-23h2-ent'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Detach'
        diskSizeGB: 256
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'avd-infra-3_OsDisk_1_1b680eaed146473d86bba7e751ee7efe')
          storageAccountType: 'Premium_LRS'
        }
        name: 'avd-infra-3_OsDisk_1_1b680eaed146473d86bba7e751ee7efe'
        osType: 'Windows'
      }
    }
  }
}

resource avd_infra_4 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-infra-4'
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
      vmSize: 'Standard_D8as_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_infra_4_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-infra-4'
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
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'windows-11'
        publisher: 'microsoftwindowsdesktop'
        sku: 'win11-23h2-ent'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Detach'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'avd-infra-4_OsDisk_1_cdb6aafe02b24225b5ad67b6192ce54c')
          storageAccountType: 'Premium_LRS'
        }
        name: 'avd-infra-4_OsDisk_1_cdb6aafe02b24225b5ad67b6192ce54c'
        osType: 'Windows'
      }
    }
  }
}

resource avd_infra_5 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-infra-5'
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
      vmSize: 'Standard_D8as_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_infra_5_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-infra-5'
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
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'windows-11'
        publisher: 'microsoftwindowsdesktop'
        sku: 'win11-23h2-ent'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Detach'
        diskSizeGB: 256
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'avd-infra-5_OsDisk_1_bdfe19ebd2d34332985394d4288ca1a6')
          storageAccountType: 'Premium_LRS'
        }
        name: 'avd-infra-5_OsDisk_1_bdfe19ebd2d34332985394d4288ca1a6'
        osType: 'Windows'
      }
    }
  }
}

resource avd_infra_7 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-infra-7'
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
      vmSize: 'Standard_D8as_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_infra_7_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-infra-7'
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
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'windows-11'
        publisher: 'microsoftwindowsdesktop'
        sku: 'win11-23h2-ent'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Detach'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'avd-infra-7_OsDisk_1_5e9f387988f047c08c842c90bb444441')
        }
        name: 'avd-infra-7_OsDisk_1_5e9f387988f047c08c842c90bb444441'
        osType: 'Windows'
      }
    }
  }
}

resource avd_infra_8 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-infra-8'
  properties: {
    additionalCapabilities: {
      hibernationEnabled: true
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D8as_v5'
      vmSizeProperties: {
        vCPUsAvailable: 8
        vCPUsPerCore: 2
      }
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_infra_8_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-infra-8'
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
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'windows-11'
        publisher: 'microsoftwindowsdesktop'
        sku: 'win11-23h2-ent'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Detach'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'avd-infra-8_OsDisk_1_667274da17064c1984166624c3432bcd')
        }
        name: 'avd-infra-8_OsDisk_1_667274da17064c1984166624c3432bcd'
        osType: 'Windows'
      }
    }
  }
}

resource avd_infra_9 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-infra-9'
  properties: {
    additionalCapabilities: {
      hibernationEnabled: true
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D8as_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_infra_9_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-infra-9'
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
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'windows-11'
        publisher: 'microsoftwindowsdesktop'
        sku: 'win11-23h2-ent'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Detach'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'avd-infra-9_OsDisk_1_ade8738f351e44948188e3458f441556')
        }
        name: 'avd-infra-9_OsDisk_1_ade8738f351e44948188e3458f441556'
        osType: 'Windows'
      }
    }
  }
}

resource avd_infra_0_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_infra_0
  location: 'eastus'
  name: 'Microsoft.PowerShell.DSC'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Powershell'
    settings: {
      configurationFunction: 'Configuration.ps1\\AddSessionHost'
      modulesUrl: 'https://wvdportalstorageblob.blob.core.windows.net/galleryartifacts/Configuration_1.0.02608.268.zip'
      properties: {
        UseAgentDownloadEndpoint: true
        hostPoolName: 'hp-infra-avd-eastus'
        registrationInfoTokenCredential: {
          Password: 'PrivateSettingsRef:RegistrationInfoToken'
          UserName: 'PLACEHOLDER_DO_NOT_USE'
        }
      }
    }
    type: 'DSC'
    typeHandlerVersion: '2.73'
  }
}

resource avd_infra_1_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_infra_1
  location: 'eastus'
  name: 'Microsoft.PowerShell.DSC'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Powershell'
    settings: {
      configurationFunction: 'Configuration.ps1\\AddSessionHost'
      modulesUrl: 'https://wvdportalstorageblob.blob.core.windows.net/galleryartifacts/Configuration_1.0.02608.268.zip'
      properties: {
        UseAgentDownloadEndpoint: true
        hostPoolName: 'hp-infra-avd-eastus'
        registrationInfoTokenCredential: {
          Password: 'PrivateSettingsRef:RegistrationInfoToken'
          UserName: 'PLACEHOLDER_DO_NOT_USE'
        }
      }
    }
    type: 'DSC'
    typeHandlerVersion: '2.73'
  }
}

resource avd_infra_10_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_infra_10
  location: 'eastus'
  name: 'Microsoft.PowerShell.DSC'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Powershell'
    settings: {
      configurationFunction: 'Configuration.ps1\\AddSessionHost'
      modulesUrl: 'https://wvdportalstorageblob.blob.core.windows.net/galleryartifacts/Configuration_1.0.02608.268.zip'
      properties: {
        UseAgentDownloadEndpoint: true
        hostPoolName: 'hp-infra-avd-eastus'
        registrationInfoTokenCredential: {
          Password: 'PrivateSettingsRef:RegistrationInfoToken'
          UserName: 'PLACEHOLDER_DO_NOT_USE'
        }
      }
    }
    type: 'DSC'
    typeHandlerVersion: '2.73'
  }
}

resource avd_infra_11_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_infra_11
  location: 'eastus'
  name: 'Microsoft.PowerShell.DSC'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Powershell'
    settings: {
      configurationFunction: 'Configuration.ps1\\AddSessionHost'
      modulesUrl: 'https://wvdportalstorageblob.blob.core.windows.net/galleryartifacts/Configuration_1.0.02608.268.zip'
      properties: {
        UseAgentDownloadEndpoint: true
        hostPoolName: 'hp-infra-avd-eastus'
        registrationInfoTokenCredential: {
          Password: 'PrivateSettingsRef:RegistrationInfoToken'
          UserName: 'PLACEHOLDER_DO_NOT_USE'
        }
      }
    }
    type: 'DSC'
    typeHandlerVersion: '2.73'
  }
}

resource avd_infra_12_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_infra_12
  location: 'eastus'
  name: 'Microsoft.PowerShell.DSC'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Powershell'
    settings: {
      configurationFunction: 'Configuration.ps1\\AddSessionHost'
      modulesUrl: 'https://wvdportalstorageblob.blob.core.windows.net/galleryartifacts/Configuration_1.0.02608.268.zip'
      properties: {
        UseAgentDownloadEndpoint: true
        hostPoolName: 'hp-infra-avd-eastus'
        registrationInfoTokenCredential: {
          Password: 'PrivateSettingsRef:RegistrationInfoToken'
          UserName: 'PLACEHOLDER_DO_NOT_USE'
        }
      }
    }
    type: 'DSC'
    typeHandlerVersion: '2.73'
  }
}

resource avd_infra_13_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_infra_13
  location: 'eastus'
  name: 'Microsoft.PowerShell.DSC'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Powershell'
    settings: {
      configurationFunction: 'Configuration.ps1\\AddSessionHost'
      modulesUrl: 'https://wvdportalstorageblob.blob.core.windows.net/galleryartifacts/Configuration_1.0.02608.268.zip'
      properties: {
        UseAgentDownloadEndpoint: true
        hostPoolName: 'hp-infra-avd-eastus'
        registrationInfoTokenCredential: {
          Password: 'PrivateSettingsRef:RegistrationInfoToken'
          UserName: 'PLACEHOLDER_DO_NOT_USE'
        }
      }
    }
    type: 'DSC'
    typeHandlerVersion: '2.73'
  }
}

resource avd_infra_2_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_infra_2
  location: 'eastus'
  name: 'Microsoft.PowerShell.DSC'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Powershell'
    settings: {
      configurationFunction: 'Configuration.ps1\\AddSessionHost'
      modulesUrl: 'https://wvdportalstorageblob.blob.core.windows.net/galleryartifacts/Configuration_1.0.02608.268.zip'
      properties: {
        UseAgentDownloadEndpoint: true
        hostPoolName: 'hp-infra-avd-eastus'
        registrationInfoTokenCredential: {
          Password: 'PrivateSettingsRef:RegistrationInfoToken'
          UserName: 'PLACEHOLDER_DO_NOT_USE'
        }
      }
    }
    type: 'DSC'
    typeHandlerVersion: '2.73'
  }
}

resource avd_infra_3_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_infra_3
  location: 'eastus'
  name: 'Microsoft.PowerShell.DSC'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Powershell'
    settings: {
      configurationFunction: 'Configuration.ps1\\AddSessionHost'
      modulesUrl: 'https://wvdportalstorageblob.blob.core.windows.net/galleryartifacts/Configuration_1.0.02608.268.zip'
      properties: {
        UseAgentDownloadEndpoint: true
        hostPoolName: 'hp-infra-avd-eastus'
        registrationInfoTokenCredential: {
          Password: 'PrivateSettingsRef:RegistrationInfoToken'
          UserName: 'PLACEHOLDER_DO_NOT_USE'
        }
      }
    }
    type: 'DSC'
    typeHandlerVersion: '2.73'
  }
}

resource avd_infra_4_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_infra_4
  location: 'eastus'
  name: 'Microsoft.PowerShell.DSC'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Powershell'
    settings: {
      configurationFunction: 'Configuration.ps1\\AddSessionHost'
      modulesUrl: 'https://wvdportalstorageblob.blob.core.windows.net/galleryartifacts/Configuration_1.0.02608.268.zip'
      properties: {
        UseAgentDownloadEndpoint: true
        hostPoolName: 'hp-infra-avd-eastus'
        registrationInfoTokenCredential: {
          Password: 'PrivateSettingsRef:RegistrationInfoToken'
          UserName: 'PLACEHOLDER_DO_NOT_USE'
        }
      }
    }
    type: 'DSC'
    typeHandlerVersion: '2.73'
  }
}

resource avd_infra_5_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_infra_5
  location: 'eastus'
  name: 'Microsoft.PowerShell.DSC'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Powershell'
    settings: {
      configurationFunction: 'Configuration.ps1\\AddSessionHost'
      modulesUrl: 'https://wvdportalstorageblob.blob.core.windows.net/galleryartifacts/Configuration_1.0.02608.268.zip'
      properties: {
        UseAgentDownloadEndpoint: true
        hostPoolName: 'hp-infra-avd-eastus'
        registrationInfoTokenCredential: {
          Password: 'PrivateSettingsRef:RegistrationInfoToken'
          UserName: 'PLACEHOLDER_DO_NOT_USE'
        }
      }
    }
    type: 'DSC'
    typeHandlerVersion: '2.73'
  }
}

resource avd_infra_7_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_infra_7
  location: 'eastus'
  name: 'Microsoft.PowerShell.DSC'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Powershell'
    settings: {
      configurationFunction: 'Configuration.ps1\\AddSessionHost'
      modulesUrl: 'https://wvdportalstorageblob.blob.core.windows.net/galleryartifacts/Configuration_1.0.02608.268.zip'
      properties: {
        UseAgentDownloadEndpoint: true
        hostPoolName: 'hp-infra-avd-eastus'
        registrationInfoTokenCredential: {
          Password: 'PrivateSettingsRef:RegistrationInfoToken'
          UserName: 'PLACEHOLDER_DO_NOT_USE'
        }
      }
    }
    type: 'DSC'
    typeHandlerVersion: '2.73'
  }
}

resource avd_infra_8_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_infra_8
  location: 'eastus'
  name: 'Microsoft.PowerShell.DSC'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Powershell'
    settings: {
      configurationFunction: 'Configuration.ps1\\AddSessionHost'
      modulesUrl: 'https://wvdportalstorageblob.blob.core.windows.net/galleryartifacts/Configuration_1.0.02608.268.zip'
      properties: {
        UseAgentDownloadEndpoint: true
        hostPoolName: 'hp-infra-avd-eastus'
        registrationInfoTokenCredential: {
          Password: 'PrivateSettingsRef:RegistrationInfoToken'
          UserName: 'PLACEHOLDER_DO_NOT_USE'
        }
      }
    }
    type: 'DSC'
    typeHandlerVersion: '2.73'
  }
}

resource avd_infra_9_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_infra_9
  location: 'eastus'
  name: 'Microsoft.PowerShell.DSC'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Powershell'
    settings: {
      configurationFunction: 'Configuration.ps1\\AddSessionHost'
      modulesUrl: 'https://wvdportalstorageblob.blob.core.windows.net/galleryartifacts/Configuration_1.0.02608.268.zip'
      properties: {
        UseAgentDownloadEndpoint: true
        hostPoolName: 'hp-infra-avd-eastus'
        registrationInfoTokenCredential: {
          Password: 'PrivateSettingsRef:RegistrationInfoToken'
          UserName: 'PLACEHOLDER_DO_NOT_USE'
        }
      }
    }
    type: 'DSC'
    typeHandlerVersion: '2.73'
  }
}

resource itinrginfavd101509360_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: itinrginfavd101509360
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

resource Microsoft_Storage_storageAccounts_fileServices_itinrginfavd101509360_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: itinrginfavd101509360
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

resource avd_infra_6 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-infra-6'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://itinrginfavd101509360.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_F8as_v6'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_infra_6_nic.id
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
      diskControllerType: 'NVMe'
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'Attach'
        deleteOption: 'Detach'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'avd-infra-6_OsDisk_1_e944b988387f475dac2d2646192eed4a')
        }
        name: 'avd-infra-6_OsDisk_1_e944b988387f475dac2d2646192eed4a'
        osType: 'Windows'
        writeAcceleratorEnabled: false
      }
    }
  }
  dependsOn: [
    itinrginfavd101509360
  ]
}

resource itinrginfavd101509360_default_bootdiagnostics_avdinfra6_fbbbafea_a0b7_4ab7_a0c6_a69a65e76053 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: itinrginfavd101509360_default
  name: 'bootdiagnostics-avdinfra6-fbbbafea-a0b7-4ab7-a0c6-a69a65e76053'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    itinrginfavd101509360
  ]
}

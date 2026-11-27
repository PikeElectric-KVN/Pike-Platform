// workloads/transmission-avd/prod/rg-transmission-avd-hosts-eastus/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-transmission-avd-hosts-eastus' (1ef331ed-cebc-450b-8aad-e55361ca022e), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource avd_ts_0_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-ts-0-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-ts-0-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.101.9'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/1ef331ed-cebc-450b-8aad-e55361ca022e/resourceGroups/rg-transmission-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-transmission-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-transmission-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_ts_1_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-ts-1-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-ts-1-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.101.5'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/1ef331ed-cebc-450b-8aad-e55361ca022e/resourceGroups/rg-transmission-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-transmission-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-transmission-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_ts_2_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-ts-2-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-ts-2-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.101.6'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/1ef331ed-cebc-450b-8aad-e55361ca022e/resourceGroups/rg-transmission-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-transmission-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-transmission-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_ts_3_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-ts-3-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-ts-3-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.101.10'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/1ef331ed-cebc-450b-8aad-e55361ca022e/resourceGroups/rg-transmission-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-transmission-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-transmission-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_ts_4_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-ts-4-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-ts-4-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.101.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/1ef331ed-cebc-450b-8aad-e55361ca022e/resourceGroups/rg-transmission-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-transmission-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-transmission-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_ts_5_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-ts-5-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-ts-5-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.101.7'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/1ef331ed-cebc-450b-8aad-e55361ca022e/resourceGroups/rg-transmission-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-transmission-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-transmission-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_ts_6_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-ts-6-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-ts-6-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.101.8'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/1ef331ed-cebc-450b-8aad-e55361ca022e/resourceGroups/rg-transmission-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-transmission-avd-eastus/subnets/hosts'
            resourceGroup: 'rg-transmission-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource avd_ts_0 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-ts-0'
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
      vmSize: 'Standard_NV6ads_A10_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_ts_0_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-ts-0'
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
          id: resourceId('Microsoft.Compute/disks', 'avd-ts-0_OsDisk_1_18aa8f67f5734bdc882cbf3599d389fe')
        }
        name: 'avd-ts-0_OsDisk_1_18aa8f67f5734bdc882cbf3599d389fe'
        osType: 'Windows'
      }
    }
  }
}

resource avd_ts_1 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-ts-1'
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
      vmSize: 'Standard_NV6ads_A10_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_ts_1_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-ts-1'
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
          id: resourceId('Microsoft.Compute/disks', 'avd-ts-1_OsDisk_1_f2eaecaf70db48738501656301ef32ef')
        }
        name: 'avd-ts-1_OsDisk_1_f2eaecaf70db48738501656301ef32ef'
        osType: 'Windows'
      }
    }
  }
}

resource avd_ts_2 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-ts-2'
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
      vmSize: 'Standard_NV6ads_A10_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_ts_2_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-ts-2'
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
          id: resourceId('Microsoft.Compute/disks', 'avd-ts-2_OsDisk_1_21d19001696b4306b3d1835a9587114f')
        }
        name: 'avd-ts-2_OsDisk_1_21d19001696b4306b3d1835a9587114f'
        osType: 'Windows'
      }
    }
  }
}

resource avd_ts_3 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-ts-3'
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
      vmSize: 'Standard_NV6ads_A10_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_ts_3_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-ts-3'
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
          id: resourceId('Microsoft.Compute/disks', 'avd-ts-3_OsDisk_1_015c33627ec04501988702c9f205d06b')
          storageAccountType: 'Premium_LRS'
        }
        name: 'avd-ts-3_OsDisk_1_015c33627ec04501988702c9f205d06b'
        osType: 'Windows'
      }
    }
  }
}

resource avd_ts_4 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-ts-4'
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
      vmSize: 'Standard_NV6ads_A10_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_ts_4_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-ts-4'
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
          id: resourceId('Microsoft.Compute/disks', 'avd-ts-4_OsDisk_1_3c7c1f0ebe0f475885f9b57bef5f2487')
        }
        name: 'avd-ts-4_OsDisk_1_3c7c1f0ebe0f475885f9b57bef5f2487'
        osType: 'Windows'
      }
    }
  }
}

resource avd_ts_5 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-ts-5'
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
      vmSize: 'Standard_NV6ads_A10_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_ts_5_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-ts-5'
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
          id: resourceId('Microsoft.Compute/disks', 'avd-ts-5_OsDisk_1_ca370a37a3e94f259693fa526226f07c')
        }
        name: 'avd-ts-5_OsDisk_1_ca370a37a3e94f259693fa526226f07c'
        osType: 'Windows'
      }
    }
  }
}

resource avd_ts_6 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-ts-6'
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
      vmSize: 'Standard_NV6ads_A10_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_ts_6_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-ts-6'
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
          id: resourceId('Microsoft.Compute/disks', 'avd-ts-6_OsDisk_1_bf338ef2b75b43f1a7d4d02af8a75638')
        }
        name: 'avd-ts-6_OsDisk_1_bf338ef2b75b43f1a7d4d02af8a75638'
        osType: 'Windows'
      }
    }
  }
}

resource avd_ts_0_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_ts_0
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
        hostPoolName: 'hp-transmission-avd-eastus'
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

resource avd_ts_1_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_ts_1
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
        hostPoolName: 'hp-transmission-avd-eastus'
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

resource avd_ts_2_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_ts_2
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
        hostPoolName: 'hp-transmission-avd-eastus'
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

resource avd_ts_3_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_ts_3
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
        hostPoolName: 'hp-transmission-avd-eastus'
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

resource avd_ts_4_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_ts_4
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
        hostPoolName: 'hp-transmission-avd-eastus'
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

resource avd_ts_5_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_ts_5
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
        hostPoolName: 'hp-transmission-avd-eastus'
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

resource avd_ts_6_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_ts_6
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
        hostPoolName: 'hp-transmission-avd-eastus'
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

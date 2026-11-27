// workloads/telecom-engineering/prod/rg-att-avd-hosts-eastus/main.bicep
// DRAFT scaffolded 2026-09-29 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-att-avd-hosts-eastus' (2d029d7a-47af-4a21-a27e-a7d916b17207), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource avd_att_0_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-att-0-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-att-0-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.200.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/2d029d7a-47af-4a21-a27e-a7d916b17207/resourceGroups/rg-att-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-att-avd/subnets/hosts'
            resourceGroup: 'rg-att-avd-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  tags: {
    'cm-resource-parent': '/subscriptions/2d029d7a-47af-4a21-a27e-a7d916b17207/resourceGroups/rg-att-avd-management/providers/Microsoft.DesktopVirtualization/hp-att-avd-eastus'
  }
}

resource avd_att_0 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-att-0'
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
      vmSize: 'Standard_D2as_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_att_0_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'avd-att-0'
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
          id: resourceId('Microsoft.Compute/disks', 'avd-att-0_OsDisk_1_e17addead23f47eab5a7808dff18ca25')
        }
        name: 'avd-att-0_OsDisk_1_e17addead23f47eab5a7808dff18ca25'
        osType: 'Windows'
      }
    }
  }
  tags: {
    'cm-resource-parent': '/subscriptions/2d029d7a-47af-4a21-a27e-a7d916b17207/resourceGroups/rg-att-avd-management/providers/Microsoft.DesktopVirtualization/hp-att-avd-eastus'
  }
}

resource avd_att_0_Microsoft_PowerShell_DSC 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_att_0
  location: 'eastus'
  name: 'Microsoft.PowerShell.DSC'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Powershell'
    settings: {
      configurationFunction: 'Configuration.ps1\\AddSessionHost'
      modulesUrl: 'https://wvdportalstorageblob.blob.core.windows.net/galleryartifacts/Configuration_1.0.02705.330.zip'
      properties: {
        UseAgentDownloadEndpoint: true
        aadJoin: true
        aadJoinPreview: false
        hostPoolName: 'hp-att-avd-eastus'
        mdmId: '0000000a-0000-0000-c000-000000000000'
        registrationInfoTokenCredential: {
          Password: 'PrivateSettingsRef:RegistrationInfoToken'
          UserName: 'PLACEHOLDER_DO_NOT_USE'
        }
        sessionHostConfigurationLastUpdateTime: ''
      }
    }
    type: 'DSC'
    typeHandlerVersion: '2.73'
  }
}

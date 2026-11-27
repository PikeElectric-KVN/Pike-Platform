// workloads/business-apps/prod/rg-talos/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-talos' (87f4a1d8-571b-4676-b2c8-42b7c0d75cf5), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource azuv_talos536_z2 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'azuv-talos536_z2'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'azuv-talos536_z2', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.240.54.68'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/87f4a1d8-571b-4676-b2c8-42b7c0d75cf5/resourceGroups/rg-infrastructure-prod/providers/Microsoft.Network/virtualNetworks/vnet-businessapps-prod-eastus/subnets/hosts'
            resourceGroup: 'rg-infrastructure-prod'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource AZUV_TALOS 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'AZUV-TALOS'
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
      vmSize: 'Standard_D8als_v6'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: azuv_talos536_z2.id
          properties: {
            deleteOption: 'Detach'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'AZUV-TALOS'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          enableHotpatching: false
          patchMode: 'AutomaticByPlatform'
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
          caching: 'ReadWrite'
          createOption: 'Attach'
          deleteOption: 'Delete'
          diskSizeGB: 256
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'AZUV-TALOS_DataDisk_0')
            storageAccountType: 'Premium_LRS'
          }
          name: 'AZUV-TALOS_DataDisk_0'
          toBeDetached: false
          writeAcceleratorEnabled: false
        }
      ]
      diskControllerType: 'NVMe'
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
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'AZUV-TALOS_OsDisk_1_09fb02a5fcaf4e629bdf84dd6c0b511a')
          storageAccountType: 'Premium_LRS'
        }
        name: 'AZUV-TALOS_OsDisk_1_09fb02a5fcaf4e629bdf84dd6c0b511a'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'ATOP'
    aum: 'dev'
    usedBy: 'Hexaware'
  }
  zones: [
    '2'
  ]
}

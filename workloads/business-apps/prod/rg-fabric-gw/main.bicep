// workloads/business-apps/prod/rg-fabric-gw/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-fabric-gw' (87f4a1d8-571b-4676-b2c8-42b7c0d75cf5), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (1 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  inline-duplicate: also declared inline in its parent; the inline form is kept

resource azuv_fab_gw_nsg 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'azuv-fab-gw-nsg'
  properties: {
    securityRules: [
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'azuv-fab-gw-nsg', 'RDP')
        name: 'RDP'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 300
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
  tags: {
    'used by': 'edw team'
  }
}

resource azuv_fab_gw 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  location: 'eastus'
  name: 'azuv-fab-gw'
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
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: azuv_fab_gw816_z1.id
          properties: {
            deleteOption: 'Detach'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'azuv-fab-gw'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'ImageDefault'
          automaticByPlatformSettings: {
            rebootSetting: 'IfRequired'
          }
          enableHotpatching: true
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2025-datacenter-azure-edition'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'azuv-fab-gw_OsDisk_1_81ff478c25cb42c18c4b9de51ced3578')
          storageAccountType: 'Premium_LRS'
        }
        name: 'azuv-fab-gw_OsDisk_1_81ff478c25cb42c18c4b9de51ced3578'
        osType: 'Windows'
      }
    }
  }
  tags: {
    'used by': 'edw team'
  }
  zones: [
    '1'
  ]
}

resource azuv_fab_gw816_z1 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'azuv-fab-gw816_z1'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'azuv-fab-gw816_z1', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.240.54.6'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/87f4a1d8-571b-4676-b2c8-42b7c0d75cf5/resourceGroups/rg-infrastructure-prod/providers/Microsoft.Network/virtualNetworks/vnet-businessapps-prod-eastus/subnets/data'
            resourceGroup: 'rg-infrastructure-prod'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: azuv_fab_gw_nsg.id
    }
    nicType: 'Standard'
  }
  tags: {
    'used by': 'edw team'
  }
}

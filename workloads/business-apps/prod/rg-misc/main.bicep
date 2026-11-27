// workloads/business-apps/prod/rg-misc/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-misc' (87f4a1d8-571b-4676-b2c8-42b7c0d75cf5), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource nic_DCV_CST01_00 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-CST01-00'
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
          'nic-DCV-CST01-00',
          'nic-DCV-CST01-00-ipConfig'
        )
        name: 'nic-DCV-CST01-00-ipConfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.54.72'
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

resource DCV_CST01 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-CST01'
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
          id: nic_DCV_CST01_00.id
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
          diskSizeGB: 600
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-CST01-datadisk-01')
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-CST01-datadisk-01'
          toBeDetached: false
        }
      ]
      diskControllerType: 'SCSI'
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'Attach'
        deleteOption: 'Detach'
        diskSizeGB: 128
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-CST01-OSdisk-00')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-CST01-OSdisk-00'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'LTI Cast Server'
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

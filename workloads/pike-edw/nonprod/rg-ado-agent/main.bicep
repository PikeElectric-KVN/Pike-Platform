// workloads/pike-edw/nonprod/rg-ado-agent/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-ado-agent' (92131074-5bf6-47e5-bd01-73b0ec091748), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource nic_DCV_AAGENT_SB01_00 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-AAGENT-SB01-00'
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
          'nic-DCV-AAGENT-SB01-00',
          'nic-DCV-AAGENT-SB01-00-ipConfig'
        )
        name: 'nic-DCV-AAGENT-SB01-00-ipConfig'
        properties: {
          primary: true
          privateIPAddress: '10.0.40.13'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/Microsoft.Network/virtualNetworks/vNet-edw-uat-eastus-001/subnets/sNet-edw-uat-eastus-001'
            resourceGroup: 'rg-edw-uat-eastus-001'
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

resource DCV_AAGENT_SB01 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  location: 'eastus'
  name: 'DCV-AAGENT-SB01'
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
          id: nic_DCV_AAGENT_SB01_00.id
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
      dataDisks: [
        {
          caching: 'None'
          createOption: 'Attach'
          deleteOption: 'Detach'
          diskSizeGB: 256
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-AAGENT-SB01-datadisk-01')
            storageAccountType: 'StandardSSD_LRS'
          }
          name: 'DCV-AAGENT-SB01-datadisk-01'
          toBeDetached: false
        }
      ]
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'Attach'
        deleteOption: 'Detach'
        diskSizeGB: 64
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-AAGENT-SB01-OSdisk-00')
          storageAccountType: 'StandardSSD_LRS'
        }
        name: 'DCV-AAGENT-SB01-OSdisk-00'
        osType: 'Windows'
      }
    }
  }
  tags: {
    'Migrate Project': 'proj-lift-and-shift'
    application: 'Azure DevOPS agent'
    businesscriticality: 'Medium'
    businessunit: 'Pike Corp Business Unit'
    costcenter: '4340 - Infrastructure - IT'
    environment: 'Non Prod'
    owner: 'Systems Team'
    region: 'EastUs'
    resourcetype: 'Dedicated'
  }
}

// workloads/microsoft-azure-enterprise/prod/ASR_VMWare/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'ASR_VMWare' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource DCV_JOHN_OsDisk_1_4087d96c887a415c8dc3872405f8ebac 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-JOHN_OsDisk_1_4087d96c887a415c8dc3872405f8ebac'
  properties: {
    creationData: {
      createOption: 'FromImage'
      imageReference: {
        id: '/Subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/Providers/Microsoft.Compute/Locations/eastus/Publishers/MicrosoftWindowsServer/ArtifactTypes/VMImage/Offers/WindowsServer/Skus/2016-Datacenter/Versions/2016.127.20180613'
      }
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 60
    diskSizeGB: 127
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    osType: 'Windows'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource TrackerRecovery 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'TrackerRecovery'
  properties: {
    creationData: {
      createOption: 'Import'
      sourceUri: 'https://pikesqlproddisks.blob.core.windows.net/vhds/DCV-TRACKER-SQL-20180810-215231.vhd'
      storageAccountId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-SQL-Production/providers/Microsoft.Storage/storageAccounts/pikesqlproddisks'
    }
    diskIOPSReadWrite: 5000
    diskMBpsReadWrite: 200
    diskSizeGB: 1024
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P30'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource dcv_john137 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-john137'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-john137', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.66'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

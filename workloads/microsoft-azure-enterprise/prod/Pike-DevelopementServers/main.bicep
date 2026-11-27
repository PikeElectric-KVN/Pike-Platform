// workloads/microsoft-azure-enterprise/prod/Pike-DevelopementServers/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Pike-DevelopementServers' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (74); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   74  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (798 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   4  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits
//   794  wad-diagnostics-table: a table the classic Azure Diagnostics (WAD/IaaSDiagnostics VM extension) creates automatically in its configured storage account, not created by ARM. The four fixed infrastructure tables (SchemasTable, WADDiagnosticInfrastructureLogsTable, WADPerformanceCountersTable, WADWindowsEventLogsTable) and the rolling WADMetricsPT1HP10DV2S<date>/WADMetricsPT1MP10DV2S<date> metrics tables (one per 10-day window, accumulating for as long as the extension has been enabled) are the extension's well-known, fixed table-naming convention -- same shape as log-analytics-builtin-table and azure-functions-diagnostic-table, one layer down at the classic-diagnostics storage account. Found 2026-10-06 in the Microsoft Azure Enterprise adoption: 746 on Pike-DMZ, 794 on Pike-DevelopementServers and 1132 on Pike-Perimeter -- without this rule the export's own resource count alone tripped Bicep's decompiler max-resources (800) limit, the same failure mode as GAPS #82's rg-migration

resource DCV_811Dev_OsDisk_1_3420683cf336405d9bb443c124264dce 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-811Dev_OsDisk_1_3420683cf336405d9bb443c124264dce'
  properties: {
    creationData: {
      createOption: 'FromImage'
      imageReference: {
        id: '/Subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/Providers/Microsoft.Compute/Locations/eastus/Publishers/MicrosoftWindowsServer/ArtifactTypes/VMImage/Offers/WindowsServer/Skus/2016-Datacenter/Versions/2016.127.20190115'
      }
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 127
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    osType: 'Windows'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource DCV_UIPCV_DEV_OsDisk_1_6f4d0bf80f2f4cb3bd86a57f411f0247 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-UIPCV-DEV_OsDisk_1_6f4d0bf80f2f4cb3bd86a57f411f0247'
  properties: {
    creationData: {
      createOption: 'FromImage'
      imageReference: {
        id: '/Subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/Providers/Microsoft.Compute/Locations/eastus/Publishers/Canonical/ArtifactTypes/VMImage/Offers/UbuntuServer/Skus/16.04-LTS/Versions/16.04.201906050'
      }
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 30
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    osType: 'Linux'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'StandardSSD_LRS'
    tier: 'Standard'
  }
}

resource DCV_UIPORCH_DEV_OsDisk_1_1dc4c51ac5e142bdbabe4f44e8658adb 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-UIPORCH-DEV_OsDisk_1_1dc4c51ac5e142bdbabe4f44e8658adb'
  properties: {
    creationData: {
      createOption: 'FromImage'
      imageReference: {
        id: '/Subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/Providers/Microsoft.Compute/Locations/eastus/Publishers/MicrosoftWindowsServer/ArtifactTypes/VMImage/Offers/WindowsServer/Skus/2016-Datacenter/Versions/2016.127.20180613'
      }
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 127
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    osType: 'Windows'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource DCV_UIPSQL_DEV_OsDisk_1_529f4d6921cd4791b517ca2c7d13b7d5 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-UIPSQL-DEV_OsDisk_1_529f4d6921cd4791b517ca2c7d13b7d5'
  properties: {
    creationData: {
      createOption: 'FromImage'
      imageReference: {
        id: '/Subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/Providers/Microsoft.Compute/Locations/eastus/Publishers/MicrosoftWindowsServer/ArtifactTypes/VMImage/Offers/WindowsServer/Skus/2016-Datacenter/Versions/2016.127.20180613'
      }
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 127
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    osType: 'Windows'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource DCV_UIPSQL_DEV_DATA 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-UIPSQL-DEV-DATA'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 5000
    diskMBpsReadWrite: 200
    diskSizeGB: 550
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource DCV_UIPTS01_DEV_OsDisk_1_efcfc537a9a14c29aa7c30dfec4a79c2 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-UIPTS01-DEV_OsDisk_1_efcfc537a9a14c29aa7c30dfec4a79c2'
  properties: {
    creationData: {
      createOption: 'FromImage'
      imageReference: {
        id: '/Subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/Providers/Microsoft.Compute/Locations/eastus/Publishers/MicrosoftWindowsServer/ArtifactTypes/VMImage/Offers/WindowsServer/Skus/2016-Datacenter/Versions/2016.127.20180613'
      }
    }
    diskIOPSReadWrite: 1100
    diskMBpsReadWrite: 125
    diskSizeGB: 175
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    osType: 'Windows'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource DCV_UIPTS01_DEV_DATA 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-UIPTS01-DEV-DATA'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 1100
    diskMBpsReadWrite: 125
    diskSizeGB: 200
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource DCV_UIPTS01_TST_OsDisk_1_be1125feace84dd0b1d5b5fdb1acaa99 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-UIPTS01-TST_OsDisk_1_be1125feace84dd0b1d5b5fdb1acaa99'
  properties: {
    creationData: {
      createOption: 'FromImage'
      imageReference: {
        id: '/Subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/Providers/Microsoft.Compute/Locations/eastus/Publishers/MicrosoftWindowsServer/ArtifactTypes/VMImage/Offers/WindowsServer/Skus/2016-Datacenter/Versions/2016.127.20180613'
      }
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 127
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    osType: 'Windows'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource DCV_UIPTS01_TST_DATA 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-UIPTS01-TST-DATA'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 1100
    diskMBpsReadWrite: 125
    diskSizeGB: 200
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource dcv_811dev586 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-811dev586'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-811dev586', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.36'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource dcv_analyticsd987 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-analyticsd987'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-analyticsd987', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.25'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource dcv_appdev281 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-appdev281'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-appdev281', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.7'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource DCV_ATA2_nic_904e8852cdfc42d8aed173460a1e832b 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'DCV-ATA2-nic-904e8852cdfc42d8aed173460a1e832b'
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
          'DCV-ATA2-nic-904e8852cdfc42d8aed173460a1e832b',
          '66585c3c3cc34d3e9cd2fde0afd3fae3'
        )
        name: '66585c3c3cc34d3e9cd2fde0afd3fae3'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.30'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource DCV_ATA3a90855c_faf8_436b_88ae_194cdefbe461 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'DCV-ATA3a90855c-faf8-436b-88ae-194cdefbe461'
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
          'DCV-ATA3a90855c-faf8-436b-88ae-194cdefbe461',
          'ipConfigDCV-ATA3a90855c-faf8-436b-88ae-194cdefbe461'
        )
        name: 'ipConfigDCV-ATA3a90855c-faf8-436b-88ae-194cdefbe461'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.27'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource dcv_bidev527 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-bidev527'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-bidev527', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.5'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource dcv_fincldev737 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-fincldev737'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-fincldev737', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.10'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource dcv_fleetwaved45 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-fleetwaved45'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-fleetwaved45', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.26'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource dcv_rpmldev2 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-rpmldev2'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-rpmldev2', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.28'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource dcv_rpsqldev562 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-rpsqldev562'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-rpsqldev562', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.29'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource dcv_shrptdbdev451 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-shrptdbdev451'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-shrptdbdev451', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.14'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource dcv_sql32dev505 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-sql32dev505'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-sql32dev505', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource dcv_sqlstrmdev472 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-sqlstrmdev472'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-sqlstrmdev472', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.16'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource dcv_tfsdev742 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-tfsdev742'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-tfsdev742', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.19'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource dcv_uipcv_dev291 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-uipcv-dev291'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-uipcv-dev291', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.33'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource dcv_uiporch_dev637 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-uiporch-dev637'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-uiporch-dev637', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.32'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource dcv_uipsql_dev788 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-uipsql-dev788'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-uipsql-dev788', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.35'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource dcv_uipts01_dev467 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-uipts01-dev467'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-uipts01-dev467', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.31'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource dcv_uipts01_tst101 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-uipts01-tst101'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-uipts01-tst101', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.34'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource dcv_webdev233 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-webdev233'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-webdev233', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.21'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource dcv_webdevsql161 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-webdevsql161'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-webdevsql161', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.22'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Development/providers/Microsoft.Network/networkSecurityGroups/NSG-Development'
      resourceGroup: 'NSG-Development'
    }
    nicType: 'Standard'
  }
}

resource pikedevservers 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikedevservers'
  properties: {
    allowBlobPublicAccess: true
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
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: false
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource pikedevserversdiag 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikedevserversdiag'
  properties: {
    allowBlobPublicAccess: true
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
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: false
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource AzureBackup_dcv_sql32dev 'Microsoft.Compute/restorePointCollections@2026-03-01' = {
  location: 'eastus'
  name: 'AzureBackup_dcv-sql32dev'
  properties: {
    source: {
      id: DCV_SQL32DEV.id
    }
  }
}

resource DCV_AnalyticsD_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_AnalyticsD
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikedevserversdiag'
      xmlCfg: null
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_AnalyticsD_VMSnapshot 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_AnalyticsD
  location: 'eastus'
  name: 'VMSnapshot'
  properties: {
    autoUpgradeMinorVersion: true
    publisher: 'Microsoft.Azure.RecoveryServices'
    settings: {
      commandStartTimeUTCTicks: '639268485164243404'
      commandToExecute: 'Snapshot'
      locale: 'en-us'
      logsBlobUri: null
      objectStr: 'eyJiYWNrdXBNZXRhZGF0YSI6W3siS2V5IjoiT3BlcmF0aW9uSWQiLCJWYWx1ZSI6ImVlY2M5MzNkLWU4YTctNDJjNS05YWRjLTI2ZWQyZjhhYmIwMCJ9LHsiS2V5Ijoidm1JZCIsIlZhbHVlIjoiYTM4MWRmMDAtNmUyZC00NDA5LTkzZWYtMmMwYTJhODc1YmZlIn0seyJLZXkiOiJDcmVhdGVkQnkiLCJWYWx1ZSI6IkNSUCJ9LHsiS2V5IjoiUGFyZW50UmVzb3VyY2VJZCIsIlZhbHVlIjoiJTJGU3Vic2NyaXB0aW9ucyUyRmIwNTgxYTIxLTZlNDYtNDAxNy1iMGYxLTM1MzBkMTFiMzViMyUyRlJlc291cmNlR3JvdXBzJTJGQVpVUkVCQUNLVVBSR19FQVNUVVNfMSUyRlZNUmVzdG9yZVBvaW50Q29sbGVjdGlvbnMlMkZBWlVSRUJBQ0tVUF9EQ1YtQU5BTFlUSUNTRF8yMjg2OTk0NDg4NzE4MTQlMkZWTVJlc3RvcmVQb2ludHMlMkZBWlVSRUJBQ0tVUF8yMDI2MTAwNl8wMTU1MTAifV0sImR5bmFtaWNDb25maWdzRnJvbUNSUCI6W3siS2V5IjoiSXNTbmFwc2hvdFR0bEVuYWJsZWQiLCJWYWx1ZSI6ZmFsc2V9LHsiS2V5IjoiVXNlTWNjZlRvRmV0Y2hEc2FzRm9yQWxsRGlza3MiLCJWYWx1ZSI6dHJ1ZX0seyJLZXkiOiJVc2VNY2NmRm9yTGFkIiwiVmFsdWUiOnRydWV9LHsiS2V5IjoiRW5hYmxlVk1TbmFwc2hvdEV4dGVuc2lvblBvbGxpbmciLCJWYWx1ZSI6ZmFsc2V9XSwiaW5jbHVkZWREaXNrcyI6eyJkYXRhRGlza0x1bkxpc3QiOltdLCJpbnN0YW50QWNjZXNzRHVyYXRpb25NaW51dGVzIjpudWxsLCJpc0FueURpcmVjdERyaXZlRGlza0luY2x1ZGVkIjpudWxsLCJpc0FueURpc2tFeGNsdWRlZCI6ZmFsc2UsImlzQW55V0FEaXNrSW5jbHVkZWQiOm51bGwsImlzT1NEaXNrSW5jbHVkZWQiOnRydWUsImlzVk1BREVFbmFibGVkIjpudWxsLCJpc1ZtZ3NCbG9iSW5jbHVkZWQiOm51bGwsImlzVm1tZEJsb2JJbmNsdWRlZCI6bnVsbH0sInNuYXBzaG90VGFza1Rva2VuIjpudWxsfQ=='
      statusBlobUri: null
      taskId: '52070ae2-6185-4132-ac32-cbfed981cba5'
      vmType: 'Microsoft.Compute/virtualMachines'
    }
    type: 'VMSnapshot'
    typeHandlerVersion: '1.0'
  }
}

resource DCV_BiDev_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_BiDev
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikedevserversdiag'
      xmlCfg: null
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_BiDev_VMSnapshot 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_BiDev
  location: 'eastus'
  name: 'VMSnapshot'
  properties: {
    autoUpgradeMinorVersion: true
    publisher: 'Microsoft.Azure.RecoveryServices'
    settings: {
      commandStartTimeUTCTicks: '639268465206227495'
      commandToExecute: 'Snapshot'
      locale: 'en-us'
      logsBlobUri: null
      objectStr: 'eyJiYWNrdXBNZXRhZGF0YSI6W3siS2V5IjoiT3BlcmF0aW9uSWQiLCJWYWx1ZSI6ImFhNmY0NmQ4LWNmMzgtNGY3NS05YTYyLTViNWYzZTM1MTIyMSJ9LHsiS2V5Ijoidm1JZCIsIlZhbHVlIjoiODIzMGZmMDktN2RkNy00NTA4LWI1ZTYtM2Y1OGRjM2ZhYmU1In0seyJLZXkiOiJDcmVhdGVkQnkiLCJWYWx1ZSI6IkNSUCJ9LHsiS2V5IjoiUGFyZW50UmVzb3VyY2VJZCIsIlZhbHVlIjoiJTJGU3Vic2NyaXB0aW9ucyUyRmIwNTgxYTIxLTZlNDYtNDAxNy1iMGYxLTM1MzBkMTFiMzViMyUyRlJlc291cmNlR3JvdXBzJTJGQVpVUkVCQUNLVVBSR19FQVNUVVNfMSUyRlZNUmVzdG9yZVBvaW50Q29sbGVjdGlvbnMlMkZBWlVSRUJBQ0tVUF9EQ1YtQklERVZfMjI4Njk4ODU4MjgzNTg1JTJGVk1SZXN0b3JlUG9pbnRzJTJGQVpVUkVCQUNLVVBfMjAyNjEwMDZfMDEyMTU0In1dLCJkeW5hbWljQ29uZmlnc0Zyb21DUlAiOlt7IktleSI6IklzU25hcHNob3RUdGxFbmFibGVkIiwiVmFsdWUiOmZhbHNlfSx7IktleSI6IlVzZU1jY2ZUb0ZldGNoRHNhc0ZvckFsbERpc2tzIiwiVmFsdWUiOnRydWV9LHsiS2V5IjoiVXNlTWNjZkZvckxhZCIsIlZhbHVlIjp0cnVlfSx7IktleSI6IkVuYWJsZVZNU25hcHNob3RFeHRlbnNpb25Qb2xsaW5nIiwiVmFsdWUiOmZhbHNlfV0sImluY2x1ZGVkRGlza3MiOnsiZGF0YURpc2tMdW5MaXN0IjpbXSwiaW5zdGFudEFjY2Vzc0R1cmF0aW9uTWludXRlcyI6bnVsbCwiaXNBbnlEaXJlY3REcml2ZURpc2tJbmNsdWRlZCI6bnVsbCwiaXNBbnlEaXNrRXhjbHVkZWQiOmZhbHNlLCJpc0FueVdBRGlza0luY2x1ZGVkIjpudWxsLCJpc09TRGlza0luY2x1ZGVkIjp0cnVlLCJpc1ZNQURFRW5hYmxlZCI6bnVsbCwiaXNWbWdzQmxvYkluY2x1ZGVkIjpudWxsLCJpc1ZtbWRCbG9iSW5jbHVkZWQiOm51bGx9LCJzbmFwc2hvdFRhc2tUb2tlbiI6bnVsbH0='
      statusBlobUri: null
      taskId: 'a3edb00c-c733-48f7-96e2-5d8aecb7eeba'
      vmType: 'Microsoft.Compute/virtualMachines'
    }
    type: 'VMSnapshot'
    typeHandlerVersion: '1.0'
  }
}

resource DCV_FleetwaveD_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_FleetwaveD
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikedevserversdiag'
      xmlCfg: null
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_FleetwaveD_VMSnapshot 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_FleetwaveD
  location: 'eastus'
  name: 'VMSnapshot'
  properties: {
    autoUpgradeMinorVersion: true
    publisher: 'Microsoft.Azure.RecoveryServices'
    settings: {
      commandStartTimeUTCTicks: '639268482420834764'
      commandToExecute: 'Snapshot'
      locale: 'en-us'
      logsBlobUri: null
      objectStr: 'eyJiYWNrdXBNZXRhZGF0YSI6W3siS2V5IjoiT3BlcmF0aW9uSWQiLCJWYWx1ZSI6IjI0ZDUwYTI3LTA1MmYtNDU0Yi1iMWU1LWQyYWM5ODQ2ODY1MiJ9LHsiS2V5Ijoidm1JZCIsIlZhbHVlIjoiNjFjNTcyNjAtMWQ1OS00YjZjLTg4YzctMjEyNDgxMzY4ODJmIn0seyJLZXkiOiJDcmVhdGVkQnkiLCJWYWx1ZSI6IkNSUCJ9LHsiS2V5IjoiUGFyZW50UmVzb3VyY2VJZCIsIlZhbHVlIjoiJTJGU3Vic2NyaXB0aW9ucyUyRmIwNTgxYTIxLTZlNDYtNDAxNy1iMGYxLTM1MzBkMTFiMzViMyUyRlJlc291cmNlR3JvdXBzJTJGQVpVUkVCQUNLVVBSR19FQVNUVVNfMSUyRlZNUmVzdG9yZVBvaW50Q29sbGVjdGlvbnMlMkZBWlVSRUJBQ0tVUF9EQ1YtRkxFRVRXQVZFRF8yMjg2OTg1NTA0OTA3ODclMkZWTVJlc3RvcmVQb2ludHMlMkZBWlVSRUJBQ0tVUF8yMDI2MTAwNl8wMTUwMzYifV0sImR5bmFtaWNDb25maWdzRnJvbUNSUCI6W3siS2V5IjoiSXNTbmFwc2hvdFR0bEVuYWJsZWQiLCJWYWx1ZSI6ZmFsc2V9LHsiS2V5IjoiVXNlTWNjZlRvRmV0Y2hEc2FzRm9yQWxsRGlza3MiLCJWYWx1ZSI6dHJ1ZX0seyJLZXkiOiJVc2VNY2NmRm9yTGFkIiwiVmFsdWUiOnRydWV9LHsiS2V5IjoiRW5hYmxlVk1TbmFwc2hvdEV4dGVuc2lvblBvbGxpbmciLCJWYWx1ZSI6ZmFsc2V9XSwiaW5jbHVkZWREaXNrcyI6eyJkYXRhRGlza0x1bkxpc3QiOltdLCJpbnN0YW50QWNjZXNzRHVyYXRpb25NaW51dGVzIjpudWxsLCJpc0FueURpcmVjdERyaXZlRGlza0luY2x1ZGVkIjpudWxsLCJpc0FueURpc2tFeGNsdWRlZCI6ZmFsc2UsImlzQW55V0FEaXNrSW5jbHVkZWQiOm51bGwsImlzT1NEaXNrSW5jbHVkZWQiOnRydWUsImlzVk1BREVFbmFibGVkIjpudWxsLCJpc1ZtZ3NCbG9iSW5jbHVkZWQiOm51bGwsImlzVm1tZEJsb2JJbmNsdWRlZCI6bnVsbH0sInNuYXBzaG90VGFza1Rva2VuIjpudWxsfQ=='
      statusBlobUri: null
      taskId: '876dddf3-be60-42de-ab72-baea3e8f2193'
      vmType: 'Microsoft.Compute/virtualMachines'
    }
    type: 'VMSnapshot'
    typeHandlerVersion: '1.0'
  }
}

resource DCV_RPMLDev_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_RPMLDev
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikedevserversdiag'
      xmlCfg: null
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_RPMLDev_VMSnapshot 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_RPMLDev
  location: 'eastus'
  name: 'VMSnapshot'
  properties: {
    autoUpgradeMinorVersion: true
    publisher: 'Microsoft.Azure.RecoveryServices'
    settings: {
      commandStartTimeUTCTicks: '639268482622104539'
      commandToExecute: 'Snapshot'
      locale: 'en-us'
      logsBlobUri: null
      objectStr: 'eyJiYWNrdXBNZXRhZGF0YSI6W3siS2V5IjoiT3BlcmF0aW9uSWQiLCJWYWx1ZSI6IjgzZmFlMWQwLWFlMWItNDU2MS1iNTI0LWI5ZWRiZmY1MGQwZSJ9LHsiS2V5Ijoidm1JZCIsIlZhbHVlIjoiNmFlOTdiNTEtOWExNy00OWI0LThiOWEtMzI4MGI4NDQyMGE2In0seyJLZXkiOiJDcmVhdGVkQnkiLCJWYWx1ZSI6IkNSUCJ9LHsiS2V5IjoiUGFyZW50UmVzb3VyY2VJZCIsIlZhbHVlIjoiJTJGU3Vic2NyaXB0aW9ucyUyRmIwNTgxYTIxLTZlNDYtNDAxNy1iMGYxLTM1MzBkMTFiMzViMyUyRlJlc291cmNlR3JvdXBzJTJGQVpVUkVCQUNLVVBSR19FQVNUVVNfMSUyRlZNUmVzdG9yZVBvaW50Q29sbGVjdGlvbnMlMkZBWlVSRUJBQ0tVUF9EQ1YtUlBNTERFVl8yMjg2OTkzMDkxODUxNTQlMkZWTVJlc3RvcmVQb2ludHMlMkZBWlVSRUJBQ0tVUF8yMDI2MTAwNl8wMTUwNTYifV0sImR5bmFtaWNDb25maWdzRnJvbUNSUCI6W3siS2V5IjoiSXNTbmFwc2hvdFR0bEVuYWJsZWQiLCJWYWx1ZSI6ZmFsc2V9LHsiS2V5IjoiVXNlTWNjZlRvRmV0Y2hEc2FzRm9yQWxsRGlza3MiLCJWYWx1ZSI6dHJ1ZX0seyJLZXkiOiJVc2VNY2NmRm9yTGFkIiwiVmFsdWUiOnRydWV9LHsiS2V5IjoiRW5hYmxlVk1TbmFwc2hvdEV4dGVuc2lvblBvbGxpbmciLCJWYWx1ZSI6ZmFsc2V9XSwiaW5jbHVkZWREaXNrcyI6eyJkYXRhRGlza0x1bkxpc3QiOlswXSwiaW5zdGFudEFjY2Vzc0R1cmF0aW9uTWludXRlcyI6bnVsbCwiaXNBbnlEaXJlY3REcml2ZURpc2tJbmNsdWRlZCI6bnVsbCwiaXNBbnlEaXNrRXhjbHVkZWQiOmZhbHNlLCJpc0FueVdBRGlza0luY2x1ZGVkIjpudWxsLCJpc09TRGlza0luY2x1ZGVkIjp0cnVlLCJpc1ZNQURFRW5hYmxlZCI6bnVsbCwiaXNWbWdzQmxvYkluY2x1ZGVkIjpudWxsLCJpc1ZtbWRCbG9iSW5jbHVkZWQiOm51bGx9LCJzbmFwc2hvdFRhc2tUb2tlbiI6bnVsbH0='
      statusBlobUri: null
      taskId: '57621f6a-7943-4648-8d86-265ffeff6db3'
      vmType: 'Microsoft.Compute/virtualMachines'
    }
    type: 'VMSnapshot'
    typeHandlerVersion: '1.0'
  }
}

resource DCV_SHRPTDBDEV_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_SHRPTDBDEV
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikedevserversdiag'
      xmlCfg: null
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_SHRPTDBDEV_VMSnapshot 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_SHRPTDBDEV
  location: 'eastus'
  name: 'VMSnapshot'
  properties: {
    autoUpgradeMinorVersion: true
    publisher: 'Microsoft.Azure.RecoveryServices'
    settings: {
      commandStartTimeUTCTicks: '639268464752094998'
      commandToExecute: 'Snapshot'
      locale: 'en-us'
      logsBlobUri: null
      objectStr: 'eyJiYWNrdXBNZXRhZGF0YSI6W3siS2V5IjoiT3BlcmF0aW9uSWQiLCJWYWx1ZSI6ImZkMmI0NDJiLTMwYTItNDUzZi1hMWU4LTljMzE3OTQ5MTMzNSJ9LHsiS2V5Ijoidm1JZCIsIlZhbHVlIjoiNGEwMWZkYzEtYjRjZC00YjM1LTk1YzktMmVlNzIzNDQ1M2JkIn0seyJLZXkiOiJDcmVhdGVkQnkiLCJWYWx1ZSI6IkNSUCJ9LHsiS2V5IjoiUGFyZW50UmVzb3VyY2VJZCIsIlZhbHVlIjoiJTJGU3Vic2NyaXB0aW9ucyUyRmIwNTgxYTIxLTZlNDYtNDAxNy1iMGYxLTM1MzBkMTFiMzViMyUyRlJlc291cmNlR3JvdXBzJTJGQVpVUkVCQUNLVVBSR19FQVNUVVNfMSUyRlZNUmVzdG9yZVBvaW50Q29sbGVjdGlvbnMlMkZBWlVSRUJBQ0tVUF9EQ1YtU0hSUFREQkRFVl8yMjg3MDA0NjYwMjg1NjYlMkZWTVJlc3RvcmVQb2ludHMlMkZBWlVSRUJBQ0tVUF8yMDI2MTAwNl8wMTIxMDkifV0sImR5bmFtaWNDb25maWdzRnJvbUNSUCI6W3siS2V5IjoiSXNTbmFwc2hvdFR0bEVuYWJsZWQiLCJWYWx1ZSI6ZmFsc2V9LHsiS2V5IjoiVXNlTWNjZlRvRmV0Y2hEc2FzRm9yQWxsRGlza3MiLCJWYWx1ZSI6dHJ1ZX0seyJLZXkiOiJVc2VNY2NmRm9yTGFkIiwiVmFsdWUiOnRydWV9LHsiS2V5IjoiRW5hYmxlVk1TbmFwc2hvdEV4dGVuc2lvblBvbGxpbmciLCJWYWx1ZSI6ZmFsc2V9XSwiaW5jbHVkZWREaXNrcyI6eyJkYXRhRGlza0x1bkxpc3QiOlswXSwiaW5zdGFudEFjY2Vzc0R1cmF0aW9uTWludXRlcyI6bnVsbCwiaXNBbnlEaXJlY3REcml2ZURpc2tJbmNsdWRlZCI6bnVsbCwiaXNBbnlEaXNrRXhjbHVkZWQiOmZhbHNlLCJpc0FueVdBRGlza0luY2x1ZGVkIjpudWxsLCJpc09TRGlza0luY2x1ZGVkIjp0cnVlLCJpc1ZNQURFRW5hYmxlZCI6bnVsbCwiaXNWbWdzQmxvYkluY2x1ZGVkIjpudWxsLCJpc1ZtbWRCbG9iSW5jbHVkZWQiOm51bGx9LCJzbmFwc2hvdFRhc2tUb2tlbiI6bnVsbH0='
      statusBlobUri: null
      taskId: '06a256ab-7e89-4b35-b219-7a52c30b5915'
      vmType: 'Microsoft.Compute/virtualMachines'
    }
    type: 'VMSnapshot'
    typeHandlerVersion: '1.0'
  }
}

resource DCV_SQL32DEV_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_SQL32DEV
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikedevservers'
      xmlCfg: null
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_SQLSTRMDEV_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_SQLSTRMDEV
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikedevserversdiag'
      xmlCfg: null
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_SQLSTRMDEV_VMSnapshot 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_SQLSTRMDEV
  location: 'eastus'
  name: 'VMSnapshot'
  properties: {
    autoUpgradeMinorVersion: true
    publisher: 'Microsoft.Azure.RecoveryServices'
    settings: {
      commandStartTimeUTCTicks: '639268460755163836'
      commandToExecute: 'Snapshot'
      locale: 'en-us'
      logsBlobUri: null
      objectStr: 'eyJiYWNrdXBNZXRhZGF0YSI6W3siS2V5IjoiT3BlcmF0aW9uSWQiLCJWYWx1ZSI6ImUzNmYyODcxLTJkMzktNGI0ZC05ZDcxLTA3N2FkMDFkYTBiZSJ9LHsiS2V5Ijoidm1JZCIsIlZhbHVlIjoiYTVlZGQ0MWQtOTkxMi00Y2JkLWIxZGQtMTUzMjAyNmY1N2Y3In0seyJLZXkiOiJDcmVhdGVkQnkiLCJWYWx1ZSI6IkNSUCJ9LHsiS2V5IjoiUGFyZW50UmVzb3VyY2VJZCIsIlZhbHVlIjoiJTJGU3Vic2NyaXB0aW9ucyUyRmIwNTgxYTIxLTZlNDYtNDAxNy1iMGYxLTM1MzBkMTFiMzViMyUyRlJlc291cmNlR3JvdXBzJTJGQVpVUkVCQUNLVVBSR19FQVNUVVNfMSUyRlZNUmVzdG9yZVBvaW50Q29sbGVjdGlvbnMlMkZBWlVSRUJBQ0tVUF9EQ1YtU1FMU1RSTURFVl8yMjg2OTg1OTA0NTcyNzQlMkZWTVJlc3RvcmVQb2ludHMlMkZBWlVSRUJBQ0tVUF8yMDI2MTAwNl8wMTE0MjkifV0sImR5bmFtaWNDb25maWdzRnJvbUNSUCI6W3siS2V5IjoiSXNTbmFwc2hvdFR0bEVuYWJsZWQiLCJWYWx1ZSI6ZmFsc2V9LHsiS2V5IjoiVXNlTWNjZlRvRmV0Y2hEc2FzRm9yQWxsRGlza3MiLCJWYWx1ZSI6dHJ1ZX0seyJLZXkiOiJVc2VNY2NmRm9yTGFkIiwiVmFsdWUiOnRydWV9LHsiS2V5IjoiRW5hYmxlVk1TbmFwc2hvdEV4dGVuc2lvblBvbGxpbmciLCJWYWx1ZSI6ZmFsc2V9XSwiaW5jbHVkZWREaXNrcyI6eyJkYXRhRGlza0x1bkxpc3QiOlswXSwiaW5zdGFudEFjY2Vzc0R1cmF0aW9uTWludXRlcyI6bnVsbCwiaXNBbnlEaXJlY3REcml2ZURpc2tJbmNsdWRlZCI6bnVsbCwiaXNBbnlEaXNrRXhjbHVkZWQiOmZhbHNlLCJpc0FueVdBRGlza0luY2x1ZGVkIjpudWxsLCJpc09TRGlza0luY2x1ZGVkIjp0cnVlLCJpc1ZNQURFRW5hYmxlZCI6bnVsbCwiaXNWbWdzQmxvYkluY2x1ZGVkIjpudWxsLCJpc1ZtbWRCbG9iSW5jbHVkZWQiOm51bGx9LCJzbmFwc2hvdFRhc2tUb2tlbiI6bnVsbH0='
      statusBlobUri: null
      taskId: '3c12a4f4-37ec-48d5-b339-0ac6a5728b19'
      vmType: 'Microsoft.Compute/virtualMachines'
    }
    type: 'VMSnapshot'
    typeHandlerVersion: '1.0'
  }
}

resource DCV_TFSDEV_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_TFSDEV
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikedevserversdiag'
      xmlCfg: null
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_TFSDEV_VMSnapshot 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_TFSDEV
  location: 'eastus'
  name: 'VMSnapshot'
  properties: {
    autoUpgradeMinorVersion: true
    publisher: 'Microsoft.Azure.RecoveryServices'
    settings: {
      commandStartTimeUTCTicks: '639268462268682150'
      commandToExecute: 'Snapshot'
      locale: 'en-us'
      logsBlobUri: null
      objectStr: 'eyJiYWNrdXBNZXRhZGF0YSI6W3siS2V5IjoiT3BlcmF0aW9uSWQiLCJWYWx1ZSI6IjlhZGY5ZTg5LTQwNjMtNGJkYi1iM2Y0LWQ3OTFlYmU5MjA1NyJ9LHsiS2V5Ijoidm1JZCIsIlZhbHVlIjoiODk3MDJkZWYtM2FjZi00YWVkLWJkNTUtZmM0YjJiMGM1MjY4In0seyJLZXkiOiJDcmVhdGVkQnkiLCJWYWx1ZSI6IkNSUCJ9LHsiS2V5IjoiUGFyZW50UmVzb3VyY2VJZCIsIlZhbHVlIjoiJTJGU3Vic2NyaXB0aW9ucyUyRmIwNTgxYTIxLTZlNDYtNDAxNy1iMGYxLTM1MzBkMTFiMzViMyUyRlJlc291cmNlR3JvdXBzJTJGQVpVUkVCQUNLVVBSR19FQVNUVVNfMSUyRlZNUmVzdG9yZVBvaW50Q29sbGVjdGlvbnMlMkZBWlVSRUJBQ0tVUF9EQ1YtVEZTREVWXzIyODcwMDQ5NzY0NDgxMSUyRlZNUmVzdG9yZVBvaW50cyUyRkFaVVJFQkFDS1VQXzIwMjYxMDA2XzAxMTcwMSJ9XSwiZHluYW1pY0NvbmZpZ3NGcm9tQ1JQIjpbeyJLZXkiOiJJc1NuYXBzaG90VHRsRW5hYmxlZCIsIlZhbHVlIjpmYWxzZX0seyJLZXkiOiJVc2VNY2NmVG9GZXRjaERzYXNGb3JBbGxEaXNrcyIsIlZhbHVlIjp0cnVlfSx7IktleSI6IlVzZU1jY2ZGb3JMYWQiLCJWYWx1ZSI6dHJ1ZX0seyJLZXkiOiJFbmFibGVWTVNuYXBzaG90RXh0ZW5zaW9uUG9sbGluZyIsIlZhbHVlIjpmYWxzZX1dLCJpbmNsdWRlZERpc2tzIjp7ImRhdGFEaXNrTHVuTGlzdCI6WzBdLCJpbnN0YW50QWNjZXNzRHVyYXRpb25NaW51dGVzIjpudWxsLCJpc0FueURpcmVjdERyaXZlRGlza0luY2x1ZGVkIjpudWxsLCJpc0FueURpc2tFeGNsdWRlZCI6ZmFsc2UsImlzQW55V0FEaXNrSW5jbHVkZWQiOm51bGwsImlzT1NEaXNrSW5jbHVkZWQiOnRydWUsImlzVk1BREVFbmFibGVkIjpudWxsLCJpc1ZtZ3NCbG9iSW5jbHVkZWQiOm51bGwsImlzVm1tZEJsb2JJbmNsdWRlZCI6bnVsbH0sInNuYXBzaG90VGFza1Rva2VuIjpudWxsfQ=='
      statusBlobUri: null
      taskId: 'ab9be241-c8dd-45a9-836d-6e584565d9e4'
      vmType: 'Microsoft.Compute/virtualMachines'
    }
    type: 'VMSnapshot'
    typeHandlerVersion: '1.0'
  }
}

resource DCV_WEBDEV_enablevmaccess 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_WEBDEV
  location: 'eastus'
  name: 'enablevmaccess'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Compute'
    settings: {
      UserName: 'padmin'
    }
    type: 'VMAccessAgent'
    typeHandlerVersion: '2.0'
  }
}

resource DCV_WEBDEV_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_WEBDEV
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikedevserversdiag'
      xmlCfg: null
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_WEBDEV_VMSnapshot 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_WEBDEV
  location: 'eastus'
  name: 'VMSnapshot'
  properties: {
    autoUpgradeMinorVersion: true
    publisher: 'Microsoft.Azure.RecoveryServices'
    settings: {
      commandStartTimeUTCTicks: '639268479535206948'
      commandToExecute: 'Snapshot'
      locale: 'en-us'
      logsBlobUri: null
      objectStr: 'eyJiYWNrdXBNZXRhZGF0YSI6W3siS2V5IjoiT3BlcmF0aW9uSWQiLCJWYWx1ZSI6ImJiOWE1ZDAzLWJlM2MtNGU5MS1iNmVlLWNiNWNjNDAyYmExMSJ9LHsiS2V5Ijoidm1JZCIsIlZhbHVlIjoiMDU4NzUyNzQtYTFiZS00OTY3LWJjZTYtM2RjOGEzYTc0ZThiIn0seyJLZXkiOiJDcmVhdGVkQnkiLCJWYWx1ZSI6IkNSUCJ9LHsiS2V5IjoiUGFyZW50UmVzb3VyY2VJZCIsIlZhbHVlIjoiJTJGU3Vic2NyaXB0aW9ucyUyRmIwNTgxYTIxLTZlNDYtNDAxNy1iMGYxLTM1MzBkMTFiMzViMyUyRlJlc291cmNlR3JvdXBzJTJGQVpVUkVCQUNLVVBSR19FQVNUVVNfMSUyRlZNUmVzdG9yZVBvaW50Q29sbGVjdGlvbnMlMkZBWlVSRUJBQ0tVUF9EQ1YtV0VCREVWXzIyODcwMDIyMjc3NjQ3OCUyRlZNUmVzdG9yZVBvaW50cyUyRkFaVVJFQkFDS1VQXzIwMjYxMDA2XzAxNDU0NyJ9XSwiZHluYW1pY0NvbmZpZ3NGcm9tQ1JQIjpbeyJLZXkiOiJJc1NuYXBzaG90VHRsRW5hYmxlZCIsIlZhbHVlIjpmYWxzZX0seyJLZXkiOiJVc2VNY2NmVG9GZXRjaERzYXNGb3JBbGxEaXNrcyIsIlZhbHVlIjp0cnVlfSx7IktleSI6IlVzZU1jY2ZGb3JMYWQiLCJWYWx1ZSI6dHJ1ZX0seyJLZXkiOiJFbmFibGVWTVNuYXBzaG90RXh0ZW5zaW9uUG9sbGluZyIsIlZhbHVlIjpmYWxzZX1dLCJpbmNsdWRlZERpc2tzIjp7ImRhdGFEaXNrTHVuTGlzdCI6W10sImluc3RhbnRBY2Nlc3NEdXJhdGlvbk1pbnV0ZXMiOm51bGwsImlzQW55RGlyZWN0RHJpdmVEaXNrSW5jbHVkZWQiOm51bGwsImlzQW55RGlza0V4Y2x1ZGVkIjpmYWxzZSwiaXNBbnlXQURpc2tJbmNsdWRlZCI6bnVsbCwiaXNPU0Rpc2tJbmNsdWRlZCI6dHJ1ZSwiaXNWTUFERUVuYWJsZWQiOm51bGwsImlzVm1nc0Jsb2JJbmNsdWRlZCI6bnVsbCwiaXNWbW1kQmxvYkluY2x1ZGVkIjpudWxsfSwic25hcHNob3RUYXNrVG9rZW4iOm51bGx9'
      statusBlobUri: null
      taskId: 'e38175e7-e3e6-4122-8de1-6076798db877'
      vmType: 'Microsoft.Compute/virtualMachines'
    }
    type: 'VMSnapshot'
    typeHandlerVersion: '1.0'
  }
}

resource DCV_WEBDEVSQL_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_WEBDEVSQL
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikedevserversdiag'
      xmlCfg: null
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_WEBDEVSQL_VMSnapshot 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_WEBDEVSQL
  location: 'eastus'
  name: 'VMSnapshot'
  properties: {
    autoUpgradeMinorVersion: true
    publisher: 'Microsoft.Azure.RecoveryServices'
    settings: {
      commandStartTimeUTCTicks: '639268480135906665'
      commandToExecute: 'Snapshot'
      locale: 'en-us'
      logsBlobUri: null
      objectStr: 'eyJiYWNrdXBNZXRhZGF0YSI6W3siS2V5IjoiT3BlcmF0aW9uSWQiLCJWYWx1ZSI6IjJiOTU5MzRlLWZjMzQtNGFhNi04Yjk4LWRkYzU4YzBhMTdjNSJ9LHsiS2V5Ijoidm1JZCIsIlZhbHVlIjoiNGUyYWYwZmEtMGRmYi00ZTBlLWE2ZTMtZmEyYjZkZDFmNDJiIn0seyJLZXkiOiJDcmVhdGVkQnkiLCJWYWx1ZSI6IkNSUCJ9LHsiS2V5IjoiUGFyZW50UmVzb3VyY2VJZCIsIlZhbHVlIjoiJTJGU3Vic2NyaXB0aW9ucyUyRmIwNTgxYTIxLTZlNDYtNDAxNy1iMGYxLTM1MzBkMTFiMzViMyUyRlJlc291cmNlR3JvdXBzJTJGQVpVUkVCQUNLVVBSR19FQVNUVVNfMSUyRlZNUmVzdG9yZVBvaW50Q29sbGVjdGlvbnMlMkZBWlVSRUJBQ0tVUF9EQ1YtV0VCREVWU1FMXzIyODcwMDM0NTI5MDEyMCUyRlZNUmVzdG9yZVBvaW50cyUyRkFaVVJFQkFDS1VQXzIwMjYxMDA2XzAxNDY0NyJ9XSwiZHluYW1pY0NvbmZpZ3NGcm9tQ1JQIjpbeyJLZXkiOiJJc1NuYXBzaG90VHRsRW5hYmxlZCIsIlZhbHVlIjpmYWxzZX0seyJLZXkiOiJVc2VNY2NmVG9GZXRjaERzYXNGb3JBbGxEaXNrcyIsIlZhbHVlIjp0cnVlfSx7IktleSI6IlVzZU1jY2ZGb3JMYWQiLCJWYWx1ZSI6dHJ1ZX0seyJLZXkiOiJFbmFibGVWTVNuYXBzaG90RXh0ZW5zaW9uUG9sbGluZyIsIlZhbHVlIjpmYWxzZX1dLCJpbmNsdWRlZERpc2tzIjp7ImRhdGFEaXNrTHVuTGlzdCI6WzBdLCJpbnN0YW50QWNjZXNzRHVyYXRpb25NaW51dGVzIjpudWxsLCJpc0FueURpcmVjdERyaXZlRGlza0luY2x1ZGVkIjpudWxsLCJpc0FueURpc2tFeGNsdWRlZCI6ZmFsc2UsImlzQW55V0FEaXNrSW5jbHVkZWQiOm51bGwsImlzT1NEaXNrSW5jbHVkZWQiOnRydWUsImlzVk1BREVFbmFibGVkIjpudWxsLCJpc1ZtZ3NCbG9iSW5jbHVkZWQiOm51bGwsImlzVm1tZEJsb2JJbmNsdWRlZCI6bnVsbH0sInNuYXBzaG90VGFza1Rva2VuIjpudWxsfQ=='
      statusBlobUri: null
      taskId: 'a99449d3-4cd6-47da-91d1-998868340956'
      vmType: 'Microsoft.Compute/virtualMachines'
    }
    type: 'VMSnapshot'
    typeHandlerVersion: '1.0'
  }
}

resource DCV_AnalyticsD_AgentCommand 'Microsoft.Compute/virtualMachines/runCommands@2026-03-01' = {
  parent: DCV_AnalyticsD
  location: 'eastus'
  name: 'AgentCommand'
  properties: {
    asyncExecution: false
    source: {
      script: '$s1Path = dir "C:\\Program Files\\SentinelOne" -filter sentinelctl.exe -File -Recurse | select -expand directoryname\ncd $s1Path\n$agentId = .\\sentinelctl.exe agent_id\nwrite-host (@{ hostname = $env:computername; agentId = $agentId } | convertto-json)'
    }
    timeoutInSeconds: 0
  }
}

resource DCV_BiDev_AgentCommand 'Microsoft.Compute/virtualMachines/runCommands@2026-03-01' = {
  parent: DCV_BiDev
  location: 'eastus'
  name: 'AgentCommand'
  properties: {
    asyncExecution: false
    source: {
      script: '$s1Path = dir "C:\\Program Files\\SentinelOne" -filter sentinelctl.exe -File -Recurse | select -expand directoryname\ncd $s1Path\n$agentId = .\\sentinelctl.exe agent_id\nwrite-host (@{ hostname = $env:computername; agentId = $agentId } | convertto-json)'
    }
    timeoutInSeconds: 0
  }
}

resource DCV_FleetwaveD_AgentCommand 'Microsoft.Compute/virtualMachines/runCommands@2026-03-01' = {
  parent: DCV_FleetwaveD
  location: 'eastus'
  name: 'AgentCommand'
  properties: {
    asyncExecution: false
    source: {
      script: '$s1Path = dir "C:\\Program Files\\SentinelOne" -filter sentinelctl.exe -File -Recurse | select -expand directoryname\ncd $s1Path\n$agentId = .\\sentinelctl.exe agent_id\nwrite-host (@{ hostname = $env:computername; agentId = $agentId } | convertto-json)'
    }
    timeoutInSeconds: 0
  }
}

resource DCV_RPMLDev_AgentCommand 'Microsoft.Compute/virtualMachines/runCommands@2026-03-01' = {
  parent: DCV_RPMLDev
  location: 'eastus'
  name: 'AgentCommand'
  properties: {
    asyncExecution: false
    source: {
      script: '$s1Path = dir "C:\\Program Files\\SentinelOne" -filter sentinelctl.exe -File -Recurse | select -expand directoryname\ncd $s1Path\n$agentId = .\\sentinelctl.exe agent_id\nwrite-host (@{ hostname = $env:computername; agentId = $agentId } | convertto-json)'
    }
    timeoutInSeconds: 0
  }
}

resource DCV_SHRPTDBDEV_AgentCommand 'Microsoft.Compute/virtualMachines/runCommands@2026-03-01' = {
  parent: DCV_SHRPTDBDEV
  location: 'eastus'
  name: 'AgentCommand'
  properties: {
    asyncExecution: false
    source: {
      script: '$s1Path = dir "C:\\Program Files\\SentinelOne" -filter sentinelctl.exe -File -Recurse | select -expand directoryname\ncd $s1Path\n$agentId = .\\sentinelctl.exe agent_id\nwrite-host (@{ hostname = $env:computername; agentId = $agentId } | convertto-json)'
    }
    timeoutInSeconds: 0
  }
}

resource DCV_SQL32DEV_AgentCommand 'Microsoft.Compute/virtualMachines/runCommands@2026-03-01' = {
  parent: DCV_SQL32DEV
  location: 'eastus'
  name: 'AgentCommand'
  properties: {
    asyncExecution: false
    source: {
      script: '$s1Path = dir "C:\\Program Files\\SentinelOne" -filter sentinelctl.exe -File -Recurse | select -expand directoryname\ncd $s1Path\n$agentId = .\\sentinelctl.exe agent_id\nwrite-host (@{ hostname = $env:computername; agentId = $agentId } | convertto-json)'
    }
    timeoutInSeconds: 0
  }
}

resource DCV_SQLSTRMDEV_AgentCommand 'Microsoft.Compute/virtualMachines/runCommands@2026-03-01' = {
  parent: DCV_SQLSTRMDEV
  location: 'eastus'
  name: 'AgentCommand'
  properties: {
    asyncExecution: false
    source: {
      script: '$s1Path = dir "C:\\Program Files\\SentinelOne" -filter sentinelctl.exe -File -Recurse | select -expand directoryname\ncd $s1Path\n$agentId = .\\sentinelctl.exe agent_id\nwrite-host (@{ hostname = $env:computername; agentId = $agentId } | convertto-json)'
    }
    timeoutInSeconds: 0
  }
}

resource DCV_TFSDEV_AgentCommand 'Microsoft.Compute/virtualMachines/runCommands@2026-03-01' = {
  parent: DCV_TFSDEV
  location: 'eastus'
  name: 'AgentCommand'
  properties: {
    asyncExecution: false
    source: {
      script: '$s1Path = dir "C:\\Program Files\\SentinelOne" -filter sentinelctl.exe -File -Recurse | select -expand directoryname\ncd $s1Path\n$agentId = .\\sentinelctl.exe agent_id\nwrite-host (@{ hostname = $env:computername; agentId = $agentId } | convertto-json)'
    }
    timeoutInSeconds: 0
  }
}

resource DCV_WEBDEV_AgentCommand 'Microsoft.Compute/virtualMachines/runCommands@2026-03-01' = {
  parent: DCV_WEBDEV
  location: 'eastus'
  name: 'AgentCommand'
  properties: {
    asyncExecution: false
    source: {
      script: '$s1Path = dir "C:\\Program Files\\SentinelOne" -filter sentinelctl.exe -File -Recurse | select -expand directoryname\ncd $s1Path\n$agentId = .\\sentinelctl.exe agent_id\nwrite-host (@{ hostname = $env:computername; agentId = $agentId } | convertto-json)'
    }
    timeoutInSeconds: 0
  }
}

resource DCV_WEBDEVSQL_AgentCommand 'Microsoft.Compute/virtualMachines/runCommands@2026-03-01' = {
  parent: DCV_WEBDEVSQL
  location: 'eastus'
  name: 'AgentCommand'
  properties: {
    asyncExecution: false
    source: {
      script: '$s1Path = dir "C:\\Program Files\\SentinelOne" -filter sentinelctl.exe -File -Recurse | select -expand directoryname\ncd $s1Path\n$agentId = .\\sentinelctl.exe agent_id\nwrite-host (@{ hostname = $env:computername; agentId = $agentId } | convertto-json)'
    }
    timeoutInSeconds: 0
  }
}

resource pikedevservers_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikedevservers
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource pikedevserversdiag_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikedevserversdiag
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_pikedevservers_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikedevservers
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_pikedevserversdiag_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikedevserversdiag
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource DCV_AnalyticsD 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-AnalyticsD'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikedevserversdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_analyticsd987.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-AnalyticsD'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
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
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-AnalyticsD_df07a832b67d456cb9ec0053e1033ed3')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-AnalyticsD_df07a832b67d456cb9ec0053e1033ed3'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'dev'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource DCV_BiDev 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-BiDev'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikedevserversdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_bidev527.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-BiDev'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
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
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-BiDev_540d2c458a5349d6ad13808bcb4f95f6')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-BiDev_540d2c458a5349d6ad13808bcb4f95f6'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'dev'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource DCV_FleetwaveD 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-FleetwaveD'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikedevserversdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_fleetwaved45.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-FleetwaveD'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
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
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-FleetwaveD_165972185d744db59c92c6c49d4fab34')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-FleetwaveD_165972185d744db59c92c6c49d4fab34'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'Fleetwave'
    aum: 'dev'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource DCV_RPMLDev 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-RPMLDev'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikedevserversdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_rpmldev2.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-RPMLDev'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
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
          caching: 'None'
          createOption: 'Empty'
          diskSizeGB: 500
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-RPMLDev-Data_eff27f403cdc488bb968a2fd27310eca')
            storageAccountType: 'Standard_LRS'
          }
          name: 'DCV-RPMLDev-Data_eff27f403cdc488bb968a2fd27310eca'
          toBeDetached: false
        }
      ]
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-RPMLDev_642511f15333451695799662b40d9fa9')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-RPMLDev_642511f15333451695799662b40d9fa9'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'dev'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource DCV_SHRPTDBDEV 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-SHRPTDBDEV'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikedevserversdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_shrptdbdev451.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-SHRPTDBDEV'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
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
          createOption: 'Empty'
          diskSizeGB: 1023
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-SHRPTDBDEV-20170801-101145_ab4ba382ec2643c39af9dcee41fe5755')
            storageAccountType: 'Standard_LRS'
          }
          name: 'DCV-SHRPTDBDEV-20170801-101145_ab4ba382ec2643c39af9dcee41fe5755'
          toBeDetached: false
        }
      ]
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 150
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-SHRPTDBDEV_748a05749cc24686991e34529737c94b')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-SHRPTDBDEV_748a05749cc24686991e34529737c94b'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'dev'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource DCV_SQL32DEV 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-SQL32DEV'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikedevservers.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_E2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_sql32dev505.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-SQL32DEV'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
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
          diskSizeGB: 1023
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'Data_Drive')
            storageAccountType: 'Standard_LRS'
          }
          name: 'Data_Drive'
          toBeDetached: false
        }
      ]
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-SQL32DEV_OsDisk_1_6e992f3404f340a892a9aa62e28d5dd3')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-SQL32DEV_OsDisk_1_6e992f3404f340a892a9aa62e28d5dd3'
        osType: 'Windows'
      }
    }
  }
  tags: {
    ServerType: 'SQL'
    aum: 'dev'
  }
  dependsOn: [
    pikedevservers
  ]
}

resource DCV_SQLSTRMDEV 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-SQLSTRMDEV'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikedevserversdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_sqlstrmdev472.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-SQLSTRMDEV'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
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
          caching: 'ReadOnly'
          createOption: 'Empty'
          diskSizeGB: 200
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-SQLSTRMDEV-20170921-103119_4f3081ed26bc4df88243137220a5e031')
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-SQLSTRMDEV-20170921-103119_4f3081ed26bc4df88243137220a5e031'
          toBeDetached: false
        }
      ]
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-SQLSTRMDEV_3c9ed5d1267d41d38a35954c08007620')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-SQLSTRMDEV_3c9ed5d1267d41d38a35954c08007620'
        osType: 'Windows'
      }
    }
  }
  tags: {
    ServerType: 'SQL'
    aum: 'dev'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource DCV_TFSDEV 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-TFSDEV'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikedevserversdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_tfsdev742.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-TFSDEV'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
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
          caching: 'None'
          createOption: 'Empty'
          diskSizeGB: 1023
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-TFSDEV-20170822-DATA1_cabb6656fdf74af38610b3594c4b41b2')
            storageAccountType: 'Standard_LRS'
          }
          name: 'DCV-TFSDEV-20170822-DATA1_cabb6656fdf74af38610b3594c4b41b2'
          toBeDetached: false
        }
      ]
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 137
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-TFSDEV_2fe4d0f804b14aeda5af283ad71fa409')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-TFSDEV_2fe4d0f804b14aeda5af283ad71fa409'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'dev'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource DCV_WEBDEV 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-WEBDEV'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikedevserversdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_webdev233.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-WEBDEV'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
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
          caching: 'None'
          createOption: 'Attach'
          deleteOption: 'Detach'
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'WindowsServer2022UpgradeDisk')
            storageAccountType: 'Standard_LRS'
          }
          name: 'WindowsServer2022UpgradeDisk'
          toBeDetached: false
          writeAcceleratorEnabled: false
        }
      ]
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-WEBDEV_14f07825102f45dfbc3ec24074b55412')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-WEBDEV_14f07825102f45dfbc3ec24074b55412'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'dev'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource DCV_WEBDEVSQL 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-WEBDEVSQL'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikedevserversdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_webdevsql161.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-WEBDEVSQL'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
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
          caching: 'ReadOnly'
          createOption: 'Empty'
          diskSizeGB: 500
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-WEBDEVSQL-20171121-120332_450103cb66ba4d18a5bd8eddd4021a17')
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-WEBDEVSQL-20171121-120332_450103cb66ba4d18a5bd8eddd4021a17'
          toBeDetached: false
        }
      ]
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-WEBDEVSQL_a6a9c661c5c34de2ba7d06cb5c71f8b9')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-WEBDEVSQL_a6a9c661c5c34de2ba7d06cb5c71f8b9'
        osType: 'Windows'
      }
    }
  }
  tags: {
    ServerType: 'SQL'
    aum: 'dev'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevservers_default_bootdiagnostics_dcvanlysi_90317adb_d8fb_41f4_a077_40e96e9bf299 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevservers_default
  name: 'bootdiagnostics-dcvanlysi-90317adb-d8fb-41f4-a077-40e96e9bf299'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevservers
  ]
}

resource pikedevservers_default_bootdiagnostics_dcvappdev_09be162a_bcdf_429c_813e_75e8d319499e 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevservers_default
  name: 'bootdiagnostics-dcvappdev-09be162a-bcdf-429c-813e-75e8d319499e'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevservers
  ]
}

resource pikedevservers_default_bootdiagnostics_dcvbidev_5988c2d4_8d55_4eef_be72_700680d7e01c 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevservers_default
  name: 'bootdiagnostics-dcvbidev-5988c2d4-8d55-4eef-be72-700680d7e01c'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevservers
  ]
}

resource pikedevservers_default_bootdiagnostics_dcvcdedev_091170c0_03d3_416d_a9af_e1717edc3961 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevservers_default
  name: 'bootdiagnostics-dcvcdedev-091170c0-03d3-416d-a9af-e1717edc3961'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevservers
  ]
}

resource pikedevservers_default_bootdiagnostics_dcvdyncld_e3df9174_55aa_42a7_a920_956728b2d531 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevservers_default
  name: 'bootdiagnostics-dcvdyncld-e3df9174-55aa-42a7-a920-956728b2d531'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevservers
  ]
}

resource pikedevservers_default_bootdiagnostics_dcvfincld_3752fa33_f61b_4a2e_a3c0_d961214e7f6b 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevservers_default
  name: 'bootdiagnostics-dcvfincld-3752fa33-f61b-4a2e-a3c0-d961214e7f6b'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevservers
  ]
}

resource pikedevservers_default_bootdiagnostics_dcvgp10te_1540f668_6678_493c_b2b5_ca2ff6f0d233 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevservers_default
  name: 'bootdiagnostics-dcvgp10te-1540f668-6678-493c-b2b5-ca2ff6f0d233'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevservers
  ]
}

resource pikedevservers_default_bootdiagnostics_dcvgpupgr_b1e5362e_2cf1_4657_9759_98636db1500a 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevservers_default
  name: 'bootdiagnostics-dcvgpupgr-b1e5362e-2cf1-4657-9759-98636db1500a'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevservers
  ]
}

resource pikedevservers_default_bootdiagnostics_dcvremote_33f10deb_b3a5_4255_9ac7_fd4ef5e5ce8d 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevservers_default
  name: 'bootdiagnostics-dcvremote-33f10deb-b3a5-4255-9ac7-fd4ef5e5ce8d'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevservers
  ]
}

resource pikedevservers_default_bootdiagnostics_dcvshrptd_93347151_d687_4478_8382_6fbb72c7a499 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevservers_default
  name: 'bootdiagnostics-dcvshrptd-93347151-d687-4478-8382-6fbb72c7a499'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevservers
  ]
}

resource pikedevservers_default_bootdiagnostics_dcvsql32d_9a10a359_82fb_4bc7_886b_5fd19dca7f8c 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevservers_default
  name: 'bootdiagnostics-dcvsql32d-9a10a359-82fb-4bc7-886b-5fd19dca7f8c'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevservers
  ]
}

resource pikedevservers_default_bootdiagnostics_dcvsqlcld_7c50f5d2_7e72_4abc_867d_29b06aa4a7df 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevservers_default
  name: 'bootdiagnostics-dcvsqlcld-7c50f5d2-7e72-4abc-867d-29b06aa4a7df'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevservers
  ]
}

resource pikedevservers_default_bootdiagnostics_dcvsqlstr_6507022d_03fc_44a3_b0c3_631a63c4e00f 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevservers_default
  name: 'bootdiagnostics-dcvsqlstr-6507022d-03fc-44a3-b0c3-631a63c4e00f'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevservers
  ]
}

resource pikedevservers_default_bootdiagnostics_dcvssrsde_7b33bda0_b59c_4d0c_8856_f5fb2c35fc6a 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevservers_default
  name: 'bootdiagnostics-dcvssrsde-7b33bda0-b59c-4d0c-8856-f5fb2c35fc6a'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevservers
  ]
}

resource pikedevservers_default_bootdiagnostics_dcvtimber_836d94ab_63ae_4dd0_ba99_09853a9c0660 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevservers_default
  name: 'bootdiagnostics-dcvtimber-836d94ab-63ae-4dd0-ba99-09853a9c0660'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevservers
  ]
}

resource pikedevservers_default_vhds 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevservers_default
  name: 'vhds'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevservers
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_cvuipsqld_0b58205a_04ad_44dc_9406_34b84b475cbd 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-cvuipsqld-0b58205a-04ad-44dc-9406-34b84b475cbd'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcv811dev_e82769ac_2699_48da_8d6c_04f576444552 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcv811dev-e82769ac-2699-48da-8d6c-04f576444552'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcv811_ed8e1238_ca20_4a56_9ee8_2090f79fb1d0 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcv811-ed8e1238-ca20-4a56-9ee8-2090f79fb1d0'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvairwat_68faea0e_b789_4220_b1fb_9dc36d829b9a 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvairwat-68faea0e-b789-4220-b1fb-9dc36d829b9a'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvanalyt_a381df00_6e2d_4409_93ef_2c0a2a875bfe 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvanalyt-a381df00-6e2d-4409-93ef-2c0a2a875bfe'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvanlysi_6110cece_de07_4c2a_a6a9_e0134af27130 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvanlysi-6110cece-de07-4c2a-a6a9-e0134af27130'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvappdev_f36a84f0_8c6a_482c_872d_641d0357fb53 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvappdev-f36a84f0-8c6a-482c-872d-641d0357fb53'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvazdevp_4b240031_8e33_41bb_9787_9f4066601198 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvazdevp-4b240031-8e33-41bb-9787-9f4066601198'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvazstgp_3e6f54dd_6e53_409b_a113_e1a2108839f2 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvazstgp-3e6f54dd-6e53-409b-a113-e1a2108839f2'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvbidev_8230ff09_7dd7_4508_b5e6_3f58dc3fabe5 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvbidev-8230ff09-7dd7-4508-b5e6-3f58dc3fabe5'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvblockc_47fbd673_9520_4c72_8d2e_1e071c37c4da 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvblockc-47fbd673-9520-4c72-8d2e-1e071c37c4da'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvcdedev_dc5fd4c5_5df9_435e_b132_a7b22815e90f 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvcdedev-dc5fd4c5-5df9-435e-b132-a7b22815e90f'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvdyncld_015df8af_adff_44a9_99bf_0b6c799c094e 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvdyncld-015df8af-adff-44a9-99bf-0b6c799c094e'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcverwin_3bc3d6e4_eb5b_4043_a44f_d62d78fde165 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcverwin-3bc3d6e4-eb5b-4043-a44f-d62d78fde165'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvfincld_854c6673_5997_4970_bc19_e96bf0a36bcc 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvfincld-854c6673-5997-4970-bc19-e96bf0a36bcc'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvfleets_71881700_07a7_43c3_a17b_76bb260634c2 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvfleets-71881700-07a7-43c3-a17b-76bb260634c2'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvfleetw_61c57260_1d59_4b6c_88c7_21248136882f 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvfleetw-61c57260-1d59-4b6c-88c7-21248136882f'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvgp10te_a5c1ac55_eb83_40d8_bdc7_7c31654a8a1d 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvgp10te-a5c1ac55-eb83-40d8-bdc7-7c31654a8a1d'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvgpupgr_e5592ad0_91b2_4d47_8594_2f962f1460e5 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvgpupgr-e5592ad0-91b2-4d47-8594-2f962f1460e5'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvgridas_1b473181_b2c4_4973_acde_597f15876b6f 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvgridas-1b473181-b2c4-4973-acde-597f15876b6f'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvjohn_e8c66457_3087_437b_b819_3eaf1ec7c929 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvjohn-e8c66457-3087-437b-b819-3eaf1ec7c929'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvlanswp_1f6558f5_bbbf_4532_98a2_25995f559289 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvlanswp-1f6558f5-bbbf-4532-98a2-25995f559289'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvlanswp_823778ab_473c_43d4_b2d0_de35795eff76 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvlanswp-823778ab-473c-43d4-b2d0-de35795eff76'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvlanswp_f5d4f009_f65a_4f06_b5de_78cf9a051bd0 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvlanswp-f5d4f009-f65a-4f06-b5de-78cf9a051bd0'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvlicasp_01014d32_3810_4b3a_a5fe_0d454a9d4f27 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvlicasp-01014d32-3810-4b3a-a5fe-0d454a9d4f27'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvlicasp_2850c2cc_5cc6_4677_8f1d_83879521113d 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvlicasp-2850c2cc-5cc6-4677-8f1d-83879521113d'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvlicerw_bc28cdf1_4403_4db9_9bd8_9efe721c7051 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvlicerw-bc28cdf1-4403-4db9-9bd8-9efe721c7051'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvlicgeo_c4573361_f608_4a14_9971_92914feadd16 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvlicgeo-c4573361-f608-4a14-9971-92914feadd16'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvlicmca_74a8b045_dc90_43f5_9b72_03f3c79c02b3 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvlicmca-74a8b045-dc90-43f5-9b72-03f3c79c02b3'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvlsconn_b7a0fb22_4d92_4aed_9b32_7f81654170e0 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvlsconn-b7a0fb22-4d92-4aed-9b32-7f81654170e0'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvoracle_ca2cf7ee_a575_4667_84d2_60c88ace3166 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvoracle-ca2cf7ee-a575-4667-84d2-60c88ace3166'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvpikess_7a4e3a2d_a566_49ad_a2c4_d23c4ae5d164 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvpikess-7a4e3a2d-a566-49ad-a2c4-d23c4ae5d164'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvpikest_5b82c7d1_5971_4b8e_a30b_3b3274dea2e9 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvpikest-5b82c7d1-5971-4b8e-a30b-3b3274dea2e9'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvprodte_2c28c3bc_b2b2_48db_b5eb_ae6396f10bfc 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvprodte-2c28c3bc-b2b2-48db-b5eb-ae6396f10bfc'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvptwebd_ddf536c6_5abd_4f91_ac98_22cca75b8bd9 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvptwebd-ddf536c6-5abd-4f91-ac98-22cca75b8bd9'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvremote_95e7e2f2_3204_4fa5_8653_ac9c0a5a2320 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvremote-95e7e2f2-3204-4fa5-8653-ac9c0a5a2320'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvrpbot0_5fd1a534_988b_4314_b17e_731d98433e00 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvrpbot0-5fd1a534-988b-4314-b17e-731d98433e00'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvrpmlde_6ae97b51_9a17_49b4_8b9a_3280b84420a6 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvrpmlde-6ae97b51-9a17-49b4-8b9a-3280b84420a6'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvrpsqld_9184296b_0128_4a4c_b67c_d0bbf8e94b1f 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvrpsqld-9184296b-0128-4a4c-b67c-d0bbf8e94b1f'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvsecrep_f43e2c57_5b83_4252_ac74_51801c7d1833 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvsecrep-f43e2c57-5b83-4252-ac74-51801c7d1833'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvshrptd_4a01fdc1_b4cd_4b35_95c9_2ee7234453bd 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvshrptd-4a01fdc1-b4cd-4b35-95c9-2ee7234453bd'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvsqlcld_503589fd_92aa_436b_b45c_57994011e103 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvsqlcld-503589fd-92aa-436b-b45c-57994011e103'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvsqlstr_a5edd41d_9912_4cbd_b1dd_1532026f57f7 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvsqlstr-a5edd41d-9912-4cbd-b1dd-1532026f57f7'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvssrsde_9b7dbc92_39b9_4480_8a95_6c825791b222 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvssrsde-9b7dbc92-39b9-4480-8a95-6c825791b222'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvstmlw_f3f1f209_3672_4d58_8dea_5fc634aafbb6 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvstmlw-f3f1f209-3672-4d58-8dea-5fc634aafbb6'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvtfsdev_89702def_3acf_4aed_bd55_fc4b2b0c5268 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvtfsdev-89702def-3acf-4aed-bd55-fc4b2b0c5268'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvtimber_b589e363_7760_49af_843a_4cf2f3d57e40 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvtimber-b589e363-7760-49af-843a-4cf2f3d57e40'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvuipcvd_ae4e837e_abc1_4af6_bc83_b28b034a8f99 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvuipcvd-ae4e837e-abc1-4af6-bc83-b28b034a8f99'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvuiporc_5a364af8_7206_4178_8462_177da3e7fda1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvuiporc-5a364af8-7206-4178-8462-177da3e7fda1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvuiporc_70e20328_50cb_4347_8dd8_e462eb4ca04f 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvuiporc-70e20328-50cb-4347-8dd8-e462eb4ca04f'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvuipsql_0d506fba_11e4_4396_ab56_0f52b71ccc9b 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvuipsql-0d506fba-11e4-4396-ab56-0f52b71ccc9b'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvuipts0_78eb5cf5_afad_440c_8471_d59ea573a6cc 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvuipts0-78eb5cf5-afad-440c-8471-d59ea573a6cc'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvuipts0_dd314fb4_92d2_44b2_96b1_9867b899844e 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvuipts0-dd314fb4-92d2-44b2-96b1-9867b899844e'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvwebdev_05875274_a1be_4967_bce6_3dc8a3a74e8b 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvwebdev-05875274-a1be-4967-bce6-3dc8a3a74e8b'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvwebdev_4e2af0fa_0dfb_4e0e_a6e3_fa2b6dd1f42b 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvwebdev-4e2af0fa-0dfb-4e0e-a6e3-fa2b6dd1f42b'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dcvzonar_e8dcd64b_dd7a_445c_ac27_2c5a72ef29c2 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dcvzonar-e8dcd64b-dd7a-445c-ac27-2c5a72ef29c2'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_dvcrpmlde_596d484c_14c1_4534_b579_6810332665ba 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-dvcrpmlde-596d484c-14c1-4534-b579-6810332665ba'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

resource pikedevserversdiag_default_bootdiagnostics_test_712ce1c5_40dc_4258_8f77_ef852dc7ee17 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedevserversdiag_default
  name: 'bootdiagnostics-test-712ce1c5-40dc-4258-8f77-ef852dc7ee17'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedevserversdiag
  ]
}

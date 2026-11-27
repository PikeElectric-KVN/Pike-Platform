// workloads/microsoft-azure-enterprise/prod/Pike-StagingServers/main.bicep
// DRAFT scaffolded 2026-10-06 (hand-assembled; see note below) from an export of
// resource group 'Pike-StagingServers' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// NOT produced by ci/units/scaffold-adoption.sh directly: curation keeps 965
// resources here, over Bicep's default 800-resource max-resources linter
// cap, so az bicep decompile needed a local bicepconfig.json with that rule
// off. This file was assembled by hand in the same shape the script
// produces, using the same curation (ci/units/lib/export-curation.jq) and
// az bicep decompile the script runs. See GAPS.md #86.
//
// Update 2026-10-06: the what-if gate found this unit still over ARM's
// actual (non-configurable) 800-resource deployment limit -- the
// bicepconfig.json max-resources override only silences the linter, not
// ARM itself. Added the wad-diagnostics-table curation rule and re-applied
// it by hand (908 WAD/classic-diagnostics tables dropped, see below),
// bringing this unit from 965 to 57 resources. See GAPS.md #86.
//
// Update 2026-10-06 (second pass): the what-if gate also found the same
// VM-extension drift confirmed on Pike-SQL-Staging: IaaSDiagnostics'
// settings.WadCfg (DCV-PCSSTGES, DCV-WEBSTG) was missing -- the decompile
// wrote settings.xmlCfg: null instead -- and VMSnapshot's settings
// (AZUV-DMZSQL, AZUV-DMZWEBSTG, DCV-PCSSTGES, DCV-WEBSTG) are Azure
// Backup's one-shot per-job payload. Fixed the same way: added the real
// WadCfg (confirmed via `az resource show` per VM) and curated out the 4
// VMSnapshot resources (azure-backup-vmsnapshot rule). See GAPS.md #86.
//
// Update 2026-10-29 (codify live drift): VM DCV-PCSSTGES and its NIC
// dcv-pcsstges451 no longer exist live (deleted in the portal by the cloud
// team), so the VM, its IaaSDiagnostics extension, its AgentCommand
// runCommand and the NIC were removed from code. Its OS disk and the
// Azure Backup restore points are still live and are not declared here.
//
// Read-only back-references stripped (18); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   18  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (1,032 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   116  arc-sql-instance: a SQL Server instance, database or availability group discovered on an Arc-connected machine by the SQL Server extension, not created by ARM. Its properties are inventory and telemetry (edition, version, patch level, last inventory upload) and the extension re-reports them. Same shape as arc-machine, one layer up: the machine is the projection of the server, this is the projection of what is running on it
//   4  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits
//   908  wad-diagnostics-table: a table the classic Azure Diagnostics (WAD/IaaSDiagnostics on Windows, LinuxDiagnostic on Linux) VM extension creates automatically in its configured storage account, not created by ARM -- found once this unit's resource count alone tripped ARM's 800-resource deployment limit; see the Update note above and GAPS.md #86
//   4  azure-backup-vmsnapshot: the Azure Backup VMSnapshot extension's settings are a one-shot payload for whichever backup job last ran, not configuration -- see the second Update note above and GAPS.md #86

resource DCV_UIPORCH_TST_OsDisk_1_0f74a8c2d08b4f5ead9c320d7ee0cd10 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-UIPORCH-TST_OsDisk_1_0f74a8c2d08b4f5ead9c320d7ee0cd10'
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

resource DCV_UIPTS01_UAT 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-UIPTS01-UAT'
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

resource azuv_dmzsql385 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'azuv-dmzsql385'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'azuv-dmzsql385', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.2.5'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-DMZ1/providers/Microsoft.Network/networkSecurityGroups/NSG-DMZ1'
      resourceGroup: 'NSG-DMZ1'
    }
    nicType: 'Standard'
  }
}

resource azuv_dmzwebstg187 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'azuv-dmzwebstg187'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'azuv-dmzwebstg187', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.2.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-DMZ1/providers/Microsoft.Network/networkSecurityGroups/NSG-DMZ1'
      resourceGroup: 'NSG-DMZ1'
    }
    nicType: 'Standard'
  }
}

resource dcv_remotestage181 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-remotestage181'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-remotestage181', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.20.9'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Stage'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Stage/providers/Microsoft.Network/networkSecurityGroups/NSG-Stage'
      resourceGroup: 'NSG-Stage'
    }
    nicType: 'Standard'
  }
}

resource dcv_uiporch_tst284 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-uiporch-tst284'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-uiporch-tst284', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.20.10'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Stage'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Stage/providers/Microsoft.Network/networkSecurityGroups/NSG-Stage'
      resourceGroup: 'NSG-Stage'
    }
    nicType: 'Standard'
  }
}

resource dcv_webstg371 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-webstg371'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-webstg371', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.20.5'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Stage'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Stage/providers/Microsoft.Network/networkSecurityGroups/NSG-Stage'
      resourceGroup: 'NSG-Stage'
    }
    nicType: 'Standard'
  }
}

resource AZUV_DMZWEBDEV_public_ip 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'AZUV-DMZWEBDEV-public-ip'
  properties: {
    dnsSettings: {
      domainNameLabel: 'azuv-dmzwebdev'
      fqdn: 'azuv-dmzwebdev.eastus.cloudapp.azure.com'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '20.237.110.252'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  zones: [
    '1'
    '2'
    '3'
  ]
}

resource AZUV_DMZWEBQA_public_ip 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'AZUV-DMZWEBQA-public-ip'
  properties: {
    dnsSettings: {
      domainNameLabel: 'azuv-dmzwebdqa'
      fqdn: 'azuv-dmzwebdqa.eastus.cloudapp.azure.com'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '20.237.111.61'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  zones: [
    '1'
    '2'
    '3'
  ]
}

resource azuv_dmzwebstg_public_ip 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'azuv-dmzwebstg-public-ip'
  properties: {
    ddosSettings: {
      protectionMode: 'VirtualNetworkInherited'
    }
    dnsSettings: {
      domainNameLabel: 'azuv-dmzwebstg'
      fqdn: 'azuv-dmzwebstg.eastus.cloudapp.azure.com'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '52.168.171.117'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource pikestagingservers 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikestagingservers'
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

resource pikestagingservers555 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikestagingservers555'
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
      bypass: 'None'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: false
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource pikestagingserversdiag 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikestagingserversdiag'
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

resource DCV_WEBSTG 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-WEBSTG'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikeiaasdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_webstg371.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-WEBSTG'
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
          id: resourceId('Microsoft.Compute/disks', 'DCV-WEBSTG_f8bab804095f46f6b9a06b12264ac55f')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-WEBSTG_f8bab804095f46f6b9a06b12264ac55f'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'dev'
  }
}

resource AZUV_DMZSQL_AzureNetworkWatcherExtension 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: Microsoft_Compute_virtualMachines_AZUV_DMZSQL
  location: 'eastus'
  name: 'AzureNetworkWatcherExtension'
  properties: {
    autoUpgradeMinorVersion: true
    publisher: 'Microsoft.Azure.NetworkWatcher'
    type: 'NetworkWatcherAgentWindows'
    typeHandlerVersion: '1.4'
  }
}

resource AZUV_DMZSQL_enablevmaccess 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: Microsoft_Compute_virtualMachines_AZUV_DMZSQL
  location: 'eastus'
  name: 'enablevmaccess'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Compute'
    settings: {
      userName: 'padmin'
    }
    type: 'VMAccessAgent'
    typeHandlerVersion: '2.0'
  }
}


resource AZUV_DMZWEBSTG_AzureNetworkWatcherExtension 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: AZUV_DMZWEBSTG
  location: 'eastus'
  name: 'AzureNetworkWatcherExtension'
  properties: {
    autoUpgradeMinorVersion: true
    publisher: 'Microsoft.Azure.NetworkWatcher'
    type: 'NetworkWatcherAgentWindows'
    typeHandlerVersion: '1.4'
  }
}

resource AZUV_DMZWEBSTG_enablevmaccess 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: AZUV_DMZWEBSTG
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



resource DCV_WEBSTG_enablevmaccess 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_WEBSTG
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

resource DCV_WEBSTG_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_WEBSTG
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
      StorageAccount: 'pikeiaasdiag'
      WadCfg: {
        DiagnosticMonitorConfiguration: {
          DiagnosticInfrastructureLogs: {
            scheduledTransferLogLevelFilter: 'Error'
          }
          Metrics: {
            MetricAggregation: [
              {
                scheduledTransferPeriod: 'PT1H'
              }
              {
                scheduledTransferPeriod: 'PT1M'
              }
            ]
            resourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-StagingServers/providers/Microsoft.Compute/virtualMachines/DCV-WEBSTG'
          }
          PerformanceCounters: {
            PerformanceCounterConfiguration: [
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Processor Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Privileged Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% User Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\Processor Frequency'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Thread Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Handle Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\System Up Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Context Switches/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processor Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\% Committed Bytes In Use'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Available Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Committed Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Cache Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Paged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Nonpaged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pages/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Page Faults/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set - Private'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Read Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Write Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Idle Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Read Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Write Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Transfers/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Reads/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Writes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Transfer'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Read'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Write'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Read Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Write Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Free Space'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Free Megabytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Total/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Outbound Errors'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received Errors'
                sampleRate: 'PT1M'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          WindowsEventLog: {
            DataSource: [
              {
                name: 'Application!*[System[(Level = 1 or Level = 2 or Level = 3)]]'
              }
              {
                name: 'Security!*[System[band(Keywords,4503599627370496)]]'
              }
              {
                name: 'System!*[System[(Level = 1 or Level = 2 or Level = 3)]]'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          overallQuotaInMB: 5120
        }
      }
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}


resource AZUV_DMZWEBSTG_AgentCommand 'Microsoft.Compute/virtualMachines/runCommands@2026-03-01' = {
  parent: AZUV_DMZWEBSTG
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

resource DCV_WEBSTG_AgentCommand 'Microsoft.Compute/virtualMachines/runCommands@2026-03-01' = {
  parent: DCV_WEBSTG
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

resource DCV_WEBSTG_RunCommand 'Microsoft.Compute/virtualMachines/runCommands@2026-03-01' = {
  parent: DCV_WEBSTG
  location: 'eastus'
  name: 'RunCommand'
  properties: {
    asyncExecution: false
    source: {
      script: 'write-host $env:computername'
    }
    timeoutInSeconds: 0
  }
}

resource azuv_dmzsql 'Microsoft.SqlVirtualMachine/sqlVirtualMachines@2023-10-01' = {
  location: 'eastus'
  name: 'azuv-dmzsql'
  properties: {
    leastPrivilegeMode: 'NotSet'
    sqlImageOffer: 'SQL2016-WS2016'
    sqlImageSku: 'Standard'
    sqlManagement: 'Full'
    sqlServerLicenseType: 'PAYG'
    virtualMachineResourceId: Microsoft_Compute_virtualMachines_AZUV_DMZSQL.id
  }
}

resource pikestagingservers_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikestagingservers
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

resource pikestagingservers555_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikestagingservers555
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
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource pikestagingserversdiag_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikestagingserversdiag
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

resource Microsoft_Storage_storageAccounts_fileServices_pikestagingservers_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikestagingservers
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

resource Microsoft_Storage_storageAccounts_fileServices_pikestagingserversdiag_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikestagingserversdiag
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

resource Microsoft_Compute_virtualMachines_AZUV_DMZSQL 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'AZUV-DMZSQL'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikestagingserversdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D4s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: azuv_dmzsql385.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'AZUV-DMZSQL'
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
          diskSizeGB: 1230
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'AZUV-DMZSQL-disk-1_cbaba8456669487caca9718362c9efe5')
            storageAccountType: 'Standard_LRS'
          }
          name: 'AZUV-DMZSQL-disk-1_cbaba8456669487caca9718362c9efe5'
          toBeDetached: false
        }
      ]
      imageReference: {
        offer: 'SQL2016SP1-WS2016'
        publisher: 'MicrosoftSQLServer'
        sku: 'Standard'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 150
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'AZUV-DMZSQL_c19dfa6a0cc64b65815e595993c5e1d3')
          storageAccountType: 'Standard_LRS'
        }
        name: 'AZUV-DMZSQL_c19dfa6a0cc64b65815e595993c5e1d3'
        osType: 'Windows'
      }
    }
  }
  tags: {
    ServerType: 'SQL'
    aum: 'prod'
  }
  dependsOn: [
    pikestagingserversdiag
  ]
}

resource AZUV_DMZWEBSTG 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'AZUV-DMZWEBSTG'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikestagingserversdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D8s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: azuv_dmzwebstg187.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'AZUV-DMZWEBSTG'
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
          diskSizeGB: 2500
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'AZUV-DMZWEBSTG-DATADISK1_83074452499a493eaa03e30295fa5f88')
            storageAccountType: 'Standard_LRS'
          }
          name: 'AZUV-DMZWEBSTG-DATADISK1_83074452499a493eaa03e30295fa5f88'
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
          id: resourceId('Microsoft.Compute/disks', 'AZUV-DMZWEBSTG_cae3758fda4441fe8c7208ed1bad1a6d')
          storageAccountType: 'Standard_LRS'
        }
        name: 'AZUV-DMZWEBSTG_cae3758fda4441fe8c7208ed1bad1a6d'
        osType: 'Windows'
      }
    }
  }
  tags: {
    DMZ: 'Yes'
    aum: 'dev'
  }
  dependsOn: [
    pikestagingserversdiag
  ]
}

resource pikestagingservers_default_azurebackup_19328804c24c878_c80400057247b4a 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikestagingservers_default
  name: 'azurebackup-19328804c24c878-c80400057247b4a'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikestagingservers
  ]
}

resource pikestagingservers_default_azurebackup_19328804c24c878_c80400066aaeebf 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikestagingservers_default
  name: 'azurebackup-19328804c24c878-c80400066aaeebf'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikestagingservers
  ]
}

resource pikestagingservers_default_bootdiagnostics_dcvfincls_a8e6f04a_629d_4fe8_9ef0_d2d595f52e02 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikestagingservers_default
  name: 'bootdiagnostics-dcvfincls-a8e6f04a-629d-4fe8-9ef0-d2d595f52e02'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikestagingservers
  ]
}

resource pikestagingservers_default_bootdiagnostics_dcvpcsstg_ee1f9d87_1588_4788_aad7_9dd82802ee59 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikestagingservers_default
  name: 'bootdiagnostics-dcvpcsstg-ee1f9d87-1588-4788-aad7-9dd82802ee59'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikestagingservers
  ]
}

resource pikestagingservers_default_bootdiagnostics_dcvremote_0cc72bbc_8025_46f3_98bb_36eaff4fd370 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikestagingservers_default
  name: 'bootdiagnostics-dcvremote-0cc72bbc-8025-46f3-98bb-36eaff4fd370'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikestagingservers
  ]
}

resource pikestagingservers_default_bootdiagnostics_dcvremote_aaef76f9_cec5_4f04_9493_754018878241 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikestagingservers_default
  name: 'bootdiagnostics-dcvremote-aaef76f9-cec5-4f04-9493-754018878241'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikestagingservers
  ]
}

resource pikestagingservers_default_bootdiagnostics_dcvssrs05_32e13ce1_a26f_468e_9158_05a62909fa01 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikestagingservers_default
  name: 'bootdiagnostics-dcvssrs05-32e13ce1-a26f-468e-9158-05a62909fa01'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikestagingservers
  ]
}

resource pikestagingservers_default_bootdiagnostics_dcvssrsst_86ec228e_a481_490d_b5cb_ea77f574c372 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikestagingservers_default
  name: 'bootdiagnostics-dcvssrsst-86ec228e-a481-490d-b5cb-ea77f574c372'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikestagingservers
  ]
}

resource pikestagingservers_default_bootdiagnostics_dcvuiporc_931b8e95_efbf_42c6_ad80_687052c7c9d0 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikestagingservers_default
  name: 'bootdiagnostics-dcvuiporc-931b8e95-efbf-42c6-ad80-687052c7c9d0'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikestagingservers
  ]
}

resource pikestagingservers_default_bootdiagnostics_dcvuipts0_1f6c0225_6e12_48b9_b4fb_2491e6105530 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikestagingservers_default
  name: 'bootdiagnostics-dcvuipts0-1f6c0225-6e12-48b9-b4fb-2491e6105530'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikestagingservers
  ]
}

resource pikestagingservers_default_bootdiagnostics_mtavssrss_96b742eb_2feb_4241_8617_499a95685988 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikestagingservers_default
  name: 'bootdiagnostics-mtavssrss-96b742eb-2feb-4241-8617-499a95685988'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikestagingservers
  ]
}

resource pikestagingservers_default_teamsql_move 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikestagingservers_default
  name: 'teamsql-move'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Blob'
  }
  dependsOn: [
    pikestagingservers
  ]
}

resource pikestagingservers_default_vhds 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikestagingservers_default
  name: 'vhds'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikestagingservers
  ]
}

resource pikestagingservers555_default_vhds 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikestagingservers555_default
  name: 'vhds'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikestagingservers555
  ]
}

resource pikestagingserversdiag_default_bootdiagnostics_azuvdmzsq_11584b9e_96fb_4003_b168_a592a91079bf 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikestagingserversdiag_default
  name: 'bootdiagnostics-azuvdmzsq-11584b9e-96fb-4003-b168-a592a91079bf'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikestagingserversdiag
  ]
}

resource pikestagingserversdiag_default_bootdiagnostics_azuvdmzwe_054cdbd2_2a79_486a_a63d_2e41348573ca 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikestagingserversdiag_default
  name: 'bootdiagnostics-azuvdmzwe-054cdbd2-2a79-486a-a63d-2e41348573ca'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikestagingserversdiag
  ]
}

resource pikestagingserversdiag_default_bootdiagnostics_azuvwebap_6e0b51d3_6038_4624_bab8_0e15ef85cefb 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikestagingserversdiag_default
  name: 'bootdiagnostics-azuvwebap-6e0b51d3-6038-4624-bab8-0e15ef85cefb'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikestagingserversdiag
  ]
}

resource pikestagingserversdiag_default_bootdiagnostics_dcvssrsst_0dc6ec90_cbbe_4c31_b03d_06b175e8c040 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikestagingserversdiag_default
  name: 'bootdiagnostics-dcvssrsst-0dc6ec90-cbbe-4c31-b03d-06b175e8c040'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikestagingserversdiag
  ]
}

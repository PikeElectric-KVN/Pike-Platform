// workloads/microsoft-azure-enterprise/prod/02b7872ec8214382855f3ae0/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group '02b7872ec8214382855f3ae0' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (1 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  dns-soa: SOA record is created automatically with the zone
//
// Hand-fixed after the what-if gate (2026-10-05), not fabricated: `az group
// export` silently omits two live VM-extension properties on Dcv-PowerBIGW.
// Both values below were confirmed with a direct `az resource show` against
// the live resource, not guessed, before being added:
//   - AzureNetworkWatcherExtension.properties.enableAutomaticUpgrade: true
//   - Microsoft.Insights.VMDiagnosticsSettings.properties.settings: the
//     IaaSDiagnostics config (StorageAccount name + WadCfg schema only --
//     no key or connection string; protectedSettings, which would carry the
//     storage key, is correctly still absent since GET never returns it).

resource privatelink_dfs_core_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.dfs.core.windows.net'
  properties: {}
  tags: {
    displayName: 'DFS'
  }
}

resource pip_dcv_powerbigw 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'pip-dcv-powerbigw'
  properties: {
    ddosSettings: {
      protectionMode: 'VirtualNetworkInherited'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '52.226.67.5'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource Dcv_PowerBIGW 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'Dcv-PowerBIGW'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikeiaasdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D8s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_powerbigw573.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'Dcv-PowerBIGW'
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
          id: resourceId('Microsoft.Compute/disks', 'Dcv-PowerBIGW_OsDisk_1_04c7da808e484582b520b221469ab864')
          storageAccountType: 'Premium_LRS'
        }
        name: 'Dcv-PowerBIGW_OsDisk_1_04c7da808e484582b520b221469ab864'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'prod'
  }
}

resource Dcv_PowerBIGW_AzureNetworkWatcherExtension 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: Dcv_PowerBIGW
  location: 'eastus'
  name: 'AzureNetworkWatcherExtension'
  properties: {
    autoUpgradeMinorVersion: true
    // Not returned by az group export; confirmed live via `az resource show`
    // (2026-10-05) before adding -- true on the live resource.
    enableAutomaticUpgrade: true
    publisher: 'Microsoft.Azure.NetworkWatcher'
    type: 'NetworkWatcherAgentWindows'
    typeHandlerVersion: '1.4'
  }
}

resource Dcv_PowerBIGW_Microsoft_Insights_VMDiagnosticsSettings 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: Dcv_PowerBIGW
  location: 'eastus'
  name: 'Microsoft.Insights.VMDiagnosticsSettings'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: json('{"StorageAccount": "pikeiaasdiag", "WadCfg": {"DiagnosticMonitorConfiguration": {"DiagnosticInfrastructureLogs": {"scheduledTransferLogLevelFilter": "Error"}, "Metrics": {"MetricAggregation": [{"scheduledTransferPeriod": "PT1H"}, {"scheduledTransferPeriod": "PT1M"}], "resourceId": "/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/02b7872ec8214382855f3ae0/providers/Microsoft.Compute/virtualMachines/Dcv-PowerBIGW"}, "PerformanceCounters": {"PerformanceCounterConfiguration": [{"counterSpecifier": "\\\\Processor Information(_Total)\\\\% Processor Time", "sampleRate": "PT60S", "unit": "Percent"}, {"counterSpecifier": "\\\\Processor Information(_Total)\\\\% Privileged Time", "sampleRate": "PT60S", "unit": "Percent"}, {"counterSpecifier": "\\\\Processor Information(_Total)\\\\% User Time", "sampleRate": "PT60S", "unit": "Percent"}, {"counterSpecifier": "\\\\Processor Information(_Total)\\\\Processor Frequency", "sampleRate": "PT60S", "unit": "Count"}, {"counterSpecifier": "\\\\System\\\\Processes", "sampleRate": "PT60S", "unit": "Count"}, {"counterSpecifier": "\\\\Process(_Total)\\\\Thread Count", "sampleRate": "PT60S", "unit": "Count"}, {"counterSpecifier": "\\\\Process(_Total)\\\\Handle Count", "sampleRate": "PT60S", "unit": "Count"}, {"counterSpecifier": "\\\\System\\\\System Up Time", "sampleRate": "PT60S", "unit": "Count"}, {"counterSpecifier": "\\\\System\\\\Context Switches/sec", "sampleRate": "PT60S", "unit": "CountPerSecond"}, {"counterSpecifier": "\\\\System\\\\Processor Queue Length", "sampleRate": "PT60S", "unit": "Count"}, {"counterSpecifier": "\\\\Memory\\\\% Committed Bytes In Use", "sampleRate": "PT60S", "unit": "Percent"}, {"counterSpecifier": "\\\\Memory\\\\Available Bytes", "sampleRate": "PT60S", "unit": "Bytes"}, {"counterSpecifier": "\\\\Memory\\\\Committed Bytes", "sampleRate": "PT60S", "unit": "Bytes"}, {"counterSpecifier": "\\\\Memory\\\\Cache Bytes", "sampleRate": "PT60S", "unit": "Bytes"}, {"counterSpecifier": "\\\\Memory\\\\Pool Paged Bytes", "sampleRate": "PT60S", "unit": "Bytes"}, {"counterSpecifier": "\\\\Memory\\\\Pool Nonpaged Bytes", "sampleRate": "PT60S", "unit": "Bytes"}, {"counterSpecifier": "\\\\Memory\\\\Pages/sec", "sampleRate": "PT60S", "unit": "CountPerSecond"}, {"counterSpecifier": "\\\\Memory\\\\Page Faults/sec", "sampleRate": "PT60S", "unit": "CountPerSecond"}, {"counterSpecifier": "\\\\Process(_Total)\\\\Working Set", "sampleRate": "PT60S", "unit": "Count"}, {"counterSpecifier": "\\\\Process(_Total)\\\\Working Set - Private", "sampleRate": "PT60S", "unit": "Count"}, {"counterSpecifier": "\\\\LogicalDisk(_Total)\\\\% Disk Time", "sampleRate": "PT60S", "unit": "Percent"}, {"counterSpecifier": "\\\\LogicalDisk(_Total)\\\\% Disk Read Time", "sampleRate": "PT60S", "unit": "Percent"}, {"counterSpecifier": "\\\\LogicalDisk(_Total)\\\\% Disk Write Time", "sampleRate": "PT60S", "unit": "Percent"}, {"counterSpecifier": "\\\\LogicalDisk(_Total)\\\\% Idle Time", "sampleRate": "PT60S", "unit": "Percent"}, {"counterSpecifier": "\\\\LogicalDisk(_Total)\\\\Disk Bytes/sec", "sampleRate": "PT60S", "unit": "BytesPerSecond"}, {"counterSpecifier": "\\\\LogicalDisk(_Total)\\\\Disk Read Bytes/sec", "sampleRate": "PT60S", "unit": "BytesPerSecond"}, {"counterSpecifier": "\\\\LogicalDisk(_Total)\\\\Disk Write Bytes/sec", "sampleRate": "PT60S", "unit": "BytesPerSecond"}, {"counterSpecifier": "\\\\LogicalDisk(_Total)\\\\Disk Transfers/sec", "sampleRate": "PT60S", "unit": "BytesPerSecond"}, {"counterSpecifier": "\\\\LogicalDisk(_Total)\\\\Disk Reads/sec", "sampleRate": "PT60S", "unit": "BytesPerSecond"}, {"counterSpecifier": "\\\\LogicalDisk(_Total)\\\\Disk Writes/sec", "sampleRate": "PT60S", "unit": "BytesPerSecond"}, {"counterSpecifier": "\\\\LogicalDisk(_Total)\\\\Avg. Disk sec/Transfer", "sampleRate": "PT60S", "unit": "Count"}, {"counterSpecifier": "\\\\LogicalDisk(_Total)\\\\Avg. Disk sec/Read", "sampleRate": "PT60S", "unit": "Count"}, {"counterSpecifier": "\\\\LogicalDisk(_Total)\\\\Avg. Disk sec/Write", "sampleRate": "PT60S", "unit": "Count"}, {"counterSpecifier": "\\\\LogicalDisk(_Total)\\\\Avg. Disk Queue Length", "sampleRate": "PT60S", "unit": "Count"}, {"counterSpecifier": "\\\\LogicalDisk(_Total)\\\\Avg. Disk Read Queue Length", "sampleRate": "PT60S", "unit": "Count"}, {"counterSpecifier": "\\\\LogicalDisk(_Total)\\\\Avg. Disk Write Queue Length", "sampleRate": "PT60S", "unit": "Count"}, {"counterSpecifier": "\\\\LogicalDisk(_Total)\\\\% Free Space", "sampleRate": "PT60S", "unit": "Percent"}, {"counterSpecifier": "\\\\LogicalDisk(_Total)\\\\Free Megabytes", "sampleRate": "PT60S", "unit": "Count"}, {"counterSpecifier": "\\\\Network Interface(*)\\\\Bytes Total/sec", "sampleRate": "PT60S", "unit": "BytesPerSecond"}, {"counterSpecifier": "\\\\Network Interface(*)\\\\Bytes Sent/sec", "sampleRate": "PT60S", "unit": "BytesPerSecond"}, {"counterSpecifier": "\\\\Network Interface(*)\\\\Bytes Received/sec", "sampleRate": "PT60S", "unit": "BytesPerSecond"}, {"counterSpecifier": "\\\\Network Interface(*)\\\\Packets/sec", "sampleRate": "PT60S", "unit": "BytesPerSecond"}, {"counterSpecifier": "\\\\Network Interface(*)\\\\Packets Sent/sec", "sampleRate": "PT60S", "unit": "BytesPerSecond"}, {"counterSpecifier": "\\\\Network Interface(*)\\\\Packets Received/sec", "sampleRate": "PT60S", "unit": "BytesPerSecond"}, {"counterSpecifier": "\\\\Network Interface(*)\\\\Packets Outbound Errors", "sampleRate": "PT60S", "unit": "Count"}, {"counterSpecifier": "\\\\Network Interface(*)\\\\Packets Received Errors", "sampleRate": "PT60S", "unit": "Count"}], "scheduledTransferPeriod": "PT1M"}, "WindowsEventLog": {"DataSource": [{"name": "Application!*[System[(Level = 1 or Level = 2 or Level = 3)]]"}, {"name": "Security!*[System[band(Keywords,4503599627370496)]]"}, {"name": "System!*[System[(Level = 1 or Level = 2 or Level = 3)]]"}], "scheduledTransferPeriod": "PT1M"}, "overallQuotaInMB": 5120}}}')
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource dcv_powerbigw573 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-powerbigw573'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-powerbigw573', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.73'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: pip_dcv_powerbigw.id
          }
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource privatelink_dfs_core_windows_net_stedwprodeastus01 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_dfs_core_windows_net
  name: 'stedwprodeastus01'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.42.5'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_dfs_core_windows_net_stedwqaeastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_dfs_core_windows_net
  name: 'stedwqaeastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.35.6'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_dfs_core_windows_net_stedwuateast001 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_dfs_core_windows_net
  name: 'stedwuateast001'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.40.7'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_dfs_core_windows_net_dve5upigiap7c 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_dfs_core_windows_net
  location: 'global'
  name: 'dve5upigiap7c'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.Network/virtualNetworks/vNet-DevTest-EDW'
      resourceGroup: 'vNet-DevTest-EDW'
    }
  }
}

resource privatelink_dfs_core_windows_net_hub 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_dfs_core_windows_net
  location: 'global'
  name: 'hub'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource privatelink_dfs_core_windows_net_pikenetwork 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_dfs_core_windows_net
  location: 'global'
  name: 'pikenetwork'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network'
      resourceGroup: 'Pike-Network-Group'
    }
  }
}

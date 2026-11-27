// workloads/microsoft-azure-enterprise/prod/Pike-SQL-Staging/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Pike-SQL-Staging' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Update 2026-10-06: the what-if gate found two drifts, fixed by hand
// (re-exporting was noisier than patching -- a fresh az group export of this
// RG drops several resource/child types the original export captured, and
// errors on three VM extensions unsupported for template export). See
// GAPS.md #86.
//   - IaaSDiagnostics' settings.WadCfg (real, stable diagnostic-monitor
//     config: performance counters, log levels) was missing on all 4 VMs
//     -- the original decompile wrote settings.xmlCfg: null instead of
//     reproducing it. Confirmed via `az resource show` on each VM's
//     IaaSDiagnostics extension and added the real WadCfg object in place
//     of the stray xmlCfg key.
//   - VMSnapshot's settings (all 4 VMs) are Azure Backup's one-shot payload
//     for whichever backup job last ran -- confirmed via `az resource show`
//     that commandStartTimeUTCTicks, taskId, objectStr's embedded restore-
//     point name and customSettings' backupTaskId had all already changed
//     since the export. New export-curation.jq rule
//     azure-backup-vmsnapshot; the 4 VMSnapshot resources are curated out
//     below rather than declared.
//
// Read-only back-references stripped (10); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   10  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (8 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   4  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits
//   4  azure-backup-vmsnapshot: the Azure Backup VMSnapshot extension's settings are a one-shot payload for whichever backup job last ran, not configuration -- see the Update note above and GAPS.md #86

resource dcv_dynclstg2428 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-dynclstg2428'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-dynclstg2428', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.4.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/SQLStage'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-SQL-Staging/providers/Microsoft.Network/networkSecurityGroups/NSG-SQL-Staging'
      resourceGroup: 'NSG-SQL-Staging'
    }
    nicType: 'Standard'
  }
}

resource dcv_finclstage166 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-finclstage166'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-finclstage166', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.4.6'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/SQLStage'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-SQL-Staging/providers/Microsoft.Network/networkSecurityGroups/NSG-SQL-Staging'
      resourceGroup: 'NSG-SQL-Staging'
    }
    nicType: 'Standard'
  }
}

resource dcv_sqlclstage200 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-sqlclstage200'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-sqlclstage200', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.4.5'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/SQLStage'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-SQL-Staging/providers/Microsoft.Network/networkSecurityGroups/NSG-SQL-Staging'
      resourceGroup: 'NSG-SQL-Staging'
    }
    nicType: 'Standard'
  }
}

resource dcv_webstgsql895 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-webstgsql895'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-webstgsql895', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.4.7'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/SQLStage'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-SQL-Staging/providers/Microsoft.Network/networkSecurityGroups/NSG-SQL-Staging'
      resourceGroup: 'NSG-SQL-Staging'
    }
    nicType: 'Standard'
  }
}

resource pikesqlstage 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikesqlstage'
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

resource pikesqlstagediag 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikesqlstagediag'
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

resource pikesqlstgssd 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikesqlstgssd'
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
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource DCV_DYNCLSTG2_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_DYNCLSTG2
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
      StorageAccount: 'pikesqlstagediag'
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
            resourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-SQL-Staging/providers/Microsoft.Compute/virtualMachines/DCV-DYNCLSTG2'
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
                name: 'Application!*[Application[(Level = 1 or Level = 2 or Level = 3)]]'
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


resource DCV_FINCLSTAGE_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_FINCLSTAGE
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
      StorageAccount: 'pikesqlstagediag'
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
            resourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-SQL-Staging/providers/Microsoft.Compute/virtualMachines/DCV-FINCLSTAGE'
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
                name: 'Application!*[Application[(Level = 1 or Level = 2 or Level = 3)]]'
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


resource DCV_SQLCLSTAGE_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: Microsoft_Compute_virtualMachines_DCV_SQLCLSTAGE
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
      StorageAccount: 'pikesqlstagediag'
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
            resourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-SQL-Staging/providers/Microsoft.Compute/virtualMachines/DCV-SQLCLSTAGE'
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
                name: 'Application!*[Application[(Level = 1 or Level = 2 or Level = 3)]]'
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


resource DCV_WEBSTGSQL_enablevmaccess 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_WEBSTGSQL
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

resource DCV_WEBSTGSQL_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_WEBSTGSQL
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
      StorageAccount: 'pikesqlstagediag'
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
            resourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-SQL-Staging/providers/Microsoft.Compute/virtualMachines/DCV-WEBSTGSQL'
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


resource DCV_DYNCLSTG2_AgentCommand 'Microsoft.Compute/virtualMachines/runCommands@2026-03-01' = {
  parent: DCV_DYNCLSTG2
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

resource DCV_FINCLSTAGE_AgentCommand 'Microsoft.Compute/virtualMachines/runCommands@2026-03-01' = {
  parent: DCV_FINCLSTAGE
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

resource DCV_SQLCLSTAGE_AgentCommand 'Microsoft.Compute/virtualMachines/runCommands@2026-03-01' = {
  parent: Microsoft_Compute_virtualMachines_DCV_SQLCLSTAGE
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

resource DCV_WEBSTGSQL_AgentCommand 'Microsoft.Compute/virtualMachines/runCommands@2026-03-01' = {
  parent: DCV_WEBSTGSQL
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

resource dcv_sqlclstage 'Microsoft.SqlVirtualMachine/sqlVirtualMachines@2023-10-01' = {
  location: 'eastus'
  name: 'dcv-sqlclstage'
  properties: {
    leastPrivilegeMode: 'NotSet'
    sqlImageOffer: 'SQL2016-WS2016'
    sqlImageSku: 'Standard'
    sqlManagement: 'LightWeight'
    sqlServerLicenseType: 'AHUB'
    virtualMachineResourceId: Microsoft_Compute_virtualMachines_DCV_SQLCLSTAGE.id
  }
}

resource pikesqlstage_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikesqlstage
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

resource pikesqlstagediag_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikesqlstagediag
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

resource pikesqlstgssd_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikesqlstgssd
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

resource Microsoft_Storage_storageAccounts_fileServices_pikesqlstage_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikesqlstage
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

resource Microsoft_Storage_storageAccounts_fileServices_pikesqlstagediag_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikesqlstagediag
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

resource DCV_DYNCLSTG2 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-DYNCLSTG2'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikesqlstagediag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_dynclstg2428.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-DYNCLSTG2'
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
            id: resourceId('Microsoft.Compute/disks', 'DCV-DYNCLSTG2-20170801-095653_a68466b2e88f42a8a21477de5a6f10d8')
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-DYNCLSTG2-20170801-095653_a68466b2e88f42a8a21477de5a6f10d8'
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
          id: resourceId('Microsoft.Compute/disks', 'DCV-DYNCLSTG2_d464748c79a54e83b28ea83ef7f91092')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-DYNCLSTG2_d464748c79a54e83b28ea83ef7f91092'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'dev'
  }
  dependsOn: [
    pikesqlstagediag
  ]
}

resource DCV_FINCLSTAGE 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-FINCLSTAGE'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikesqlstagediag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_finclstage166.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-FINCLSTAGE'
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
          diskSizeGB: 1023
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-FINCLSTAGE-20170801-100421_24de86a95ab747df9f8622723e2fb573')
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-FINCLSTAGE-20170801-100421_24de86a95ab747df9f8622723e2fb573'
          toBeDetached: false
        }
        {
          caching: 'ReadOnly'
          createOption: 'Empty'
          diskSizeGB: 500
          lun: 1
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-FINCLSTAGE-Data-Drive_fec742b9e1ab463f88be49bcd9bfa295')
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-FINCLSTAGE-Data-Drive_fec742b9e1ab463f88be49bcd9bfa295'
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
          id: resourceId('Microsoft.Compute/disks', 'DCV-FINCLSTAGE_c2b4afde70cb468bb7a046281b80e07e')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-FINCLSTAGE_c2b4afde70cb468bb7a046281b80e07e'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'dev'
  }
  dependsOn: [
    pikesqlstagediag
  ]
}

resource Microsoft_Compute_virtualMachines_DCV_SQLCLSTAGE 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-SQLCLSTAGE'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikesqlstagediag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D8s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_sqlclstage200.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-SQLCLSTAGE'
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
          lun: 2
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-SQLCLSTAGE-20180205-105929_4c290b2a920f484683785fa82f4c1deb')
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-SQLCLSTAGE-20180205-105929_4c290b2a920f484683785fa82f4c1deb'
          toBeDetached: false
        }
        {
          caching: 'ReadOnly'
          createOption: 'Empty'
          diskSizeGB: 1023
          lun: 3
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-SQLCLSTAGE-20180212-125149_d8cf14660b5445a6a027b4934ab82c3d')
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-SQLCLSTAGE-20180212-125149_d8cf14660b5445a6a027b4934ab82c3d'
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
          id: resourceId('Microsoft.Compute/disks', 'DCV-SQLCLSTAGE_c117a1ea54b44796922f0ebd1244e56f')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-SQLCLSTAGE_c117a1ea54b44796922f0ebd1244e56f'
        osType: 'Windows'
      }
    }
  }
  tags: {
    ServerType: 'SQL'
    aum: 'dev'
  }
  dependsOn: [
    pikesqlstagediag
  ]
}

resource DCV_WEBSTGSQL 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-WEBSTGSQL'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikesqlstagediag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_webstgsql895.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-WEBSTGSQL'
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
            id: resourceId('Microsoft.Compute/disks', 'DCV-WEBSTGSQL-20171121-120241_4a191434b11c4776bff94a780bb6d399')
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-WEBSTGSQL-20171121-120241_4a191434b11c4776bff94a780bb6d399'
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
          id: resourceId('Microsoft.Compute/disks', 'DCV-WEBSTGSQL_10b2161baf344fb4b77953c18dcd270d')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-WEBSTGSQL_10b2161baf344fb4b77953c18dcd270d'
        osType: 'Windows'
      }
    }
  }
  tags: {
    ServerType: 'SQL'
    aum: 'dev'
  }
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstage_default_bootdiagnostics_dcvdyncls_1bf39e5e_4910_4f5b_ac5b_c85c84043467 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikesqlstage_default
  name: 'bootdiagnostics-dcvdyncls-1bf39e5e-4910-4f5b-ac5b-c85c84043467'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikesqlstage
  ]
}

resource pikesqlstage_default_bootdiagnostics_dcvfincls_5b346ff5_a713_4c5d_ba36_3d370c5fb0f8 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikesqlstage_default
  name: 'bootdiagnostics-dcvfincls-5b346ff5-a713-4c5d-ba36-3d370c5fb0f8'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikesqlstage
  ]
}

resource pikesqlstage_default_bootdiagnostics_dcvsqlcls_bdcc0682_2c31_4000_9d6d_61bbc44d9d8f 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikesqlstage_default
  name: 'bootdiagnostics-dcvsqlcls-bdcc0682-2c31-4000-9d6d-61bbc44d9d8f'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikesqlstage
  ]
}

resource pikesqlstage_default_vhds 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikesqlstage_default
  name: 'vhds'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikesqlstage
  ]
}

resource pikesqlstagediag_default_bootdiagnostics_dcvdyncls_e30fd2c1_5f2f_4026_9c37_9f9d442f7381 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikesqlstagediag_default
  name: 'bootdiagnostics-dcvdyncls-e30fd2c1-5f2f-4026-9c37-9f9d442f7381'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_bootdiagnostics_dcvfincls_d36e897c_5902_4fca_b1c3_6907a3259941 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikesqlstagediag_default
  name: 'bootdiagnostics-dcvfincls-d36e897c-5902-4fca-b1c3-6907a3259941'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_bootdiagnostics_dcvsqlcls_583242bd_1e2f_4dc0_a42c_b54f2e2d40d6 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikesqlstagediag_default
  name: 'bootdiagnostics-dcvsqlcls-583242bd-1e2f-4dc0-a42c-b54f2e2d40d6'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_bootdiagnostics_dcvssrs05_cb50b898_c0fc_4ccf_8c12_0e4e039585a5 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikesqlstagediag_default
  name: 'bootdiagnostics-dcvssrs05-cb50b898-c0fc-4ccf-8c12-0e4e039585a5'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_bootdiagnostics_dcvwebstg_9ea10d72_33a1_4d33_a179_40caa9c5a6ae 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikesqlstagediag_default
  name: 'bootdiagnostics-dcvwebstg-9ea10d72-33a1-4d33-a179-40caa9c5a6ae'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstgssd_default_vhds 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikesqlstgssd_default
  name: 'vhds'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikesqlstgssd
  ]
}

resource pikesqlstage_default_SchemasTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstage/default/SchemasTable'
  properties: {}
  dependsOn: [
    pikesqlstage
  ]
}

resource pikesqlstage_default_WADDiagnosticInfrastructureLogsTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstage/default/WADDiagnosticInfrastructureLogsTable'
  properties: {}
  dependsOn: [
    pikesqlstage
  ]
}

resource pikesqlstage_default_WADMetricsPT1HP10DV2S20170719 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstage/default/WADMetricsPT1HP10DV2S20170719'
  properties: {}
  dependsOn: [
    pikesqlstage
  ]
}

resource pikesqlstage_default_WADMetricsPT1MP10DV2S20170719 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstage/default/WADMetricsPT1MP10DV2S20170719'
  properties: {}
  dependsOn: [
    pikesqlstage
  ]
}

resource pikesqlstage_default_WADPerformanceCountersTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstage/default/WADPerformanceCountersTable'
  properties: {}
  dependsOn: [
    pikesqlstage
  ]
}

resource pikesqlstage_default_WADWindowsEventLogsTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstage/default/WADWindowsEventLogsTable'
  properties: {}
  dependsOn: [
    pikesqlstage
  ]
}

resource pikesqlstagediag_default_SchemasTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/SchemasTable'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADDiagnosticInfrastructureLogsTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADDiagnosticInfrastructureLogsTable'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20170719 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20170719'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20170729 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20170729'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20170808 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20170808'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20170818 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20170818'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20170828 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20170828'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20170907 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20170907'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20170917 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20170917'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20170927 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20170927'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20171007 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20171007'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20171017 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20171017'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20171027 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20171027'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20171106 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20171106'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20171116 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20171116'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20171126 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20171126'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20171206 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20171206'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20171216 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20171216'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20171226 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20171226'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180105 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180105'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180115 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180115'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180125 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180125'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180204 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180204'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180214 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180214'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180224 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180224'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180306 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180306'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180316 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180316'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180326 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180326'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180405 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180405'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180415 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180415'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180425 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180425'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180505 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180505'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180515 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180515'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180525 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180525'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180604 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180604'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180614 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180614'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180624 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180624'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180704 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180704'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180714 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180714'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180724 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180724'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180803 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180803'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180813 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180813'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180823 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180823'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180902 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180902'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180912 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180912'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20180922 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20180922'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20181002 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20181002'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20181012 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20181012'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20181022 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20181022'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20181101 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20181101'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20181111 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20181111'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20181121 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20181121'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20181201 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20181201'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20181211 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20181211'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20181221 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20181221'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20181231 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20181231'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190110 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190110'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190120 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190120'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190130 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190130'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190209 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190209'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190219 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190219'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190301 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190301'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190311 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190311'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190321 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190321'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190331 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190331'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190410 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190410'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190420 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190420'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190430 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190430'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190510 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190510'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190520 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190520'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190530 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190530'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190609 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190609'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190619 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190619'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190629 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190629'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190709 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190709'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190719 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190719'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190729 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190729'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190808 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190808'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190818 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190818'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190828 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190828'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190907 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190907'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190917 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190917'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20190927 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20190927'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20191007 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20191007'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20191017 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20191017'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20191027 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20191027'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20191106 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20191106'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20191116 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20191116'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20191126 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20191126'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20191206 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20191206'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20191216 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20191216'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20191226 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20191226'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200105 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200105'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200115 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200115'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200125 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200125'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200204 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200204'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200214 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200214'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200224 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200224'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200305 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200305'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200315 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200315'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200325 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200325'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200404 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200404'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200414 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200414'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200424 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200424'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200504 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200504'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200514 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200514'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200524 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200524'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200603 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200603'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200613 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200613'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200623 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200623'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200703 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200703'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200713 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200713'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200723 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200723'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200802 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200802'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200812 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200812'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200822 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200822'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200901 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200901'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200911 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200911'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20200921 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20200921'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20201001 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20201001'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20201011 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20201011'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20201021 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20201021'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20201031 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20201031'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20201110 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20201110'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20201120 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20201120'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20201130 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20201130'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20201210 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20201210'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20201220 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20201220'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20201230 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20201230'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210109 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210109'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210119 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210119'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210129 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210129'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210208 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210208'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210218 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210218'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210228 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210228'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210310 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210310'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210320 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210320'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210330 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210330'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210409 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210409'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210419 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210419'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210429 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210429'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210509 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210509'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210519 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210519'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210529 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210529'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210608 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210608'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210618 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210618'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210628 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210628'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210708 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210708'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210718 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210718'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210728 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210728'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210807 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210807'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210817 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210817'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210827 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210827'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210906 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210906'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210916 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210916'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20210926 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20210926'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20211006 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20211006'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20211016 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20211016'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20211026 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20211026'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20211105 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20211105'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20211115 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20211115'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20211125 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20211125'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20211205 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20211205'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20211215 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20211215'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20211225 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20211225'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220104 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220104'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220114 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220114'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220124 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220124'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220203 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220203'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220213 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220213'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220223 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220223'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220305 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220305'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220315 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220315'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220325 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220325'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220404 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220404'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220414 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220414'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220424 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220424'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220504 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220504'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220514 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220514'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220524 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220524'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220603 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220603'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220613 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220613'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220623 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220623'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220703 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220703'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220713 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220713'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220723 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220723'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220802 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220802'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220812 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220812'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220822 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220822'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220901 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220901'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220911 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220911'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20220921 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20220921'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20221001 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20221001'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20221011 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20221011'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20221021 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20221021'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20221031 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20221031'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20221110 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20221110'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20221120 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20221120'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20221130 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20221130'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20221210 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20221210'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20221220 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20221220'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20221230 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20221230'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230109 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230109'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230119 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230119'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230129 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230129'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230208 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230208'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230218 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230218'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230228 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230228'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230310 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230310'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230320 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230320'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230330 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230330'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230409 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230409'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230419 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230419'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230429 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230429'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230509 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230509'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230519 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230519'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230529 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230529'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230608 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230608'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230618 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230618'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230628 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230628'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230708 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230708'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230718 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230718'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230728 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230728'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230807 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230807'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230817 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230817'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230827 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230827'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230906 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230906'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230916 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230916'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20230926 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20230926'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20231006 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20231006'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20231016 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20231016'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20231026 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20231026'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20231105 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20231105'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20231115 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20231115'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20231125 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20231125'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20231205 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20231205'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20231215 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20231215'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20231225 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20231225'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240104 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240104'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240114 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240114'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240124 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240124'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240203 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240203'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240213 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240213'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240223 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240223'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240304 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240304'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240314 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240314'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240324 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240324'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240403 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240403'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240413 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240413'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240423 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240423'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240503 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240503'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240513 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240513'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240523 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240523'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240602 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240602'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240612 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240612'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240622 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240622'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240702 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240702'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240712 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240712'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240722 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240722'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240801 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240801'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240811 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240811'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240821 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240821'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240831 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240831'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240910 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240910'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240920 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240920'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20240930 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20240930'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20241010 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20241010'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20241020 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20241020'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20241030 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20241030'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20241109 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20241109'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20241119 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20241119'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20241129 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20241129'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20241209 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20241209'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20241219 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20241219'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20241229 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20241229'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250108 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250108'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250118 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250118'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250128 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250128'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250207 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250207'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250217 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250217'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250227 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250227'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250309 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250309'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250319 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250319'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250329 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250329'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250408 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250408'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250418 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250418'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250428 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250428'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250508 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250508'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250518 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250518'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250528 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250528'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250607 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250607'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250617 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250617'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250627 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250627'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250707 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250707'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250717 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250717'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250727 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250727'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250806 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250806'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250816 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250816'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250826 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250826'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250905 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250905'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250915 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250915'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20250925 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20250925'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20251005 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20251005'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20251015 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20251015'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20251025 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20251025'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20251104 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20251104'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20251114 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20251114'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20251124 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20251124'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20251204 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20251204'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20251214 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20251214'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20251224 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20251224'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260103 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260103'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260113 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260113'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260123 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260123'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260202 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260202'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260212 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260212'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260222 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260222'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260304 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260304'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260314 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260314'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260324 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260324'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260403 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260403'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260413 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260413'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260423 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260423'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260503 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260503'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260513 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260513'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260523 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260523'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260602 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260602'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260612 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260612'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260622 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260622'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260702 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260702'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260712 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260712'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260722 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260722'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260801 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260801'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260811 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260811'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260821 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260821'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260831 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260831'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260910 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260910'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260920 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260920'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1HP10DV2S20260930 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1HP10DV2S20260930'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20170719 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20170719'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20170729 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20170729'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20170808 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20170808'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20170818 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20170818'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20170828 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20170828'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20170907 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20170907'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20170917 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20170917'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20170927 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20170927'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20171007 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20171007'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20171017 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20171017'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20171027 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20171027'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20171106 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20171106'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20171116 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20171116'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20171126 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20171126'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20171206 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20171206'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20171216 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20171216'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20171226 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20171226'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180105 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180105'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180115 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180115'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180125 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180125'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180204 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180204'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180214 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180214'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180224 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180224'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180306 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180306'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180316 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180316'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180326 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180326'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180405 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180405'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180415 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180415'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180425 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180425'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180505 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180505'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180515 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180515'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180525 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180525'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180604 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180604'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180614 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180614'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180624 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180624'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180704 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180704'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180714 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180714'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180724 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180724'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180803 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180803'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180813 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180813'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180823 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180823'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180902 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180902'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180912 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180912'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20180922 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20180922'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20181002 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20181002'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20181012 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20181012'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20181022 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20181022'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20181101 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20181101'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20181111 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20181111'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20181121 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20181121'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20181201 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20181201'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20181211 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20181211'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20181221 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20181221'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20181231 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20181231'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190110 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190110'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190120 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190120'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190130 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190130'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190209 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190209'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190219 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190219'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190301 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190301'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190311 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190311'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190321 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190321'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190331 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190331'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190410 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190410'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190420 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190420'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190430 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190430'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190510 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190510'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190520 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190520'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190530 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190530'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190609 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190609'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190619 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190619'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190629 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190629'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190709 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190709'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190719 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190719'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190729 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190729'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190808 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190808'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190818 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190818'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190828 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190828'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190907 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190907'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190917 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190917'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20190927 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20190927'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20191007 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20191007'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20191017 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20191017'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20191027 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20191027'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20191106 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20191106'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20191116 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20191116'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20191126 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20191126'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20191206 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20191206'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20191216 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20191216'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20191226 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20191226'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200105 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200105'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200115 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200115'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200125 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200125'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200204 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200204'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200214 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200214'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200224 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200224'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200305 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200305'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200315 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200315'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200325 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200325'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200404 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200404'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200414 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200414'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200424 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200424'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200504 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200504'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200514 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200514'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200524 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200524'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200603 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200603'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200613 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200613'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200623 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200623'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200703 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200703'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200713 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200713'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200723 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200723'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200802 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200802'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200812 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200812'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200822 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200822'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200901 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200901'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200911 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200911'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20200921 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20200921'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20201001 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20201001'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20201011 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20201011'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20201021 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20201021'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20201031 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20201031'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20201110 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20201110'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20201120 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20201120'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20201130 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20201130'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20201210 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20201210'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20201220 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20201220'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20201230 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20201230'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210109 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210109'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210119 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210119'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210129 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210129'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210208 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210208'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210218 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210218'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210228 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210228'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210310 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210310'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210320 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210320'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210330 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210330'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210409 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210409'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210419 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210419'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210429 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210429'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210509 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210509'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210519 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210519'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210529 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210529'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210608 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210608'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210618 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210618'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210628 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210628'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210708 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210708'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210718 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210718'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210728 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210728'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210807 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210807'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210817 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210817'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210827 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210827'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210906 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210906'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210916 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210916'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20210926 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20210926'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20211006 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20211006'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20211016 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20211016'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20211026 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20211026'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20211105 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20211105'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20211115 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20211115'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20211125 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20211125'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20211205 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20211205'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20211215 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20211215'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20211225 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20211225'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220104 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220104'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220114 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220114'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220124 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220124'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220203 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220203'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220213 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220213'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220223 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220223'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220305 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220305'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220315 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220315'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220325 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220325'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220404 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220404'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220414 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220414'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220424 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220424'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220504 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220504'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220514 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220514'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220524 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220524'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220603 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220603'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220613 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220613'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220623 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220623'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220703 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220703'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220713 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220713'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220723 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220723'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220802 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220802'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220812 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220812'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220822 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220822'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220901 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220901'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220911 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220911'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20220921 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20220921'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20221001 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20221001'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20221011 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20221011'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20221021 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20221021'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20221031 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20221031'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20221110 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20221110'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20221120 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20221120'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20221130 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20221130'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20221210 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20221210'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20221220 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20221220'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20221230 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20221230'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230109 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230109'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230119 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230119'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230129 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230129'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230208 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230208'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230218 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230218'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230228 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230228'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230310 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230310'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230320 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230320'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230330 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230330'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230409 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230409'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230419 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230419'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230429 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230429'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230509 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230509'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230519 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230519'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230529 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230529'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230608 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230608'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230618 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230618'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230628 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230628'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230708 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230708'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230718 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230718'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230728 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230728'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230807 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230807'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230817 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230817'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230827 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230827'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230906 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230906'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230916 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230916'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20230926 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20230926'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20231006 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20231006'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20231016 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20231016'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20231026 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20231026'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20231105 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20231105'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20231115 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20231115'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20231125 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20231125'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20231205 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20231205'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20231215 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20231215'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20231225 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20231225'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240104 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240104'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240114 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240114'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240124 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240124'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240203 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240203'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240213 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240213'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240223 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240223'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240304 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240304'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240314 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240314'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240324 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240324'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240403 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240403'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240413 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240413'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240423 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240423'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240503 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240503'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240513 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240513'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240523 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240523'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240602 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240602'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240612 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240612'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240622 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240622'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240702 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240702'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240712 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240712'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240722 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240722'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240801 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240801'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240811 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240811'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240821 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240821'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240831 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240831'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240910 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240910'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240920 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240920'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20240930 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20240930'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20241010 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20241010'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20241020 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20241020'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20241030 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20241030'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20241109 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20241109'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20241119 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20241119'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20241129 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20241129'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20241209 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20241209'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20241219 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20241219'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20241229 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20241229'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250108 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250108'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250118 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250118'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250128 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250128'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250207 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250207'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250217 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250217'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250227 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250227'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250309 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250309'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250319 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250319'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250329 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250329'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250408 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250408'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250418 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250418'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250428 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250428'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250508 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250508'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250518 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250518'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250528 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250528'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250607 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250607'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250617 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250617'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250627 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250627'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250707 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250707'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250717 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250717'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250727 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250727'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250806 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250806'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250816 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250816'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250826 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250826'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250905 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250905'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250915 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250915'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20250925 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20250925'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20251005 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20251005'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20251015 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20251015'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20251025 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20251025'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20251104 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20251104'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20251114 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20251114'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20251124 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20251124'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20251204 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20251204'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20251214 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20251214'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20251224 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20251224'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260103 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260103'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260113 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260113'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260123 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260123'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260202 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260202'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260212 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260212'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260222 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260222'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260304 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260304'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260314 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260314'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260324 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260324'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260403 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260403'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260413 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260413'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260423 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260423'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260503 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260503'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260513 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260513'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260523 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260523'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260602 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260602'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260612 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260612'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260622 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260622'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260702 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260702'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260712 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260712'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260722 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260722'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260801 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260801'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260811 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260811'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260821 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260821'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260831 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260831'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260910 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260910'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260920 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260920'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADMetricsPT1MP10DV2S20260930 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADMetricsPT1MP10DV2S20260930'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADPerformanceCountersTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADPerformanceCountersTable'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

resource pikesqlstagediag_default_WADWindowsEventLogsTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikesqlstagediag/default/WADWindowsEventLogsTable'
  properties: {}
  dependsOn: [
    pikesqlstagediag
  ]
}

// workloads/it-infrastructure/prod/rg-ltim-recast/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-ltim-recast' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (2 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource azuv_ltim_recast_ip 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'azuv-ltim-recast-ip'
  properties: {
    idleTimeoutInMinutes: 4
    ipAddress: '20.42.100.238'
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
  ]
}

resource rgltimrecastdiag 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'rgltimrecastdiag'
  properties: {
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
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
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      bypass: 'None'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource azuv_ltim_recast 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'azuv-ltim-recast'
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
      vmSize: 'Standard_F16als_v6'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: azuv_ltim_recast772_z1.id
          properties: {
            deleteOption: 'Detach'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'azuv-ltim-recas'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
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
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    storageProfile: {
      dataDisks: [
        {
          caching: 'ReadOnly'
          createOption: 'Attach'
          deleteOption: 'Detach'
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'azuv-ltim-recast-DataDisk-0')
          }
          name: 'azuv-ltim-recast-DataDisk-0'
          toBeDetached: false
          writeAcceleratorEnabled: false
        }
      ]
      diskControllerType: 'NVMe'
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2022-datacenter-azure-edition-hotpatch'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'azuv-ltim-recast_OsDisk_1_ace501f47c7c4ec3a17c26b0d46a9798')
        }
        name: 'azuv-ltim-recast_OsDisk_1_ace501f47c7c4ec3a17c26b0d46a9798'
        osType: 'Windows'
      }
    }
  }
  zones: [
    '1'
  ]
}

resource azuv_ltim_recast_Microsoft_Insights_VMDiagnosticsSettings 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: azuv_ltim_recast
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
    settings: {
      StorageAccount: 'rgltimrecastdiag'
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
            resourceId: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-ltim-recast/providers/Microsoft.Compute/virtualMachines/azuv-ltim-recast'
          }
          PerformanceCounters: {
            PerformanceCounterConfiguration: [
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Processor Time'
                sampleRate: 'PT60S'
                unit: 'Percent'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Privileged Time'
                sampleRate: 'PT60S'
                unit: 'Percent'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% User Time'
                sampleRate: 'PT60S'
                unit: 'Percent'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\Processor Frequency'
                sampleRate: 'PT60S'
                unit: 'Count'
              }
              {
                counterSpecifier: '\\System\\Processes'
                sampleRate: 'PT60S'
                unit: 'Count'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Thread Count'
                sampleRate: 'PT60S'
                unit: 'Count'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Handle Count'
                sampleRate: 'PT60S'
                unit: 'Count'
              }
              {
                counterSpecifier: '\\System\\System Up Time'
                sampleRate: 'PT60S'
                unit: 'Count'
              }
              {
                counterSpecifier: '\\System\\Context Switches/sec'
                sampleRate: 'PT60S'
                unit: 'CountPerSecond'
              }
              {
                counterSpecifier: '\\System\\Processor Queue Length'
                sampleRate: 'PT60S'
                unit: 'Count'
              }
              {
                counterSpecifier: '\\Memory\\% Committed Bytes In Use'
                sampleRate: 'PT60S'
                unit: 'Percent'
              }
              {
                counterSpecifier: '\\Memory\\Available Bytes'
                sampleRate: 'PT60S'
                unit: 'Bytes'
              }
              {
                counterSpecifier: '\\Memory\\Committed Bytes'
                sampleRate: 'PT60S'
                unit: 'Bytes'
              }
              {
                counterSpecifier: '\\Memory\\Cache Bytes'
                sampleRate: 'PT60S'
                unit: 'Bytes'
              }
              {
                counterSpecifier: '\\Memory\\Pool Paged Bytes'
                sampleRate: 'PT60S'
                unit: 'Bytes'
              }
              {
                counterSpecifier: '\\Memory\\Pool Nonpaged Bytes'
                sampleRate: 'PT60S'
                unit: 'Bytes'
              }
              {
                counterSpecifier: '\\Memory\\Pages/sec'
                sampleRate: 'PT60S'
                unit: 'CountPerSecond'
              }
              {
                counterSpecifier: '\\Memory\\Page Faults/sec'
                sampleRate: 'PT60S'
                unit: 'CountPerSecond'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set'
                sampleRate: 'PT60S'
                unit: 'Count'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set - Private'
                sampleRate: 'PT60S'
                unit: 'Count'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Time'
                sampleRate: 'PT60S'
                unit: 'Percent'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Read Time'
                sampleRate: 'PT60S'
                unit: 'Percent'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Write Time'
                sampleRate: 'PT60S'
                unit: 'Percent'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Idle Time'
                sampleRate: 'PT60S'
                unit: 'Percent'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Bytes/sec'
                sampleRate: 'PT60S'
                unit: 'BytesPerSecond'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Read Bytes/sec'
                sampleRate: 'PT60S'
                unit: 'BytesPerSecond'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Write Bytes/sec'
                sampleRate: 'PT60S'
                unit: 'BytesPerSecond'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Transfers/sec'
                sampleRate: 'PT60S'
                unit: 'BytesPerSecond'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Reads/sec'
                sampleRate: 'PT60S'
                unit: 'BytesPerSecond'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Writes/sec'
                sampleRate: 'PT60S'
                unit: 'BytesPerSecond'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Transfer'
                sampleRate: 'PT60S'
                unit: 'Count'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Read'
                sampleRate: 'PT60S'
                unit: 'Count'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Write'
                sampleRate: 'PT60S'
                unit: 'Count'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Queue Length'
                sampleRate: 'PT60S'
                unit: 'Count'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Read Queue Length'
                sampleRate: 'PT60S'
                unit: 'Count'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Write Queue Length'
                sampleRate: 'PT60S'
                unit: 'Count'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Free Space'
                sampleRate: 'PT60S'
                unit: 'Percent'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Free Megabytes'
                sampleRate: 'PT60S'
                unit: 'Count'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Total/sec'
                sampleRate: 'PT60S'
                unit: 'BytesPerSecond'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Sent/sec'
                sampleRate: 'PT60S'
                unit: 'BytesPerSecond'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Received/sec'
                sampleRate: 'PT60S'
                unit: 'BytesPerSecond'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets/sec'
                sampleRate: 'PT60S'
                unit: 'BytesPerSecond'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Sent/sec'
                sampleRate: 'PT60S'
                unit: 'BytesPerSecond'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received/sec'
                sampleRate: 'PT60S'
                unit: 'BytesPerSecond'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Outbound Errors'
                sampleRate: 'PT60S'
                unit: 'Count'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received Errors'
                sampleRate: 'PT60S'
                unit: 'Count'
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
      xmlCfg: null
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource azuv_ltim_recast772_z1 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'azuv-ltim-recast772_z1'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'azuv-ltim-recast772_z1', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.240.0.13'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: azuv_ltim_recast_ip.id
            properties: {
              deleteOption: 'Detach'
            }
          }
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure/subnets/default'
            resourceGroup: 'rg-infrastructure-shared'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource rgltimrecastdiag_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: rgltimrecastdiag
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

resource Microsoft_Storage_storageAccounts_fileServices_rgltimrecastdiag_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: rgltimrecastdiag
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource rgltimrecastdiag_default_SchemasTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgltimrecastdiag/default/SchemasTable'
  properties: {}
  dependsOn: [
    rgltimrecastdiag
  ]
}

resource rgltimrecastdiag_default_WADDiagnosticInfrastructureLogsTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgltimrecastdiag/default/WADDiagnosticInfrastructureLogsTable'
  properties: {}
  dependsOn: [
    rgltimrecastdiag
  ]
}

resource rgltimrecastdiag_default_WADMetricsPT1HP10DV2S20250319 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgltimrecastdiag/default/WADMetricsPT1HP10DV2S20250319'
  properties: {}
  dependsOn: [
    rgltimrecastdiag
  ]
}

resource rgltimrecastdiag_default_WADMetricsPT1HP10DV2S20250329 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgltimrecastdiag/default/WADMetricsPT1HP10DV2S20250329'
  properties: {}
  dependsOn: [
    rgltimrecastdiag
  ]
}

resource rgltimrecastdiag_default_WADMetricsPT1HP10DV2S20250408 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgltimrecastdiag/default/WADMetricsPT1HP10DV2S20250408'
  properties: {}
  dependsOn: [
    rgltimrecastdiag
  ]
}

resource rgltimrecastdiag_default_WADMetricsPT1HP10DV2S20250418 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgltimrecastdiag/default/WADMetricsPT1HP10DV2S20250418'
  properties: {}
  dependsOn: [
    rgltimrecastdiag
  ]
}

resource rgltimrecastdiag_default_WADMetricsPT1HP10DV2S20250428 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgltimrecastdiag/default/WADMetricsPT1HP10DV2S20250428'
  properties: {}
  dependsOn: [
    rgltimrecastdiag
  ]
}

resource rgltimrecastdiag_default_WADMetricsPT1HP10DV2S20250607 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgltimrecastdiag/default/WADMetricsPT1HP10DV2S20250607'
  properties: {}
  dependsOn: [
    rgltimrecastdiag
  ]
}

resource rgltimrecastdiag_default_WADMetricsPT1HP10DV2S20250617 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgltimrecastdiag/default/WADMetricsPT1HP10DV2S20250617'
  properties: {}
  dependsOn: [
    rgltimrecastdiag
  ]
}

resource rgltimrecastdiag_default_WADMetricsPT1MP10DV2S20250319 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgltimrecastdiag/default/WADMetricsPT1MP10DV2S20250319'
  properties: {}
  dependsOn: [
    rgltimrecastdiag
  ]
}

resource rgltimrecastdiag_default_WADMetricsPT1MP10DV2S20250329 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgltimrecastdiag/default/WADMetricsPT1MP10DV2S20250329'
  properties: {}
  dependsOn: [
    rgltimrecastdiag
  ]
}

resource rgltimrecastdiag_default_WADMetricsPT1MP10DV2S20250408 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgltimrecastdiag/default/WADMetricsPT1MP10DV2S20250408'
  properties: {}
  dependsOn: [
    rgltimrecastdiag
  ]
}

resource rgltimrecastdiag_default_WADMetricsPT1MP10DV2S20250418 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgltimrecastdiag/default/WADMetricsPT1MP10DV2S20250418'
  properties: {}
  dependsOn: [
    rgltimrecastdiag
  ]
}

resource rgltimrecastdiag_default_WADMetricsPT1MP10DV2S20250428 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgltimrecastdiag/default/WADMetricsPT1MP10DV2S20250428'
  properties: {}
  dependsOn: [
    rgltimrecastdiag
  ]
}

resource rgltimrecastdiag_default_WADMetricsPT1MP10DV2S20250607 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgltimrecastdiag/default/WADMetricsPT1MP10DV2S20250607'
  properties: {}
  dependsOn: [
    rgltimrecastdiag
  ]
}

resource rgltimrecastdiag_default_WADMetricsPT1MP10DV2S20250617 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgltimrecastdiag/default/WADMetricsPT1MP10DV2S20250617'
  properties: {}
  dependsOn: [
    rgltimrecastdiag
  ]
}

resource rgltimrecastdiag_default_WADPerformanceCountersTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgltimrecastdiag/default/WADPerformanceCountersTable'
  properties: {}
  dependsOn: [
    rgltimrecastdiag
  ]
}

resource rgltimrecastdiag_default_WADWindowsEventLogsTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgltimrecastdiag/default/WADWindowsEventLogsTable'
  properties: {}
  dependsOn: [
    rgltimrecastdiag
  ]
}

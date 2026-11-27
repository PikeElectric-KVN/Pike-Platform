// workloads/business-apps/prod/rg-elk/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-elk' (87f4a1d8-571b-4676-b2c8-42b7c0d75cf5), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource MSVMI_eastus_azuv_elk_prod_01 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'MSVMI-eastus-azuv-elk-prod-01'
  properties: {
    dataFlows: [
      {
        destinations: [
          'vmInsightworkspace'
        ]
        streams: [
          'Microsoft-InsightsMetrics'
        ]
      }
    ]
    dataSources: {
      performanceCounters: [
        {
          counterSpecifiers: [
            '\\VmInsights\\DetailedMetrics'
          ]
          name: 'Microsoft-InsightsMetrics'
          samplingFrequencyInSeconds: 60
          streams: [
            'Microsoft-InsightsMetrics'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'vmInsightworkspace'
          workspaceResourceId: '/subscriptions/87f4a1d8-571b-4676-b2c8-42b7c0d75cf5/resourcegroups/rg-monitoring-prod/providers/microsoft.operationalinsights/workspaces/law-businessapps-prod-eastus'
        }
      ]
    }
  }
}

resource MSVMI_eastus_azuv_elk_prod_02 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'MSVMI-eastus-azuv-elk-prod-02'
  properties: {
    dataFlows: [
      {
        destinations: [
          'vmInsightworkspace'
        ]
        streams: [
          'Microsoft-InsightsMetrics'
        ]
      }
    ]
    dataSources: {
      performanceCounters: [
        {
          counterSpecifiers: [
            '\\VmInsights\\DetailedMetrics'
          ]
          name: 'Microsoft-InsightsMetrics'
          samplingFrequencyInSeconds: 60
          streams: [
            'Microsoft-InsightsMetrics'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'vmInsightworkspace'
          workspaceResourceId: '/subscriptions/87f4a1d8-571b-4676-b2c8-42b7c0d75cf5/resourcegroups/rg-monitoring-prod/providers/microsoft.operationalinsights/workspaces/law-businessapps-prod-eastus'
        }
      ]
    }
  }
}

resource MSVMOtel_eastus_azuv_elk_prod_01 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'MSVMOtel-eastus-azuv-elk-prod-01'
  properties: {
    dataFlows: [
      {
        destinations: [
          'MonitoringAccountDestination'
        ]
        streams: [
          'Microsoft-OtelPerfMetrics'
        ]
      }
    ]
    dataSources: {
      performanceCountersOTel: [
        {
          counterSpecifiers: [
            'system.filesystem.usage'
            'system.disk.io'
            'system.disk.operation_time'
            'system.disk.operations'
            'system.memory.usage'
            'system.network.io'
            'system.cpu.time'
            'system.network.dropped'
            'system.network.errors'
            'system.uptime'
          ]
          name: 'OtelDataSource'
          samplingFrequencyInSeconds: 60
          streams: [
            'Microsoft-OtelPerfMetrics'
          ]
        }
      ]
    }
    destinations: {
      monitoringAccounts: [
        {
          accountResourceId: '/subscriptions/87f4a1d8-571b-4676-b2c8-42b7c0d75cf5/resourcegroups/defaultresourcegroup-eus/providers/microsoft.monitor/accounts/defaultazuremonitorworkspace-eus'
          name: 'MonitoringAccountDestination'
        }
      ]
    }
  }
}

resource MSVMOtel_eastus_azuv_elk_prod_02 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'MSVMOtel-eastus-azuv-elk-prod-02'
  properties: {
    dataFlows: [
      {
        destinations: [
          'MonitoringAccountDestination'
        ]
        streams: [
          'Microsoft-OtelPerfMetrics'
        ]
      }
    ]
    dataSources: {
      performanceCountersOTel: [
        {
          counterSpecifiers: [
            'system.filesystem.usage'
            'system.disk.io'
            'system.disk.operation_time'
            'system.disk.operations'
            'system.memory.usage'
            'system.network.io'
            'system.cpu.time'
            'system.network.dropped'
            'system.network.errors'
            'system.uptime'
          ]
          name: 'OtelDataSource'
          samplingFrequencyInSeconds: 60
          streams: [
            'Microsoft-OtelPerfMetrics'
          ]
        }
      ]
    }
    destinations: {
      monitoringAccounts: [
        {
          accountResourceId: '/subscriptions/87f4a1d8-571b-4676-b2c8-42b7c0d75cf5/resourcegroups/defaultresourcegroup-eus/providers/microsoft.monitor/accounts/defaultazuremonitorworkspace-eus'
          name: 'MonitoringAccountDestination'
        }
      ]
    }
  }
}

resource azuv_elk_dev_0116_z2 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'azuv-elk-dev-0116_z2'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'azuv-elk-dev-0116_z2', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.240.54.69'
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

resource azuv_elk_prod_01247_z2 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'azuv-elk-prod-01247_z2'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'azuv-elk-prod-01247_z2', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.240.54.70'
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

resource azuv_elk_prod_02910_z2 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'azuv-elk-prod-02910_z2'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'azuv-elk-prod-02910_z2', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.240.54.71'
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

resource azuv_elk_dev_01 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'azuv-elk-dev-01'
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
      vmSize: 'Standard_D8as_v6'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: azuv_elk_dev_0116_z2.id
          properties: {
            deleteOption: 'Detach'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'azuv-elk-dev-01'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            rebootSetting: 'IfRequired'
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
      dataDisks: []
      diskControllerType: 'NVMe'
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
          id: resourceId('Microsoft.Compute/disks', 'azuv-elk-dev-01_OsDisk_1_d81213a1e9b74a85a429d21968973547')
          storageAccountType: 'Premium_LRS'
        }
        name: 'azuv-elk-dev-01_OsDisk_1_d81213a1e9b74a85a429d21968973547'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'dev'
    usedBy: 'Hexaware'
  }
  zones: [
    '2'
  ]
}

resource azuv_elk_prod_01 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'azuv-elk-prod-01'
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
      vmSize: 'Standard_D8s_v5'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: azuv_elk_prod_01247_z2.id
          properties: {
            deleteOption: 'Detach'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'azuv-elk-prod-0'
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
          id: resourceId('Microsoft.Compute/disks', 'azuv-elk-prod-01_OsDisk_1_befb45325eaa470d8dbfe4f075ff0e03')
          storageAccountType: 'Premium_LRS'
        }
        name: 'azuv-elk-prod-01_OsDisk_1_befb45325eaa470d8dbfe4f075ff0e03'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'prod'
    usedby: 'Hexaware'
  }
  zones: [
    '2'
  ]
}

resource azuv_elk_prod_02 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'azuv-elk-prod-02'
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
      vmSize: 'Standard_D8s_v6'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: azuv_elk_prod_02910_z2.id
          properties: {
            deleteOption: 'Detach'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'azuv-elk-prod-0'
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
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      diskControllerType: 'NVMe'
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
          id: resourceId('Microsoft.Compute/disks', 'azuv-elk-prod-02_OsDisk_1_d83f8dbbf59248bf97de0d9b7cd6e8d5')
          storageAccountType: 'Premium_LRS'
        }
        name: 'azuv-elk-prod-02_OsDisk_1_d83f8dbbf59248bf97de0d9b7cd6e8d5'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'prod'
    usedby: 'Hexaware'
  }
  zones: [
    '2'
  ]
}

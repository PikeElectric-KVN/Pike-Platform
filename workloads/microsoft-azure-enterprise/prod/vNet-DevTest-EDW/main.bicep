// workloads/microsoft-azure-enterprise/prod/vNet-DevTest-EDW/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'vNet-DevTest-EDW' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (4); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   2  microsoft.insights/actionGroups properties.logicAppReceivers
//   2  microsoft.insights/actionGroups properties.webhookReceivers
//
// Curated out of the export (21 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   9  dns-soa: SOA record is created automatically with the zone
//   12  inline-duplicate: also declared inline in its parent; the inline form is kept

resource EDW_Group 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'northcentralus'
  name: 'EDW Group'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: [
      {
        emailAddress: 'VHebbatam@pike.com'
        name: 'EdwOps_-EmailAction-'
        useCommonAlertSchema: false
      }
    ]
    enabled: true
    eventHubReceivers: []
    groupShortName: 'EDW Group'
    itsmReceivers: []
    smsReceivers: []
    voiceReceivers: []
  }
}

resource EDWOperations 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'EDWOperations'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: [
      {
        emailAddress: 'EdwOperations@pike.com'
        name: 'Test ETL Run Notification_-EmailAction-'
        useCommonAlertSchema: false
      }
    ]
    enabled: true
    eventHubReceivers: []
    groupShortName: 'EdwOps'
    itsmReceivers: []
    smsReceivers: []
    voiceReceivers: []
  }
}

resource databricksnsgawcibja22slkw 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'databricksnsgawcibja22slkw'
  properties: {
    securityRules: []
  }
}

resource devtestedwvm_nsg 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'devtestedwvm-nsg'
  properties: {
    securityRules: [
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'devtestedwvm-nsg',
          'AllowAnyHTTPInbound'
        )
        name: 'AllowAnyHTTPInbound'
        properties: {
          access: 'Allow'
          description: 'For Synapse to .net core for power bi partition refresh'
          destinationAddressPrefix: '10.0.32.5'
          destinationAddressPrefixes: []
          destinationPortRange: '80'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 100
          protocol: 'TCP'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'devtestedwvm-nsg',
          'AllowTagHTTPOutbound'
        )
        name: 'AllowTagHTTPOutbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationAddressPrefixes: []
          destinationPortRange: '80'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 110
          protocol: 'TCP'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
}

resource privatelink_azurewebsites_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.azurewebsites.net'
  properties: {}
}

resource privatelink_blob_core_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.blob.core.windows.net'
  properties: {}
}

resource privatelink_database_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.database.windows.net'
  properties: {}
}

resource privatelink_datafactory_azure_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.datafactory.azure.net'
  properties: {}
}

resource privatelink_file_core_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.file.core.windows.net'
  properties: {}
}

resource privatelink_queue_core_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.queue.core.windows.net'
  properties: {}
}

resource privatelink_servicebus_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.servicebus.windows.net'
  properties: {}
}

resource privatelink_sql_azuresynapse_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.sql.azuresynapse.net'
  properties: {}
}

resource privatelink_vaultcore_azure_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.vaultcore.azure.net'
  properties: {}
}

resource pikeedwdevtestrt 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'eastus'
  name: 'pikeedwdevtestrt'
  properties: {
    disableBgpRoutePropagation: false
    routes: []
  }
}

resource devtestedwvm 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'devtestedwvm'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: devtestedwvm18.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'pikeedwdevtest'
      allowExtensionOperations: true
      computerName: 'devtestedwvm'
      requireGuestProvisionSignal: true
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
        sku: '2019-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'devtestedwvm_disk1_8ee3a15b1a1242b89d53aaaa9dc47359')
          storageAccountType: 'Premium_LRS'
        }
        name: 'devtestedwvm_disk1_8ee3a15b1a1242b89d53aaaa9dc47359'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'dev'
  }
}

resource devtestedwvm_AzureNetworkWatcherExtension 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: devtestedwvm
  location: 'eastus'
  name: 'AzureNetworkWatcherExtension'
  properties: {
    autoUpgradeMinorVersion: true
    publisher: 'Microsoft.Azure.NetworkWatcher'
    type: 'NetworkWatcherAgentWindows'
    typeHandlerVersion: '1.4'
  }
}

resource devtestedwvm_enablevmaccess 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: devtestedwvm
  location: 'eastus'
  name: 'enablevmaccess'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Compute'
    settings: {
      userName: 'pikeedwdevtest'
    }
    type: 'VMAccessAgent'
    typeHandlerVersion: '2.0'
  }
}

resource privatelink_datafactory_azure_net_pikeedwdevtestadf_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_datafactory_azure_net
  name: 'pikeedwdevtestadf.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.32.6'
      }
    ]
    metadata: {
      creator: 'created by private endpoint PikeEdwDevTestAdfPrivEndPt with resource guid 09411930-836b-49c1-931f-e9b749e9d4e6'
    }
    ttl: 10
  }
}

resource privatelink_sql_azuresynapse_net_pikeedwqasynapse_ws 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_sql_azuresynapse_net
  name: 'pikeedwqasynapse-ws'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.35.8'
      }
    ]
    ttl: 600
  }
}

resource privatelink_sql_azuresynapse_net_pikeedwqasynapse_ws_ondemand 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_sql_azuresynapse_net
  name: 'pikeedwqasynapse-ws-ondemand'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.35.9'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_sql_azuresynapse_net_syn_ws_edw_prod_eastus_001 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_sql_azuresynapse_net
  name: 'syn-ws-edw-prod-eastus-001'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.42.9'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_sql_azuresynapse_net_syn_ws_edw_prod_eastus_001_ondemand 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_sql_azuresynapse_net
  name: 'syn-ws-edw-prod-eastus-001-ondemand'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.42.10'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_sql_azuresynapse_net_syn_ws_edw_uat_eastus_001 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_sql_azuresynapse_net
  name: 'syn-ws-edw-uat-eastus-001'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.40.9'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_sql_azuresynapse_net_syn_ws_edw_uat_eastus_001_ondemand 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_sql_azuresynapse_net
  name: 'syn-ws-edw-uat-eastus-001-ondemand'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.40.10'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_vaultcore_azure_net_kv_edw_prod_eastus_002 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_vaultcore_azure_net
  name: 'kv-edw-prod-eastus-002'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.42.11'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_vaultcore_azure_net_kv_edwqa_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_vaultcore_azure_net
  name: 'kv-edwqa-eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.35.14'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_vaultcore_azure_net_kv_edw_uat_eastus_001 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_vaultcore_azure_net
  name: 'kv-edw-uat-eastus-001'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.41.68'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_vaultcore_azure_net_kv_itsec_112a5d1586b4403 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_vaultcore_azure_net
  name: 'kv-itsec-112a5d1586b4403'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.10.20'
      }
    ]
    metadata: {
      creator: 'created by private endpoint kv-itsec-112a5d1586b4403-pe with resource guid 20d6500c-f98f-4494-9794-3bea178847a2'
    }
    ttl: 10
  }
}

resource privatelink_vaultcore_azure_net_proj_lift_and_1346kv 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_vaultcore_azure_net
  name: 'proj-lift-and-1346kv'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.253.7'
      }
    ]
    metadata: {
      creator: 'created by private endpoint proj-lift-and-1346kv1958pe with resource guid 32c9ecd5-cfb6-4360-b274-5283bc836ddc'
    }
    ttl: 10
  }
}

resource privatelink_vaultcore_azure_net_vault_1u0z7fwjn2mpmtyq4w 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_vaultcore_azure_net
  name: 'vault-1u0z7fwjn2mpmtyq4w'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.0.40'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-ftknox-kv with resource guid 7342f400-c6c7-43cf-b985-aa8078ce82af'
    }
    ttl: 10
  }
}

resource privatelink_sql_azuresynapse_net_10_40_8_pike 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_sql_azuresynapse_net
  location: 'global'
  name: '10.40.8-pike'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network'
      resourceGroup: 'Pike-Network-Group'
    }
  }
}

resource privatelink_sql_azuresynapse_net_hub 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_sql_azuresynapse_net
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

resource privatelink_vaultcore_azure_net_10_40_8_pike 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_vaultcore_azure_net
  location: 'global'
  name: '10.40.8-pike'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'NxDomainRedirect'
    virtualNetwork: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network'
      resourceGroup: 'Pike-Network-Group'
    }
  }
}

resource privatelink_vaultcore_azure_net_hub 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_vaultcore_azure_net
  location: 'global'
  name: 'hub'
  properties: {
    registrationEnabled: true
    resolutionPolicy: 'NxDomainRedirect'
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource devteststorendpoint 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'devteststorendpoint'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'devteststorendpoint',
          'devteststorendpoint_a3ee3217-3669-4a96-9f6c-9dc1dcb3d013'
        )
        name: 'devteststorendpoint_a3ee3217-3669-4a96-9f6c-9dc1dcb3d013'
        properties: {
          groupIds: [
            'blob'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'storage account being deleted'
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/vNet-DevTest-EDW/providers/Microsoft.Storage/storageAccounts/pikeedwdevteststorage'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW')
    }
  }
  dependsOn: []
}

resource DFSEndpoint 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'DFSEndpoint'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId('Microsoft.Network/privateEndpoints/privateLinkServiceConnections', 'DFSEndpoint', 'DFSEndpoint')
        name: 'DFSEndpoint'
        properties: {
          groupIds: [
            'dfs'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'storage account being deleted'
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.Storage/storageAccounts/pikeedwdevteststorage'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW')
    }
  }
  tags: {
    displayName: 'DFS'
  }
  dependsOn: []
}

resource EdwSqlServerPE 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'EdwSqlServerPE'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'EdwSqlServerPE',
          'EdwSqlServerPE'
        )
        name: 'EdwSqlServerPE'
        properties: {
          groupIds: [
            'sqlServer'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.Sql/servers/pikeedwdevtestsqlserver'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW')
    }
  }
  tags: {
    PrivateEndpoint: 'Sql Server PE'
  }
  dependsOn: []
}

resource edw_sql_sl_dev_pe 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'edw-sql-sl-dev-pe'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'edw-sql-sl-dev-pe-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'edw-sql-sl-dev-pe',
          'edw-sql-sl-dev-pe'
        )
        name: 'edw-sql-sl-dev-pe'
        properties: {
          groupIds: [
            'sqlServer'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-approved'
            status: 'Approved'
          }
          privateLinkServiceId: '/subscriptions/f8220797-80f4-49f2-8d85-092193eee049/resourceGroups/rg-edw-dev-fc/providers/Microsoft.Sql/servers/edw-sql-sl-dev'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW')
    }
  }
  dependsOn: []
}

resource PikeEdwDevTestAdfPrivEndPt 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'PikeEdwDevTestAdfPrivEndPt'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'PikeEdwDevTestAdfPrivEndPt',
          'PikeEdwDevTestAdfPrivEndPt'
        )
        name: 'PikeEdwDevTestAdfPrivEndPt'
        properties: {
          groupIds: [
            'dataFactory'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-Approved'
            status: 'Approved'
          }
          privateLinkServiceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.DataFactory/factories/PikeEdwDevTestAdf'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW')
    }
  }
  dependsOn: []
}

resource privateendpointsynapse 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'privateendpointsynapse'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'privateendpointsynapse',
          'privateendpointsynapse'
        )
        name: 'privateendpointsynapse'
        properties: {
          groupIds: [
            'Web'
          ]
          privateLinkServiceConnectionState: {
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.Synapse/privateLinkHubs/privatelinksynapsehub'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW')
    }
  }
  dependsOn: []
}

resource SqlDedicatedPE 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'SqlDedicatedPE'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'SqlDedicatedPE',
          'SqlDedicatedPE'
        )
        name: 'SqlDedicatedPE'
        properties: {
          groupIds: [
            'Sql'
          ]
          privateLinkServiceConnectionState: {
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.Synapse/workspaces/pikeedwdevtestsynapseanalyticsws'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW')
    }
  }
  tags: {
    synapsesubresource: 'DedicatedSqlPool'
  }
  dependsOn: []
}

resource SqlOnDemandPE 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'SqlOnDemandPE'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'SqlOnDemandPE',
          'SqlOnDemandPE'
        )
        name: 'SqlOnDemandPE'
        properties: {
          groupIds: [
            'SqlOnDemand'
          ]
          privateLinkServiceConnectionState: {
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.Synapse/workspaces/pikeedwdevtestsynapseanalyticsws'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW')
    }
  }
  dependsOn: []
}

resource SynapseDedicatedPE 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'SynapseDedicatedPE'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'SynapseDedicatedPE',
          'SynapseDedicatedPE'
        )
        name: 'SynapseDedicatedPE'
        properties: {
          groupIds: [
            'Sql'
          ]
          privateLinkServiceConnectionState: {
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.Synapse/workspaces/pikeedwdevtestsynapseaws'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW')
    }
  }
  tags: {
    PrivateEndpoint: 'SynapseDedicatedPE'
  }
  dependsOn: []
}

resource SynapseDevPE 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'SynapseDevPE'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'SynapseDevPE',
          'SynapseDevPE'
        )
        name: 'SynapseDevPE'
        properties: {
          groupIds: [
            'Dev'
          ]
          privateLinkServiceConnectionState: {
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.Synapse/workspaces/pikeedwdevtestsynapseaws'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW')
    }
  }
  tags: {
    PrivateEndpoint: 'SynapseDevPE'
  }
  dependsOn: []
}

resource SynapseDev_PE 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'SynapseDev-PE'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'SynapseDev-PE',
          'SynapseDev-PE'
        )
        name: 'SynapseDev-PE'
        properties: {
          groupIds: [
            'Dev'
          ]
          privateLinkServiceConnectionState: {
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.Synapse/workspaces/pikeedwdevtestsynapseanalyticsws'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW')
    }
  }
  dependsOn: []
}

resource synapse_powerbi_refresh_dev_pe 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'synapse-powerbi-refresh-dev-pe'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'synapse-powerbi-refresh-dev-pe-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'synapse-powerbi-refresh-dev-pe',
          'synapse-powerbi-refresh-dev-pe'
        )
        name: 'synapse-powerbi-refresh-dev-pe'
        properties: {
          groupIds: [
            'sites'
          ]
          privateLinkServiceConnectionState: {
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.Web/sites/synapse-powerbi-refresh-dev'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW')
    }
  }
  dependsOn: []
}

resource SynapseServerlessPE 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'SynapseServerlessPE'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'SynapseServerlessPE',
          'SynapseServerlessPE'
        )
        name: 'SynapseServerlessPE'
        properties: {
          groupIds: [
            'SqlOnDemand'
          ]
          privateLinkServiceConnectionState: {
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.Synapse/workspaces/pikeedwdevtestsynapseaws'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW')
    }
  }
  dependsOn: []
}

resource vaultdevtestprivendpoint 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'vaultdevtestprivendpoint'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'vaultdevtestprivendpoint',
          'vaultdevtestprivendpoint_ddf448ec-e645-43c6-8780-15b90d1c2017'
        )
        name: 'vaultdevtestprivendpoint_ddf448ec-e645-43c6-8780-15b90d1c2017'
        properties: {
          groupIds: [
            'vault'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.KeyVault/vaults/PikeEdwDevTestKv'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW')
    }
  }
  dependsOn: []
}

resource DFSEndpoint_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: DFSEndpoint
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-dfs-core-windows-net'
        properties: {
          privateDnsZoneId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/02b7872ec8214382855f3ae0/providers/Microsoft.Network/privateDnsZones/privatelink.dfs.core.windows.net'
        }
      }
    ]
  }
}

resource edw_sql_sl_dev_pe_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: edw_sql_sl_dev_pe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-database-windows-net'
        properties: {
          privateDnsZoneId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/core-shared/providers/Microsoft.Network/privateDnsZones/privatelink.database.windows.net'
        }
      }
    ]
  }
}

resource privateendpointsynapse_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: privateendpointsynapse
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-azuresynapse-net'
        properties: {
          privateDnsZoneId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-network-group/providers/Microsoft.Network/privateDnsZones/privatelink.azuresynapse.net'
        }
      }
    ]
  }
}

resource SynapseDevPE_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: SynapseDevPE
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-dev-azuresynapse-net'
        properties: {
          privateDnsZoneId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/core-shared/providers/Microsoft.Network/privateDnsZones/privatelink.dev.azuresynapse.net'
        }
      }
    ]
  }
}

resource SynapseDev_PE_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: SynapseDev_PE
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-dev-azuresynapse-net'
        properties: {
          privateDnsZoneId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/core-shared/providers/Microsoft.Network/privateDnsZones/privatelink.dev.azuresynapse.net'
        }
      }
    ]
  }
}

resource synapse_powerbi_refresh_dev_pe_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: synapse_powerbi_refresh_dev_pe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-azurewebsites-net'
        properties: {
          privateDnsZoneId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/core-shared/providers/Microsoft.Network/privateDnsZones/privatelink.azurewebsites.net'
        }
      }
    ]
  }
}

resource vng_edw_dev 'Microsoft.Network/virtualNetworkGateways@2025-07-01' = {
  location: 'eastus'
  name: 'vng-edw-dev'
  properties: {
    activeActive: false
    adminState: 'Enabled'
    allowRemoteVnetTraffic: true
    allowVirtualWanTraffic: true
    disableIPSecReplayProtection: false
    enableBgp: false
    enableBgpRouteTranslationForNat: false
    enableHighBandwidthVpnGateway: false
    enablePrivateIpAddress: false
    gatewayType: 'ExpressRoute'
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/virtualNetworkGateways/ipConfigurations', 'vng-edw-dev', 'default')
        name: 'default'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'GatewaySubnet')
          }
        }
      }
    ]
    natRules: []
    sku: {
      name: 'ErGw1AZ'
      tier: 'ErGw1AZ'
    }
    virtualNetworkGatewayMigrationStatus: {
      phase: 'None'
      state: 'None'
    }
    virtualNetworkGatewayPolicyGroups: []
    vpnGatewayGeneration: 'None'
    vpnType: 'PolicyBased'
  }
  tags: {
    CreatedBy: 'GatewaySKUMigration'
  }
  dependsOn: []
}

resource vNet_DevTest_EDW 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vNet-DevTest-EDW'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.32.0/23'
        '10.0.34.0/25'
        '10.0.128.0/17'
        '192.168.53.64/28'
        '192.168.53.0/27'
      ]
    }
    dhcpOptions: {
      dnsServers: [
        '10.40.8.10'
        '10.50.10.10'
        '10.50.10.11'
      ]
    }
    enableDdosProtection: false
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'GatewaySubnet')
        name: 'GatewaySubnet'
        properties: {
          addressPrefixes: [
            '192.168.53.64/28'
            '192.168.53.0/27'
          ]
          delegations: []
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW-Data')
        name: 'vNet-DevTest-EDW-Data'
        properties: {
          addressPrefix: '10.0.33.0/24'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vNet-DevTest-EDW','vNet-DevTest-EDW-Data')}/delegations/delegation'
              name: 'delegation'
              properties: {
                serviceName: 'Microsoft.Web/serverfarms'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/subnets',
          'vNet-DevTest-EDW',
          'vNet-DevTest-EDW-AZ-SecLogicApp-01'
        )
        name: 'vNet-DevTest-EDW-AZ-SecLogicApp-01'
        properties: {
          addressPrefix: '10.0.34.0/27'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/subnets',
          'vNet-DevTest-EDW',
          'vNet-DevTest-EDW-AZ-SecLogicApp-02'
        )
        name: 'vNet-DevTest-EDW-AZ-SecLogicApp-02'
        properties: {
          addressPrefix: '10.0.34.32/27'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vNet-DevTest-EDW','vNet-DevTest-EDW-AZ-SecLogicApp-02')}/delegations/Microsoft.PowerPlatform.vnetaccesslinks'
              name: 'Microsoft.PowerPlatform.vnetaccesslinks'
              properties: {
                serviceName: 'Microsoft.PowerPlatform/vnetaccesslinks'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/subnets',
          'vNet-DevTest-EDW',
          'vNet-DevTest-EDW-AZ-SecLogicApp-04'
        )
        name: 'vNet-DevTest-EDW-AZ-SecLogicApp-04'
        properties: {
          addressPrefix: '10.0.34.96/27'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vNet-DevTest-EDW','vNet-DevTest-EDW-AZ-SecLogicApp-04')}/delegations/delegation'
              name: 'delegation'
              properties: {
                serviceName: 'Microsoft.Web/serverfarms'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/subnets',
          'vNet-DevTest-EDW',
          'vNet-DevTest-EDW-AZ-SecLogicApp-03'
        )
        name: 'vNet-DevTest-EDW-AZ-SecLogicApp-03'
        properties: {
          addressPrefix: '10.0.34.64/27'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vNet-DevTest-EDW','vNet-DevTest-EDW-AZ-SecLogicApp-03')}/delegations/delegation'
              name: 'delegation'
              properties: {
                serviceName: 'Microsoft.Web/serverfarms'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: []
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW')
        name: 'vNet-DevTest-EDW'
        properties: {
          addressPrefix: '10.0.32.0/24'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                'eastus'
              ]
              service: 'Microsoft.Sql'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.Web'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW-DataPrivate')
        name: 'vNet-DevTest-EDW-DataPrivate'
        properties: {
          addressPrefix: '10.0.128.0/18'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vNet-DevTest-EDW','vNet-DevTest-EDW-DataPrivate')}/delegations/databricks-del-zgbiadgbhkeyi'
              name: 'databricks-del-zgbiadgbhkeyi'
              properties: {
                serviceName: 'Microsoft.Databricks/workspaces'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          networkSecurityGroup: {
            id: databricksnsgawcibja22slkw.id
          }
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW-DataPublic')
        name: 'vNet-DevTest-EDW-DataPublic'
        properties: {
          addressPrefix: '10.0.192.0/18'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vNet-DevTest-EDW','vNet-DevTest-EDW-DataPublic')}/delegations/databricks-del-6n2zgboghq6cs'
              name: 'databricks-del-6n2zgboghq6cs'
              properties: {
                serviceName: 'Microsoft.Databricks/workspaces'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          networkSecurityGroup: {
            id: databricksnsgawcibja22slkw.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                'eastus'
                'westus'
                'westus3'
              ]
              service: 'Microsoft.Storage'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
          ]
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vNet-DevTest-EDW',
          'vnet-devtest-edw-to-vnet-edwdevsqlmi'
        )
        name: 'vnet-devtest-edw-to-vnet-edwdevsqlmi'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Disconnected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.0.64.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/edw-sql-mi/providers/Microsoft.Network/virtualNetworks/vnet-edwdevsqlmi'
            resourceGroup: 'edw-sql-mi'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.0.64.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
    ]
  }
}

resource devtestedwvm18 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'devtestedwvm18'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'devtestedwvm18', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.0.32.5'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-DevTest-EDW', 'vNet-DevTest-EDW')
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: devtestedwvm_nsg.id
    }
    nicType: 'Standard'
  }
}

resource privatelink_azurewebsites_net_dd0d7f0b9f458 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_azurewebsites_net
  location: 'global'
  name: 'dd0d7f0b9f458'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_DevTest_EDW.id
    }
  }
}

resource privatelink_blob_core_windows_net_dve5upigiap7c 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  location: 'global'
  name: 'dve5upigiap7c'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_DevTest_EDW.id
    }
  }
}

resource privatelink_database_windows_net_dve5upigiap7c 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_database_windows_net
  location: 'global'
  name: 'dve5upigiap7c'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_DevTest_EDW.id
    }
  }
}

resource privatelink_datafactory_azure_net_dve5upigiap7c 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_datafactory_azure_net
  location: 'global'
  name: 'dve5upigiap7c'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_DevTest_EDW.id
    }
  }
}

resource privatelink_file_core_windows_net_dve5upigiap7c 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  location: 'global'
  name: 'dve5upigiap7c'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_DevTest_EDW.id
    }
  }
}

resource privatelink_queue_core_windows_net_dve5upigiap7c 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_queue_core_windows_net
  location: 'global'
  name: 'dve5upigiap7c'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_DevTest_EDW.id
    }
  }
}

resource privatelink_servicebus_windows_net_dve5upigiap7c 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_servicebus_windows_net
  location: 'global'
  name: 'dve5upigiap7c'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_DevTest_EDW.id
    }
  }
}

resource privatelink_sql_azuresynapse_net_dve5upigiap7c 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_sql_azuresynapse_net
  location: 'global'
  name: 'dve5upigiap7c'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_DevTest_EDW.id
    }
  }
}

resource privatelink_vaultcore_azure_net_dve5upigiap7c 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_vaultcore_azure_net
  location: 'global'
  name: 'dve5upigiap7c'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_DevTest_EDW.id
    }
  }
}

resource devteststorendpoint_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: devteststorendpoint
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink_blob_core_windows_net'
        properties: {
          privateDnsZoneId: privatelink_blob_core_windows_net.id
        }
      }
    ]
  }
}

resource EdwSqlServerPE_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: EdwSqlServerPE
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-database-windows-net'
        properties: {
          privateDnsZoneId: privatelink_database_windows_net.id
        }
      }
    ]
  }
}

resource PikeEdwDevTestAdfPrivEndPt_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: PikeEdwDevTestAdfPrivEndPt
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-datafactory-azure-net'
        properties: {
          privateDnsZoneId: privatelink_datafactory_azure_net.id
        }
      }
    ]
  }
}

resource SqlDedicatedPE_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: SqlDedicatedPE
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-sql-azuresynapse-net'
        properties: {
          privateDnsZoneId: privatelink_sql_azuresynapse_net.id
        }
      }
    ]
  }
}

resource SqlOnDemandPE_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: SqlOnDemandPE
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-sql-azuresynapse-net'
        properties: {
          privateDnsZoneId: privatelink_sql_azuresynapse_net.id
        }
      }
    ]
  }
}

resource SynapseDedicatedPE_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: SynapseDedicatedPE
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-sql-azuresynapse-net'
        properties: {
          privateDnsZoneId: privatelink_sql_azuresynapse_net.id
        }
      }
    ]
  }
}

resource SynapseServerlessPE_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: SynapseServerlessPE
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-sql-azuresynapse-net'
        properties: {
          privateDnsZoneId: privatelink_sql_azuresynapse_net.id
        }
      }
    ]
  }
}

resource vaultdevtestprivendpoint_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: vaultdevtestprivendpoint
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink_vaultcore_azure_net'
        properties: {
          privateDnsZoneId: privatelink_vaultcore_azure_net.id
        }
      }
    ]
  }
}

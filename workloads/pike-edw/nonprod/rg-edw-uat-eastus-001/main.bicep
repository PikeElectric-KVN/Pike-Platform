// workloads/pike-edw/nonprod/rg-edw-uat-eastus-001/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-edw-uat-eastus-001' (92131074-5bf6-47e5-bd01-73b0ec091748), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (15 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   6  dns-soa: SOA record is created automatically with the zone
//   9  inline-duplicate: also declared inline in its parent; the inline form is kept

resource failure_anomalies_weekly_bid_uat 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - weekly-bid-uat'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/pikeedwdev/providers/microsoft.insights/actiongroups/application insights smart detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/rg-edw-uat-eastus-001/providers/microsoft.insights/components/weekly-bid-uat'
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource Application_Insights_Smart_Detection 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'Application Insights Smart Detection'
  properties: {
    armRoleReceivers: [
      {
        name: 'Monitoring Contributor'
        roleId: '749f88d5-cbae-40b8-bcfc-e573ddc772fa'
        useCommonAlertSchema: true
      }
      {
        name: 'Monitoring Reader'
        roleId: '43d0d8ad-25c7-4714-9337-8ba259a9fe05'
        useCommonAlertSchema: true
      }
    ]
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: []
    enabled: true
    eventHubReceivers: []
    groupShortName: 'SmartDetect'
    itsmReceivers: []
    logicAppReceivers: []
    smsReceivers: []
    voiceReceivers: []
    webhookReceivers: []
  }
}

resource vm_edw_uat_eastus_001_nsg 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'vm-edw-uat-eastus-001-nsg'
  properties: {
    securityRules: [
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'vm-edw-uat-eastus-001-nsg', 'RDP')
        name: 'RDP'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 300
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
}

resource vm_edw_uat_eastus_002_nsg 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'vm-edw-uat-eastus-002-nsg'
  properties: {
    securityRules: [
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'vm-edw-uat-eastus-002-nsg', 'RDP')
        name: 'RDP'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 300
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
}

resource privatelink_blob_core_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.blob.core.windows.net'
  properties: {}
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
}

resource privatelink_dev_azuresynapse_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.dev.azuresynapse.net'
  properties: {}
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
}

resource privatelink_dfs_core_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.dfs.core.windows.net'
  properties: {}
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
}

resource privatelink_file_core_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.file.core.windows.net'
  properties: {}
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
}

resource privatelink_sql_azuresynapse_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.sql.azuresynapse.net'
  properties: {}
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
}

resource privatelink_vaultcore_azure_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.vaultcore.azure.net'
  properties: {}
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
}

resource vNet_edw_uat_eastus_001 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vNet-edw-uat-eastus-001'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.40.0/24'
        '10.0.41.64/27'
        '192.168.53.128/28'
        '192.168.53.160/27'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-edw-uat-eastus-001', 'GatewaySubnet')
        name: 'GatewaySubnet'
        properties: {
          addressPrefixes: [
            '192.168.53.128/28'
            '192.168.53.160/27'
          ]
          delegations: []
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
          ]
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/subnets',
          'vNet-edw-uat-eastus-001',
          'sNet-edw-uat-eastus-003'
        )
        name: 'sNet-edw-uat-eastus-003'
        properties: {
          addressPrefix: '10.0.41.80/28'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vNet-edw-uat-eastus-001','sNet-edw-uat-eastus-003')}/delegations/delegation'
              name: 'delegation'
              properties: {
                serviceName: 'Microsoft.Web/serverfarms'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/subnets',
          'vNet-edw-uat-eastus-001',
          'sNet-edw-uat-eastus-001'
        )
        name: 'sNet-edw-uat-eastus-001'
        properties: {
          addressPrefix: '10.0.40.0/24'
          delegations: []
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
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.Web'
            }
          ]
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/subnets',
          'vNet-edw-uat-eastus-001',
          'sNet-edw-uat-eastus-002'
        )
        name: 'sNet-edw-uat-eastus-002'
        properties: {
          addressPrefix: '10.0.41.64/28'
          delegations: []
          privateEndpointNetworkPolicies: 'RouteTableEnabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vNet-edw-uat-eastus-001',
          'vNet-edw-uat-eastus-001-vnet-edwsqlmiuat'
        )
        name: 'vNet-edw-uat-eastus-001-vnet-edwsqlmiuat'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Disconnected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.0.66.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edwsqlmiuat/providers/Microsoft.Network/virtualNetworks/vnet-edwsqlmiuat'
            resourceGroup: 'rg-edwsqlmiuat'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.0.66.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vNet-edw-uat-eastus-001', 'hub')
        name: 'hub'
        properties: {
          allowForwardedTraffic: true
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          enableOnlyIPv6Peering: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.254.0/23'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
            resourceGroup: 'rg-hub-network'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.254.0/23'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vNet-edw-uat-eastus-001',
          'vnet-ctt-quickbase-uat'
        )
        name: 'vnet-ctt-quickbase-uat'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          enableOnlyIPv6Peering: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.211.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/ab960d36-1dcc-4eb9-89f7-96378ee6c10c/resourceGroups/rg-infrastructure-uat/providers/Microsoft.Network/virtualNetworks/vnet-ctt-quickbase-uat'
            resourceGroup: 'rg-infrastructure-uat'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.211.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
    ]
  }
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
}

resource azureblob 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azureblob'
  properties: {
    api: {
      brandColor: '#804998'
      description: 'Microsoft Azure Storage provides a massively scalable, durable, and highly available storage for data on the cloud, and serves as the data storage solution for modern applications. Connect to Blob Storage to perform various operations such as create, update, get and delete on blobs in your Azure Storage account.'
      displayName: 'Azure Blob Storage'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azureblob/icon.png'
      id: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/providers/Microsoft.Web/locations/eastus/managedApis/azureblob'
      name: 'azureblob'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2024-08-12T14:12:16.51745Z'
    createdTime: '2024-08-12T14:12:16.51745Z'
    customParameterValues: {}
    displayName: 'stedwuateast001'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/Microsoft.Web/connections/azureblob/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource azureblob_1 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azureblob-1'
  properties: {
    api: {
      brandColor: '#804998'
      description: 'Microsoft Azure Storage provides a massively scalable, durable, and highly available storage for data on the cloud, and serves as the data storage solution for modern applications. Connect to Blob Storage to perform various operations such as create, update, get and delete on blobs in your Azure Storage account.'
      displayName: 'Azure Blob Storage'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azureblob/icon.png'
      id: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/providers/Microsoft.Web/locations/eastus/managedApis/azureblob'
      name: 'azureblob'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2024-08-12T14:18:21.8217989Z'
    createdTime: '2024-08-12T14:18:21.8217989Z'
    customParameterValues: {}
    displayName: 'stedwuateast001'
    statuses: [
      {
        status: 'Connected'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/Microsoft.Web/connections/azureblob-1/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource sql 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'sql'
  properties: {
    api: {
      brandColor: '#ba141a'
      description: 'Microsoft SQL Server is a relational database management system developed by Microsoft. Connect to SQL Server to manage data. You can perform various actions such as create, update, get, and delete on rows in a table.'
      displayName: 'SQL Server'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1828/1.0.1828.4964/sql/icon.png'
      id: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/providers/Microsoft.Web/locations/eastus/managedApis/sql'
      name: 'sql'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2025-12-12T15:02:42.7473703Z'
    createdTime: '2025-12-12T15:02:42.7473703Z'
    customParameterValues: {}
    displayName: 'sql'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/Microsoft.Web/connections/sql/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource teams 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'teams'
  properties: {
    api: {
      description: 'Microsoft Teams enables you to get all your content, tools and conversations in the team workspace with Microsoft 365.'
      displayName: 'Microsoft Teams'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1829/1.0.1829.5052/teams/icon.png'
      id: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/providers/Microsoft.Web/locations/eastus/managedApis/teams'
      name: 'teams'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-09-25T15:05:58.2973097Z'
    createdTime: '2023-11-20T09:04:37.385155Z'
    customParameterValues: {}
    displayName: 'svc-edw-support-uat@pike.com'
    nonSecretParameterValues: {}
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/Microsoft.Web/connections/teams/extensions/proxy/beta/me/teamwork?api-version=2016-06-01'
      }
    ]
  }
}

resource failure_anomalies_app_ar_notes_uat 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - app-ar-notes-uat'
  properties: {
    actionGroups: {
      groupIds: [
        Application_Insights_Smart_Detection.id
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/rg-edw-uat-eastus-001/providers/microsoft.insights/components/app-ar-notes-uat'
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource failure_anomalies_fn_ar_notes_uat_002 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - fn-ar-notes-uat-002'
  properties: {
    actionGroups: {
      groupIds: [
        Application_Insights_Smart_Detection.id
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/rg-edw-uat-eastus-001/providers/microsoft.insights/components/fn-ar-notes-uat-002'
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource failure_anomalies_fn_qb_ods_eng_uat_001 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - fn-qb-ods-eng-uat-001'
  properties: {
    actionGroups: {
      groupIds: [
        Application_Insights_Smart_Detection.id
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/rg-edw-uat-eastus-001/providers/microsoft.insights/components/fn-qb-ods-eng-uat-001'
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource vm_edw_uat_eastus_001 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'vm-edw-uat-eastus-001'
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
          id: vm_edw_uat_eastus615.id
          properties: {
            deleteOption: 'Delete'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'vm-edw-uat-east'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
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
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2019-datacenter-gensecond'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'vm-edw-uat-eastus-001_disk1_d8605016e7cd47828ac0383adb9826b0')
          storageAccountType: 'Premium_LRS'
        }
        name: 'vm-edw-uat-eastus-001_disk1_d8605016e7cd47828ac0383adb9826b0'
        osType: 'Windows'
      }
    }
  }
  tags: {
    Environment: 'EDW UAT Controlled Environment'
    aum: 'prod'
  }
}

resource vm_edw_uat_eastus_002 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'vm-edw-uat-eastus-002'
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
          id: vm_edw_uat_eastus381.id
          properties: {
            deleteOption: 'Delete'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'vm-edw-uat-east'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          enableHotpatching: false
          patchMode: 'AutomaticByOS'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2019-datacenter-gensecond'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'vm-edw-uat-eastus-002_disk1_4d910552e839459aa65887b833cdc640')
        }
        name: 'vm-edw-uat-eastus-002_disk1_4d910552e839459aa65887b833cdc640'
        osType: 'Windows'
      }
    }
  }
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
}

resource vm_edw_uat_eastus_001_enablevmaccess 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: vm_edw_uat_eastus_001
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

resource conn_edw_uat_flex_atl3 'Microsoft.Network/connections@2025-07-01' = {
  location: 'eastus'
  name: 'conn-edw-uat-flex-atl3'
  properties: {
    authenticationType: 'PSK'
    authorizationKey: '*****************'
    connectionMode: 'Default'
    connectionType: 'ExpressRoute'
    dpdTimeoutSeconds: 0
    enableBgp: false
    enablePrivateLinkFastPath: false
    expressRouteGatewayBypass: false
    gatewayCustomBgpIpAddresses: []
    ipsecPolicies: []
    peer: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/expressRouteCircuits/er-flex-atl3'
      resourceGroup: 'rg-hub-network'
    }
    routingConfiguration: {}
    routingWeight: 0
    trafficSelectorPolicies: []
    tunnelProperties: []
    useLocalAzureIpAddress: false
    usePolicyBasedTrafficSelectors: false
    virtualNetworkGateway1: {
      id: vng_edw_uat.id
      properties: {}
    }
  }
}

resource conn_edw_uat_flex_clt4 'Microsoft.Network/connections@2025-07-01' = {
  location: 'eastus'
  name: 'conn-edw-uat-flex-clt4'
  properties: {
    authenticationType: 'PSK'
    authorizationKey: '*****************'
    connectionMode: 'Default'
    connectionType: 'ExpressRoute'
    dpdTimeoutSeconds: 0
    enableBgp: false
    enablePrivateLinkFastPath: false
    expressRouteGatewayBypass: false
    gatewayCustomBgpIpAddresses: []
    ipsecPolicies: []
    peer: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/expressRouteCircuits/er-flex-clt4'
      resourceGroup: 'rg-hub-network'
    }
    routingConfiguration: {}
    routingWeight: 0
    trafficSelectorPolicies: []
    tunnelProperties: []
    useLocalAzureIpAddress: false
    usePolicyBasedTrafficSelectors: false
    virtualNetworkGateway1: {
      id: vng_edw_uat.id
      properties: {}
    }
  }
}

resource privatelink_blob_core_windows_net_scaneastusnnqbalm 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  name: 'scaneastusnnqbalm'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.34.5'
      }
    ]
    ttl: 3600
  }
}

resource pe_kv_edw_uat_eastus_001 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-kv-edw-uat-eastus-001'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'pe-kv-edw-uat-eastus-001-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-kv-edw-uat-eastus-001',
          'pe-kv-edw-uat-eastus-001'
        )
        name: 'pe-kv-edw-uat-eastus-001'
        properties: {
          groupIds: [
            'vault'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/Microsoft.KeyVault/vaults/kv-edw-uat-eastus-001'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-edw-uat-eastus-001', 'sNet-edw-uat-eastus-002')
    }
  }
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
  dependsOn: []
}

resource pe_pikeedwuatsynapsews_dedicated 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-pikeedwuatsynapsews-dedicated'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-pikeedwuatsynapsews-dedicated',
          'pe-pikeedwuatsynapsews-dedicated'
        )
        name: 'pe-pikeedwuatsynapsews-dedicated'
        properties: {
          groupIds: [
            'Sql'
          ]
          privateLinkServiceConnectionState: {
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/Microsoft.Synapse/workspaces/syn-ws-edw-uat-eastus-001'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-edw-uat-eastus-001', 'sNet-edw-uat-eastus-001')
    }
  }
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
  dependsOn: []
}

resource pe_pikeedwuatsynapsews_dev 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-pikeedwuatsynapsews-dev'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-pikeedwuatsynapsews-dev',
          'pe-pikeedwuatsynapsews-dev'
        )
        name: 'pe-pikeedwuatsynapsews-dev'
        properties: {
          groupIds: [
            'Dev'
          ]
          privateLinkServiceConnectionState: {
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/Microsoft.Synapse/workspaces/syn-ws-edw-uat-eastus-001'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-edw-uat-eastus-001', 'sNet-edw-uat-eastus-001')
    }
  }
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
  dependsOn: []
}

resource pe_pikeedwuatsynapsews_ondemand 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-pikeedwuatsynapsews-ondemand'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-pikeedwuatsynapsews-ondemand',
          'pe-pikeedwuatsynapsews-ondemand'
        )
        name: 'pe-pikeedwuatsynapsews-ondemand'
        properties: {
          groupIds: [
            'SqlOnDemand'
          ]
          privateLinkServiceConnectionState: {
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/Microsoft.Synapse/workspaces/syn-ws-edw-uat-eastus-001'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-edw-uat-eastus-001', 'sNet-edw-uat-eastus-001')
    }
  }
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
  dependsOn: []
}

resource pe_stblob_edw_uat_eastus_001 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-stblob-edw-uat-eastus-001'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-stblob-edw-uat-eastus-001',
          'pe-stblob-edw-uat-eastus-001'
        )
        name: 'pe-stblob-edw-uat-eastus-001'
        properties: {
          groupIds: [
            'blob'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'storage account being deleted'
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/Microsoft.Storage/storageAccounts/stedwuateast001'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-edw-uat-eastus-001', 'sNet-edw-uat-eastus-001')
    }
  }
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
  dependsOn: []
}

resource pe_stdfs_edw_uat_eastus_001 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-stdfs-edw-uat-eastus-001'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-stdfs-edw-uat-eastus-001',
          'pe-stdfs-edw-uat-eastus-001'
        )
        name: 'pe-stdfs-edw-uat-eastus-001'
        properties: {
          groupIds: [
            'dfs'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'storage account being deleted'
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/Microsoft.Storage/storageAccounts/stedwuateast001'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-edw-uat-eastus-001', 'sNet-edw-uat-eastus-001')
    }
  }
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
  dependsOn: []
}

resource pe_stfile_edw_uat_eastus_001 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-stfile-edw-uat-eastus-001'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-stfile-edw-uat-eastus-001',
          'pe-stfile-edw-uat-eastus-001'
        )
        name: 'pe-stfile-edw-uat-eastus-001'
        properties: {
          groupIds: [
            'file'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'storage account being deleted'
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/Microsoft.Storage/storageAccounts/stedwuateast001'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-edw-uat-eastus-001', 'sNet-edw-uat-eastus-001')
    }
  }
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
  dependsOn: []
}

resource synapse_powerbi_refresh_uat_pe 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'synapse-powerbi-refresh-uat-pe'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'synapse-powerbi-refresh-uat-pe',
          'synapse-powerbi-refresh-uat-pe-8e19'
        )
        name: 'synapse-powerbi-refresh-uat-pe-8e19'
        properties: {
          groupIds: [
            'sites'
          ]
          privateLinkServiceConnectionState: {
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-uat'
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-edw-uat-eastus-001', 'sNet-edw-uat-eastus-001')
    }
  }
  dependsOn: []
}

resource synapse_powerbi_refresh_uat_pe_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: synapse_powerbi_refresh_uat_pe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'synpase-powerbi-refresh-uat-privatelink_azurewebsites_net'
        properties: {
          privateDnsZoneId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/core-shared/providers/Microsoft.Network/privateDnsZones/privatelink.azurewebsites.net'
        }
      }
    ]
  }
}

resource vng_edw_uat 'Microsoft.Network/virtualNetworkGateways@2025-07-01' = {
  location: 'eastus'
  name: 'vng-edw-uat'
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
        id: resourceId('Microsoft.Network/virtualNetworkGateways/ipConfigurations', 'vng-edw-uat', 'default')
        name: 'default'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-edw-uat-eastus-001', 'GatewaySubnet')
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

resource vm_edw_uat_eastus381 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'vm-edw-uat-eastus381'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'vm-edw-uat-eastus381', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.0.40.11'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId(
              'Microsoft.Network/virtualNetworks/subnets',
              'vNet-edw-uat-eastus-001',
              'sNet-edw-uat-eastus-001'
            )
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: vm_edw_uat_eastus_002_nsg.id
    }
    nicType: 'Standard'
  }
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
}

resource vm_edw_uat_eastus615 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'vm-edw-uat-eastus615'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'vm-edw-uat-eastus615', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.0.40.5'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId(
              'Microsoft.Network/virtualNetworks/subnets',
              'vNet-edw-uat-eastus-001',
              'sNet-edw-uat-eastus-001'
            )
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: vm_edw_uat_eastus_001_nsg.id
    }
    nicType: 'Standard'
  }
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
}

resource privatelink_blob_core_windows_net_twqymeszsdtum 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  location: 'global'
  name: 'twqymeszsdtum'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_edw_uat_eastus_001.id
    }
  }
}

resource privatelink_dev_azuresynapse_net_twqymeszsdtum 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_dev_azuresynapse_net
  location: 'global'
  name: 'twqymeszsdtum'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_edw_uat_eastus_001.id
    }
  }
}

resource privatelink_dfs_core_windows_net_twqymeszsdtum 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_dfs_core_windows_net
  location: 'global'
  name: 'twqymeszsdtum'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_edw_uat_eastus_001.id
    }
  }
}

resource privatelink_file_core_windows_net_twqymeszsdtum 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  location: 'global'
  name: 'twqymeszsdtum'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_edw_uat_eastus_001.id
    }
  }
}

resource privatelink_sql_azuresynapse_net_twqymeszsdtum 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_sql_azuresynapse_net
  location: 'global'
  name: 'twqymeszsdtum'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_edw_uat_eastus_001.id
    }
  }
}

resource privatelink_vaultcore_azure_net_twqymeszsdtum 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_vaultcore_azure_net
  location: 'global'
  name: 'twqymeszsdtum'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_edw_uat_eastus_001.id
    }
  }
}

resource pe_kv_edw_uat_eastus_001_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_kv_edw_uat_eastus_001
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-vaultcore-azure-net'
        properties: {
          privateDnsZoneId: privatelink_vaultcore_azure_net.id
        }
      }
    ]
  }
}

resource pe_pikeedwuatsynapsews_dedicated_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_pikeedwuatsynapsews_dedicated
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

resource pe_pikeedwuatsynapsews_dev_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_pikeedwuatsynapsews_dev
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-dev-azuresynapse-net'
        properties: {
          privateDnsZoneId: privatelink_dev_azuresynapse_net.id
        }
      }
    ]
  }
}

resource pe_pikeedwuatsynapsews_ondemand_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_pikeedwuatsynapsews_ondemand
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

resource pe_stblob_edw_uat_eastus_001_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_stblob_edw_uat_eastus_001
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-blob-core-windows-net'
        properties: {
          privateDnsZoneId: privatelink_blob_core_windows_net.id
        }
      }
    ]
  }
}

resource pe_stdfs_edw_uat_eastus_001_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_stdfs_edw_uat_eastus_001
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-dfs-core-windows-net'
        properties: {
          privateDnsZoneId: privatelink_dfs_core_windows_net.id
        }
      }
    ]
  }
}

resource pe_stfile_edw_uat_eastus_001_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_stfile_edw_uat_eastus_001
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-file-core-windows-net'
        properties: {
          privateDnsZoneId: privatelink_file_core_windows_net.id
        }
      }
    ]
  }
}

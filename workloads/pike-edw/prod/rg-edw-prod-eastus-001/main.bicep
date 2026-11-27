// workloads/pike-edw/prod/rg-edw-prod-eastus-001/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-edw-prod-eastus-001' (47e828b0-eef6-4f8d-a8df-1078c92062ec), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (789 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   6  dns-soa: SOA record is created automatically with the zone
//   7  inline-duplicate: also declared inline in its parent; the inline form is kept
//   688  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   40  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   48  secret: secrets never belong in code; values are managed outside Git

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

resource edwoperationsprod 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'edwoperationsprod'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: [
      {
        emailAddress: 'edwoperations@pike.com'
        name: 'EDWOperations_-EmailAction-'
        useCommonAlertSchema: false
      }
      {
        emailAddress: 'rwitteman@pike.com'
        name: 'RobW_-EmailAction-'
        useCommonAlertSchema: false
      }
      {
        emailAddress: 'estanley@pike.com'
        name: 'EnochS_-EmailAction-'
        useCommonAlertSchema: false
      }
      {
        emailAddress: 'skatta@pike.com'
        name: 'Srinadh_-EmailAction-'
        useCommonAlertSchema: false
      }
    ]
    enabled: true
    eventHubReceivers: []
    groupShortName: 'edwopprod'
    itsmReceivers: []
    logicAppReceivers: []
    smsReceivers: []
    voiceReceivers: []
    webhookReceivers: []
  }
}

resource syn_ws_edw_prod_eastus_001_oracle_table_live_sync_failure 'microsoft.insights/metricalerts@2026-01-01' = {
  location: 'global'
  name: 'syn-ws-edw-prod-eastus-001-oracle_table_live_sync_failure'
  properties: {
    actions: [
      {
        actionGroupId: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourcegroups/rg-edw_prod/providers/microsoft.insights/actiongroups/pike edw action group'
        webHookProperties: {}
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: [
            {
              name: 'Result'
              operator: 'Include'
              values: [
                'Failed'
              ]
            }
            {
              name: 'FailureType'
              operator: 'Include'
              values: [
                'UserError'
              ]
            }
            {
              name: 'Activity'
              operator: 'Include'
              values: [
                'Send an Email'
              ]
            }
            {
              name: 'ActivityType'
              operator: 'Include'
              values: [
                'SynapseNotebook'
              ]
            }
            {
              name: 'Pipeline'
              operator: 'Include'
              values: [
                'Oracle_Table_Live_Sync'
              ]
            }
          ]
          metricName: 'IntegrationActivityRunsEnded'
          metricNamespace: 'Microsoft.Synapse/workspaces'
          name: 'Metric1'
          operator: 'GreaterThanOrEqual'
          skipMetricValidation: false
          threshold: json('1')
          timeAggregation: 'Count'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
    }
    enabled: false
    evaluationFrequency: 'PT1M'
    scopes: [
      '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Synapse/workspaces/syn-ws-edw-prod-eastus-001'
    ]
    severity: 1
    targetResourceRegion: 'eastus'
    targetResourceType: 'Microsoft.Synapse/workspaces'
    windowSize: 'PT5M'
  }
}

resource vm_edw_prod_eastus_001_nsg 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'vm-edw-prod-eastus-001-nsg'
  properties: {
    securityRules: [
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'vm-edw-prod-eastus-001-nsg', 'RDP')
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
    Environment: 'EDW Prod Controlled Environment'
  }
}

resource privatelink_blob_core_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.blob.core.windows.net'
  properties: {}
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
}

resource privatelink_dev_azuresynapse_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.dev.azuresynapse.net'
  properties: {}
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
}

resource privatelink_dfs_core_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.dfs.core.windows.net'
  properties: {}
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
}

resource privatelink_file_core_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.file.core.windows.net'
  properties: {}
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
}

resource privatelink_sql_azuresynapse_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.sql.azuresynapse.net'
  properties: {}
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
}

resource privatelink_vaultcore_azure_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.vaultcore.azure.net'
  properties: {}
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
}

resource vNet_edw_prod_eastus_001 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vNet-edw-prod-eastus-001'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.41.96/28'
        '10.0.42.0/24'
        '192.168.53.144/28'
        '192.168.53.96/27'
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
        id: resourceId(
          'Microsoft.Network/virtualNetworks/subnets',
          'vNet-edw-prod-eastus-001',
          'sNet-edw-prod-eastus-001'
        )
        name: 'sNet-edw-prod-eastus-001'
        properties: {
          addressPrefix: '10.0.42.0/24'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-edw-prod-eastus-001', 'GatewaySubnet')
        name: 'GatewaySubnet'
        properties: {
          addressPrefixes: [
            '192.168.53.144/28'
            '192.168.53.96/27'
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
          'vNet-edw-prod-eastus-001',
          'sNet-edw-prod-eastus-002'
        )
        name: 'sNet-edw-prod-eastus-002'
        properties: {
          addressPrefix: '10.0.41.96/28'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vNet-edw-prod-eastus-001','sNet-edw-prod-eastus-002')}/delegations/delegation'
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
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vNet-edw-prod-eastus-001',
          'vNet-edw-prod-eastus-001-vnet-edwsqlmiprod'
        )
        name: 'vNet-edw-prod-eastus-001-vnet-edwsqlmiprod'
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
              '10.0.67.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/edwsqlmiprod/providers/Microsoft.Network/virtualNetworks/vnet-edwsqlmiprod'
            resourceGroup: 'edwsqlmiprod'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.0.67.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vNet-edw-prod-eastus-001',
          'dynamicslogicapps'
        )
        name: 'dynamicslogicapps'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.220.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/adb5ae00-1d28-405c-a89e-118ce5fd5d21/resourceGroups/rg-logicapps-synapse/providers/Microsoft.Network/virtualNetworks/vnet-dynamics-la'
            resourceGroup: 'rg-logicapps-synapse'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.220.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vNet-edw-prod-eastus-001',
          'ctt-functions-prod'
        )
        name: 'ctt-functions-prod'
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
              '10.240.212.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/6608dcae-39ef-4c90-9c34-6673f18bc746/resourceGroups/rg-infrastructure-prod/providers/Microsoft.Network/virtualNetworks/vnet-ctt-quickbase-prod'
            resourceGroup: 'rg-infrastructure-prod'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.212.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
    ]
  }
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
}

resource law_edw_prod_eastus_001 'microsoft.operationalinsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-edw-prod-eastus-001'
  properties: {
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
      legacy: 0
      searchVersion: 1
    }
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
    retentionInDays: 30
    sku: {
      name: 'pergb2018'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
}

resource office365 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'office365'
  properties: {
    api: {
      brandColor: '#0078D4'
      description: 'Microsoft Office 365 is a cloud-based service that is designed to help meet your organization\'s needs for robust security, reliability, and user productivity.'
      displayName: 'Office 365 Outlook'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/office365/icon.png'
      id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/providers/Microsoft.Web/locations/eastus/managedApis/office365'
      name: 'office365'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2023-08-22T14:49:25.8830205Z'
    createdTime: '2022-05-31T20:07:45.5846361Z'
    customParameterValues: {}
    displayName: 'kpatel@pike.com'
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
        requestUri: 'https://management.azure.com:443/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/connections/office365/extensions/proxy/testconnection?api-version=2016-06-01'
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
      id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/providers/Microsoft.Web/locations/eastus/managedApis/sql'
      name: 'sql'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2025-12-12T15:16:41.6838656Z'
    createdTime: '2025-12-12T15:16:41.6838656Z'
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
        requestUri: 'https://management.azure.com:443/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/connections/sql/extensions/proxy/testconnection?api-version=2016-06-01'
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
      id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/providers/Microsoft.Web/locations/eastus/managedApis/teams'
      name: 'teams'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-09-25T12:38:24.4764731Z'
    createdTime: '2023-12-13T14:58:00.5701913Z'
    customParameterValues: {}
    displayName: 'svc-edw-support@pike.com'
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
        requestUri: 'https://management.azure.com:443/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/connections/teams/extensions/proxy/beta/me/teamwork?api-version=2016-06-01'
      }
    ]
  }
}

resource vm_edw_prod_eastus_001 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'vm-edw-prod-eastus-001'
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
          id: vm_edw_prod_eastu489.id
          properties: {
            deleteOption: 'Detach'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'vm-edw-prod-eas'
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
          id: resourceId('Microsoft.Compute/disks', 'vm-edw-prod-eastus-001_disk1_9231fa57d0f34fceb893c1975243230e')
          storageAccountType: 'Premium_LRS'
        }
        name: 'vm-edw-prod-eastus-001_disk1_9231fa57d0f34fceb893c1975243230e'
        osType: 'Windows'
      }
    }
  }
  tags: {
    Environment: 'EDW Prod Controlled Environment'
    aum: 'prod'
  }
}

resource Synapse_Integration_Failures 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'Synapse Integration Failures'
  properties: {
    actions: {
      actionGroups: [
        edwoperationsprod.id
      ]
      actionProperties: {}
      customProperties: {}
    }
    autoMitigate: false
    criteria: {
      allOf: [
        {
          dimensions: []
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'SynapseIntegrationActivityRuns\n| where Status == \'Failed\'\n'
          resourceIdColumn: '_ResourceId'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    displayName: 'Synapse Integration Failures'
    enabled: false
    evaluationFrequency: 'PT1M'
    scopes: [
      '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001'
    ]
    severity: 0
    windowSize: 'PT1M'
  }
}

resource Synapse_Integration_Pipeline_Failures 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'Synapse Integration Pipeline Failures'
  properties: {
    actions: {
      actionGroups: [
        edwoperationsprod.id
      ]
      actionProperties: {}
      customProperties: {}
    }
    autoMitigate: false
    criteria: {
      allOf: [
        {
          dimensions: []
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'SynapseIntegrationPipelineRuns\r\n| where Level == \'Error\''
          resourceIdColumn: '_ResourceId'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    displayName: 'Synapse Integration Pipeline Failures'
    enabled: true
    evaluationFrequency: 'PT5M'
    scopes: [
      '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001'
    ]
    severity: 0
    targetResourceTypes: []
    windowSize: 'PT5M'
  }
}

resource kv_edw_prod_eastus_002 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-edw-prod-eastus-002'
  properties: {
    accessPolicies: [
      {
        objectId: '9120a0fc-dfb9-4751-b3b7-a61969cc5ee3'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: 'e93c5a65-cd83-4898-960a-ba8b88cd916e'
        permissions: {
          certificates: []
          keys: []
          secrets: [
            'Get'
            'List'
            'Set'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '6790ff34-f708-43a8-82c9-bb618ea8f1b5'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '59d480f1-4b37-4d47-a343-7fdae1fe88f4'
        permissions: {
          certificates: []
          keys: []
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '41568dc1-1082-47f3-a006-d2f59f828283'
        permissions: {
          certificates: []
          keys: []
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
    ]
    enableRbacAuthorization: false
    enableSoftDelete: true
    enabledForDeployment: true
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: true
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Deny'
      ipRules: [
        {
          value: '3.141.139.141/32'
        }
        {
          value: '3.16.8.18/32'
        }
        {
          value: '3.21.179.77/32'
        }
      ]
      virtualNetworkRules: [
        {
          id: resourceId(
            'Microsoft.Network/virtualNetworks/subnets',
            'vNet-edw-prod-eastus-001',
            'sNet-edw-prod-eastus-001'
          )
          ignoreMissingVnetServiceEndpoint: false
        }
      ]
    }
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kv-edw-prod-eastus-002.vault.azure.net/'
  }
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
  dependsOn: []
}

resource kv_edw_prod_eastus_01 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-edw-prod-eastus-01'
  properties: {
    accessPolicies: [
      {
        objectId: '9120a0fc-dfb9-4751-b3b7-a61969cc5ee3'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: 'f798b26b-e932-4416-95ae-ef0552b81aa4'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
    ]
    enablePurgeProtection: true
    enableRbacAuthorization: false
    enableSoftDelete: true
    enabledForDeployment: true
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: true
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Deny'
      ipRules: [
        {
          value: '3.141.139.141/32'
        }
        {
          value: '3.16.8.18/32'
        }
        {
          value: '3.21.179.77/32'
        }
        {
          value: '208.104.247.50/32'
        }
      ]
      virtualNetworkRules: [
        {
          id: resourceId(
            'Microsoft.Network/virtualNetworks/subnets',
            'vNet-edw-prod-eastus-001',
            'sNet-edw-prod-eastus-001'
          )
          ignoreMissingVnetServiceEndpoint: false
        }
      ]
    }
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kv-edw-prod-eastus-01.vault.azure.net/'
  }
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
  dependsOn: []
}

resource kv_edw_prod_eastus_002_pe_kv_edw_prod_eastus_44749c32_c341_4788_afd5_3e1890d02032 'Microsoft.KeyVault/vaults/privateEndpointConnections@2026-03-01-preview' = {
  parent: kv_edw_prod_eastus_002
  location: 'eastus'
  name: 'pe-kv-edw-prod-eastus_44749c32-c341-4788-afd5-3e1890d02032'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionsRequired: 'None'
      status: 'Approved'
    }
  }
}

resource conn_edw_prod_flex_atl3 'Microsoft.Network/connections@2025-07-01' = {
  location: 'eastus'
  name: 'conn-edw-prod-flex-atl3'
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
      id: vng_edw_prod.id
      properties: {}
    }
  }
}

resource conn_edw_prod_flex_clt4 'Microsoft.Network/connections@2025-07-01' = {
  location: 'eastus'
  name: 'conn-edw-prod-flex-clt4'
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
      id: vng_edw_prod.id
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

resource privatelink_vaultcore_azure_net_kv_edw_prod_eastus_002 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_vaultcore_azure_net
  name: 'kv-edw-prod-eastus-002'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.42.11'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-kv-edw-prod-eastus with resource guid c0558335-bf7c-4737-afbf-7329f6cf5621'
    }
    ttl: 10
  }
}

resource edw_sql_sl_prod_pe 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'edw-sql-sl-prod-pe'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'edw-sql-sl-prod-pe-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'edw-sql-sl-prod-pe',
          'edw-sql-sl-prod-pe'
        )
        name: 'edw-sql-sl-prod-pe'
        properties: {
          groupIds: [
            'sqlServer'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-approved'
            status: 'Approved'
          }
          privateLinkServiceId: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-sql-sl-prod/providers/Microsoft.Sql/servers/edw-sql-sl-prod'
        }
      }
    ]
    subnet: {
      id: resourceId(
        'Microsoft.Network/virtualNetworks/subnets',
        'vNet-edw-prod-eastus-001',
        'sNet-edw-prod-eastus-001'
      )
    }
  }
  dependsOn: []
}

resource pe_pikeedwprodsynapsews_dedicated 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-pikeedwprodsynapsews-dedicated'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-pikeedwprodsynapsews-dedicated',
          'pe-pikeedwprodsynapsews-dedicated'
        )
        name: 'pe-pikeedwprodsynapsews-dedicated'
        properties: {
          groupIds: [
            'Sql'
          ]
          privateLinkServiceConnectionState: {
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Synapse/workspaces/syn-ws-edw-prod-eastus-001'
        }
      }
    ]
    subnet: {
      id: resourceId(
        'Microsoft.Network/virtualNetworks/subnets',
        'vNet-edw-prod-eastus-001',
        'sNet-edw-prod-eastus-001'
      )
    }
  }
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
  dependsOn: []
}

resource pe_pikeedwprodsynapsews_dev 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-pikeedwprodsynapsews-dev'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-pikeedwprodsynapsews-dev',
          'pe-pikeedwprodsynapsews-dev'
        )
        name: 'pe-pikeedwprodsynapsews-dev'
        properties: {
          groupIds: [
            'Dev'
          ]
          privateLinkServiceConnectionState: {
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Synapse/workspaces/syn-ws-edw-prod-eastus-001'
        }
      }
    ]
    subnet: {
      id: resourceId(
        'Microsoft.Network/virtualNetworks/subnets',
        'vNet-edw-prod-eastus-001',
        'sNet-edw-prod-eastus-001'
      )
    }
  }
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
  dependsOn: []
}

resource pe_pikeedwprodsynapsews_ondemand 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-pikeedwprodsynapsews-ondemand'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-pikeedwprodsynapsews-ondemand',
          'pe-pikeedwprodsynapsews-ondemand'
        )
        name: 'pe-pikeedwprodsynapsews-ondemand'
        properties: {
          groupIds: [
            'SqlOnDemand'
          ]
          privateLinkServiceConnectionState: {
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Synapse/workspaces/syn-ws-edw-prod-eastus-001'
        }
      }
    ]
    subnet: {
      id: resourceId(
        'Microsoft.Network/virtualNetworks/subnets',
        'vNet-edw-prod-eastus-001',
        'sNet-edw-prod-eastus-001'
      )
    }
  }
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
  dependsOn: []
}

resource pe_stblob_edw_prod_eastus_001 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-stblob-edw-prod-eastus-001'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-stblob-edw-prod-eastus-001',
          'pe-stblob-edw-prod-eastus-001'
        )
        name: 'pe-stblob-edw-prod-eastus-001'
        properties: {
          groupIds: [
            'blob'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'storage account being deleted'
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Storage/storageAccounts/stedwprodeastus01'
        }
      }
    ]
    subnet: {
      id: resourceId(
        'Microsoft.Network/virtualNetworks/subnets',
        'vNet-edw-prod-eastus-001',
        'sNet-edw-prod-eastus-001'
      )
    }
  }
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
  dependsOn: []
}

resource pe_stdfs_edw_prod_eastus_001 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-stdfs-edw-prod-eastus-001'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-stdfs-edw-prod-eastus-001',
          'pe-stdfs-edw-prod-eastus-001'
        )
        name: 'pe-stdfs-edw-prod-eastus-001'
        properties: {
          groupIds: [
            'dfs'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'storage account being deleted'
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Storage/storageAccounts/stedwprodeastus01'
        }
      }
    ]
    subnet: {
      id: resourceId(
        'Microsoft.Network/virtualNetworks/subnets',
        'vNet-edw-prod-eastus-001',
        'sNet-edw-prod-eastus-001'
      )
    }
  }
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
  dependsOn: []
}

resource pe_stfile_edw_prod_eastus_001 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-stfile-edw-prod-eastus-001'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-stfile-edw-prod-eastus-001',
          'pe-stfile-edw-prod-eastus-001'
        )
        name: 'pe-stfile-edw-prod-eastus-001'
        properties: {
          groupIds: [
            'file'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'storage account being deleted'
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Storage/storageAccounts/stedwprodeastus01'
        }
      }
    ]
    subnet: {
      id: resourceId(
        'Microsoft.Network/virtualNetworks/subnets',
        'vNet-edw-prod-eastus-001',
        'sNet-edw-prod-eastus-001'
      )
    }
  }
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
  dependsOn: []
}

resource synapse_powerbi_refresh_prod_pe 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'synapse-powerbi-refresh-prod-pe'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'synapse-powerbi-refresh-prod-pe-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'synapse-powerbi-refresh-prod-pe',
          'synapse-powerbi-refresh-prod-pe'
        )
        name: 'synapse-powerbi-refresh-prod-pe'
        properties: {
          groupIds: [
            'sites'
          ]
          privateLinkServiceConnectionState: {
            status: 'Disconnected'
          }
          privateLinkServiceId: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Web/sites/synapse-powerbi-refresh-prod'
        }
      }
    ]
    subnet: {
      id: resourceId(
        'Microsoft.Network/virtualNetworks/subnets',
        'vNet-edw-prod-eastus-001',
        'sNet-edw-prod-eastus-001'
      )
    }
  }
  dependsOn: []
}

resource edw_sql_sl_prod_pe_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: edw_sql_sl_prod_pe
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

resource synapse_powerbi_refresh_prod_pe_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: synapse_powerbi_refresh_prod_pe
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

resource vng_edw_prod 'Microsoft.Network/virtualNetworkGateways@2025-07-01' = {
  location: 'eastus'
  name: 'vng-edw-prod'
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
        id: resourceId('Microsoft.Network/virtualNetworkGateways/ipConfigurations', 'vng-edw-prod', 'default')
        name: 'default'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vNet-edw-prod-eastus-001', 'GatewaySubnet')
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

resource law_edw_prod_eastus_001_SparkListenerEvent_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_edw_prod_eastus_001
  name: 'SparkListenerEvent_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 30
    schema: {
      columns: [
        {
          displayName: 'Options_null_s'
          name: 'Options_null_s'
          type: 'string'
        }
        {
          displayName: 'Task_End_Reason_Kill_Reason_s'
          name: 'Task_End_Reason_Kill_Reason_s'
          type: 'string'
        }
        {
          displayName: 'Task_End_Reason_Accumulator_Updates_s'
          name: 'Task_End_Reason_Accumulator_Updates_s'
          type: 'string'
        }
        {
          displayName: 'Stage_Info_Failure_Reason_s'
          name: 'Stage_Info_Failure_Reason_s'
          type: 'string'
        }
        {
          displayName: 'Job_Result_Exception_Message_s'
          name: 'Job_Result_Exception_Message_s'
          type: 'string'
        }
        {
          displayName: 'Job_Result_Exception_Stack_Trace_s'
          name: 'Job_Result_Exception_Stack_Trace_s'
          type: 'string'
        }
        {
          displayName: 'DataType_s'
          name: 'DataType_s'
          type: 'string'
        }
        {
          displayName: 'Path_s'
          name: 'Path_s'
          type: 'string'
        }
        {
          displayName: 'Committer_Version_d'
          name: 'Committer_Version_d'
          type: 'real'
        }
        {
          displayName: 'Mode_s'
          name: 'Mode_s'
          type: 'string'
        }
        {
          displayName: 'Options_quoteAll_s'
          name: 'Options_quoteAll_s'
          type: 'string'
        }
        {
          displayName: 'Options_path_s'
          name: 'Options_path_s'
          type: 'string'
        }
        {
          displayName: 'Task_End_Reason_Executor_ID_s'
          name: 'Task_End_Reason_Executor_ID_s'
          type: 'string'
        }
        {
          displayName: 'Task_End_Reason_Exit_Caused_By_App_b'
          name: 'Task_End_Reason_Exit_Caused_By_App_b'
          type: 'boolean'
        }
        {
          displayName: 'Task_End_Reason_Loss_Reason_s'
          name: 'Task_End_Reason_Loss_Reason_s'
          type: 'string'
        }
        {
          displayName: 'App_Name_s'
          name: 'App_Name_s'
          type: 'string'
        }
        {
          displayName: 'App_ID_s'
          name: 'App_ID_s'
          type: 'string'
        }
        {
          displayName: 'User_s'
          name: 'User_s'
          type: 'string'
        }
        {
          displayName: 'App_Attempt_ID_s'
          name: 'App_Attempt_ID_s'
          type: 'string'
        }
        {
          displayName: 'Driver_Logs_stdout_s'
          name: 'Driver_Logs_stdout_s'
          type: 'string'
        }
        {
          displayName: 'Driver_Logs_stderr_s'
          name: 'Driver_Logs_stderr_s'
          type: 'string'
        }
        {
          displayName: 'Driver_Attributes_NM_HTTP_ADDRESS_s'
          name: 'Driver_Attributes_NM_HTTP_ADDRESS_s'
          type: 'string'
        }
        {
          displayName: 'Driver_Attributes_USER_s'
          name: 'Driver_Attributes_USER_s'
          type: 'string'
        }
        {
          displayName: 'Driver_Attributes_LOG_FILES_s'
          name: 'Driver_Attributes_LOG_FILES_s'
          type: 'string'
        }
        {
          displayName: 'Driver_Attributes_NM_HTTP_PORT_s'
          name: 'Driver_Attributes_NM_HTTP_PORT_s'
          type: 'string'
        }
        {
          displayName: 'Driver_Attributes_CLUSTER_ID_g'
          name: 'Driver_Attributes_CLUSTER_ID_g'
          type: 'guid'
        }
        {
          displayName: 'Driver_Attributes_NM_PORT_s'
          name: 'Driver_Attributes_NM_PORT_s'
          type: 'string'
        }
        {
          displayName: 'Driver_Attributes_HTTP_SCHEME_s'
          name: 'Driver_Attributes_HTTP_SCHEME_s'
          type: 'string'
        }
        {
          displayName: 'Driver_Attributes_NM_HOST_s'
          name: 'Driver_Attributes_NM_HOST_s'
          type: 'string'
        }
        {
          displayName: 'Driver_Attributes_CONTAINER_ID_s'
          name: 'Driver_Attributes_CONTAINER_ID_s'
          type: 'string'
        }
        {
          displayName: 'aggreLogPath_s'
          name: 'aggreLogPath_s'
          type: 'string'
        }
        {
          displayName: 'Options_ignoreLeadingWhiteSpace_s'
          name: 'Options_ignoreLeadingWhiteSpace_s'
          type: 'string'
        }
        {
          displayName: 'Options_sep_s'
          name: 'Options_sep_s'
          type: 'string'
        }
        {
          displayName: 'Options_quote_s'
          name: 'Options_quote_s'
          type: 'string'
        }
        {
          displayName: 'Options_ignoreTrailingWhiteSpace_s'
          name: 'Options_ignoreTrailingWhiteSpace_s'
          type: 'string'
        }
        {
          displayName: 'Options_lineSep_s'
          name: 'Options_lineSep_s'
          type: 'string'
        }
        {
          displayName: 'Options_multiLine_s'
          name: 'Options_multiLine_s'
          type: 'string'
        }
        {
          displayName: 'Options_nullValue_s'
          name: 'Options_nullValue_s'
          type: 'string'
        }
        {
          displayName: 'Options_escape_s'
          name: 'Options_escape_s'
          type: 'string'
        }
        {
          displayName: 'Options_mode_s'
          name: 'Options_mode_s'
          type: 'string'
        }
        {
          displayName: 'Options_columnNameOfCorruptRecord_s'
          name: 'Options_columnNameOfCorruptRecord_s'
          type: 'string'
        }
        {
          displayName: 'jobGroupId_g'
          name: 'jobGroupId_g'
          type: 'guid'
        }
        {
          displayName: 'Removed_Reason_s'
          name: 'Removed_Reason_s'
          type: 'string'
        }
        {
          displayName: 'Format_s'
          name: 'Format_s'
          type: 'string'
        }
        {
          displayName: 'Options_header_s'
          name: 'Options_header_s'
          type: 'string'
        }
        {
          displayName: 'Options_inferSchema_s'
          name: 'Options_inferSchema_s'
          type: 'string'
        }
        {
          displayName: 'Locations_s'
          name: 'Locations_s'
          type: 'string'
        }
        {
          displayName: 'sparkPlanInfo_metadata_Location_s'
          name: 'sparkPlanInfo_metadata_Location_s'
          type: 'string'
        }
        {
          displayName: 'sparkPlanInfo_metadata_ReadSchema_s'
          name: 'sparkPlanInfo_metadata_ReadSchema_s'
          type: 'string'
        }
        {
          displayName: 'sparkPlanInfo_metadata_Format_s'
          name: 'sparkPlanInfo_metadata_Format_s'
          type: 'string'
        }
        {
          displayName: 'sparkPlanInfo_metadata_Batched_s'
          name: 'sparkPlanInfo_metadata_Batched_s'
          type: 'string'
        }
        {
          displayName: 'sparkPlanInfo_metadata_PartitionFilters_s'
          name: 'sparkPlanInfo_metadata_PartitionFilters_s'
          type: 'string'
        }
        {
          displayName: 'sparkPlanInfo_metadata_PushedFilters_s'
          name: 'sparkPlanInfo_metadata_PushedFilters_s'
          type: 'string'
        }
        {
          displayName: 'sparkPlanInfo_metadata_DataFilters_s'
          name: 'sparkPlanInfo_metadata_DataFilters_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_legacy_timeParserPolicy_s'
          name: 'Properties_spark_sql_legacy_timeParserPolicy_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_context_activityrunid_s'
          name: 'Properties_spark_synapse_context_activityrunid_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_livy_synapse_sql_displayFormatter_enabled_s'
          name: 'Properties_spark_livy_synapse_sql_displayFormatter_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_context_pipelinejobid_s'
          name: 'Properties_spark_synapse_context_pipelinejobid_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_nbs_runid_s'
          name: 'Properties_spark_synapse_nbs_runid_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_livy_server_session_timeout_s'
          name: 'Properties_spark_livy_server_session_timeout_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_nbs_kernelid_g'
          name: 'Properties_spark_synapse_nbs_kernelid_g'
          type: 'guid'
        }
        {
          displayName: 'Properties_spark_network_timeout_s'
          name: 'Properties_spark_network_timeout_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_rpc_message_maxSize_s'
          name: 'Properties_spark_rpc_message_maxSize_s'
          type: 'string'
        }
        {
          displayName: 'detail_data_s'
          name: 'detail_data_s'
          type: 'string'
        }
        {
          displayName: 'detail_uxMetadata_columnKeys_s'
          name: 'detail_uxMetadata_columnKeys_s'
          type: 'string'
        }
        {
          displayName: 'detail_uxMetadata_isGroupedKey_s'
          name: 'detail_uxMetadata_isGroupedKey_s'
          type: 'string'
        }
        {
          displayName: 'detail_uxMetadata_type_s'
          name: 'detail_uxMetadata_type_s'
          type: 'string'
        }
        {
          displayName: 'kind_s'
          name: 'kind_s'
          type: 'string'
        }
        {
          displayName: 'database_s'
          name: 'database_s'
          type: 'string'
        }
        {
          displayName: 'Properties_callSite_short_s'
          name: 'Properties_callSite_short_s'
          type: 'string'
        }
        {
          displayName: 'sqlPlanMetrics_s'
          name: 'sqlPlanMetrics_s'
          type: 'string'
        }
        {
          displayName: 'id_d'
          name: 'id_d'
          type: 'real'
        }
        {
          displayName: 'helplink_s'
          name: 'helplink_s'
          type: 'string'
        }
        {
          displayName: 'source_s'
          name: 'source_s'
          type: 'string'
        }
        {
          displayName: 'Level'
          name: 'Level'
          type: 'string'
        }
        {
          displayName: 'stageId_d'
          name: 'stageId_d'
          type: 'real'
        }
        {
          displayName: 'jobId_d'
          name: 'jobId_d'
          type: 'real'
        }
        {
          displayName: 'Properties_spark_databricks_delta_lastCommitVersionInSession_s'
          name: 'Properties_spark_databricks_delta_lastCommitVersionInSession_s'
          type: 'string'
        }
        {
          displayName: 'name_s'
          name: 'name_s'
          type: 'string'
        }
        {
          displayName: 'executionId_s'
          name: 'executionId_s'
          type: 'string'
        }
        {
          displayName: 'startVersion_d'
          name: 'startVersion_d'
          type: 'real'
        }
        {
          displayName: 'commitVersion_d'
          name: 'commitVersion_d'
          type: 'real'
        }
        {
          displayName: 'readVersion_d'
          name: 'readVersion_d'
          type: 'real'
        }
        {
          displayName: 'numAdd_d'
          name: 'numAdd_d'
          type: 'real'
        }
        {
          displayName: 'numRemove_d'
          name: 'numRemove_d'
          type: 'real'
        }
        {
          displayName: 'bytesNew_d'
          name: 'bytesNew_d'
          type: 'real'
        }
        {
          displayName: 'numFilesTotal_d'
          name: 'numFilesTotal_d'
          type: 'real'
        }
        {
          displayName: 'sizeInBytesTotal_d'
          name: 'sizeInBytesTotal_d'
          type: 'real'
        }
        {
          displayName: 'numAbsolutePathsInAdd_d'
          name: 'numAbsolutePathsInAdd_d'
          type: 'real'
        }
        {
          displayName: 'numDistinctPartitionsInAdd_d'
          name: 'numDistinctPartitionsInAdd_d'
          type: 'real'
        }
        {
          displayName: 'RDD_ID_d'
          name: 'RDD_ID_d'
          type: 'real'
        }
        {
          displayName: 'description_s'
          name: 'description_s'
          type: 'string'
        }
        {
          displayName: 'details_s'
          name: 'details_s'
          type: 'string'
        }
        {
          displayName: 'physicalPlanDescription_s'
          name: 'physicalPlanDescription_s'
          type: 'string'
        }
        {
          displayName: 'sparkPlanInfo_nodeName_s'
          name: 'sparkPlanInfo_nodeName_s'
          type: 'string'
        }
        {
          displayName: 'sparkPlanInfo_simpleString_s'
          name: 'sparkPlanInfo_simpleString_s'
          type: 'string'
        }
        {
          displayName: 'sparkPlanInfo_children_s'
          name: 'sparkPlanInfo_children_s'
          type: 'string'
        }
        {
          displayName: 'sparkPlanInfo_metrics_s'
          name: 'sparkPlanInfo_metrics_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_dep_enabled_s'
          name: 'Properties_spark_synapse_dep_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_dist_archives_s'
          name: 'Properties_spark_yarn_dist_archives_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_trackingUrl_enabled_s'
          name: 'Properties_spark_trackingUrl_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_rapids_sql_concurrentGpuTasks_s'
          name: 'Properties_spark_rapids_sql_concurrentGpuTasks_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_files_maxPartitionBytes_s'
          name: 'Properties_spark_sql_files_maxPartitionBytes_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_delta_logStore_class_s'
          name: 'Properties_spark_delta_logStore_class_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_serializer_s'
          name: 'Properties_spark_serializer_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_dotnet_nuget_fallbackPackagesPath_s'
          name: 'Properties_spark_dotnet_nuget_fallbackPackagesPath_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advise_nameToClass_TimeSkew_s'
          name: 'Properties_spark_advise_nameToClass_TimeSkew_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_execution_arrow_pyspark_fallback_enabled_s'
          name: 'Properties_spark_sql_execution_arrow_pyspark_fallback_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_cbo_joinReorder_enabled_s'
          name: 'Properties_spark_sql_cbo_joinReorder_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_warehouse_dir_s'
          name: 'Properties_spark_sql_warehouse_dir_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_cardinalityEstimation_enabled_s'
          name: 'Properties_spark_sql_cardinalityEstimation_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_scheduler_listenerbus_eventqueue_shared_timeout_s'
          name: 'Properties_spark_scheduler_listenerbus_eventqueue_shared_timeout_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_jars_s'
          name: 'Properties_spark_yarn_jars_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_history_rpc_batch_size_s'
          name: 'Properties_spark_synapse_history_rpc_batch_size_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_io_compression_lz4_blockSize_s'
          name: 'Properties_spark_io_compression_lz4_blockSize_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advise_nameToClass_PercentilesMergeAdvise_s'
          name: 'Properties_spark_advise_nameToClass_PercentilesMergeAdvise_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_executor_extraJavaOptions_s'
          name: 'Properties_spark_executor_extraJavaOptions_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_driver_host_s'
          name: 'Properties_spark_driver_host_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_jars_ivy_lockStrategy_s'
          name: 'Properties_spark_jars_ivy_lockStrategy_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_context_activityrunid_g'
          name: 'Properties_spark_synapse_context_activityrunid_g'
          type: 'guid'
        }
        {
          displayName: 'Properties_spark_synapse_history_rpc_update_retry_waitMs_s'
          name: 'Properties_spark_synapse_history_rpc_update_retry_waitMs_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_autoBroadcastJoinThreshold_s'
          name: 'Properties_spark_sql_autoBroadcastJoinThreshold_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_pushdown_project_below_expand_enabled_s'
          name: 'Properties_spark_sql_pushdown_project_below_expand_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_hadoop_synapse_vfs_enabled_s'
          name: 'Properties_spark_hadoop_synapse_vfs_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_eventLog_enabled_s'
          name: 'Properties_spark_eventLog_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_storage_decommission_rddBlocks_enabled_s'
          name: 'Properties_spark_storage_decommission_rddBlocks_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_inputOutput_data_enabled_s'
          name: 'Properties_spark_inputOutput_data_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_executor_memoryOverhead_s'
          name: 'Properties_spark_executor_memoryOverhead_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_livy_spark_major_version_s'
          name: 'Properties_spark_livy_spark_major_version_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_shuffle_service_client_class_s'
          name: 'Properties_spark_shuffle_service_client_class_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advise_nameToClass_NonEqJoinAdvise_s'
          name: 'Properties_spark_advise_nameToClass_NonEqJoinAdvise_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_logAnalytics_keyVault_key_secret_s'
          name: 'Properties_spark_synapse_logAnalytics_keyVault_key_secret_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_history_rpc_update_delayMs_s'
          name: 'Properties_spark_synapse_history_rpc_update_delayMs_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_driver_maxResultSize_s'
          name: 'Properties_spark_driver_maxResultSize_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_executorEnv_PATH_s'
          name: 'Properties_spark_executorEnv_PATH_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_jobidentifier_s'
          name: 'Properties_spark_synapse_jobidentifier_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_mlflow_pysparkml_autolog_logModelAllowlistFile_s'
          name: 'Properties_spark_mlflow_pysparkml_autolog_logModelAllowlistFile_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_ui_port_s'
          name: 'Properties_spark_ui_port_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_sizeBasedJoinReorder_enabled_s'
          name: 'Properties_spark_sql_sizeBasedJoinReorder_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_driver_port_s'
          name: 'Properties_spark_driver_port_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_shuffle_service_enabled_s'
          name: 'Properties_spark_shuffle_service_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advise_nameToClass_DivisionExprAdvise_s'
          name: 'Properties_spark_advise_nameToClass_DivisionExprAdvise_s'
          type: 'string'
        }
        {
          displayName: 'Properties___fetch_continuous_blocks_in_batch_enabled_s'
          name: 'Properties___fetch_continuous_blocks_in_batch_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_cluster_node_name_s'
          name: 'Properties_spark_cluster_node_name_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_extraListeners_s'
          name: 'Properties_spark_extraListeners_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_eventLog_buffer_kb_s'
          name: 'Properties_spark_eventLog_buffer_kb_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_hint_error_handler_s'
          name: 'Properties_spark_sql_hint_error_handler_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_rdd_compress_s'
          name: 'Properties_spark_rdd_compress_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_app_attempt_id_s'
          name: 'Properties_spark_app_attempt_id_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_driver_extraLibraryPath_s'
          name: 'Properties_spark_driver_extraLibraryPath_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_jarLoadOrder_userJarFirst_s'
          name: 'Properties_spark_jarLoadOrder_userJarFirst_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_preaggregation_partition_key_based_stats_enabled_s'
          name: 'Properties_spark_sql_preaggregation_partition_key_based_stats_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_appLiveStatusPlugins_s'
          name: 'Properties_spark_appLiveStatusPlugins_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_dynamicAllocation_disableIfMinMaxNotSpecified_enabled_s'
          name: 'Properties_spark_dynamicAllocation_disableIfMinMaxNotSpecified_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_diagnostic_emitter_ShoeboxEmitter_proxyServiceIp_s'
          name: 'Properties_spark_synapse_diagnostic_emitter_ShoeboxEmitter_proxyServiceIp_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_kryo_registrator_s'
          name: 'Properties_spark_kryo_registrator_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_queue_s'
          name: 'Properties_spark_yarn_queue_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_executorEnv_PYTHONPATH_s'
          name: 'Properties_spark_executorEnv_PYTHONPATH_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_appMasterEnv_PYSPARK_PYTHON_s'
          name: 'Properties_spark_yarn_appMasterEnv_PYSPARK_PYTHON_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_hadoop_fs_azure_block_blob_with_compaction_dir_s'
          name: 'Properties_spark_hadoop_fs_azure_block_blob_with_compaction_dir_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_repl_class_uri_s'
          name: 'Properties_spark_repl_class_uri_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_populateHadoopClasspath_overWrite_s'
          name: 'Properties_spark_yarn_populateHadoopClasspath_overWrite_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_orc_filterPushdown_s'
          name: 'Properties_spark_sql_orc_filterPushdown_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_dotnet_ignoreSparkPatchVersionCheck_s'
          name: 'Properties_spark_dotnet_ignoreSparkPatchVersionCheck_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_cluster_environment_type_s'
          name: 'Properties_spark_cluster_environment_type_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_tokenServiceEndpoint_s'
          name: 'Properties_spark_tokenServiceEndpoint_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_context_pipelinejobid_g'
          name: 'Properties_spark_synapse_context_pipelinejobid_g'
          type: 'guid'
        }
        {
          displayName: 'Properties_spark_jars_ivy_retrieve_symlink_s'
          name: 'Properties_spark_jars_ivy_retrieve_symlink_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_hadoop_mapreduce_fileoutputcommitter_algorithm_version_s'
          name: 'Properties_spark_hadoop_mapreduce_fileoutputcommitter_algorithm_version_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_dotnet_packages_s'
          name: 'Properties_spark_dotnet_packages_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_shuffle_unsafe_file_output_buffer_s'
          name: 'Properties_spark_shuffle_unsafe_file_output_buffer_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_kryoserializer_buffer_max_s'
          name: 'Properties_spark_kryoserializer_buffer_max_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_history_rpc_sparkContext_enabled_s'
          name: 'Properties_spark_synapse_history_rpc_sparkContext_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_catalog_spark_catalog_s'
          name: 'Properties_spark_sql_catalog_spark_catalog_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_executor_decommission_enabled_s'
          name: 'Properties_spark_yarn_executor_decommission_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_spark_cluster_type_s'
          name: 'Properties_spark_sql_spark_cluster_type_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_app_id_s'
          name: 'Properties_spark_yarn_app_id_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sparkr_r_command_s'
          name: 'Properties_spark_sparkr_r_command_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_storage_decommission_notifyExternalShuffleService_s'
          name: 'Properties_spark_storage_decommission_notifyExternalShuffleService_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_parquet_footerCache_size_s'
          name: 'Properties_spark_sql_parquet_footerCache_size_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_pruneFileSourcePartitions_enableStats_s'
          name: 'Properties_spark_sql_pruneFileSourcePartitions_enableStats_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_repl_class_outputDir_s'
          name: 'Properties_spark_repl_class_outputDir_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_bloom_enabled_s'
          name: 'Properties_spark_sql_bloom_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_crossJoin_enabled_s'
          name: 'Properties_spark_sql_crossJoin_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advise_nameToClass_ViewAndTableNameCollision_s'
          name: 'Properties_spark_advise_nameToClass_ViewAndTableNameCollision_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_scheduler_listenerbus_eventqueue_sparkRpcHistoryServer_timeout_s'
          name: 'Properties_spark_scheduler_listenerbus_eventqueue_sparkRpcHistoryServer_timeout_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_pool_name_s'
          name: 'Properties_spark_synapse_pool_name_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_hadoop_synapse_vfs_debug_log_level_s'
          name: 'Properties_spark_hadoop_synapse_vfs_debug_log_level_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_window_sort_optimization_enabled_s'
          name: 'Properties_spark_sql_window_sort_optimization_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_workspace_tenantId_g'
          name: 'Properties_spark_synapse_workspace_tenantId_g'
          type: 'guid'
        }
        {
          displayName: 'Properties_spark_app_name_s'
          name: 'Properties_spark_app_name_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_livy_synapse_ipythonInterpreter_enabled_s'
          name: 'Properties_spark_livy_synapse_ipythonInterpreter_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_dotnet_shell_command_s'
          name: 'Properties_spark_dotnet_shell_command_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_storage_decommission_shuffleBlocks_enabled_s'
          name: 'Properties_spark_storage_decommission_shuffleBlocks_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_context_notebookname_s'
          name: 'Properties_spark_synapse_context_notebookname_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_use_rollup_aggregate_s'
          name: 'Properties_spark_sql_use_rollup_aggregate_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_hive_metastore_jars_s'
          name: 'Properties_spark_sql_hive_metastore_jars_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_optimizer_dynamicShufflePruning_enabled_s'
          name: 'Properties_spark_sql_optimizer_dynamicShufflePruning_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_normalize_aggregate_enabled_s'
          name: 'Properties_spark_sql_normalize_aggregate_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_r_shell_command_s'
          name: 'Properties_spark_r_shell_command_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_diagnostic_builtinEmitters_s'
          name: 'Properties_spark_synapse_diagnostic_builtinEmitters_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_vegas_useCache_s'
          name: 'Properties_spark_synapse_vegas_useCache_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_workspace_name_s'
          name: 'Properties_spark_synapse_workspace_name_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_executorEnv_SPARKR_INLINE_SESSION_LEVEL_ENABLE_s'
          name: 'Properties_spark_executorEnv_SPARKR_INLINE_SESSION_LEVEL_ENABLE_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_nbs_runid_g'
          name: 'Properties_spark_synapse_nbs_runid_g'
          type: 'guid'
        }
        {
          displayName: 'Properties_spark_synapse_logAnalytics_workspaceId_g'
          name: 'Properties_spark_synapse_logAnalytics_workspaceId_g'
          type: 'guid'
        }
        {
          displayName: 'Properties_spark_locality_wait_s'
          name: 'Properties_spark_locality_wait_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_driver_memory_s'
          name: 'Properties_spark_driver_memory_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sqlanalyticsconnector_stagingdir_prefix_s'
          name: 'Properties_spark_sqlanalyticsconnector_stagingdir_prefix_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_vhd_id_g'
          name: 'Properties_spark_synapse_vhd_id_g'
          type: 'guid'
        }
        {
          displayName: 'Properties_spark_executor_instances_s'
          name: 'Properties_spark_executor_instances_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_appMasterEnv_MMLSPARK_PLATFORM_INFO_s'
          name: 'Properties_spark_yarn_appMasterEnv_MMLSPARK_PLATFORM_INFO_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_tracking_webUrl_s'
          name: 'Properties_spark_tracking_webUrl_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_cluster_region_s'
          name: 'Properties_spark_cluster_region_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_bnlj_codegen_enabled_s'
          name: 'Properties_spark_sql_bnlj_codegen_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_decommission_enabled_s'
          name: 'Properties_spark_decommission_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_optimizer_dynamicPartitionPruning_reuseBroadcastOnly_s'
          name: 'Properties_spark_sql_optimizer_dynamicPartitionPruning_reuseBroadcastOnly_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_hadoop_javax_jdo_option_ConnectionDriverName_s'
          name: 'Properties_spark_hadoop_javax_jdo_option_ConnectionDriverName_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_history_rpc_update_retry_maxNumber_s'
          name: 'Properties_spark_synapse_history_rpc_update_retry_maxNumber_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_stop_improvement_enabled_s'
          name: 'Properties_spark_stop_improvement_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_lighter_server_plugin_s'
          name: 'Properties_spark_lighter_server_plugin_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_submit_pyFiles_s'
          name: 'Properties_spark_submit_pyFiles_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advise_nameToClass_DeltaZOrderAdvise_s'
          name: 'Properties_spark_advise_nameToClass_DeltaZOrderAdvise_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_sources_parallelPartitionDiscovery_parallelism_s'
          name: 'Properties_spark_sql_sources_parallelPartitionDiscovery_parallelism_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_dpp_size_estimate_s'
          name: 'Properties_spark_sql_dpp_size_estimate_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_session_token_s'
          name: 'Properties_spark_synapse_session_token_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_appMasterEnv_JAVA_TOOL_OPTIONS_s'
          name: 'Properties_spark_yarn_appMasterEnv_JAVA_TOOL_OPTIONS_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_driver_memoryOverhead_s'
          name: 'Properties_spark_driver_memoryOverhead_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_containerLauncherMaxThreads_s'
          name: 'Properties_spark_yarn_containerLauncherMaxThreads_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_appMasterEnv_AZURE_SERVICE_s'
          name: 'Properties_spark_yarn_appMasterEnv_AZURE_SERVICE_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_unsafe_sorter_spill_reader_buffer_size_s'
          name: 'Properties_spark_unsafe_sorter_spill_reader_buffer_size_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_rpc_listener_nodeInfo_enabled_s'
          name: 'Properties_spark_synapse_rpc_listener_nodeInfo_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_appMasterEnv_SPARKR_INLINE_SESSION_LEVEL_ENABLE_s'
          name: 'Properties_spark_yarn_appMasterEnv_SPARKR_INLINE_SESSION_LEVEL_ENABLE_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_legacy_replaceDatabricksSparkAvro_enabled_s'
          name: 'Properties_spark_sql_legacy_replaceDatabricksSparkAvro_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_autotune_trackingId_g'
          name: 'Properties_spark_autotune_trackingId_g'
          type: 'guid'
        }
        {
          displayName: 'Properties_spark_yarn_stagingDir_s'
          name: 'Properties_spark_yarn_stagingDir_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_ui_enhancement_enabled_s'
          name: 'Properties_spark_ui_enhancement_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_vhd_name_s'
          name: 'Properties_spark_synapse_vhd_name_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_secondary_jars_s'
          name: 'Properties_spark_yarn_secondary_jars_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_nonjvm_error_buffer_size_s'
          name: 'Properties_spark_nonjvm_error_buffer_size_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_hadoop_synapse_vfs_enabled_extensions_s'
          name: 'Properties_spark_hadoop_synapse_vfs_enabled_extensions_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_appMasterEnv_PATH_s'
          name: 'Properties_spark_yarn_appMasterEnv_PATH_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_storage_decommission_enabled_s'
          name: 'Properties_spark_storage_decommission_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_local_window_optimization_enabled_s'
          name: 'Properties_spark_sql_local_window_optimization_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_execution_collapseAggregateNodes_s'
          name: 'Properties_spark_sql_execution_collapseAggregateNodes_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advise_nameToClass_FileBadRecordAdvise_s'
          name: 'Properties_spark_advise_nameToClass_FileBadRecordAdvise_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_autoscale_executorResourceInfoTag_enabled_s'
          name: 'Properties_spark_autoscale_executorResourceInfoTag_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_use_codegen_for_window_functions_s'
          name: 'Properties_spark_sql_use_codegen_for_window_functions_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_arcadia_session_token_s'
          name: 'Properties_spark_arcadia_session_token_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_history_fs_cleaner_enabled_s'
          name: 'Properties_spark_history_fs_cleaner_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_dynamicAllocation_maxExecutors_s'
          name: 'Properties_spark_dynamicAllocation_maxExecutors_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_shuffle_io_serverThreads_s'
          name: 'Properties_spark_shuffle_io_serverThreads_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_ml_predict_enabled_s'
          name: 'Properties_spark_synapse_ml_predict_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advise_nameToClass_DeltaSmallFileAutoOptimizeAdvise_s'
          name: 'Properties_spark_advise_nameToClass_DeltaSmallFileAutoOptimizeAdvise_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_hadoop_synapse_vfs_disabled_extensions_s'
          name: 'Properties_spark_hadoop_synapse_vfs_disabled_extensions_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_history_rpc_waitAppStart_enabled_s'
          name: 'Properties_spark_synapse_history_rpc_waitAppStart_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_tracking_driverLogUrl_s'
          name: 'Properties_spark_tracking_driverLogUrl_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_decimalDivision_optimizationEnabled_s'
          name: 'Properties_spark_sql_decimalDivision_optimizationEnabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_rpc_listener_historyServer_address_s'
          name: 'Properties_spark_synapse_rpc_listener_historyServer_address_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_scheduler_minRegisteredResourcesRatio_s'
          name: 'Properties_spark_scheduler_minRegisteredResourcesRatio_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_vegas_cacheSize_s'
          name: 'Properties_spark_synapse_vegas_cacheSize_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_app_startTime_s'
          name: 'Properties_spark_app_startTime_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_executor_id_s'
          name: 'Properties_spark_executor_id_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_executorEnv_JAVA_TOOL_OPTIONS_s'
          name: 'Properties_spark_executorEnv_JAVA_TOOL_OPTIONS_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_hadoop_fs_azure_client_correlationid__g'
          name: 'Properties_spark_hadoop_fs_azure_client_correlationid__g'
          type: 'guid'
        }
        {
          displayName: 'Properties_spark_synapse_diagnostic_emitter_ShoeboxEmitter_type_s'
          name: 'Properties_spark_synapse_diagnostic_emitter_ShoeboxEmitter_type_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_cbo_enabled_s'
          name: 'Properties_spark_sql_cbo_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advise_nameToClass_TaskError_s'
          name: 'Properties_spark_advise_nameToClass_TaskError_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_app_container_log_dir_s'
          name: 'Properties_spark_yarn_app_container_log_dir_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_driver_cores_s'
          name: 'Properties_spark_driver_cores_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_context_activityname_s'
          name: 'Properties_spark_synapse_context_activityname_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_hadoop_javax_jdo_option_ConnectionPassword_s'
          name: 'Properties_spark_hadoop_javax_jdo_option_ConnectionPassword_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advise_nameToClass_HintOverridden_s'
          name: 'Properties_spark_advise_nameToClass_HintOverridden_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_driver_extraJavaOptions_s'
          name: 'Properties_spark_driver_extraJavaOptions_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_preaggregation_enabled_s'
          name: 'Properties_spark_sql_preaggregation_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_hive_convertMetastoreOrc_s'
          name: 'Properties_spark_sql_hive_convertMetastoreOrc_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_pythonRunnerOutputStream_plugin_s'
          name: 'Properties_spark_pythonRunnerOutputStream_plugin_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_dist_pyFiles_s'
          name: 'Properties_spark_yarn_dist_pyFiles_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_jobGroup_sourceMapping_enabled_s'
          name: 'Properties_spark_jobGroup_sourceMapping_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_livy_synapse_cancelImprovement_enabled_s'
          name: 'Properties_spark_livy_synapse_cancelImprovement_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_submit_deployMode_s'
          name: 'Properties_spark_submit_deployMode_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_joinConditionReorder_enabled_s'
          name: 'Properties_spark_sql_joinConditionReorder_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advise_nameToClass_DataSkew_s'
          name: 'Properties_spark_advise_nameToClass_DataSkew_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_exchange_reuse_correction_enabled_s'
          name: 'Properties_spark_sql_exchange_reuse_correction_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_nonjvm_error_forwarding_enabled_s'
          name: 'Properties_spark_nonjvm_error_forwarding_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_reset_appName_enabled_s'
          name: 'Properties_spark_reset_appName_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advise_nameToClass_DriverError_s'
          name: 'Properties_spark_advise_nameToClass_DriverError_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_am_waitTime_s'
          name: 'Properties_spark_yarn_am_waitTime_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_org_apache_hadoop_yarn_server_webproxy_amfilter_AmIpFilter_param_RM_HA_URLS_s'
          name: 'Properties_spark_org_apache_hadoop_yarn_server_webproxy_amfilter_AmIpFilter_param_RM_HA_URLS_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_ui_prometheus_enabled_s'
          name: 'Properties_spark_ui_prometheus_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advise_nameToClass_ExecutorError_s'
          name: 'Properties_spark_advise_nameToClass_ExecutorError_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_maxAppAttempts_s'
          name: 'Properties_spark_yarn_maxAppAttempts_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_master_s'
          name: 'Properties_spark_master_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_execution_arrow_pyspark_enabled_s'
          name: 'Properties_spark_sql_execution_arrow_pyspark_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_clusteridentifier_g'
          name: 'Properties_spark_synapse_clusteridentifier_g'
          type: 'guid'
        }
        {
          displayName: 'Properties_spark_yarn_preserve_staging_files_s'
          name: 'Properties_spark_yarn_preserve_staging_files_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_tags_s'
          name: 'Properties_spark_yarn_tags_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_executorEnv_SPARK_HOME_s'
          name: 'Properties_spark_executorEnv_SPARK_HOME_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_history_rpc_message_maxSize_s'
          name: 'Properties_spark_synapse_history_rpc_message_maxSize_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_jars_ivy_retrieve_cleanup_s'
          name: 'Properties_spark_jars_ivy_retrieve_cleanup_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_history_fs_cleaner_interval_s'
          name: 'Properties_spark_history_fs_cleaner_interval_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_hadoop_javax_jdo_option_ConnectionURL_s'
          name: 'Properties_spark_hadoop_javax_jdo_option_ConnectionURL_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_customercorrelationid_g'
          name: 'Properties_spark_synapse_customercorrelationid_g'
          type: 'guid'
        }
        {
          displayName: 'Properties_spark_livy_synapse_skipSplitCodeExecution_enabled_s'
          name: 'Properties_spark_livy_synapse_skipSplitCodeExecution_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_ui_filters_s'
          name: 'Properties_spark_ui_filters_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_logAnalytics_enabled_s'
          name: 'Properties_spark_synapse_logAnalytics_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_history_rpc_update_intervalMs_s'
          name: 'Properties_spark_synapse_history_rpc_update_intervalMs_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_rapids_sql_explain_s'
          name: 'Properties_spark_rapids_sql_explain_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_cluster_name_g'
          name: 'Properties_spark_cluster_name_g'
          type: 'guid'
        }
        {
          displayName: 'Properties_spark_executor_extraLibraryPath_s'
          name: 'Properties_spark_executor_extraLibraryPath_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_vegas_EnableProgressiveDownload_s'
          name: 'Properties_spark_synapse_vegas_EnableProgressiveDownload_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_executor_memory_s'
          name: 'Properties_spark_executor_memory_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_submit_waitAppCompletion_s'
          name: 'Properties_spark_yarn_submit_waitAppCompletion_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advise_nameToClass_HintNotRecognized_s'
          name: 'Properties_spark_advise_nameToClass_HintNotRecognized_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_shuffle_file_buffer_s'
          name: 'Properties_spark_shuffle_file_buffer_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_driver_extraClassPath_s'
          name: 'Properties_spark_driver_extraClassPath_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_livy_session_type_s'
          name: 'Properties_spark_livy_session_type_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_eventLog_dir_s'
          name: 'Properties_spark_eventLog_dir_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_ui_advise_hub_impl_class_s'
          name: 'Properties_spark_ui_advise_hub_impl_class_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_dynamicAllocation_enabled_s'
          name: 'Properties_spark_dynamicAllocation_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_executor_extraClassPath_s'
          name: 'Properties_spark_executor_extraClassPath_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_execution_id_s'
          name: 'Properties_spark_sql_execution_id_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_catalogImplementation_s'
          name: 'Properties_spark_sql_catalogImplementation_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_smart_shuffle_enabled_s'
          name: 'Properties_spark_sql_smart_shuffle_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_executor_cores_s'
          name: 'Properties_spark_executor_cores_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_history_ui_port_s'
          name: 'Properties_spark_history_ui_port_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_livy_pipeInteractiveConsoleBacktoSparkConsole_enabled_s'
          name: 'Properties_spark_livy_pipeInteractiveConsoleBacktoSparkConsole_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_cluster_type_s'
          name: 'Properties_spark_cluster_type_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_statistics_fallBackToHdfs_s'
          name: 'Properties_spark_sql_statistics_fallBackToHdfs_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_isPython_s'
          name: 'Properties_spark_yarn_isPython_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_appMasterEnv_DOTNET_WORKER_2_1_0_DIR_s'
          name: 'Properties_spark_yarn_appMasterEnv_DOTNET_WORKER_2_1_0_DIR_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advise_nameToClass_HintRelationsNotFound_s'
          name: 'Properties_spark_advise_nameToClass_HintRelationsNotFound_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_hadoop_javax_jdo_option_ConnectionUserName_s'
          name: 'Properties_spark_hadoop_javax_jdo_option_ConnectionUserName_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_org_apache_hadoop_yarn_server_webproxy_amfilter_AmIpFilter_param_PROXY_HOSTS_s'
          name: 'Properties_spark_org_apache_hadoop_yarn_server_webproxy_amfilter_AmIpFilter_param_PROXY_HOSTS_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_dynamicAllocation_minExecutors_s'
          name: 'Properties_spark_dynamicAllocation_minExecutors_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_hadoop_synapse_vfs_acceptedThreadNames_s'
          name: 'Properties_spark_hadoop_synapse_vfs_acceptedThreadNames_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_studioHost_s'
          name: 'Properties_spark_synapse_studioHost_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_convertInnerJoinToLeftSemiJoin_s'
          name: 'Properties_spark_sql_convertInnerJoinToLeftSemiJoin_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_history_rpc_port_s'
          name: 'Properties_spark_synapse_history_rpc_port_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_scheduler_heartbeat_interval_ms_s'
          name: 'Properties_spark_yarn_scheduler_heartbeat_interval_ms_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sparkContextAfterInit_plugins_s'
          name: 'Properties_spark_sparkContextAfterInit_plugins_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_shuffle_io_backLog_s'
          name: 'Properties_spark_shuffle_io_backLog_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_orc_impl_s'
          name: 'Properties_spark_sql_orc_impl_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_history_rpc_update_timeoutMs_s'
          name: 'Properties_spark_synapse_history_rpc_update_timeoutMs_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advise_nameToClass_RandomSplitInconsistentAdvise_s'
          name: 'Properties_spark_advise_nameToClass_RandomSplitInconsistentAdvise_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_execution_pyspark_udf_simplifiedTraceback_enabled_s'
          name: 'Properties_spark_sql_execution_pyspark_udf_simplifiedTraceback_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_org_apache_hadoop_yarn_server_webproxy_amfilter_AmIpFilter_param_PROXY_URI_BASES_s'
          name: 'Properties_spark_org_apache_hadoop_yarn_server_webproxy_amfilter_AmIpFilter_param_PROXY_URI_BASES_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_cluster_environment_name_s'
          name: 'Properties_spark_cluster_environment_name_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_history_store_path_s'
          name: 'Properties_spark_history_store_path_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_logAnalytics_keyVault_name_s'
          name: 'Properties_spark_synapse_logAnalytics_keyVault_name_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_extensions_s'
          name: 'Properties_spark_sql_extensions_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advise_nameToClass_SparkStopAdvise_s'
          name: 'Properties_spark_advise_nameToClass_SparkStopAdvise_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_redaction_regex_s'
          name: 'Properties_spark_redaction_regex_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_nbs_kernelid_s'
          name: 'Properties_spark_synapse_nbs_kernelid_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_logAnalytics_keyVault_linkedServiceName_s'
          name: 'Properties_spark_synapse_logAnalytics_keyVault_linkedServiceName_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_databricks_delta_vacuum_parallelDelete_enabled_s'
          name: 'Properties_spark_databricks_delta_vacuum_parallelDelete_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_rpc_listener_nodeInfo_path_s'
          name: 'Properties_spark_synapse_rpc_listener_nodeInfo_path_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advise_nameToClass_DeltaSmallFileAdvise_s'
          name: 'Properties_spark_advise_nameToClass_DeltaSmallFileAdvise_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_advisor_enabled_s'
          name: 'Properties_spark_advisor_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_yarn_dist_jars_s'
          name: 'Properties_spark_yarn_dist_jars_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_synapse_gatewayHost_s'
          name: 'Properties_spark_synapse_gatewayHost_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_app_id_s'
          name: 'Properties_spark_app_id_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_preaggregation_pushdown_below_union_enabled_s'
          name: 'Properties_spark_sql_preaggregation_pushdown_below_union_enabled_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_sql_hive_metastore_version_s'
          name: 'Properties_spark_sql_hive_metastore_version_s'
          type: 'string'
        }
        {
          displayName: 'Stage_Info_Completion_Time_d'
          name: 'Stage_Info_Completion_Time_d'
          type: 'real'
        }
        {
          displayName: 'Completion_Time_d'
          name: 'Completion_Time_d'
          type: 'real'
        }
        {
          displayName: 'Job_Result_Result_s'
          name: 'Job_Result_Result_s'
          type: 'string'
        }
        {
          displayName: 'accumUpdates_s'
          name: 'accumUpdates_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_jobGroup_id_g'
          name: 'Properties_spark_jobGroup_id_g'
          type: 'guid'
        }
        {
          displayName: 'Job_ID_d'
          name: 'Job_ID_d'
          type: 'real'
        }
        {
          displayName: 'Submission_Time_d'
          name: 'Submission_Time_d'
          type: 'real'
        }
        {
          displayName: 'Stage_Infos_s'
          name: 'Stage_Infos_s'
          type: 'string'
        }
        {
          displayName: 'Stage_IDs_s'
          name: 'Stage_IDs_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_job_interruptOnCancel_s'
          name: 'Properties_spark_job_interruptOnCancel_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_rdd_scope_s'
          name: 'Properties_spark_rdd_scope_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_rdd_scope_noOverride_s'
          name: 'Properties_spark_rdd_scope_noOverride_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_job_description_s'
          name: 'Properties_spark_job_description_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_jobGroup_sourceId_s'
          name: 'Properties_spark_jobGroup_sourceId_s'
          type: 'string'
        }
        {
          displayName: 'Properties_spark_jobGroup_id_s'
          name: 'Properties_spark_jobGroup_id_s'
          type: 'string'
        }
        {
          displayName: 'Properties_appId_s'
          name: 'Properties_appId_s'
          type: 'string'
        }
        {
          displayName: 'Properties_tokenServiceEndpoint_s'
          name: 'Properties_tokenServiceEndpoint_s'
          type: 'string'
        }
        {
          displayName: 'Properties_sessionToken_s'
          name: 'Properties_sessionToken_s'
          type: 'string'
        }
        {
          displayName: 'Stage_Info_Stage_ID_d'
          name: 'Stage_Info_Stage_ID_d'
          type: 'real'
        }
        {
          displayName: 'Stage_Info_Stage_Attempt_ID_d'
          name: 'Stage_Info_Stage_Attempt_ID_d'
          type: 'real'
        }
        {
          displayName: 'Stage_Info_Stage_Name_s'
          name: 'Stage_Info_Stage_Name_s'
          type: 'string'
        }
        {
          displayName: 'Stage_Info_Number_of_Tasks_d'
          name: 'Stage_Info_Number_of_Tasks_d'
          type: 'real'
        }
        {
          displayName: 'Stage_Info_RDD_Info_s'
          name: 'Stage_Info_RDD_Info_s'
          type: 'string'
        }
        {
          displayName: 'Stage_Info_Parent_IDs_s'
          name: 'Stage_Info_Parent_IDs_s'
          type: 'string'
        }
        {
          displayName: 'Stage_Info_Details_s'
          name: 'Stage_Info_Details_s'
          type: 'string'
        }
        {
          displayName: 'Stage_Info_Submission_Time_d'
          name: 'Stage_Info_Submission_Time_d'
          type: 'real'
        }
        {
          displayName: 'Stage_Info_Accumulables_s'
          name: 'Stage_Info_Accumulables_s'
          type: 'string'
        }
        {
          displayName: 'Stage_Info_Resource_Profile_Id_d'
          name: 'Stage_Info_Resource_Profile_Id_d'
          type: 'real'
        }
        {
          displayName: 'Stage_ID_d'
          name: 'Stage_ID_d'
          type: 'real'
        }
        {
          displayName: 'Stage_Attempt_ID_d'
          name: 'Stage_Attempt_ID_d'
          type: 'real'
        }
        {
          displayName: 'Task_ID_d'
          name: 'Task_ID_d'
          type: 'real'
        }
        {
          displayName: 'Task_Attempt_ID_d'
          name: 'Task_Attempt_ID_d'
          type: 'real'
        }
        {
          displayName: 'Common_Path_s'
          name: 'Common_Path_s'
          type: 'string'
        }
        {
          displayName: 'Input_Info_s'
          name: 'Input_Info_s'
          type: 'string'
        }
        {
          displayName: 'Task_Info_Task_ID_d'
          name: 'Task_Info_Task_ID_d'
          type: 'real'
        }
        {
          displayName: 'Task_Info_Index_d'
          name: 'Task_Info_Index_d'
          type: 'real'
        }
        {
          displayName: 'Task_Info_Attempt_d'
          name: 'Task_Info_Attempt_d'
          type: 'real'
        }
        {
          displayName: 'Task_Info_Launch_Time_d'
          name: 'Task_Info_Launch_Time_d'
          type: 'real'
        }
        {
          displayName: 'Task_Info_Executor_ID_s'
          name: 'Task_Info_Executor_ID_s'
          type: 'string'
        }
        {
          displayName: 'Task_Info_Host_s'
          name: 'Task_Info_Host_s'
          type: 'string'
        }
        {
          displayName: 'Task_Info_Locality_s'
          name: 'Task_Info_Locality_s'
          type: 'string'
        }
        {
          displayName: 'Task_Info_Speculative_b'
          name: 'Task_Info_Speculative_b'
          type: 'boolean'
        }
        {
          displayName: 'Task_Info_Getting_Result_Time_d'
          name: 'Task_Info_Getting_Result_Time_d'
          type: 'real'
        }
        {
          displayName: 'Task_Info_Finish_Time_d'
          name: 'Task_Info_Finish_Time_d'
          type: 'real'
        }
        {
          displayName: 'Task_Info_Failed_b'
          name: 'Task_Info_Failed_b'
          type: 'boolean'
        }
        {
          displayName: 'Task_Info_Killed_b'
          name: 'Task_Info_Killed_b'
          type: 'boolean'
        }
        {
          displayName: 'Task_Info_Accumulables_s'
          name: 'Task_Info_Accumulables_s'
          type: 'string'
        }
        {
          displayName: 'Task_Type_s'
          name: 'Task_Type_s'
          type: 'string'
        }
        {
          displayName: 'Task_End_Reason_Reason_s'
          name: 'Task_End_Reason_Reason_s'
          type: 'string'
        }
        {
          displayName: 'Task_Executor_Metrics_JVMHeapMemory_d'
          name: 'Task_Executor_Metrics_JVMHeapMemory_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_JVMOffHeapMemory_d'
          name: 'Task_Executor_Metrics_JVMOffHeapMemory_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_OnHeapExecutionMemory_d'
          name: 'Task_Executor_Metrics_OnHeapExecutionMemory_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_OffHeapExecutionMemory_d'
          name: 'Task_Executor_Metrics_OffHeapExecutionMemory_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_OnHeapStorageMemory_d'
          name: 'Task_Executor_Metrics_OnHeapStorageMemory_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_OffHeapStorageMemory_d'
          name: 'Task_Executor_Metrics_OffHeapStorageMemory_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_OnHeapUnifiedMemory_d'
          name: 'Task_Executor_Metrics_OnHeapUnifiedMemory_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_OffHeapUnifiedMemory_d'
          name: 'Task_Executor_Metrics_OffHeapUnifiedMemory_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_DirectPoolMemory_d'
          name: 'Task_Executor_Metrics_DirectPoolMemory_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_MappedPoolMemory_d'
          name: 'Task_Executor_Metrics_MappedPoolMemory_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_ProcessTreeJVMVMemory_d'
          name: 'Task_Executor_Metrics_ProcessTreeJVMVMemory_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_ProcessTreeJVMRSSMemory_d'
          name: 'Task_Executor_Metrics_ProcessTreeJVMRSSMemory_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_ProcessTreePythonVMemory_d'
          name: 'Task_Executor_Metrics_ProcessTreePythonVMemory_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_ProcessTreePythonRSSMemory_d'
          name: 'Task_Executor_Metrics_ProcessTreePythonRSSMemory_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_ProcessTreeOtherVMemory_d'
          name: 'Task_Executor_Metrics_ProcessTreeOtherVMemory_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_ProcessTreeOtherRSSMemory_d'
          name: 'Task_Executor_Metrics_ProcessTreeOtherRSSMemory_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_MinorGCCount_d'
          name: 'Task_Executor_Metrics_MinorGCCount_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_MinorGCTime_d'
          name: 'Task_Executor_Metrics_MinorGCTime_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_MajorGCCount_d'
          name: 'Task_Executor_Metrics_MajorGCCount_d'
          type: 'real'
        }
        {
          displayName: 'Task_Executor_Metrics_MajorGCTime_d'
          name: 'Task_Executor_Metrics_MajorGCTime_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Executor_Deserialize_Time_d'
          name: 'Task_Metrics_Executor_Deserialize_Time_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Executor_Deserialize_CPU_Time_d'
          name: 'Task_Metrics_Executor_Deserialize_CPU_Time_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Executor_Run_Time_d'
          name: 'Task_Metrics_Executor_Run_Time_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Executor_CPU_Time_d'
          name: 'Task_Metrics_Executor_CPU_Time_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Peak_Execution_Memory_d'
          name: 'Task_Metrics_Peak_Execution_Memory_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Peak_Executor_Memory_Used_d'
          name: 'Task_Metrics_Peak_Executor_Memory_Used_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Peak_Storage_Memory_Used_d'
          name: 'Task_Metrics_Peak_Storage_Memory_Used_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Result_Size_d'
          name: 'Task_Metrics_Result_Size_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_JVM_GC_Time_d'
          name: 'Task_Metrics_JVM_GC_Time_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Result_Serialization_Time_d'
          name: 'Task_Metrics_Result_Serialization_Time_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Memory_Bytes_Spilled_d'
          name: 'Task_Metrics_Memory_Bytes_Spilled_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Disk_Bytes_Spilled_d'
          name: 'Task_Metrics_Disk_Bytes_Spilled_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Shuffle_Read_Metrics_Remote_Blocks_Fetched_d'
          name: 'Task_Metrics_Shuffle_Read_Metrics_Remote_Blocks_Fetched_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Shuffle_Read_Metrics_Local_Blocks_Fetched_d'
          name: 'Task_Metrics_Shuffle_Read_Metrics_Local_Blocks_Fetched_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Shuffle_Read_Metrics_Fetch_Wait_Time_d'
          name: 'Task_Metrics_Shuffle_Read_Metrics_Fetch_Wait_Time_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Shuffle_Read_Metrics_Remote_Bytes_Read_d'
          name: 'Task_Metrics_Shuffle_Read_Metrics_Remote_Bytes_Read_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Shuffle_Read_Metrics_Remote_Bytes_Read_To_Disk_d'
          name: 'Task_Metrics_Shuffle_Read_Metrics_Remote_Bytes_Read_To_Disk_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Shuffle_Read_Metrics_Local_Bytes_Read_d'
          name: 'Task_Metrics_Shuffle_Read_Metrics_Local_Bytes_Read_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Shuffle_Read_Metrics_Total_Records_Read_d'
          name: 'Task_Metrics_Shuffle_Read_Metrics_Total_Records_Read_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Shuffle_Write_Metrics_Shuffle_Bytes_Written_d'
          name: 'Task_Metrics_Shuffle_Write_Metrics_Shuffle_Bytes_Written_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Shuffle_Write_Metrics_Shuffle_Write_Time_d'
          name: 'Task_Metrics_Shuffle_Write_Metrics_Shuffle_Write_Time_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Shuffle_Write_Metrics_Shuffle_Records_Written_d'
          name: 'Task_Metrics_Shuffle_Write_Metrics_Shuffle_Records_Written_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Input_Metrics_Bytes_Read_d'
          name: 'Task_Metrics_Input_Metrics_Bytes_Read_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Input_Metrics_Time_Spend_in_FileScanRdd_d'
          name: 'Task_Metrics_Input_Metrics_Time_Spend_in_FileScanRdd_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Input_Metrics_CPU_Time_Spend_in_FileScanRdd_d'
          name: 'Task_Metrics_Input_Metrics_CPU_Time_Spend_in_FileScanRdd_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Input_Metrics_Records_Read_d'
          name: 'Task_Metrics_Input_Metrics_Records_Read_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Output_Metrics_Bytes_Written_d'
          name: 'Task_Metrics_Output_Metrics_Bytes_Written_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Output_Metrics_Records_Written_d'
          name: 'Task_Metrics_Output_Metrics_Records_Written_d'
          type: 'real'
        }
        {
          displayName: 'Task_Metrics_Updated_Blocks_s'
          name: 'Task_Metrics_Updated_Blocks_s'
          type: 'string'
        }
        {
          displayName: 'executionId_d'
          name: 'executionId_d'
          type: 'real'
        }
        {
          displayName: 'time_d'
          name: 'time_d'
          type: 'real'
        }
        {
          displayName: 'analyzeTime_d'
          name: 'analyzeTime_d'
          type: 'real'
        }
        {
          displayName: 'logicalOptimizerTime_d'
          name: 'logicalOptimizerTime_d'
          type: 'real'
        }
        {
          displayName: 'planningTime_d'
          name: 'planningTime_d'
          type: 'real'
        }
        {
          displayName: 'Event_s'
          name: 'Event_s'
          type: 'string'
        }
        {
          displayName: 'jobGroupId_s'
          name: 'jobGroupId_s'
          type: 'string'
        }
        {
          displayName: 'jobSourceId_s'
          name: 'jobSourceId_s'
          type: 'string'
        }
        {
          displayName: 'workspaceName_s'
          name: 'workspaceName_s'
          type: 'string'
        }
        {
          displayName: 'applicationId_s'
          name: 'applicationId_s'
          type: 'string'
        }
        {
          displayName: 'applicationName_s'
          name: 'applicationName_s'
          type: 'string'
        }
        {
          displayName: 'applicationIdentifier_s'
          name: 'applicationIdentifier_s'
          type: 'string'
        }
        {
          displayName: 'executorId_s'
          name: 'executorId_s'
          type: 'string'
        }
        {
          displayName: 'livyId_s'
          name: 'livyId_s'
          type: 'string'
        }
        {
          displayName: 'nodeType_s'
          name: 'nodeType_s'
          type: 'string'
        }
        {
          displayName: 'clusterName_s'
          name: 'clusterName_s'
          type: 'string'
        }
        {
          displayName: 'Timestamp_d'
          name: 'Timestamp_d'
          type: 'real'
        }
        {
          displayName: 'Executor_ID_s'
          name: 'Executor_ID_s'
          type: 'string'
        }
        {
          displayName: 'Executor_Info_Host_s'
          name: 'Executor_Info_Host_s'
          type: 'string'
        }
        {
          displayName: 'Executor_Info_Total_Cores_d'
          name: 'Executor_Info_Total_Cores_d'
          type: 'real'
        }
        {
          displayName: 'Executor_Info_Log_Urls_stdout_s'
          name: 'Executor_Info_Log_Urls_stdout_s'
          type: 'string'
        }
        {
          displayName: 'Executor_Info_Log_Urls_stderr_s'
          name: 'Executor_Info_Log_Urls_stderr_s'
          type: 'string'
        }
        {
          displayName: 'Executor_Info_Attributes_NM_HTTP_ADDRESS_s'
          name: 'Executor_Info_Attributes_NM_HTTP_ADDRESS_s'
          type: 'string'
        }
        {
          displayName: 'Executor_Info_Attributes_USER_s'
          name: 'Executor_Info_Attributes_USER_s'
          type: 'string'
        }
        {
          displayName: 'Executor_Info_Attributes_LOG_FILES_s'
          name: 'Executor_Info_Attributes_LOG_FILES_s'
          type: 'string'
        }
        {
          displayName: 'Executor_Info_Attributes_NM_HTTP_PORT_s'
          name: 'Executor_Info_Attributes_NM_HTTP_PORT_s'
          type: 'string'
        }
        {
          displayName: 'Executor_Info_Attributes_CLUSTER_ID_g'
          name: 'Executor_Info_Attributes_CLUSTER_ID_g'
          type: 'guid'
        }
        {
          displayName: 'Executor_Info_Attributes_NM_PORT_s'
          name: 'Executor_Info_Attributes_NM_PORT_s'
          type: 'string'
        }
        {
          displayName: 'Executor_Info_Attributes_HTTP_SCHEME_s'
          name: 'Executor_Info_Attributes_HTTP_SCHEME_s'
          type: 'string'
        }
        {
          displayName: 'Executor_Info_Attributes_NM_HOST_s'
          name: 'Executor_Info_Attributes_NM_HOST_s'
          type: 'string'
        }
        {
          displayName: 'Executor_Info_Attributes_CONTAINER_ID_s'
          name: 'Executor_Info_Attributes_CONTAINER_ID_s'
          type: 'string'
        }
        {
          displayName: 'Executor_Info_Resource_Profile_Id_d'
          name: 'Executor_Info_Resource_Profile_Id_d'
          type: 'real'
        }
        {
          displayName: 'Block_Manager_ID_Executor_ID_s'
          name: 'Block_Manager_ID_Executor_ID_s'
          type: 'string'
        }
        {
          displayName: 'Block_Manager_ID_Host_s'
          name: 'Block_Manager_ID_Host_s'
          type: 'string'
        }
        {
          displayName: 'Block_Manager_ID_Port_d'
          name: 'Block_Manager_ID_Port_d'
          type: 'real'
        }
        {
          displayName: 'Maximum_Memory_d'
          name: 'Maximum_Memory_d'
          type: 'real'
        }
        {
          displayName: 'Maximum_Onheap_Memory_d'
          name: 'Maximum_Onheap_Memory_d'
          type: 'real'
        }
        {
          displayName: 'Maximum_Offheap_Memory_d'
          name: 'Maximum_Offheap_Memory_d'
          type: 'real'
        }
      ]
      displayName: 'SparkListenerEvent_CL'
      name: 'SparkListenerEvent_CL'
    }
    totalRetentionInDays: 30
  }
}

resource law_edw_prod_eastus_001_SparkLoggingEvent_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_edw_prod_eastus_001
  name: 'SparkLoggingEvent_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 30
    schema: {
      columns: [
        {
          displayName: 'userId_g'
          name: 'userId_g'
          type: 'guid'
        }
        {
          displayName: 'file_s'
          name: 'file_s'
          type: 'string'
        }
        {
          displayName: 'line_number_d'
          name: 'line_number_d'
          type: 'real'
        }
        {
          displayName: 'class_s'
          name: 'class_s'
          type: 'string'
        }
        {
          displayName: 'method_s'
          name: 'method_s'
          type: 'string'
        }
        {
          displayName: 'CorrelationId'
          name: 'CorrelationId'
          type: 'string'
        }
        {
          displayName: 'exception_exception_class_s'
          name: 'exception_exception_class_s'
          type: 'string'
        }
        {
          displayName: 'exception_exception_message_s'
          name: 'exception_exception_message_s'
          type: 'string'
        }
        {
          displayName: 'exception_stacktrace_s'
          name: 'exception_stacktrace_s'
          type: 'string'
        }
        {
          displayName: 'mdc_taskName_s'
          name: 'mdc_taskName_s'
          type: 'string'
        }
        {
          displayName: 'Message'
          name: 'Message'
          type: 'string'
        }
        {
          displayName: 'logger_name_s'
          name: 'logger_name_s'
          type: 'string'
        }
        {
          displayName: 'Level'
          name: 'Level'
          type: 'string'
        }
        {
          displayName: 'thread_name_s'
          name: 'thread_name_s'
          type: 'string'
        }
        {
          displayName: 'nodeType_s'
          name: 'nodeType_s'
          type: 'string'
        }
        {
          displayName: 'executorId_s'
          name: 'executorId_s'
          type: 'string'
        }
        {
          displayName: 'livyId_s'
          name: 'livyId_s'
          type: 'string'
        }
        {
          displayName: 'applicationName_s'
          name: 'applicationName_s'
          type: 'string'
        }
        {
          displayName: 'clusterName_s'
          name: 'clusterName_s'
          type: 'string'
        }
        {
          displayName: 'applicationIdentifier_s'
          name: 'applicationIdentifier_s'
          type: 'string'
        }
        {
          displayName: 'applicationId_s'
          name: 'applicationId_s'
          type: 'string'
        }
        {
          displayName: 'workspaceName_s'
          name: 'workspaceName_s'
          type: 'string'
        }
      ]
      displayName: 'SparkLoggingEvent_CL'
      name: 'SparkLoggingEvent_CL'
    }
    totalRetentionInDays: 30
  }
}

resource law_edw_prod_eastus_001_SparkMetrics_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_edw_prod_eastus_001
  name: 'SparkMetrics_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 30
    schema: {
      columns: [
        {
          displayName: 'userId_g'
          name: 'userId_g'
          type: 'guid'
        }
        {
          displayName: 'value_s'
          name: 'value_s'
          type: 'string'
        }
        {
          displayName: 'value_d'
          name: 'value_d'
          type: 'real'
        }
        {
          displayName: 'metric_type_s'
          name: 'metric_type_s'
          type: 'string'
        }
        {
          displayName: 'name_s'
          name: 'name_s'
          type: 'string'
        }
        {
          displayName: 'workspaceName_s'
          name: 'workspaceName_s'
          type: 'string'
        }
        {
          displayName: 'applicationId_s'
          name: 'applicationId_s'
          type: 'string'
        }
        {
          displayName: 'applicationName_s'
          name: 'applicationName_s'
          type: 'string'
        }
        {
          displayName: 'applicationIdentifier_s'
          name: 'applicationIdentifier_s'
          type: 'string'
        }
        {
          displayName: 'executorId_s'
          name: 'executorId_s'
          type: 'string'
        }
        {
          displayName: 'livyId_s'
          name: 'livyId_s'
          type: 'string'
        }
        {
          displayName: 'nodeType_s'
          name: 'nodeType_s'
          type: 'string'
        }
        {
          displayName: 'clusterName_s'
          name: 'clusterName_s'
          type: 'string'
        }
        {
          displayName: 'count_d'
          name: 'count_d'
          type: 'real'
        }
        {
          displayName: 'max_d'
          name: 'max_d'
          type: 'real'
        }
        {
          displayName: 'mean_d'
          name: 'mean_d'
          type: 'real'
        }
        {
          displayName: 'min_d'
          name: 'min_d'
          type: 'real'
        }
        {
          displayName: 'p50_d'
          name: 'p50_d'
          type: 'real'
        }
        {
          displayName: 'p75_d'
          name: 'p75_d'
          type: 'real'
        }
        {
          displayName: 'p95_d'
          name: 'p95_d'
          type: 'real'
        }
        {
          displayName: 'p98_d'
          name: 'p98_d'
          type: 'real'
        }
        {
          displayName: 'p99_d'
          name: 'p99_d'
          type: 'real'
        }
        {
          displayName: 'p999_d'
          name: 'p999_d'
          type: 'real'
        }
        {
          displayName: 'stddev_d'
          name: 'stddev_d'
          type: 'real'
        }
        {
          displayName: 'm15_rate_d'
          name: 'm15_rate_d'
          type: 'real'
        }
        {
          displayName: 'm1_rate_d'
          name: 'm1_rate_d'
          type: 'real'
        }
        {
          displayName: 'm5_rate_d'
          name: 'm5_rate_d'
          type: 'real'
        }
        {
          displayName: 'mean_rate_d'
          name: 'mean_rate_d'
          type: 'real'
        }
        {
          displayName: 'duration_units_s'
          name: 'duration_units_s'
          type: 'string'
        }
        {
          displayName: 'rate_units_s'
          name: 'rate_units_s'
          type: 'string'
        }
      ]
      displayName: 'SparkMetrics_CL'
      name: 'SparkMetrics_CL'
    }
    totalRetentionInDays: 30
  }
}

resource vm_edw_prod_eastu489 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'vm-edw-prod-eastu489'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'vm-edw-prod-eastu489', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.0.42.7'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId(
              'Microsoft.Network/virtualNetworks/subnets',
              'vNet-edw-prod-eastus-001',
              'sNet-edw-prod-eastus-001'
            )
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: vm_edw_prod_eastus_001_nsg.id
    }
    nicType: 'Standard'
  }
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
}

resource privatelink_blob_core_windows_net_c55c5csr7jmws 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  location: 'global'
  name: 'c55c5csr7jmws'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_edw_prod_eastus_001.id
    }
  }
}

resource privatelink_dev_azuresynapse_net_c55c5csr7jmws 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_dev_azuresynapse_net
  location: 'global'
  name: 'c55c5csr7jmws'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_edw_prod_eastus_001.id
    }
  }
}

resource privatelink_dfs_core_windows_net_c55c5csr7jmws 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_dfs_core_windows_net
  location: 'global'
  name: 'c55c5csr7jmws'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_edw_prod_eastus_001.id
    }
  }
}

resource privatelink_file_core_windows_net_c55c5csr7jmws 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  location: 'global'
  name: 'c55c5csr7jmws'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_edw_prod_eastus_001.id
    }
  }
}

resource privatelink_sql_azuresynapse_net_c55c5csr7jmws 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_sql_azuresynapse_net
  location: 'global'
  name: 'c55c5csr7jmws'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_edw_prod_eastus_001.id
    }
  }
}

resource privatelink_vaultcore_azure_net_c55c5csr7jmws 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_vaultcore_azure_net
  location: 'global'
  name: 'c55c5csr7jmws'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: vNet_edw_prod_eastus_001.id
    }
  }
}

resource pe_kv_edw_prod_eastus 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'pe-kv-edw-prod-eastus'
  properties: {
    customDnsConfigs: []
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'pe-kv-edw-prod-eastus',
          'pe-kv-edw-prod-eastus_44749c32-c341-4788-afd5-3e1890d02032'
        )
        name: 'pe-kv-edw-prod-eastus_44749c32-c341-4788-afd5-3e1890d02032'
        properties: {
          groupIds: [
            'vault'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            status: 'Approved'
          }
          privateLinkServiceId: kv_edw_prod_eastus_002.id
        }
      }
    ]
    subnet: {
      id: resourceId(
        'Microsoft.Network/virtualNetworks/subnets',
        'vNet-edw-prod-eastus-001',
        'sNet-edw-prod-eastus-001'
      )
    }
  }
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
}

resource pe_kv_edw_prod_eastus_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_kv_edw_prod_eastus
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-vaultcore_azure_net'
        properties: {
          privateDnsZoneId: privatelink_vaultcore_azure_net.id
        }
      }
    ]
  }
}

resource pe_pikeedwprodsynapsews_dedicated_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_pikeedwprodsynapsews_dedicated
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

resource pe_pikeedwprodsynapsews_dev_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_pikeedwprodsynapsews_dev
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

resource pe_pikeedwprodsynapsews_ondemand_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_pikeedwprodsynapsews_ondemand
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

resource pe_stblob_edw_prod_eastus_001_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_stblob_edw_prod_eastus_001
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

resource pe_stdfs_edw_prod_eastus_001_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_stdfs_edw_prod_eastus_001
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

resource pe_stfile_edw_prod_eastus_001_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: pe_stfile_edw_prod_eastus_001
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

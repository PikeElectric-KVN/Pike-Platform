// workloads/shared-services/prod/rg-monitoring/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-monitoring' (dd3b0df5-64b5-4957-91d9-460799751de0), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (5); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   3  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//   1  microsoft.insights/actionGroups properties.logicAppReceivers
//   1  microsoft.insights/actionGroups properties.webhookReceivers
//
// Curated out of the export (730 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   689  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource ag_vm_start_failure_webhook 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'ag-vm-start-failure-webhook'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: []
    enabled: true
    eventHubReceivers: []
    groupShortName: 'VM Webhook'
    itsmReceivers: []
    smsReceivers: []
    voiceReceivers: []
  }
}

resource NWTA_420e6b54_5d5f_41bb_aa88_4bfee1OL025D 'Microsoft.Insights/dataCollectionEndpoints@2024-03-11' = {
  location: 'eastus'
  name: 'NWTA-420e6b54-5d5f-41bb-aa88-4bfee1OL025D'
  properties: {
    configurationAccess: {}
    immutableId: 'dce-9b79baf1c4e34be393b981fb00bc4d5d'
    logsIngestion: {}
    metricsIngestion: {}
    networkAcls: {
      publicNetworkAccess: 'Enabled'
    }
  }
}

resource CLT_ExpressRoute_Peer_Down 'microsoft.insights/metricAlerts@2026-01-01' = {
  location: 'global'
  name: 'CLT ExpressRoute Peer Down'
  properties: {
    actions: []
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: [
            {
              name: 'Peer'
              operator: 'Include'
              values: [
                '*'
              ]
            }
          ]
          metricName: 'BgpAvailability'
          metricNamespace: 'Microsoft.Network/expressRouteCircuits'
          name: 'Metric1'
          operator: 'LessThan'
          skipMetricValidation: false
          threshold: json('100')
          timeAggregation: 'Average'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
    }
    enabled: true
    evaluationFrequency: 'PT1M'
    scopes: [
      '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/expressRouteCircuits/er-flex-clt4'
    ]
    severity: 2
    targetResourceRegion: 'eastus'
    targetResourceType: 'Microsoft.Network/expressRouteCircuits'
    windowSize: 'PT5M'
  }
}

resource RAL_ExpressRoute_Peer_Down 'microsoft.insights/metricAlerts@2026-01-01' = {
  location: 'global'
  name: 'RAL ExpressRoute Peer Down'
  properties: {
    actions: []
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: [
            {
              name: 'Peer'
              operator: 'Include'
              values: [
                '*'
              ]
            }
          ]
          metricName: 'BgpAvailability'
          metricNamespace: 'microsoft.network/expressroutecircuits'
          name: 'Metric1'
          operator: 'LessThan'
          threshold: json('100')
          timeAggregation: 'Average'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
    }
    enabled: true
    evaluationFrequency: 'PT1M'
    scopes: [
      '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/expressRouteCircuits/er-flex-atl3'
    ]
    severity: 2
    targetResourceRegion: 'eastus'
    targetResourceType: 'Microsoft.Network/expressRouteCircuits'
    windowSize: 'PT5M'
  }
}

resource law_sharedservices 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-sharedservices'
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
}

resource sasharedmonitoring 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'sasharedmonitoring'
  properties: {
    accessTier: 'Hot'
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

resource NetworkMonitoring_law_sharedservices 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'eastus'
  name: 'NetworkMonitoring(law-sharedservices)'
  plan: {
    name: 'NetworkMonitoring(law-sharedservices)'
    product: 'OMSGallery/NetworkMonitoring'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId(
        'Microsoft.OperationalInsights/workspaces/views',
        'law-sharedservices',
        'NetworkMonitoring(law-sharedservices)'
      )
    ]
    workspaceResourceId: law_sharedservices.id
  }
}

resource sasharedmonitoring_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sasharedmonitoring
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
    staticWebsite: {
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_sasharedmonitoring_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sasharedmonitoring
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

resource NWTA_420e6b54_5d5f_41bb_aa88_4bfee1f5cdc3A28N2O 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'NWTA-420e6b54-5d5f-41bb-aa88-4bfee1f5cdc3A28N2O'
  properties: {
    dataCollectionEndpointId: NWTA_420e6b54_5d5f_41bb_aa88_4bfee1OL025D.id
    dataFlows: [
      {
        destinations: [
          'law-sharedservices'
        ]
        streams: [
          'Microsoft-NTANetAnalytics'
          'Microsoft-NTATopologyDetails'
          'Microsoft-NTAIpDetails'
          'Microsoft-NTAInsights'
        ]
      }
    ]
    destinations: {
      logAnalytics: [
        {
          name: 'law-sharedservices'
          workspaceResourceId: law_sharedservices.id
        }
      ]
    }
  }
}

resource sasharedmonitoring_default_insights_logs_flowlogflowevent 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sasharedmonitoring_default
  name: 'insights-logs-flowlogflowevent'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sasharedmonitoring
  ]
}

resource sasharedmonitoring_default_vpnpacketcapture 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sasharedmonitoring_default
  name: 'vpnpacketcapture'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sasharedmonitoring
  ]
}

resource sasharedmonitoring_default_vpntroubleshooting 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sasharedmonitoring_default
  name: 'vpntroubleshooting'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sasharedmonitoring
  ]
}

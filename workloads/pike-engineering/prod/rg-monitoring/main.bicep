// workloads/pike-engineering/prod/rg-monitoring/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-monitoring' (6608dcae-39ef-4c90-9c34-6673f18bc746), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (739 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   13  app-insights-default: default smart-detection rules
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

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

resource Engineering_File_Sync_Server_Offline 'Microsoft.Insights/metricAlerts@2026-01-01' = {
  location: 'global'
  name: 'Engineering File Sync Server Offline'
  properties: {
    actions: [
      {
        actionGroupId: '/subscriptions/C034023E-30F9-4CC2-BB48-3E2DD650E85F/resourceGroups/rg-monitoring/providers/microsoft.insights/actionGroups/ag-email'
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
              name: 'ServerName'
              operator: 'Include'
              values: [
                '*'
              ]
            }
          ]
          metricName: 'StorageSyncServerHeartbeat'
          metricNamespace: 'microsoft.storagesync/storagesyncservices'
          name: 'Metric1'
          operator: 'LessThan'
          threshold: json('1')
          timeAggregation: 'Maximum'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
    }
    enabled: true
    evaluationFrequency: 'PT5M'
    scopes: [
      '/subscriptions/6608dcae-39ef-4c90-9c34-6673f18bc746/resourceGroups/rg-engineering-files/providers/Microsoft.StorageSync/storageSyncServices/afs-engineering'
    ]
    severity: 0
    targetResourceRegion: 'eastus'
    targetResourceType: 'Microsoft.StorageSync/storageSyncServices'
    windowSize: 'PT15M'
  }
}

resource Engineering_FPS_File_Sync_Server_Offline 'Microsoft.Insights/metricAlerts@2026-01-01' = {
  location: 'global'
  name: 'Engineering-FPS File Sync Server Offline'
  properties: {
    actions: [
      {
        actionGroupId: '/subscriptions/C034023E-30F9-4CC2-BB48-3E2DD650E85F/resourceGroups/rg-monitoring/providers/microsoft.insights/actionGroups/ag-email'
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
              name: 'ServerName'
              operator: 'Include'
              values: [
                '*'
              ]
            }
          ]
          metricName: 'StorageSyncServerHeartbeat'
          metricNamespace: 'microsoft.storagesync/storagesyncservices'
          name: 'Metric1'
          operator: 'LessThan'
          threshold: json('1')
          timeAggregation: 'Maximum'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
    }
    enabled: true
    evaluationFrequency: 'PT5M'
    scopes: [
      '/subscriptions/6608dcae-39ef-4c90-9c34-6673f18bc746/resourceGroups/rg-fps-fileshares/providers/Microsoft.StorageSync/storageSyncServices/afs-fps-fileshares'
    ]
    severity: 0
    targetResourceRegion: 'eastus'
    targetResourceType: 'Microsoft.StorageSync/storageSyncServices'
    windowSize: 'PT15M'
  }
}

resource law_engineering_prod 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-engineering-prod'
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
      name: 'PerGB2018'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource ai_ctt_quickbase_prod_tm 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'ai-ctt-quickbase-prod-tm'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: law_engineering_prod.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource failure_anomalies_ai_ctt_quickbase_prod_tm 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - ai-ctt-quickbase-prod-tm'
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
      ai_ctt_quickbase_prod_tm.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

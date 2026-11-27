// workloads/microsoft-azure-enterprise/prod/Pike-ApplicationInsights/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Pike-ApplicationInsights' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (4); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   2  microsoft.insights/actionGroups properties.logicAppReceivers
//   2  microsoft.insights/actionGroups properties.webhookReceivers
//
// Curated out of the export (39 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   39  app-insights-default: default smart-detection rules

resource Migration_AG1 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'Migration_AG1'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: []
    enabled: true
    eventHubReceivers: []
    groupShortName: 'Migrated1'
    itsmReceivers: []
    smsReceivers: []
    voiceReceivers: []
  }
}

resource Migration_AG2 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'Migration_AG2'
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
    groupShortName: 'Migrated2'
    itsmReceivers: []
    smsReceivers: []
    voiceReceivers: []
  }
}

resource AZUV_DMZWEBSTG_OracleWebServicesStg 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'AZUV-DMZWEBSTG-OracleWebServicesStg'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'RedField'
    IngestionMode: 'Disabled'
    Request_Source: 'StatusMonitor'
    RetentionInDays: 90
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource AZUV_DMZWEBSTG_PikeMobile 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'AZUV-DMZWEBSTG-PikeMobile'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'RedField'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'StatusMonitor'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/ai_azuv-dmzwebstg-pikemobile_9a69469b-cb97-4229-88b6-2d58e5f2d190_managed/providers/Microsoft.OperationalInsights/workspaces/managed-AZUV-DMZWEBSTG-PikeMobile-ws'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource staging_pikepeople_com 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'staging.pikepeople.com'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'RedField'
    IngestionMode: 'Disabled'
    Request_Source: 'StatusMonitor'
    RetentionInDays: 90
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource failure_anomalies_azuv_dmzwebstg_oraclewebservicesstg 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - azuv-dmzwebstg-oraclewebservicesstg'
  properties: {
    actionGroups: {
      groupIds: [
        Migration_AG1.id
        Migration_AG2.id
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      AZUV_DMZWEBSTG_OracleWebServicesStg.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/Pike-ApplicationInsights/providers/microsoft.insights/components/AZUV-DMZWEBSTG-OracleWebServicesStg': 'Resource'
  }
}

resource failure_anomalies_azuv_dmzwebstg_pikemobile 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - azuv-dmzwebstg-pikemobile'
  properties: {
    actionGroups: {
      groupIds: [
        Migration_AG1.id
        Migration_AG2.id
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      AZUV_DMZWEBSTG_PikeMobile.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/Pike-ApplicationInsights/providers/microsoft.insights/components/AZUV-DMZWEBSTG-PikeMobile': 'Resource'
  }
}

resource failure_anomalies_staging_pikepeople_com 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - staging.pikepeople.com'
  properties: {
    actionGroups: {
      groupIds: [
        Migration_AG1.id
        Migration_AG2.id
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      staging_pikepeople_com.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/Pike-ApplicationInsights/providers/microsoft.insights/components/staging.pikepeople.com': 'Resource'
  }
}

// workloads/microsoft-azure-enterprise/prod/AADLogs/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'AADLogs' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (4); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   2  microsoft.insights/actionGroups properties.logicAppReceivers
//   2  microsoft.insights/actionGroups properties.webhookReceivers
//
// Curated out of the export (726 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource breakglassalertaction 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'breakglassalertaction'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: [
      {
        emailAddress: 'rwitteman@pike.com'
        name: 'EmailRob_-EmailAction-'
        useCommonAlertSchema: true
      }
      {
        emailAddress: 'estanley@pike.com'
        name: 'EmailEnoch_-EmailAction-'
        useCommonAlertSchema: true
      }
    ]
    enabled: true
    eventHubReceivers: []
    groupShortName: 'BreakGlass'
    itsmReceivers: []
    smsReceivers: []
    voiceReceivers: []
  }
}

resource SvcAcctNotification 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'SvcAcctNotification'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: []
    enabled: true
    eventHubReceivers: []
    groupShortName: 'SvcAcctNotif'
    itsmReceivers: []
    smsReceivers: []
    voiceReceivers: []
  }
}

resource _4signonlogs 'microsoft.operationalinsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: '4signonlogs'
  properties: {
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
      legacy: 2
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

resource Break_Glass_Successful_Login 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'Break Glass Successful Login'
  properties: {
    actions: {
      actionGroups: [
        breakglassalertaction.id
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
          operator: 'GreaterThanOrEqual'
          query: 'SigninLogs\n| where UserId == \'b833753e-8ac2-4a59-bf68-a9c1b1a1ed10\' and ResultType == 0\n'
          threshold: json('1')
          timeAggregation: 'Count'
        }
      ]
    }
    displayName: 'Break Glass Successful Login'
    enabled: true
    evaluationFrequency: 'PT1M'
    scopes: [
      _4signonlogs.id
    ]
    severity: 0
    targetResourceTypes: [
      'microsoft.operationalinsights/workspaces'
    ]
    windowSize: 'PT1M'
  }
}

resource ServiceAccountLogin 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'ServiceAccountLogin'
  properties: {
    actions: {
      actionGroups: [
        SvcAcctNotification.id
      ]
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
          operator: 'Equal'
          query: 'SigninLogs \n | where OperationName == "Sign-in activity" \n | where UserDisplayName in ("svc_PowerContracting-PROD", "Pike-Dynamics")\n'
          threshold: json('1')
          timeAggregation: 'Count'
        }
      ]
    }
    description: 'A service account has been used to login.'
    displayName: 'ServiceAccountLogin'
    enabled: false
    evaluationFrequency: 'PT1M'
    scopes: [
      _4signonlogs.id
    ]
    severity: 4
    targetResourceTypes: [
      'microsoft.operationalinsights/workspaces'
    ]
    windowSize: 'PT5M'
  }
}

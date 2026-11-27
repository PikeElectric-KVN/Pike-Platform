// workloads/boomi/prod/rg-boomi-monitor-prod/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-boomi-monitor-prod' (4b0c63e7-71c0-469b-852c-6785c5c7b31e), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (726 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource dce_boomi_monitor_prod 'Microsoft.Insights/dataCollectionEndpoints@2024-03-11' = {
  location: 'eastus'
  name: 'dce-boomi-monitor-prod'
  properties: {
    configurationAccess: {}
    immutableId: 'dce-0f5eef7b8d934644b5bf044a03b85f2b'
    logsIngestion: {}
    metricsIngestion: {}
    networkAcls: {
      publicNetworkAccess: 'Enabled'
    }
  }
}

resource law_boomi_monitor_prod 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-boomi-monitor-prod'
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

resource dcr_boomi_monitor_prod_transform_errors 'microsoft.insights/metricalerts@2026-01-01' = {
  location: 'global'
  name: 'dcr-boomi-monitor-prod transform errors'
  properties: {
    actions: [
      {
        actionGroupId: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/it-eacc-prd/providers/Microsoft.Insights/actionGroups/email-rob'
        webHookProperties: {}
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: []
          metricName: 'TransformationErrors_Count'
          metricNamespace: 'microsoft.insights/datacollectionrules'
          name: 'Metric1'
          operator: 'GreaterThan'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.MultipleResourceMultipleMetricCriteria'
    }
    enabled: true
    evaluationFrequency: 'PT5M'
    scopes: [
      dcr_boomi_monitor_prod.id
    ]
    severity: 1
    targetResourceRegion: 'eastus'
    targetResourceType: 'Microsoft.Insights/dataCollectionRules'
    windowSize: 'PT5M'
  }
}

resource dcr_lawlogixactivity_prod_transform_errors 'microsoft.insights/metricalerts@2026-01-01' = {
  location: 'global'
  name: 'dcr-lawlogixactivity-prod transform errors'
  properties: {
    actions: [
      {
        actionGroupId: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/it-eacc-prd/providers/Microsoft.Insights/actionGroups/email-rob'
        webHookProperties: {}
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: []
          metricName: 'TransformationErrors_Count'
          metricNamespace: 'microsoft.insights/datacollectionrules'
          name: 'Metric1'
          operator: 'GreaterThan'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.MultipleResourceMultipleMetricCriteria'
    }
    enabled: true
    evaluationFrequency: 'PT5M'
    scopes: [
      dcr_LawlogixActivity_prod.id
    ]
    severity: 1
    targetResourceRegion: 'eastus'
    targetResourceType: 'Microsoft.Insights/dataCollectionRules'
    windowSize: 'PT5M'
  }
}

resource dcr_tyndaleeligibilityactivity_prod_transform_errors 'microsoft.insights/metricalerts@2026-01-01' = {
  location: 'global'
  name: 'dcr-tyndaleeligibilityactivity-prod transform errors'
  properties: {
    actions: [
      {
        actionGroupId: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/it-eacc-prd/providers/Microsoft.Insights/actionGroups/email-rob'
        webHookProperties: {}
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: []
          metricName: 'TransformationErrors_Count'
          metricNamespace: 'microsoft.insights/datacollectionrules'
          name: 'Metric1'
          operator: 'GreaterThan'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.MultipleResourceMultipleMetricCriteria'
    }
    enabled: true
    evaluationFrequency: 'PT5M'
    scopes: [
      dcr_TyndaleEligibilityActivity_prod.id
    ]
    severity: 1
    targetResourceRegion: 'eastus'
    targetResourceType: 'Microsoft.Insights/dataCollectionRules'
    windowSize: 'PT5M'
  }
}

resource law_boomi_monitor_prod_BoomiLogs_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_boomi_monitor_prod
  name: 'BoomiLogs_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 30
    schema: {
      columns: [
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          name: 'processName'
          type: 'string'
        }
        {
          name: 'executionId'
          type: 'string'
        }
        {
          name: 'environment'
          type: 'string'
        }
        {
          name: 'executionDate'
          type: 'datetime'
        }
        {
          name: 'category'
          type: 'string'
        }
        {
          name: 'errorMessage'
          type: 'string'
        }
      ]
      name: 'BoomiLogs_CL'
    }
    totalRetentionInDays: 30
  }
}

resource law_boomi_monitor_prod_LawlogixActivity_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_boomi_monitor_prod
  name: 'LawlogixActivity_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 30
    schema: {
      columns: [
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          name: 'dateProcessed'
          type: 'datetime'
        }
        {
          name: 'personNumber'
          type: 'int'
        }
        {
          name: 'firstName'
          type: 'string'
        }
        {
          name: 'lastName'
          type: 'string'
        }
        {
          name: 'email'
          type: 'string'
        }
        {
          name: 'legalEmployer'
          type: 'string'
        }
        {
          name: 'jobName'
          type: 'string'
        }
        {
          name: 'startDate'
          type: 'datetime'
        }
        {
          name: 'endDate'
          type: 'datetime'
        }
        {
          name: 'lawlogixResponse'
          type: 'string'
        }
        {
          name: 'boomiExecutionId'
          type: 'string'
        }
        {
          name: 'process'
          type: 'string'
        }
        {
          name: 'status'
          type: 'string'
        }
      ]
      name: 'LawlogixActivity_CL'
    }
    totalRetentionInDays: 30
  }
}

resource law_boomi_monitor_prod_TyndaleEligibilityActivity_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_boomi_monitor_prod
  name: 'TyndaleEligibilityActivity_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 30
    schema: {
      columns: [
        {
          name: 'TimeGenerated'
          type: 'datetime'
        }
        {
          name: 'employeeNumber'
          type: 'int'
        }
        {
          name: 'employeeName'
          type: 'string'
        }
        {
          name: 'employeeType'
          type: 'string'
        }
        {
          name: 'Email'
          type: 'string'
        }
        {
          name: 'allowanceExpirationDate'
          type: 'datetime'
        }
        {
          name: 'legalEmployer'
          type: 'string'
        }
        {
          name: 'frNewHireAmount'
          type: 'real'
        }
        {
          name: 'frRehireAmount'
          type: 'real'
        }
        {
          name: 'bRenewalAmount'
          type: 'real'
        }
        {
          name: 'brollOverAmount'
          type: 'real'
        }
        {
          name: 'frPayrollDeductionLimit'
          type: 'real'
        }
        {
          name: 'frRenewalAmount'
          type: 'real'
        }
        {
          name: 'frRollOverAmount'
          type: 'real'
        }
        {
          name: 'supervisor'
          type: 'string'
        }
        {
          name: 'recordType'
          type: 'string'
        }
        {
          name: 'status'
          type: 'string'
        }
        {
          name: 'lastOperation'
          type: 'string'
        }
        {
          name: 'dateUpdated'
          type: 'datetime'
        }
      ]
      name: 'TyndaleEligibilityActivity_CL'
    }
    totalRetentionInDays: 30
  }
}

resource dcr_boomi_monitor_prod 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'dcr-boomi-monitor-prod'
  properties: {
    dataCollectionEndpointId: dce_boomi_monitor_prod.id
    dataFlows: [
      {
        destinations: [
          'BoomiLogs_CL'
        ]
        outputStream: 'Custom-BoomiLogs_CL'
        streams: [
          'Custom-BoomiLogs_CL'
        ]
        transformKql: 'source | extend TimeGenerated = now()'
      }
    ]
    destinations: {
      logAnalytics: [
        {
          name: 'BoomiLogs_CL'
          workspaceResourceId: law_boomi_monitor_prod.id
        }
      ]
    }
    streamDeclarations: {
      'Custom-BoomiLogs_CL': {
        columns: [
          {
            name: 'TimeGenerated'
            type: 'datetime'
          }
          {
            name: 'processName'
            type: 'string'
          }
          {
            name: 'executionId'
            type: 'string'
          }
          {
            name: 'environment'
            type: 'string'
          }
          {
            name: 'executionDate'
            type: 'datetime'
          }
          {
            name: 'category'
            type: 'string'
          }
          {
            name: 'errorMessage'
            type: 'string'
          }
        ]
      }
    }
  }
}

resource dcr_LawlogixActivity_prod 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'dcr-LawlogixActivity-prod'
  properties: {
    dataCollectionEndpointId: dce_boomi_monitor_prod.id
    dataFlows: [
      {
        destinations: [
          'LawlogixActivity_CL'
        ]
        outputStream: 'Custom-LawlogixActivity_CL'
        streams: [
          'Custom-LawlogixActivity_CL'
        ]
        transformKql: 'source | extend TimeGenerated = now()'
      }
    ]
    destinations: {
      logAnalytics: [
        {
          name: 'LawlogixActivity_CL'
          workspaceResourceId: law_boomi_monitor_prod.id
        }
      ]
    }
    streamDeclarations: {
      'Custom-LawlogixActivity_CL': {
        columns: [
          {
            name: 'TimeGenerated'
            type: 'datetime'
          }
          {
            name: 'dateProcessed'
            type: 'datetime'
          }
          {
            name: 'personNumber'
            type: 'int'
          }
          {
            name: 'firstName'
            type: 'string'
          }
          {
            name: 'lastName'
            type: 'string'
          }
          {
            name: 'email'
            type: 'string'
          }
          {
            name: 'legalEmployer'
            type: 'string'
          }
          {
            name: 'jobName'
            type: 'string'
          }
          {
            name: 'startDate'
            type: 'datetime'
          }
          {
            name: 'endDate'
            type: 'datetime'
          }
          {
            name: 'lawlogixResponse'
            type: 'string'
          }
          {
            name: 'boomiExecutionId'
            type: 'string'
          }
          {
            name: 'process'
            type: 'string'
          }
          {
            name: 'status'
            type: 'string'
          }
        ]
      }
    }
  }
}

resource dcr_TyndaleEligibilityActivity_prod 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'dcr-TyndaleEligibilityActivity-prod'
  properties: {
    dataCollectionEndpointId: dce_boomi_monitor_prod.id
    dataFlows: [
      {
        destinations: [
          'TyndaleEligibilityActivity_CL'
        ]
        outputStream: 'Custom-TyndaleEligibilityActivity_CL'
        streams: [
          'Custom-TyndaleEligibilityActivity_CL'
        ]
        transformKql: 'source | extend TimeGenerated = now()'
      }
    ]
    destinations: {
      logAnalytics: [
        {
          name: 'TyndaleEligibilityActivity_CL'
          workspaceResourceId: law_boomi_monitor_prod.id
        }
      ]
    }
    streamDeclarations: {
      'Custom-TyndaleEligibilityActivity_CL': {
        columns: [
          {
            name: 'TimeGenerated'
            type: 'datetime'
          }
          {
            name: 'employeeNumber'
            type: 'int'
          }
          {
            name: 'employeeName'
            type: 'string'
          }
          {
            name: 'employeeType'
            type: 'string'
          }
          {
            name: 'Email'
            type: 'string'
          }
          {
            name: 'allowanceExpirationDate'
            type: 'datetime'
          }
          {
            name: 'legalEmployer'
            type: 'string'
          }
          {
            name: 'frNewHireAmount'
            type: 'real'
          }
          {
            name: 'frRehireAmount'
            type: 'real'
          }
          {
            name: 'bRenewalAmount'
            type: 'real'
          }
          {
            name: 'brollOverAmount'
            type: 'real'
          }
          {
            name: 'frPayrollDeductionLimit'
            type: 'real'
          }
          {
            name: 'frRenewalAmount'
            type: 'real'
          }
          {
            name: 'frRollOverAmount'
            type: 'real'
          }
          {
            name: 'supervisor'
            type: 'string'
          }
          {
            name: 'recordType'
            type: 'string'
          }
          {
            name: 'status'
            type: 'string'
          }
          {
            name: 'lastOperation'
            type: 'string'
          }
          {
            name: 'dateUpdated'
            type: 'datetime'
          }
        ]
      }
    }
  }
}

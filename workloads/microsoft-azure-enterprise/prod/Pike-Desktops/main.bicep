// workloads/microsoft-azure-enterprise/prod/Pike-Desktops/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Pike-Desktops' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (4); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   2  microsoft.insights/actionGroups properties.logicAppReceivers
//   2  microsoft.insights/actionGroups properties.webhookReceivers
//
// Curated out of the export (804 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   718  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   86  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource pike_desktops_AG_1 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'pike-desktops_AG_1'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: [
      {
        emailAddress: 'level2omsalerts@pike.com'
        name: 'email address 1'
        useCommonAlertSchema: false
      }
    ]
    enabled: true
    eventHubReceivers: []
    groupShortName: 'AG_1'
    itsmReceivers: []
    smsReceivers: []
    voiceReceivers: []
  }
}

resource pike_desktops_AG_2 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'pike-desktops_AG_2'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: [
      {
        emailAddress: 'cttemples@pike.com'
        name: 'email address 1'
        useCommonAlertSchema: false
      }
      {
        emailAddress: 'jmiller@pike.com'
        name: 'email address 2'
        useCommonAlertSchema: false
      }
      {
        emailAddress: 'jschmidt@pike.com'
        name: 'email address 3'
        useCommonAlertSchema: false
      }
      {
        emailAddress: 'mwilliams@pike.com'
        name: 'email address 4'
        useCommonAlertSchema: false
      }
      {
        emailAddress: 'soates@pike.com'
        name: 'email address 5'
        useCommonAlertSchema: false
      }
    ]
    enabled: true
    eventHubReceivers: []
    groupShortName: 'AG_2'
    itsmReceivers: []
    smsReceivers: []
    voiceReceivers: []
  }
}

resource pike_desktops 'microsoft.operationalinsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'pike-desktops'
  properties: {
    features: {
      legacy: 2
      searchVersion: 1
    }
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
    retentionInDays: 30
    sku: {
      name: 'standard'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource pike_desktops_EnterpriseTelemetry 'Microsoft.OperationalInsights/workspaces/linkedservices@2025-07-01' = {
  parent: pike_desktops
  location: 'eastus'
  name: 'EnterpriseTelemetry'
  properties: {
    provisioningState: 'Succeeded'
    resourceId: 'EnterpriseTelemetryResource'
    resourceMetadata: '<EnterpriseTelemetryMetadata xmlns:i="http://www.w3.org/2001/XMLSchema-instance" xmlns="http://schemas.datacontract.org/2004/07/Microsoft.ManagementServices.Analytics.CommonLibrary.EnterpriseTelemetryLibrary.Contracts">\r\n  <SubscriptionTypes xmlns:d2p1="http://schemas.microsoft.com/2003/10/Serialization/Arrays">\r\n    <d2p1:string>WaaSUpdateInsights</d2p1:string>\r\n  </SubscriptionTypes>\r\n  <commercialIdList xmlns:d2p1="http://schemas.microsoft.com/2003/10/Serialization/Arrays">\r\n    <d2p1:guid>b22c2133-d61c-4982-b7c1-7132bd01ea21</d2p1:guid>\r\n  </commercialIdList>\r\n</EnterpriseTelemetryMetadata>'
  }
}

resource AgentHealthAssessment_pike_desktops 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'AgentHealthAssessment(pike-desktops)'
  plan: {
    name: 'AgentHealthAssessment(pike-desktops)'
    product: 'OMSGallery/AgentHealthAssessment'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId(
        'microsoft.operationalinsights/workspaces/views',
        'pike-desktops',
        'AgentHealthAssessment(pike-desktops)'
      )
    ]
    workspaceResourceId: pike_desktops.id
  }
}

resource AlertManagement_pike_desktops 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'AlertManagement(pike-desktops)'
  plan: {
    name: 'AlertManagement(pike-desktops)'
    product: 'OMSGallery/AlertManagement'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-desktops', 'AlertManagement(pike-desktops)')
    ]
    workspaceResourceId: pike_desktops.id
  }
}

resource AntiMalware_pike_desktops 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'AntiMalware(pike-desktops)'
  plan: {
    name: 'AntiMalware(pike-desktops)'
    product: 'OMSGallery/AntiMalware'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-desktops', 'AntiMalware(pike-desktops)')
    ]
    workspaceResourceId: pike_desktops.id
  }
}

resource Office365_pike_desktops 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'Office365(pike-desktops)'
  plan: {
    name: 'Office365(pike-desktops)'
    product: 'OMSGallery/Office365'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-desktops', 'Office365(pike-desktops)')
    ]
    workspaceResourceId: pike_desktops.id
  }
}

resource SecurityCenterFree_pike_desktops 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'SecurityCenterFree(pike-desktops)'
  plan: {
    name: 'SecurityCenterFree(pike-desktops)'
    product: 'OMSGallery/SecurityCenterFree'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: []
    workspaceResourceId: pike_desktops.id
  }
}

resource SurfaceHub_pike_desktops 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'SurfaceHub(pike-desktops)'
  plan: {
    name: 'SurfaceHub(pike-desktops)'
    product: 'OMSGallery/SurfaceHub'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-desktops', 'SurfaceHub(pike-desktops)')
    ]
    workspaceResourceId: pike_desktops.id
  }
}

resource WaaSUpdateInsights_pike_desktops 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'WaaSUpdateInsights(pike-desktops)'
  plan: {
    name: 'WaaSUpdateInsights(pike-desktops)'
    product: 'OMSGallery/WaaSUpdateInsights'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-desktops', 'WaaSUpdateInsights(pike-desktops)')
    ]
    workbookTemplates: [
      {
        id: {
          public: 'https://ucworkbooks.blob.core.windows.net/workbooktemplates/SafeguardHolds.workbook'
        }
        source: 'url'
      }
    ]
    workspaceResourceId: pike_desktops.id
  }
}

resource pike_desktops_56fb1e91_2544_4cf5_b8e7_dfcae61a2487_6018e4f5_1a5e_4750_b7b4_367c305e6cf1_10ffac50_7788_40c4_b9dc_c16c9ee58788 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'pike-desktops|56fb1e91-2544-4cf5-b8e7-dfcae61a2487|6018e4f5-1a5e-4750-b7b4-367c305e6cf1|10ffac50-7788-40c4-b9dc-c16c9ee58788'
  properties: {
    actions: {
      actionGroups: [
        pike_desktops_AG_1.id
      ]
    }
    criteria: {
      allOf: [
        {
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'Event | where EventID == 7 and EventLevel == 1 | summarize AggregatedValue = count() by Computer\r\n// Oql: Type=Event EventID=7 AND EventLevel=1 | measure count() by  Computer'
          threshold: json('5')
          timeAggregation: 'Count'
        }
      ]
    }
    description: 'PC\'s reporting bad blocks'
    displayName: 'PC\'s reporting bad blocks'
    enabled: true
    evaluationFrequency: 'PT12H'
    scopes: [
      pike_desktops.id
    ]
    severity: 0
    windowSize: 'P1D'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-desktops/providers/Microsoft.OperationalInsights/workspaces/pike-desktops': 'Resource'
  }
}

resource pike_desktops_8674cf84_fab9_46ae_8112_c70f11720b91_a395e1aa_6835_4003_b11b_ea5b0af2b860_b5dd1b7f_bd6f_4b02_90d4_93fc7559be94 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'pike-desktops|8674cf84-fab9-46ae-8112-c70f11720b91|a395e1aa-6835-4003-b11b-ea5b0af2b860|b5dd1b7f-bd6f-4b02-90d4-93fc7559be94'
  properties: {
    actions: {
      actionGroups: [
        pike_desktops_AG_2.id
      ]
    }
    criteria: {
      allOf: [
        {
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'Event\n| where EventID == 24635 and EventLevel == 1\n\n'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    description: 'Bitlocker PCRs did not match'
    displayName: 'Bitlocker PCRs did not match'
    enabled: true
    evaluationFrequency: 'P1D'
    scopes: [
      pike_desktops.id
    ]
    severity: 0
    windowSize: 'P1D'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-desktops/providers/Microsoft.OperationalInsights/workspaces/pike-desktops': 'Resource'
  }
}

resource pike_desktops_bf89df01_5b6b_4f27_a662_a9e9d373f334_6c70b73e_ca12_4874_a802_3accf0da2c70_ebda3a5d_ea7a_4705_aeda_a5646889de9c 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'pike-desktops|bf89df01-5b6b-4f27-a662-a9e9d373f334|6c70b73e-ca12-4874-a802-3accf0da2c70|ebda3a5d-ea7a-4705-aeda-a5646889de9c'
  properties: {
    actions: {
      actionGroups: [
        pike_desktops_AG_2.id
      ]
    }
    criteria: {
      allOf: [
        {
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'Event\n| where EventID == 24636 and EventLevel == 1\n'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    description: 'BitLocker-Driver Event 24636    “Failed to get Bitlocker Key"'
    displayName: 'Failed to get Bitlocker Key'
    enabled: true
    evaluationFrequency: 'P1D'
    scopes: [
      pike_desktops.id
    ]
    severity: 0
    windowSize: 'P1D'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-desktops/providers/Microsoft.OperationalInsights/workspaces/pike-desktops': 'Resource'
  }
}

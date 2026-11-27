// workloads/pike-edw/prod/DefaultResourceGroup-EUS/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'DefaultResourceGroup-EUS' (47e828b0-eef6-4f8d-a8df-1078c92062ec), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (738 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   699  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource defaultworkspace_47e828b0_eef6_4f8d_a8df_1078c92062ec_eus 'microsoft.operationalinsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'defaultworkspace-47e828b0-eef6-4f8d-a8df-1078c92062ec-eus'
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
      name: 'standalone'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource MSVMI_DefaultWorkspace_47e828b0_eef6_4f8d_a8df_1078c92062ec_EUS 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'MSVMI-DefaultWorkspace-47e828b0-eef6-4f8d-a8df-1078c92062ec-EUS'
  properties: {
    dataFlows: [
      {
        destinations: [
          'VMInsightsPerf-Logs-Dest'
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
          name: 'VMInsightsPerfCounters'
          samplingFrequencyInSeconds: 60
          streams: [
            'Microsoft-InsightsMetrics'
          ]
        }
      ]
    }
    description: 'Data collection rule for VM Insights.'
    destinations: {
      logAnalytics: [
        {
          name: 'VMInsightsPerf-Logs-Dest'
          workspaceResourceId: defaultworkspace_47e828b0_eef6_4f8d_a8df_1078c92062ec_eus.id
        }
      ]
    }
  }
}

resource SecurityCenterFree_DefaultWorkspace_47e828b0_eef6_4f8d_a8df_1078c92062ec_EUS 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'SecurityCenterFree(DefaultWorkspace-47e828b0-eef6-4f8d-a8df-1078c92062ec-EUS)'
  plan: {
    name: 'SecurityCenterFree(defaultworkspace-47e828b0-eef6-4f8d-a8df-1078c92062ec-eus)'
    product: 'OMSGallery/SecurityCenterFree'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: []
    workspaceResourceId: defaultworkspace_47e828b0_eef6_4f8d_a8df_1078c92062ec_eus.id
  }
}

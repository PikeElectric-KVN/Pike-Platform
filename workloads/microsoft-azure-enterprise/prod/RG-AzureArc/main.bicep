// workloads/microsoft-azure-enterprise/prod/RG-AzureArc/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'RG-AzureArc' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (726 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource sqlbpa_la_sqlassess_ql01_dev_206033_dce 'Microsoft.Insights/dataCollectionEndpoints@2024-03-11' = {
  location: 'eastus'
  name: 'sqlbpa-la-sqlassess-ql01-dev-206033-dce'
  properties: {
    configurationAccess: {}
    immutableId: 'dce-7dbd3a0dc2684b31b4dacfb24362689a'
    logsIngestion: {}
    networkAcls: {
      publicNetworkAccess: 'Enabled'
    }
  }
}

resource sqlbpa_la_sqlassess_tlsqldev_497192_dce 'Microsoft.Insights/dataCollectionEndpoints@2024-03-11' = {
  location: 'eastus'
  name: 'sqlbpa-la-sqlassess-tlsqldev-497192-dce'
  properties: {
    configurationAccess: {}
    immutableId: 'dce-b680857438b64644be33b31b399451fa'
    logsIngestion: {}
    networkAcls: {
      publicNetworkAccess: 'Enabled'
    }
  }
}

resource la_sqlassessment 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'la-sqlassessment'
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

resource la_sqlassessment_SqlAssessment_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: la_sqlassessment
  name: 'SqlAssessment_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 30
    schema: {
      columns: [
        {
          name: 'TimeGenerated'
          type: 'DateTime'
        }
        {
          name: 'RawData'
          type: 'String'
        }
      ]
      name: 'SqlAssessment_CL'
    }
    totalRetentionInDays: 30
  }
}

resource sqlbpa_la_sqlassess_ql01_dev_206033_dcr 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'sqlbpa-la-sqlassess-ql01-dev-206033-dcr'
  properties: {
    dataCollectionEndpointId: sqlbpa_la_sqlassess_ql01_dev_206033_dce.id
    dataFlows: [
      {
        destinations: [
          'la-sqlassessment'
        ]
        outputStream: 'Custom-SqlAssessment_CL'
        streams: [
          'Custom-SqlAssessment_CL'
        ]
        transformKql: 'source'
      }
    ]
    dataSources: {
      logFiles: [
        {
          filePatterns: [
            'C:\\Windows\\System32\\config\\systemprofile\\AppData\\Local\\Microsoft SQL Server Extension Agent\\Assessment\\*.csv'
          ]
          format: 'text'
          name: 'SqlAssessment_CL'
          settings: {
            text: {
              recordStartTimestampFormat: 'ISO 8601'
            }
          }
          streams: [
            'Custom-SqlAssessment_CL'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'la-sqlassessment'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'la-sqlassessment'
          )
        }
      ]
    }
    streamDeclarations: {
      'Custom-SqlAssessment_CL': {
        columns: [
          {
            name: 'TimeGenerated'
            type: 'datetime'
          }
          {
            name: 'RawData'
            type: 'string'
          }
        ]
      }
    }
  }
}

resource sqlbpa_la_sqlassess_tlsqldev_497192_dcr 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'sqlbpa-la-sqlassess-tlsqldev-497192-dcr'
  properties: {
    dataCollectionEndpointId: sqlbpa_la_sqlassess_tlsqldev_497192_dce.id
    dataFlows: [
      {
        destinations: [
          'la-sqlassessment'
        ]
        outputStream: 'Custom-SqlAssessment_CL'
        streams: [
          'Custom-SqlAssessment_CL'
        ]
        transformKql: 'source'
      }
    ]
    dataSources: {
      logFiles: [
        {
          filePatterns: [
            'C:\\Windows\\System32\\config\\systemprofile\\AppData\\Local\\Microsoft SQL Server Extension Agent\\Assessment\\*.csv'
          ]
          format: 'text'
          name: 'SqlAssessment_CL'
          settings: {
            text: {
              recordStartTimestampFormat: 'ISO 8601'
            }
          }
          streams: [
            'Custom-SqlAssessment_CL'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'la-sqlassessment'
          workspaceResourceId: resourceId(
            subscription().subscriptionId,
            resourceGroup().name,
            'Microsoft.OperationalInsights/workspaces',
            'la-sqlassessment'
          )
        }
      ]
    }
    streamDeclarations: {
      'Custom-SqlAssessment_CL': {
        columns: [
          {
            name: 'TimeGenerated'
            type: 'datetime'
          }
          {
            name: 'RawData'
            type: 'string'
          }
        ]
      }
    }
  }
}

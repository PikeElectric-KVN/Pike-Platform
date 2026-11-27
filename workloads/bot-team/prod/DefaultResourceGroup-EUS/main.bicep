// workloads/bot-team/prod/DefaultResourceGroup-EUS/main.bicep
// DRAFT scaffolded 2026-09-29 by ci/units/scaffold-adoption.sh from an export of
// resource group 'DefaultResourceGroup-EUS' (b8e6a398-8a21-45ae-9737-bb7754600385), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (726 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource DefaultWorkspace_b8e6a398_8a21_45ae_9737_bb7754600385_EUS 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'DefaultWorkspace-b8e6a398-8a21-45ae-9737-bb7754600385-EUS'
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

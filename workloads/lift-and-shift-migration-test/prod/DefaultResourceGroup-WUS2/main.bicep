// workloads/lift-and-shift-migration-test/prod/DefaultResourceGroup-WUS2/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'DefaultResourceGroup-WUS2' (0c8fbed1-5596-4c39-a2ad-22051644875d), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (726 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource DefaultWorkspace_0c8fbed1_5596_4c39_a2ad_22051644875d_WUS2 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'westus2'
  name: 'DefaultWorkspace-0c8fbed1-5596-4c39-a2ad-22051644875d-WUS2'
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

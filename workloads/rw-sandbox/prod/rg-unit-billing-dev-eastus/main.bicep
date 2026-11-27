// workloads/rw-sandbox/prod/rg-unit-billing-dev-eastus/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-unit-billing-dev-eastus' (51d269a4-7274-4e65-8229-91b4e11a3d40), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (726 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource law_unit_billing_dev_eastus 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-unit-billing-dev-eastus'
  properties: {
    features: {
      disableLocalAuth: true
      enableLogAccessUsingOnlyResourcePermissions: false
      legacy: 0
      searchVersion: 1
    }
    forceCmkForQuery: true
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

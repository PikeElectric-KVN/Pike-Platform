// workloads/joel-schrock-sandbox/nonprod/DefaultResourceGroup-SCUS/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'DefaultResourceGroup-SCUS' (0bd53422-507a-4055-a1a3-d9a7aeef4815), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (725 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   686  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource DefaultWorkspace_0bd53422_507a_4055_a1a3_d9a7aeef4815_SCUS 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'southcentralus'
  name: 'DefaultWorkspace-0bd53422-507a-4055-a1a3-d9a7aeef4815-SCUS'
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

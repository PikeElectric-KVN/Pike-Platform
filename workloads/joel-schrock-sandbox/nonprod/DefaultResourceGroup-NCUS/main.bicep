// workloads/joel-schrock-sandbox/nonprod/DefaultResourceGroup-NCUS/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'DefaultResourceGroup-NCUS' (0bd53422-507a-4055-a1a3-d9a7aeef4815), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (726 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource DefaultWorkspace_0bd53422_507a_4055_a1a3_d9a7aeef4815_NCUS 'Microsoft.OperationalInsights/workspaces@2026-03-01' = {
  location: 'northcentralus'
  name: 'DefaultWorkspace-0bd53422-507a-4055-a1a3-d9a7aeef4815-NCUS'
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

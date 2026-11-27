// workloads/boomi/nonprod/LogAnalyticsDefaultResources/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'LogAnalyticsDefaultResources' (9c51737c-bcce-419c-9ccf-16b638b322d6), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource DefaultQueryPack 'microsoft.operationalInsights/querypacks@2025-07-01' = {
  location: 'eastus'
  name: 'DefaultQueryPack'
  properties: {}
}

resource DefaultQueryPack_c90aa775_4d60_47ea_a7f3_037e7f337e69 'microsoft.operationalInsights/querypacks/queries@2025-07-01' = {
  parent: DefaultQueryPack
  name: 'c90aa775-4d60-47ea-a7f3-037e7f337e69'
  properties: {
    body: 'BoomiLogs_CL \r\n| where environment contains "On-Premise Production"\r\n| summarize TotalErrors = count() by processName\r\n| render piechart   '
    displayName: 'Boomi Process Error Pie Graph'
    related: {
      categories: [
        'applications'
      ]
      resourceTypes: [
        'microsoft.operationalinsights/workspaces'
      ]
    }
    tags: {
      labels: []
    }
  }
}

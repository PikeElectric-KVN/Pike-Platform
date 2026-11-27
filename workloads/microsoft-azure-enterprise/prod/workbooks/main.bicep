// workloads/microsoft-azure-enterprise/prod/workbooks/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'workbooks' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource decbfb05_bf9a_4e1c_9639_dcdeb178e0eb 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: 'decbfb05-bf9a-4e1c-9639-dcdeb178e0eb'
  properties: {
    category: 'workbook'
    displayName: 'Orphan Resources'
    serializedData: null
    sourceId: 'azure monitor'
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Orphan Resources'
  }
}

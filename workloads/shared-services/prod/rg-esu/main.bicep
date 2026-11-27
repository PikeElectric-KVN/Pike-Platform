// workloads/shared-services/prod/rg-esu/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-esu' (dd3b0df5-64b5-4957-91d9-460799751de0), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource arc_esu 'Microsoft.HybridCompute/licenses@2025-02-19-preview' = {
  location: 'eastus'
  name: 'arc-esu'
  properties: {
    licenseDetails: {
      edition: 'Standard'
      processors: 8
      state: 'Deactivated'
      target: 'Windows Server 2012'
      type: 'vCore'
    }
    licenseType: 'ESU'
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
}

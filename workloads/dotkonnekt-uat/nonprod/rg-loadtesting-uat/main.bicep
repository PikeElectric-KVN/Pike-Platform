// workloads/dotkonnekt-uat/nonprod/rg-loadtesting-uat/main.bicep
// DRAFT scaffolded 2026-09-29 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-loadtesting-uat' (b833e15a-2a8a-4df5-94f0-742be7aa9af8), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource alt_jha_uat 'Microsoft.LoadTestService/loadtests@2024-12-01-preview' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'alt-jha-uat'
  properties: {}
}

// workloads/edw/prod/rg-edw-ai-fc/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-edw-ai-fc' (a8d4d386-7352-4ada-adfc-fb15f69403e6), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource fcuedwaimodelling 'Microsoft.Fabric/capacities@2023-11-01' = {
  location: 'North Central US'
  name: 'fcuedwaimodelling'
  properties: {
    administration: {
      members: [
        'NKothakapu@pike.com'
        'SKatta-adm@pike.com'
      ]
    }
  }
  sku: {
    name: 'F64'
    tier: 'Fabric'
  }
  tags: {
    'used by': 'edw team for ai models'
  }
}

// workloads/microsoft-azure-enterprise/prod/DynamicsBilling/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'DynamicsBilling' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource DynamicsBillingPolicy 'Microsoft.PowerPlatform/accounts@2020-10-30-preview' = {
  location: 'UnitedStates'
  name: 'DynamicsBillingPolicy'
  properties: {}
}

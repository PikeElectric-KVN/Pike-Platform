// workloads/it-infrastructure/prod/defaultresourcegroup-eus/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'defaultresourcegroup-eus' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource defaultazuremonitorworkspace_eus 'microsoft.monitor/accounts@2025-10-03' = {
  location: 'eastus'
  name: 'defaultazuremonitorworkspace-eus'
  properties: {
    metrics: {
      enableAccessUsingResourcePermissions: true
    }
    publicNetworkAccess: 'Enabled'
  }
}

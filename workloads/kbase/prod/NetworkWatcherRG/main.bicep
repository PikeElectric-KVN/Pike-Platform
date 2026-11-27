// workloads/kbase/prod/NetworkWatcherRG/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'NetworkWatcherRG' (8c69e00c-4740-43c1-9e42-a8f10d8802b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource NetworkWatcher_eastus2 'Microsoft.Network/networkWatchers@2025-07-01' = {
  location: 'eastus2'
  name: 'NetworkWatcher_eastus2'
  properties: {}
}

// workloads/electriccode/prod/NetworkWatcherRG/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'NetworkWatcherRG' (7e8ce1e2-5b16-4b88-b2b4-b81f7712ee5f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource NetworkWatcher_eastus 'Microsoft.Network/networkWatchers@2025-07-01' = {
  location: 'eastus'
  name: 'NetworkWatcher_eastus'
  properties: {}
}

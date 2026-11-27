// workloads/lift-and-shift-migration-test/prod/NetworkWatcherRG/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'NetworkWatcherRG' (0c8fbed1-5596-4c39-a2ad-22051644875d), in mode: adoption. Exports are a starting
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

resource NetworkWatcher_westus 'Microsoft.Network/networkWatchers@2025-07-01' = {
  location: 'westus'
  name: 'NetworkWatcher_westus'
  properties: {}
}

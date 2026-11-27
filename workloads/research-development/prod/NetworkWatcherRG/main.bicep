// workloads/research-development/prod/NetworkWatcherRG/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'NetworkWatcherRG' (2fa45aec-148d-4cf7-b03e-5447c5a84162), in mode: adoption. Exports are a starting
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

resource NetworkWatcher_eastus2 'Microsoft.Network/networkWatchers@2025-07-01' = {
  location: 'eastus2'
  name: 'NetworkWatcher_eastus2'
  properties: {}
}

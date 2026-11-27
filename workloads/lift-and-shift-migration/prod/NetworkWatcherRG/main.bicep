// workloads/lift-and-shift-migration/prod/NetworkWatcherRG/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'NetworkWatcherRG' (84bebef4-e2e3-4326-9391-19dff7a96fe2), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource NetworkWatcher_centralus 'Microsoft.Network/networkWatchers@2025-07-01' = {
  location: 'centralus'
  name: 'NetworkWatcher_centralus'
  properties: {}
}

resource NetworkWatcher_eastus 'Microsoft.Network/networkWatchers@2025-07-01' = {
  location: 'eastus'
  name: 'NetworkWatcher_eastus'
  properties: {}
}

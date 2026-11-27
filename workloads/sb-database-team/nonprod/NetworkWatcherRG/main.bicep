// workloads/sb-database-team/nonprod/NetworkWatcherRG/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'NetworkWatcherRG' (b9ac9bb4-1cae-41c6-abff-3429a5b6c563), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource NetworkWatcher_westus2 'Microsoft.Network/networkWatchers@2025-07-01' = {
  location: 'westus2'
  name: 'NetworkWatcher_westus2'
  properties: {}
}

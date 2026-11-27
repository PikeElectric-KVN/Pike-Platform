// workloads/it-infrastructure/prod/NetworkWatcherRG/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'NetworkWatcherRG' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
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

resource NetworkWatcher_eastus_avd_infra_6_1 'Microsoft.Network/networkWatchers/packetCaptures@2025-07-01' = {
  parent: NetworkWatcher_eastus
  name: 'avd-infra-6_1'
  properties: {
    bytesToCapturePerPacket: 0
    filters: [
      {
        protocol: 'Any'
      }
    ]
    scope: {
      exclude: []
      include: []
    }
    storageLocation: {
      storageId: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-intuneapps/providers/Microsoft.Storage/storageAccounts/intunebuiltapplications'
      storagePath: 'https://intunebuiltapplications.blob.core.windows.net/network-watcher-logs/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourcegroups/rg-infra-avd-hosts-eastus/providers/microsoft.compute/virtualmachines/avd-infra-6/2025/04/07/packetcapture_14_25_26_496.cap'
    }
    target: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-avd-hosts-eastus/providers/Microsoft.Compute/virtualMachines/avd-infra-6'
    targetType: 'AzureVM'
    timeLimitInSeconds: 18000
    totalBytesPerSession: 1073741824
  }
}

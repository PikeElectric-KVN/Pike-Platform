// workloads/microsoft-azure-enterprise/prod/NetworkWatcherRG/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'NetworkWatcherRG' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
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

resource NetworkWatcher_eastus_Microsoft_NetworkDevelopmentNSG_DMZ_DEV 'Microsoft.Network/networkWatchers/flowLogs@2025-07-01' = {
  parent: NetworkWatcher_eastus
  location: 'eastus'
  name: 'Microsoft.NetworkDevelopmentNSG-DMZ-DEV'
  properties: {
    enabled: true
    flowAnalyticsConfiguration: {
      networkWatcherFlowAnalyticsConfiguration: {
        enabled: true
        trafficAnalyticsInterval: 60
        workspaceId: '29cb94ef-58fc-4f13-8031-0410df003b4f'
        workspaceRegion: 'eastus'
        workspaceResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/pike-servers/providers/microsoft.operationalinsights/workspaces/pike-servers'
      }
    }
    format: {
      type: 'JSON'
      version: 1
    }
    retentionPolicy: {
      days: 2
      enabled: true
    }
    storageId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Development/providers/Microsoft.Storage/storageAccounts/sadevstddiag'
    targetResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Development/providers/Microsoft.Network/networkSecurityGroups/NSG-DMZ-DEV'
  }
}

resource NetworkWatcher_eastus_Pike_Network_pike_network_group_flowlog 'Microsoft.Network/networkWatchers/flowLogs@2025-07-01' = {
  parent: NetworkWatcher_eastus
  location: 'eastus'
  name: 'Pike-Network-pike-network-group-flowlog'
  properties: {
    enabled: true
    flowAnalyticsConfiguration: {
      networkWatcherFlowAnalyticsConfiguration: {
        enabled: true
        trafficAnalyticsInterval: 10
        workspaceId: '420e6b54-5d5f-41bb-aa88-4bfee1f5cdc3'
        workspaceRegion: 'eastus'
        workspaceResourceId: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourcegroups/rg-monitoring/providers/microsoft.operationalinsights/workspaces/law-sharedservices'
      }
    }
    format: {
      type: 'JSON'
      version: 2
    }
    retentionPolicy: {
      days: 7
      enabled: true
    }
    storageId: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-monitoring/providers/Microsoft.Storage/storageAccounts/sasharedmonitoring'
    targetResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network'
  }
}

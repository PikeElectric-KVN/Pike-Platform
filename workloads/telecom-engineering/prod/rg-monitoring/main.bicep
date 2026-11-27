// workloads/telecom-engineering/prod/rg-monitoring/main.bicep
// DRAFT scaffolded 2026-09-29 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-monitoring' (2d029d7a-47af-4a21-a27e-a7d916b17207), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource telecom_file_sync_server_offline 'microsoft.insights/metricalerts@2026-01-01' = {
  location: 'global'
  name: 'telecom file sync server offline'
  properties: {
    actions: [
      {
        actionGroupId: '/subscriptions/C034023E-30F9-4CC2-BB48-3E2DD650E85F/resourceGroups/rg-monitoring/providers/microsoft.insights/actionGroups/ag-email'
        webHookProperties: {}
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: [
            {
              name: 'ServerName'
              operator: 'Include'
              values: [
                '*'
              ]
            }
          ]
          metricName: 'StorageSyncServerHeartbeat'
          metricNamespace: 'microsoft.storagesync/storagesyncservices'
          name: 'Metric1'
          operator: 'LessThan'
          threshold: json('1')
          timeAggregation: 'Maximum'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
    }
    enabled: true
    evaluationFrequency: 'PT5M'
    scopes: [
      '/subscriptions/2d029d7a-47af-4a21-a27e-a7d916b17207/resourceGroups/rg-telecom-files/providers/Microsoft.StorageSync/storageSyncServices/afs-telecom'
    ]
    severity: 0
    targetResourceRegion: 'eastus'
    targetResourceType: 'Microsoft.StorageSync/storageSyncServices'
    windowSize: 'PT15M'
  }
}

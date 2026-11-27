// workloads/it-infrastructure/prod/rg-arc-sql/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-arc-sql' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource MSVMI_eastus_dcv_intlsql 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'MSVMI-eastus-dcv-intlsql'
  properties: {
    dataFlows: [
      {
        destinations: [
          'vmInsightworkspace'
        ]
        streams: [
          'Microsoft-InsightsMetrics'
        ]
      }
    ]
    dataSources: {
      performanceCounters: [
        {
          counterSpecifiers: [
            '\\VmInsights\\DetailedMetrics'
          ]
          name: 'Microsoft-InsightsMetrics'
          samplingFrequencyInSeconds: 60
          streams: [
            'Microsoft-InsightsMetrics'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'vmInsightworkspace'
          workspaceResourceId: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourcegroups/rg-dns-backups/providers/microsoft.operationalinsights/workspaces/law-dns-backups'
        }
      ]
    }
  }
}

resource MSVMOtel_eastus_dcv_intlsql 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'MSVMOtel-eastus-dcv-intlsql'
  properties: {
    dataFlows: [
      {
        destinations: [
          'MonitoringAccountDestination'
        ]
        streams: [
          'Microsoft-OtelPerfMetrics'
        ]
      }
    ]
    dataSources: {
      performanceCountersOTel: [
        {
          counterSpecifiers: [
            'system.filesystem.usage'
            'system.disk.io'
            'system.disk.operation_time'
            'system.disk.operations'
            'system.memory.usage'
            'system.network.io'
            'system.cpu.time'
            'system.network.dropped'
            'system.network.errors'
            'system.uptime'
          ]
          name: 'OtelDataSource'
          samplingFrequencyInSeconds: 60
          streams: [
            'Microsoft-OtelPerfMetrics'
          ]
        }
      ]
    }
    destinations: {
      monitoringAccounts: [
        {
          accountResourceId: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourcegroups/defaultresourcegroup-eus/providers/microsoft.monitor/accounts/defaultazuremonitorworkspace-eus'
          name: 'MonitoringAccountDestination'
        }
      ]
    }
  }
}

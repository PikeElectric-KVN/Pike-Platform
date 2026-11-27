// workloads/pike-edw/nonprod/pikeadfmonitor/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'pikeadfmonitor' (92131074-5bf6-47e5-bd01-73b0ec091748), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (13 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   13  app-insights-default: default smart-detection rules

resource pikeadfmonitor 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus2'
  name: 'pikeadfmonitor'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'Bluefield'
    IngestionMode: 'Disabled'
    Request_Source: 'rest'
    RetentionInDays: 90
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource failure_anomalies_pikeadfmonitor 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - pikeadfmonitor'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/pikeedwdev/providers/microsoft.insights/actiongroups/application insights smart detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      pikeadfmonitor.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

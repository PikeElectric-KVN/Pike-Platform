// workloads/business-apps/nonprod/rg-monitoring-dev/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-monitoring-dev' (55eb9f42-4a67-4017-a010-8930460a44f8), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (727 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   688  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource law_businessapps_dev_eastus 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-businessapps-dev-eastus'
  properties: {
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
      legacy: 0
      searchVersion: 1
    }
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
    retentionInDays: 30
    sku: {
      name: 'PerGB2018'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource SQLAuditing_law_businessapps_dev_eastus 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'eastus'
  name: 'SQLAuditing[law-businessapps-dev-eastus]'
  plan: {
    name: 'SQLAuditing[law-businessapps-dev-eastus]'
    product: 'SQLAuditing'
    promotionCode: ''
    publisher: 'Microsoft'
    version: '1.0'
  }
  properties: {
    containedResources: [
      resourceId('Microsoft.OperationalInsights/workspaces/views', 'law-businessapps-dev-eastus', 'SQLSecurityInsights')
      resourceId(
        'Microsoft.OperationalInsights/workspaces/views',
        'law-businessapps-dev-eastus',
        'SQLAccessToSensitiveData'
      )
    ]
    referencedResources: []
    workspaceResourceId: law_businessapps_dev_eastus.id
  }
}

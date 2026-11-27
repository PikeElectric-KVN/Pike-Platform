// workloads/pike-edw/nonprod/DefaultResourceGroup-EUS2/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'DefaultResourceGroup-EUS2' (92131074-5bf6-47e5-bd01-73b0ec091748), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (737 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   698  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource defaultworkspace_92131074_5bf6_47e5_bd01_73b0ec091748_eus2 'microsoft.operationalinsights/workspaces@2025-07-01' = {
  location: 'eastus2'
  name: 'defaultworkspace-92131074-5bf6-47e5-bd01-73b0ec091748-eus2'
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
      name: 'standalone'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource SecurityCenterFree_DefaultWorkspace_92131074_5bf6_47e5_bd01_73b0ec091748_EUS2 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US 2'
  name: 'SecurityCenterFree(DefaultWorkspace-92131074-5bf6-47e5-bd01-73b0ec091748-EUS2)'
  plan: {
    name: 'SecurityCenterFree(defaultworkspace-92131074-5bf6-47e5-bd01-73b0ec091748-eus2)'
    product: 'OMSGallery/SecurityCenterFree'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: []
    workspaceResourceId: defaultworkspace_92131074_5bf6_47e5_bd01_73b0ec091748_eus2.id
  }
}

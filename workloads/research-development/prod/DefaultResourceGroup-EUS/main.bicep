// workloads/research-development/prod/DefaultResourceGroup-EUS/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'DefaultResourceGroup-EUS' (2fa45aec-148d-4cf7-b03e-5447c5a84162), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (738 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   699  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource defaultworkspace_2fa45aec_148d_4cf7_b03e_5447c5a84162_eus 'microsoft.operationalinsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'defaultworkspace-2fa45aec-148d-4cf7-b03e-5447c5a84162-eus'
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

resource SecurityCenterFree_DefaultWorkspace_2fa45aec_148d_4cf7_b03e_5447c5a84162_EUS 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'SecurityCenterFree(DefaultWorkspace-2fa45aec-148d-4cf7-b03e-5447c5a84162-EUS)'
  plan: {
    name: 'SecurityCenterFree(defaultworkspace-2fa45aec-148d-4cf7-b03e-5447c5a84162-eus)'
    product: 'OMSGallery/SecurityCenterFree'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: []
    workspaceResourceId: defaultworkspace_2fa45aec_148d_4cf7_b03e_5447c5a84162_eus.id
  }
}

// workloads/it-security-redcanary/prod/rg-entralogs-redcanary/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-entralogs-redcanary' (be6cf8cf-73ec-4f39-ac4f-c8f79e1d1180), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (726 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

param namespaces_rc_azure_log_ingest_eastus_externalid string
param workspaces_law_entraid_redcanary_name string

resource workspaces_law_entraid_redcanary_name_resource 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: workspaces_law_entraid_redcanary_name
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
      name: 'pergb2018'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource workspaces_law_entraid_redcanary_name_RC_MSFT_Entra_ID_Data_Export 'Microsoft.OperationalInsights/workspaces/dataexports@2025-07-01' = {
  parent: workspaces_law_entraid_redcanary_name_resource
  location: 'eastus'
  name: 'RC-MSFT-Entra-ID-Data-Export'
  properties: {
    createdDate: '2024-08-29T13:36:37.5666542Z'
    dataExportId: '7ed96070-f83b-496b-9f6e-5a279b3930ae'
    destination: {
      metaData: {
        eventHubName: 'e95a82205'
      }
      resourceId: namespaces_rc_azure_log_ingest_eastus_externalid
    }
    enable: true
    lastModifiedDate: '2024-08-29T13:36:37.5666542Z'
    tableNames: [
      'AADManagedIdentitySignInLogs'
      'AADServicePrincipalRiskEvents'
      'AADServicePrincipalSignInLogs'
      'AADUserRiskEvents'
      'ADFSSignInLogs'
      'AuditLogs'
      'SigninLogs'
    ]
  }
}

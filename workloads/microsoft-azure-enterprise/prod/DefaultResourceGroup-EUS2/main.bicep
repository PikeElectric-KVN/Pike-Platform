// workloads/microsoft-azure-enterprise/prod/DefaultResourceGroup-EUS2/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'DefaultResourceGroup-EUS2' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (749 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   692  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   57  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//
// Hand-fixed after the what-if gate (2026-10-05): both OMS Gallery solutions
// (ChangeTracking, Updates) below are missing `properties.configurations`,
// which az group export silently omits. Confirmed live via `az resource
// show` before adding -- the default scope config, not a custom value.

resource workspace_eb16d29c_9293_4d25_aaaa_6e0544a038a2_eus2 'microsoft.operationalinsights/workspaces@2025-07-01' = {
  location: 'eastus2'
  name: 'workspace-eb16d29c-9293-4d25-aaaa-6e0544a038a2-eus2'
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

resource workspace_eb16d29c_9293_4d25_aaaa_6e0544a038a2_eus2_Automation 'Microsoft.OperationalInsights/workspaces/linkedservices@2025-07-01' = {
  parent: workspace_eb16d29c_9293_4d25_aaaa_6e0544a038a2_eus2
  location: 'eastus2'
  name: 'Automation'
  properties: {
    provisioningState: 'Succeeded'
    resourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/RG-AzureCore/providers/Microsoft.Automation/automationAccounts/AzureAutomationAccount'
  }
}

resource ChangeTracking_Workspace_eb16d29c_9293_4d25_aaaa_6e0544a038a2_EUS2 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US 2'
  name: 'ChangeTracking(Workspace-eb16d29c-9293-4d25-aaaa-6e0544a038a2-EUS2)'
  plan: {
    name: 'ChangeTracking(workspace-eb16d29c-9293-4d25-aaaa-6e0544a038a2-eus2)'
    product: 'OMSGallery/ChangeTracking'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    // Not returned by az group export; confirmed live via `az resource show`
    // (2026-10-05) before adding. Default scope config, not custom targeting.
    configurations: [
      {
        name: 'SolutionTargeting'
        value: 'MicrosoftDefaultScopeConfig-ChangeTracking'
      }
    ]
    containedResources: [
      resourceId(
        'microsoft.operationalinsights/workspaces/views',
        'workspace-eb16d29c-9293-4d25-aaaa-6e0544a038a2-eus2',
        'ChangeTracking(Workspace-eb16d29c-9293-4d25-aaaa-6e0544a038a2-EUS2)'
      )
    ]
    workspaceResourceId: workspace_eb16d29c_9293_4d25_aaaa_6e0544a038a2_eus2.id
  }
}

resource Updates_Workspace_eb16d29c_9293_4d25_aaaa_6e0544a038a2_EUS2 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US 2'
  name: 'Updates(Workspace-eb16d29c-9293-4d25-aaaa-6e0544a038a2-EUS2)'
  plan: {
    name: 'Updates(workspace-eb16d29c-9293-4d25-aaaa-6e0544a038a2-eus2)'
    product: 'OMSGallery/Updates'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    // Not returned by az group export; confirmed live via `az resource show`
    // (2026-10-05) before adding. Default scope config, not custom targeting.
    configurations: [
      {
        name: 'SolutionTargeting'
        value: 'MicrosoftDefaultScopeConfig-Updates'
      }
    ]
    containedResources: [
      resourceId(
        'microsoft.operationalinsights/workspaces/views',
        'workspace-eb16d29c-9293-4d25-aaaa-6e0544a038a2-eus2',
        'Updates(Workspace-eb16d29c-9293-4d25-aaaa-6e0544a038a2-EUS2)'
      )
    ]
    workspaceResourceId: workspace_eb16d29c_9293_4d25_aaaa_6e0544a038a2_eus2.id
  }
}

// workloads/microsoft-azure-enterprise/prod/DefaultResourceGroup-EUS/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'DefaultResourceGroup-EUS' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (738 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   699  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource defaultworkspace_b0581a21_6e46_4017_b0f1_3530d11b35b3_eus 'microsoft.operationalinsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'defaultworkspace-b0581a21-6e46-4017-b0f1-3530d11b35b3-eus'
  properties: {
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
      legacy: 2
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

resource defaultworkspace_b0581a21_6e46_4017_b0f1_3530d11b35b3_eus_ContainerNodeInventory_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: defaultworkspace_b0581a21_6e46_4017_b0f1_3530d11b35b3_eus
  name: 'ContainerNodeInventory_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 30
    schema: {
      columns: [
        {
          displayName: 'ClassName_s'
          name: 'ClassName_s'
          type: 'string'
        }
        {
          displayName: 'InstanceID_g'
          name: 'InstanceID_g'
          type: 'guid'
        }
        {
          displayName: 'DockerVersion_s'
          name: 'DockerVersion_s'
          type: 'string'
        }
        {
          displayName: 'OperatingSystem_s'
          name: 'OperatingSystem_s'
          type: 'string'
        }
        {
          displayName: 'Volume_s'
          name: 'Volume_s'
          type: 'string'
        }
        {
          displayName: 'Network_s'
          name: 'Network_s'
          type: 'string'
        }
        {
          displayName: 'NodeRole_s'
          name: 'NodeRole_s'
          type: 'string'
        }
        {
          displayName: 'OrchestratorType_s'
          name: 'OrchestratorType_s'
          type: 'string'
        }
      ]
      displayName: 'ContainerNodeInventory_CL'
      name: 'ContainerNodeInventory_CL'
    }
    totalRetentionInDays: 30
  }
}

resource defaultworkspace_b0581a21_6e46_4017_b0f1_3530d11b35b3_eus_KubeEvents_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: defaultworkspace_b0581a21_6e46_4017_b0f1_3530d11b35b3_eus
  name: 'KubeEvents_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 30
    schema: {
      columns: [
        {
          displayName: 'ObjectKind_s'
          name: 'ObjectKind_s'
          type: 'string'
        }
        {
          displayName: 'Namespace_s'
          name: 'Namespace_s'
          type: 'string'
        }
        {
          displayName: 'Name_s'
          name: 'Name_s'
          type: 'string'
        }
        {
          displayName: 'Reason_s'
          name: 'Reason_s'
          type: 'string'
        }
        {
          displayName: 'Message'
          name: 'Message'
          type: 'string'
        }
        {
          displayName: 'Type_s'
          name: 'Type_s'
          type: 'string'
        }
        {
          displayName: 'TimeGenerated_s'
          name: 'TimeGenerated_s'
          type: 'string'
        }
        {
          displayName: 'SourceComponent_s'
          name: 'SourceComponent_s'
          type: 'string'
        }
        {
          displayName: 'FirstSeen_s'
          name: 'FirstSeen_s'
          type: 'string'
        }
        {
          displayName: 'LastSeen_s'
          name: 'LastSeen_s'
          type: 'string'
        }
        {
          displayName: 'Count_s'
          name: 'Count_s'
          type: 'string'
        }
        {
          displayName: 'ClusterName_s'
          name: 'ClusterName_s'
          type: 'string'
        }
      ]
      displayName: 'KubeEvents_CL'
      name: 'KubeEvents_CL'
    }
    totalRetentionInDays: 30
  }
}

resource defaultworkspace_b0581a21_6e46_4017_b0f1_3530d11b35b3_eus_KubePodInventory_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: defaultworkspace_b0581a21_6e46_4017_b0f1_3530d11b35b3_eus
  name: 'KubePodInventory_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 30
    schema: {
      columns: [
        {
          displayName: 'Name_s'
          name: 'Name_s'
          type: 'string'
        }
        {
          displayName: 'PodUid_s'
          name: 'PodUid_s'
          type: 'string'
        }
        {
          displayName: 'PodLabel_s'
          name: 'PodLabel_s'
          type: 'string'
        }
        {
          displayName: 'Namespace_s'
          name: 'Namespace_s'
          type: 'string'
        }
        {
          displayName: 'PodCreationTimeStamp_s'
          name: 'PodCreationTimeStamp_s'
          type: 'string'
        }
        {
          displayName: 'PodStatus_s'
          name: 'PodStatus_s'
          type: 'string'
        }
        {
          displayName: 'PodIp_s'
          name: 'PodIp_s'
          type: 'string'
        }
        {
          displayName: 'ClusterName_s'
          name: 'ClusterName_s'
          type: 'string'
        }
      ]
      displayName: 'KubePodInventory_CL'
      name: 'KubePodInventory_CL'
    }
    totalRetentionInDays: 30
  }
}

resource SecurityCenterFree_DefaultWorkspace_b0581a21_6e46_4017_b0f1_3530d11b35b3_EUS 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'eastus'
  name: 'SecurityCenterFree(DefaultWorkspace-b0581a21-6e46-4017-b0f1-3530d11b35b3-EUS)'
  plan: {
    name: 'SecurityCenterFree(defaultworkspace-b0581a21-6e46-4017-b0f1-3530d11b35b3-eus)'
    product: 'OMSGallery/SecurityCenterFree'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: []
    workspaceResourceId: defaultworkspace_b0581a21_6e46_4017_b0f1_3530d11b35b3_eus.id
  }
}

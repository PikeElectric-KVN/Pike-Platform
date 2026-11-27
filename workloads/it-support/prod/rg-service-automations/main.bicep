// workloads/it-support/prod/rg-service-automations/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-service-automations' (27d60492-3256-4ab4-af18-a31162bd787a), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (752 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   25  automation-builtin-package: a module Azure ships with a runtime environment (PowerShell-5.1 and friends arrive with Azure, Azure.Storage, AuditPolicyDsc and ~50 more). The export writes them with an empty contentLink, which carries no configuration and can never match live -- and deploying an empty contentLink is worse than useless, because it describes a module with no content. A module somebody uploaded has a real contentLink uri and is kept, which is what this condition turns on
//   688  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource aa_service_automations 'Microsoft.Automation/automationAccounts@2024-10-23' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'aa-service-automations'
  properties: {
    disableLocalAuth: false
    encryption: {
      identity: {}
      keySource: 'Microsoft.Automation'
    }
    publicNetworkAccess: true
    sku: {
      name: 'Basic'
    }
  }
}

resource law_service_automations 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-service-automations'
  properties: {
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
      legacy: 0
      searchVersion: 1
    }
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
    retentionInDays: 365
    sku: {
      name: 'pergb2018'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource aa_service_automations_RW_PSGraph 'Microsoft.Automation/automationAccounts/certificates@2024-10-23' = {
  parent: aa_service_automations
  name: 'RW-PSGraph'
  properties: {
    base64Value: null
    isExportable: false
    thumbprint: 'FBD961E2D79F9B421A3B825C8A2D28B0B6F2F60D'
  }
}

resource aa_service_automations_ServiceDeskEmail 'Microsoft.Automation/automationAccounts/certificates@2024-10-23' = {
  parent: aa_service_automations
  name: 'ServiceDeskEmail'
  properties: {
    base64Value: null
    isExportable: false
    thumbprint: '0D527F9914A6FC015F09EA84EE4640E00BAA6D64'
  }
}

resource aa_service_automations_Azure 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: aa_service_automations
  name: 'Azure'
  properties: {
    fieldDefinitions: {
      AutomationCertificateName: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
      SubscriptionID: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
    }
    isGlobal: true
  }
}

resource aa_service_automations_AzureClassicCertificate 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: aa_service_automations
  name: 'AzureClassicCertificate'
  properties: {
    fieldDefinitions: {
      CertificateAssetName: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
      SubscriptionId: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
      SubscriptionName: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
    }
    isGlobal: true
  }
}

resource aa_service_automations_AzureServicePrincipal 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: aa_service_automations
  name: 'AzureServicePrincipal'
  properties: {
    fieldDefinitions: {
      ApplicationId: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
      CertificateThumbprint: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
      SubscriptionId: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
      TenantId: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
    }
    isGlobal: true
  }
}

resource aa_service_automations_rodc 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: aa_service_automations
  name: 'rodc'
  properties: {
    credential: {}
  }
}

resource aa_service_automations_0a903eff_b136_47c5_86bb_f1b54f9eccd8 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: aa_service_automations
  name: '0a903eff-b136-47c5-86bb-f1b54f9eccd8'
  properties: {
    runOn: 'rodc'
    runbook: {
      name: 'Coordinator'
    }
    schedule: {
      name: 'Daily'
    }
  }
}

resource aa_service_automations_AuditPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'AuditPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Accounts 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Accounts'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Advisor 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Advisor'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Aks 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Aks'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_AnalysisServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.AnalysisServices'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_ApiManagement 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.ApiManagement'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_App 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.App'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_AppConfiguration 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.AppConfiguration'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_ApplicationInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.ApplicationInsights'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_ArcResourceBridge 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.ArcResourceBridge'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Attestation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Attestation'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Automanage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Automanage'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Automation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Automation'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Batch 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Batch'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Billing 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Billing'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Cdn 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Cdn'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_CloudService 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.CloudService'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_CognitiveServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.CognitiveServices'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Compute 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Compute'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_ConfidentialLedger 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.ConfidentialLedger'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_ContainerInstance 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.ContainerInstance'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_ContainerRegistry 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.ContainerRegistry'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_CosmosDB 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.CosmosDB'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_DataBoxEdge 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.DataBoxEdge'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Databricks 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Databricks'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_DataFactory 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.DataFactory'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_DataLakeAnalytics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.DataLakeAnalytics'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_DataLakeStore 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.DataLakeStore'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_DataProtection 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.DataProtection'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_DataShare 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.DataShare'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_DeploymentManager 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.DeploymentManager'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_DesktopVirtualization 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.DesktopVirtualization'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_DevCenter 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.DevCenter'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_DevTestLabs 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.DevTestLabs'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Dns 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Dns'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_EventGrid 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.EventGrid'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_EventHub 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.EventHub'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_FrontDoor 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.FrontDoor'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Functions 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Functions'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_HDInsight 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.HDInsight'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_HealthcareApis 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.HealthcareApis'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_IotHub 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.IotHub'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_KeyVault 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.KeyVault'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Kusto 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Kusto'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_LoadTesting 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.LoadTesting'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_LogicApp 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.LogicApp'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_MachineLearning 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.MachineLearning'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_MachineLearningServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.MachineLearningServices'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Maintenance 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Maintenance'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_ManagedServiceIdentity 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.ManagedServiceIdentity'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_ManagedServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.ManagedServices'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_MarketplaceOrdering 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.MarketplaceOrdering'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Media 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Media'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Migrate 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Migrate'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Monitor 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Monitor'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_MySql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.MySql'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Network 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Network'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_NetworkCloud 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.NetworkCloud'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_NotificationHubs 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.NotificationHubs'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_OperationalInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.OperationalInsights'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_PolicyInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.PolicyInsights'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_PostgreSql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.PostgreSql'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_PowerBIEmbedded 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.PowerBIEmbedded'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_PrivateDns 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.PrivateDns'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_RecoveryServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.RecoveryServices'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_RedisCache 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.RedisCache'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_RedisEnterpriseCache 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.RedisEnterpriseCache'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Relay 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Relay'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_ResourceMover 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.ResourceMover'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Resources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Resources'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Security 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Security'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_SecurityInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.SecurityInsights'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_ServiceBus 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.ServiceBus'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_ServiceFabric 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.ServiceFabric'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_SignalR 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.SignalR'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Sql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Sql'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_SqlVirtualMachine 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.SqlVirtualMachine'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_StackHCI 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.StackHCI'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Storage'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_StorageMover 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.StorageMover'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_StorageSync 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.StorageSync'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_StreamAnalytics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.StreamAnalytics'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Support 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Support'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Synapse 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Synapse'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_TrafficManager 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.TrafficManager'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Az_Websites 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Az.Websites'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_modules_aa_service_automations_Azure 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Azure'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Azure_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Azure.Storage'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_AzureRM_Automation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'AzureRM.Automation'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_AzureRM_Compute 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'AzureRM.Compute'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_AzureRM_Profile 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'AzureRM.Profile'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_AzureRM_Resources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'AzureRM.Resources'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_AzureRM_Sql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'AzureRM.Sql'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_AzureRM_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'AzureRM.Storage'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_ComputerManagementDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'ComputerManagementDsc'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_GPRegistryPolicyParser 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'GPRegistryPolicyParser'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Microsoft_PowerShell_Core 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Microsoft.PowerShell.Core'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Microsoft_PowerShell_Diagnostics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Microsoft.PowerShell.Diagnostics'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Microsoft_PowerShell_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Microsoft.PowerShell.Management'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Microsoft_PowerShell_Security 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Microsoft.PowerShell.Security'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Microsoft_PowerShell_Utility 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Microsoft.PowerShell.Utility'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Microsoft_WSMan_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Microsoft.WSMan.Management'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_Orchestrator_AssetManagement_Cmdlets 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Orchestrator.AssetManagement.Cmdlets'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_PSDscResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'PSDscResources'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_SecurityPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'SecurityPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_StateConfigCompositeResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'StateConfigCompositeResources'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_xDSCDomainjoin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'xDSCDomainjoin'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_xPowerShellExecutionPolicy 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'xPowerShellExecutionPolicy'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_xRemoteDesktopAdmin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: aa_service_automations
  name: 'xRemoteDesktopAdmin'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Accounts 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Accounts'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Advisor 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Advisor'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Aks 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Aks'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_AnalysisServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.AnalysisServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_ApiManagement 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.ApiManagement'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_App 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.App'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_AppConfiguration 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.AppConfiguration'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_ApplicationInsights 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.ApplicationInsights'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_ArcResourceBridge 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.ArcResourceBridge'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Attestation 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Attestation'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Automanage 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Automanage'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Automation 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Automation'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Batch 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Batch'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Billing 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Billing'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Cdn 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Cdn'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_CloudService 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.CloudService'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_CognitiveServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.CognitiveServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Compute 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Compute'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_ConfidentialLedger 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.ConfidentialLedger'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_ContainerInstance 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.ContainerInstance'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_ContainerRegistry 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.ContainerRegistry'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_CosmosDB 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.CosmosDB'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_DataBoxEdge 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.DataBoxEdge'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Databricks 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Databricks'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_DataFactory 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.DataFactory'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_DataLakeAnalytics 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.DataLakeAnalytics'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_DataLakeStore 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.DataLakeStore'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_DataProtection 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.DataProtection'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_DataShare 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.DataShare'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_DeploymentManager 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.DeploymentManager'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_DesktopVirtualization 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.DesktopVirtualization'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_DevCenter 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.DevCenter'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_DevTestLabs 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.DevTestLabs'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Dns 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Dns'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_EventGrid 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.EventGrid'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_EventHub 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.EventHub'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_FrontDoor 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.FrontDoor'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Functions 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Functions'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_HDInsight 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.HDInsight'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_HealthcareApis 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.HealthcareApis'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_IotHub 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.IotHub'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_KeyVault 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.KeyVault'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Kusto 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Kusto'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_LoadTesting 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.LoadTesting'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_LogicApp 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.LogicApp'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_MachineLearning 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.MachineLearning'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_MachineLearningServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.MachineLearningServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Maintenance 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Maintenance'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_ManagedServiceIdentity 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.ManagedServiceIdentity'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_ManagedServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.ManagedServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_MarketplaceOrdering 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.MarketplaceOrdering'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Media 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Media'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Migrate 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Migrate'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Monitor 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Monitor'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_MySql 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.MySql'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Network 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Network'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_NetworkCloud 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.NetworkCloud'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_NotificationHubs 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.NotificationHubs'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_OperationalInsights 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.OperationalInsights'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_PolicyInsights 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.PolicyInsights'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_PostgreSql 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.PostgreSql'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_PowerBIEmbedded 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.PowerBIEmbedded'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_PrivateDns 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.PrivateDns'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_RecoveryServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.RecoveryServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_RedisCache 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.RedisCache'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_RedisEnterpriseCache 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.RedisEnterpriseCache'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Relay 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Relay'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_ResourceMover 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.ResourceMover'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Resources 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Resources'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Security 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Security'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_SecurityInsights 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.SecurityInsights'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_ServiceBus 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.ServiceBus'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_ServiceFabric 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.ServiceFabric'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_SignalR 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.SignalR'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Sql 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Sql'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_SqlVirtualMachine 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.SqlVirtualMachine'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_StackHCI 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.StackHCI'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Storage 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Storage'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_StorageMover 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.StorageMover'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_StorageSync 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.StorageSync'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_StreamAnalytics 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.StreamAnalytics'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Support 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Support'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Synapse 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Synapse'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_TrafficManager 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.TrafficManager'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_aa_service_automations_Az_Websites 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: aa_service_automations
  name: 'Az.Websites'
  properties: {
    contentLink: {}
  }
}

resource aa_service_automations_ContractorExpiration 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: aa_service_automations
  location: 'eastus'
  name: 'ContractorExpiration'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource aa_service_automations_Coordinator 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: aa_service_automations
  location: 'eastus'
  name: 'Coordinator'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource aa_service_automations_GetEmailBody 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: aa_service_automations
  location: 'eastus'
  name: 'GetEmailBody'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource aa_service_automations_SendEmail 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: aa_service_automations
  location: 'eastus'
  name: 'SendEmail'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource aa_service_automations_VerifyPrerequisites 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: aa_service_automations
  location: 'eastus'
  name: 'VerifyPrerequisites'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource aa_service_automations_PowerShell_5_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: aa_service_automations
  location: 'eastus'
  name: 'PowerShell-5.1'
  properties: {
    defaultPackages: {
      az: '11.2.0'
    }
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: PowerShell & Runtime version: 5.1. It automatically populates Packages defined for PowerShell 5.1 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'PowerShell'
      version: '5.1'
    }
  }
}

resource aa_service_automations_PowerShell_7_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: aa_service_automations
  location: 'eastus'
  name: 'PowerShell-7.1'
  properties: {
    defaultPackages: {
      az: '8.0.0'
    }
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: PowerShell & Runtime version: 7.1. It automatically populates Packages defined for PowerShell 7.1 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'PowerShell'
      version: '7.1'
    }
  }
}

resource aa_service_automations_PowerShell_7_2 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: aa_service_automations
  location: 'eastus'
  name: 'PowerShell-7.2'
  properties: {
    defaultPackages: {
      az: '11.2.0'
      'azure cli': '2.56.0'
    }
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: PowerShell & Runtime version: 7.2. It automatically populates Packages defined for PowerShell 7.2 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'PowerShell'
      version: '7.2'
    }
  }
}

resource aa_service_automations_Python_2_7 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: aa_service_automations
  location: 'eastus'
  name: 'Python-2.7'
  properties: {
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: Python & Runtime version: 2.7. It automatically populates Packages defined for Python 2.7 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'Python'
      version: '2.7'
    }
  }
}

resource aa_service_automations_Python_3_10 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: aa_service_automations
  location: 'eastus'
  name: 'Python-3.10'
  properties: {
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: Python & Runtime version: 3.10. It automatically populates Packages defined for Python 3.10 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'Python'
      version: '3.10'
    }
  }
}

resource aa_service_automations_Python_3_8 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: aa_service_automations
  location: 'eastus'
  name: 'Python-3.8'
  properties: {
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: Python & Runtime version: 3.8. It automatically populates Packages defined for Python 3.8 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'Python'
      version: '3.8'
    }
  }
}

resource aa_service_automations_Daily 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Daily'
  properties: {
    expiryTime: '9999-12-31T18:59:00-05:00'
    frequency: 'Day'
    interval: 1
    startTime: '2024-12-08T08:00:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource aa_service_automations_Daily_Test 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: aa_service_automations
  name: 'Daily - Test'
  properties: {
    expiryTime: '2025-12-07T13:35:00-05:00'
    frequency: 'Day'
    interval: 1
    startTime: '2024-12-05T08:00:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource aa_service_automations_github 'Microsoft.Automation/automationAccounts/sourceControls@2024-10-23' = {
  parent: aa_service_automations
  name: 'github'
  properties: {
    autoSync: true
    branch: 'main'
    folderPath: '/src'
    publishRunbook: true
    repoUrl: 'https://github.com/PikeElectric/azure-aa-service-automations.git'
    sourceType: 'GitHub'
  }
}

resource aa_service_automations_MailTo 'Microsoft.Automation/automationAccounts/variables@2024-10-23' = {
  parent: aa_service_automations
  name: 'MailTo'
  properties: {
    isEncrypted: false
    value: '"rwitteman@pike.com"'
  }
}

resource aa_service_automations_aa_service_automations_github_webhook 'Microsoft.Automation/automationAccounts/webhooks@2024-10-23' = {
  parent: aa_service_automations
  name: 'aa-service-automations_github_webhook'
  properties: {
    expiryTime: '2025-12-03T15:52:54.4367685+00:00'
    isEnabled: true
    parameters: {
      AutomationAccountName: 'aa-service-automations'
      AzureEnvironmentName: 'AzureCloud'
      ResourceGroupName: 'rg-service-automations'
      SourceControlAccountId: 'c958b45d-99f1-40c1-847a-86067b51d60c'
      SourceControlName: 'github'
      SubscriptionId: '27d60492-3256-4ab4-af18-a31162bd787a'
    }
    runbook: {
      name: 'Process-SourceControlWebhook'
    }
  }
}

resource Contractor_Expiration_Email_Problem 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  kind: 'LogAlert'
  location: 'eastus'
  name: 'Contractor Expiration Email Problem'
  properties: {
    actions: {
      actionGroups: [
        '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourcegroups/it-eacc-prd/providers/microsoft.insights/actiongroups/email-rob'
      ]
      actionProperties: {}
      customProperties: {}
    }
    autoMitigate: false
    criteria: {
      allOf: [
        {
          dimensions: []
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'AzureDiagnostics\n| where ResultDescription has_any (\'error\',\'failed\')\n\n'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    displayName: 'Contractor Expiration Email Problem'
    enabled: true
    evaluationFrequency: 'PT5M'
    scopes: [
      aa_service_automations.id
    ]
    severity: 1
    targetResourceTypes: [
      'Microsoft.Automation/automationAccounts'
    ]
    windowSize: 'PT5M'
  }
}

resource Contractor_Expiration_Job_Failed 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  kind: 'LogAlert'
  location: 'eastus'
  name: 'Contractor Expiration Job Failed'
  properties: {
    actions: {
      actionGroups: [
        '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourcegroups/it-eacc-prd/providers/microsoft.insights/actiongroups/email-rob'
      ]
      actionProperties: {}
      customProperties: {}
    }
    autoMitigate: true
    criteria: {
      allOf: [
        {
          dimensions: []
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'AzureDiagnostics\n| where ResultType == "Failed"\n'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    displayName: 'Contractor Expiration Job Failed'
    enabled: true
    evaluationFrequency: 'PT5M'
    scopes: [
      aa_service_automations.id
    ]
    severity: 0
    targetResourceTypes: [
      'Microsoft.Automation/automationAccounts'
    ]
    windowSize: 'PT5M'
  }
}

resource aa_service_automations_rodc_f4231e02_3bc1_4b4d_bd7c_33ab9c46cd0d 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: aa_service_automations_rodc
  name: 'f4231e02-3bc1-4b4d-bd7c-33ab9c46cd0d'
  properties: {
    vmResourceId: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-arc-domaincontrollers/providers/Microsoft.HybridCompute/machines/DCV-DC01'
  }
  dependsOn: [
    aa_service_automations
  ]
}

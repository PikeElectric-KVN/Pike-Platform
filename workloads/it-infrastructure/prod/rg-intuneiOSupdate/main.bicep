// workloads/it-infrastructure/prod/rg-intuneiOSupdate/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-intuneiOSupdate' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (54 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   54  automation-builtin-package: a module Azure ships with a runtime environment (PowerShell-5.1 and friends arrive with Azure, Azure.Storage, AuditPolicyDsc and ~50 more). The export writes them with an empty contentLink, which carries no configuration and can never match live -- and deploying an empty contentLink is worse than useless, because it describes a module with no content. A module somebody uploaded has a real contentLink uri and is kept, which is what this condition turns on

resource Intune_iOS_App_ExpirationAlerts 'Microsoft.Automation/automationAccounts@2024-10-23' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'Intune-iOS-App-ExpirationAlerts'
  properties: {
    disableLocalAuth: false
    publicNetworkAccess: true
  }
}

resource iOS_Update_Intune 'Microsoft.Automation/automationAccounts@2024-10-23' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'iOS-Update-Intune'
  properties: {
    disableLocalAuth: false
    publicNetworkAccess: true
  }
}

resource Intune_iOS_App_ExpirationAlerts_Azure 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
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

resource Intune_iOS_App_ExpirationAlerts_AzureClassicCertificate 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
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

resource Intune_iOS_App_ExpirationAlerts_AzureServicePrincipal 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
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

resource iOS_Update_Intune_Azure 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: iOS_Update_Intune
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

resource iOS_Update_Intune_AzureClassicCertificate 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: iOS_Update_Intune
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

resource iOS_Update_Intune_AzureServicePrincipal 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: iOS_Update_Intune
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

resource Intune_iOS_App_ExpirationAlerts_cf96c430_8ce7_4543_9f2d_ba8406a97f1e 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'cf96c430-8ce7-4543-9f2d-ba8406a97f1e'
  properties: {
    runbook: {
      name: 'Check-Intune-iOS-Expiration'
    }
    schedule: {
      name: 'iOS-App-Expiration-Alert'
    }
  }
}

resource Intune_iOS_App_ExpirationAlerts_AuditPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'AuditPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Accounts 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Accounts'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Advisor 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Advisor'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Aks 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Aks'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_AnalysisServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.AnalysisServices'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_ApiManagement 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ApiManagement'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_App 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.App'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_AppConfiguration 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.AppConfiguration'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_ApplicationInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ApplicationInsights'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_ArcResourceBridge 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ArcResourceBridge'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Attestation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Attestation'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Automanage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Automanage'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Automation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Automation'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Batch 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Batch'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Billing 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Billing'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Cdn 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Cdn'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_CloudService 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.CloudService'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_CognitiveServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.CognitiveServices'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Compute 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Compute'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_ConfidentialLedger 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ConfidentialLedger'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_ContainerInstance 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ContainerInstance'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_ContainerRegistry 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ContainerRegistry'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_CosmosDB 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.CosmosDB'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_DataBoxEdge 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DataBoxEdge'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Databricks 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Databricks'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_DataFactory 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DataFactory'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_DataLakeAnalytics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DataLakeAnalytics'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_DataLakeStore 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DataLakeStore'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_DataProtection 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DataProtection'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_DataShare 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DataShare'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_DeploymentManager 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DeploymentManager'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_DesktopVirtualization 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DesktopVirtualization'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_DevCenter 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DevCenter'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_DevTestLabs 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DevTestLabs'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Dns 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Dns'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_EventGrid 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.EventGrid'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_EventHub 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.EventHub'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_FrontDoor 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.FrontDoor'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Functions 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Functions'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_HDInsight 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.HDInsight'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_HealthcareApis 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.HealthcareApis'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_IotHub 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.IotHub'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_KeyVault 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.KeyVault'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Kusto 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Kusto'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_LoadTesting 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.LoadTesting'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_LogicApp 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.LogicApp'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_MachineLearning 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.MachineLearning'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_MachineLearningServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.MachineLearningServices'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Maintenance 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Maintenance'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_ManagedServiceIdentity 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ManagedServiceIdentity'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_ManagedServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ManagedServices'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_MarketplaceOrdering 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.MarketplaceOrdering'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Media 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Media'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Migrate 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Migrate'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Monitor 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Monitor'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_MySql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.MySql'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Network 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Network'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_NetworkCloud 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.NetworkCloud'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_NotificationHubs 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.NotificationHubs'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_OperationalInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.OperationalInsights'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_PolicyInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.PolicyInsights'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_PostgreSql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.PostgreSql'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_PowerBIEmbedded 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.PowerBIEmbedded'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_PrivateDns 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.PrivateDns'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_RecoveryServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.RecoveryServices'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_RedisCache 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.RedisCache'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_RedisEnterpriseCache 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.RedisEnterpriseCache'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Relay 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Relay'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_ResourceMover 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ResourceMover'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Resources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Resources'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Security 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Security'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_SecurityInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.SecurityInsights'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_ServiceBus 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ServiceBus'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_ServiceFabric 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ServiceFabric'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_SignalR 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.SignalR'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Sql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Sql'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_SqlVirtualMachine 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.SqlVirtualMachine'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_StackHCI 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.StackHCI'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Storage'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_StorageMover 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.StorageMover'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_StorageSync 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.StorageSync'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_StreamAnalytics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.StreamAnalytics'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Support 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Support'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Synapse 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Synapse'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_TrafficManager 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.TrafficManager'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Az_Websites 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Websites'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_modules_Intune_iOS_App_ExpirationAlerts_Azure 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Azure'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Azure_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Azure.Storage'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_AzureRM_Automation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'AzureRM.Automation'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_AzureRM_Compute 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'AzureRM.Compute'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_AzureRM_Profile 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'AzureRM.Profile'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_AzureRM_Resources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'AzureRM.Resources'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_AzureRM_Sql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'AzureRM.Sql'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_AzureRM_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'AzureRM.Storage'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_ComputerManagementDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'ComputerManagementDsc'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_GPRegistryPolicyParser 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'GPRegistryPolicyParser'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Microsoft_PowerShell_Core 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Microsoft.PowerShell.Core'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Microsoft_PowerShell_Diagnostics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Microsoft.PowerShell.Diagnostics'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Microsoft_PowerShell_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Microsoft.PowerShell.Management'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Microsoft_PowerShell_Security 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Microsoft.PowerShell.Security'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Microsoft_PowerShell_Utility 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Microsoft.PowerShell.Utility'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Microsoft_WSMan_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Microsoft.WSMan.Management'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Orchestrator_AssetManagement_Cmdlets 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Orchestrator.AssetManagement.Cmdlets'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_PSDscResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'PSDscResources'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_SecurityPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'SecurityPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_StateConfigCompositeResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'StateConfigCompositeResources'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_xDSCDomainjoin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'xDSCDomainjoin'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_xPowerShellExecutionPolicy 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'xPowerShellExecutionPolicy'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_xRemoteDesktopAdmin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'xRemoteDesktopAdmin'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_AuditPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'AuditPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Accounts 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Accounts'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Advisor 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Advisor'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Aks 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Aks'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_AnalysisServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.AnalysisServices'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_ApiManagement 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.ApiManagement'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_App 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.App'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_AppConfiguration 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.AppConfiguration'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_ApplicationInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.ApplicationInsights'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_ArcResourceBridge 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.ArcResourceBridge'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Attestation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Attestation'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Automanage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Automanage'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Automation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Automation'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Batch 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Batch'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Billing 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Billing'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Cdn 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Cdn'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_CloudService 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.CloudService'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_CognitiveServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.CognitiveServices'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Compute 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Compute'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_ConfidentialLedger 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.ConfidentialLedger'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_ContainerInstance 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.ContainerInstance'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_ContainerRegistry 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.ContainerRegistry'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_CosmosDB 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.CosmosDB'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_DataBoxEdge 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.DataBoxEdge'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Databricks 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Databricks'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_DataFactory 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.DataFactory'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_DataLakeAnalytics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.DataLakeAnalytics'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_DataLakeStore 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.DataLakeStore'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_DataProtection 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.DataProtection'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_DataShare 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.DataShare'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_DeploymentManager 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.DeploymentManager'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_DesktopVirtualization 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.DesktopVirtualization'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_DevCenter 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.DevCenter'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_DevTestLabs 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.DevTestLabs'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Dns 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Dns'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_EventGrid 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.EventGrid'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_EventHub 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.EventHub'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_FrontDoor 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.FrontDoor'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Functions 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Functions'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_HDInsight 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.HDInsight'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_HealthcareApis 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.HealthcareApis'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_IotHub 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.IotHub'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_KeyVault 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.KeyVault'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Kusto 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Kusto'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_LoadTesting 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.LoadTesting'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_LogicApp 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.LogicApp'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_MachineLearning 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.MachineLearning'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_MachineLearningServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.MachineLearningServices'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Maintenance 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Maintenance'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_ManagedServiceIdentity 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.ManagedServiceIdentity'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_ManagedServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.ManagedServices'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_MarketplaceOrdering 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.MarketplaceOrdering'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Media 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Media'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Migrate 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Migrate'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Monitor 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Monitor'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_MySql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.MySql'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Network 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Network'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_NetworkCloud 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.NetworkCloud'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_NotificationHubs 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.NotificationHubs'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_OperationalInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.OperationalInsights'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_PolicyInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.PolicyInsights'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_PostgreSql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.PostgreSql'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_PowerBIEmbedded 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.PowerBIEmbedded'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_PrivateDns 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.PrivateDns'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_RecoveryServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.RecoveryServices'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_RedisCache 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.RedisCache'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_RedisEnterpriseCache 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.RedisEnterpriseCache'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Relay 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Relay'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_ResourceMover 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.ResourceMover'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Resources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Resources'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Security 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Security'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_SecurityInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.SecurityInsights'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_ServiceBus 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.ServiceBus'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_ServiceFabric 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.ServiceFabric'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_SignalR 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.SignalR'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Sql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Sql'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_SqlVirtualMachine 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.SqlVirtualMachine'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_StackHCI 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.StackHCI'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Storage'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_StorageMover 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.StorageMover'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_StorageSync 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.StorageSync'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_StreamAnalytics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.StreamAnalytics'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Support 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Support'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Synapse 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Synapse'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_TrafficManager 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.TrafficManager'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Az_Websites 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Az.Websites'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_modules_iOS_Update_Intune_Azure 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Azure'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Azure_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Azure.Storage'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_AzureRM_Automation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'AzureRM.Automation'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_AzureRM_Compute 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'AzureRM.Compute'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_AzureRM_Profile 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'AzureRM.Profile'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_AzureRM_Resources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'AzureRM.Resources'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_AzureRM_Sql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'AzureRM.Sql'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_AzureRM_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'AzureRM.Storage'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_ComputerManagementDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'ComputerManagementDsc'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_GPRegistryPolicyParser 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'GPRegistryPolicyParser'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Microsoft_PowerShell_Core 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Microsoft.PowerShell.Core'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Microsoft_PowerShell_Diagnostics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Microsoft.PowerShell.Diagnostics'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Microsoft_PowerShell_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Microsoft.PowerShell.Management'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Microsoft_PowerShell_Security 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Microsoft.PowerShell.Security'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Microsoft_PowerShell_Utility 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Microsoft.PowerShell.Utility'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Microsoft_WSMan_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Microsoft.WSMan.Management'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Orchestrator_AssetManagement_Cmdlets 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'Orchestrator.AssetManagement.Cmdlets'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_PSDscResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'PSDscResources'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_SecurityPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'SecurityPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_StateConfigCompositeResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'StateConfigCompositeResources'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_xDSCDomainjoin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'xDSCDomainjoin'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_xPowerShellExecutionPolicy 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'xPowerShellExecutionPolicy'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_xRemoteDesktopAdmin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'xRemoteDesktopAdmin'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Accounts 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Accounts'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Advisor 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Advisor'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Aks 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Aks'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_AnalysisServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.AnalysisServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_ApiManagement 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ApiManagement'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_App 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.App'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_AppConfiguration 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.AppConfiguration'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_ApplicationInsights 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ApplicationInsights'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_ArcResourceBridge 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ArcResourceBridge'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Attestation 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Attestation'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Automanage 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Automanage'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Automation 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Automation'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Batch 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Batch'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Billing 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Billing'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Cdn 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Cdn'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_CloudService 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.CloudService'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_CognitiveServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.CognitiveServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Compute 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Compute'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_ConfidentialLedger 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ConfidentialLedger'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_ContainerInstance 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ContainerInstance'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_ContainerRegistry 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ContainerRegistry'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_CosmosDB 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.CosmosDB'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_DataBoxEdge 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DataBoxEdge'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Databricks 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Databricks'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_DataFactory 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DataFactory'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_DataLakeAnalytics 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DataLakeAnalytics'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_DataLakeStore 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DataLakeStore'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_DataProtection 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DataProtection'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_DataShare 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DataShare'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_DeploymentManager 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DeploymentManager'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_DesktopVirtualization 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DesktopVirtualization'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_DevCenter 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DevCenter'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_DevTestLabs 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.DevTestLabs'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Dns 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Dns'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_EventGrid 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.EventGrid'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_EventHub 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.EventHub'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_FrontDoor 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.FrontDoor'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Functions 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Functions'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_HDInsight 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.HDInsight'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_HealthcareApis 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.HealthcareApis'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_IotHub 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.IotHub'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_KeyVault 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.KeyVault'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Kusto 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Kusto'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_LoadTesting 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.LoadTesting'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_LogicApp 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.LogicApp'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_MachineLearning 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.MachineLearning'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_MachineLearningServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.MachineLearningServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Maintenance 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Maintenance'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_ManagedServiceIdentity 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ManagedServiceIdentity'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_ManagedServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ManagedServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_MarketplaceOrdering 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.MarketplaceOrdering'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Media 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Media'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Migrate 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Migrate'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Monitor 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Monitor'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_MySql 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.MySql'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Network 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Network'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_NetworkCloud 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.NetworkCloud'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_NotificationHubs 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.NotificationHubs'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_OperationalInsights 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.OperationalInsights'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_PolicyInsights 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.PolicyInsights'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_PostgreSql 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.PostgreSql'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_PowerBIEmbedded 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.PowerBIEmbedded'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_PrivateDns 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.PrivateDns'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_RecoveryServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.RecoveryServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_RedisCache 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.RedisCache'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_RedisEnterpriseCache 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.RedisEnterpriseCache'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Relay 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Relay'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_ResourceMover 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ResourceMover'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Resources 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Resources'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Security 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Security'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_SecurityInsights 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.SecurityInsights'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_ServiceBus 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ServiceBus'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_ServiceFabric 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.ServiceFabric'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_SignalR 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.SignalR'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Sql 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Sql'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_SqlVirtualMachine 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.SqlVirtualMachine'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_StackHCI 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.StackHCI'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Storage 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Storage'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_StorageMover 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.StorageMover'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_StorageSync 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.StorageSync'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_StreamAnalytics 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.StreamAnalytics'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Support 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Support'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Synapse 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Synapse'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_TrafficManager 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.TrafficManager'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_Intune_iOS_App_ExpirationAlerts_Az_Websites 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Az.Websites'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Microsoft_Graph_Applications 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Microsoft.Graph.Applications'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Microsoft_Graph_Authentication 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Microsoft.Graph.Authentication'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_Microsoft_Graph_DeviceManagement 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'Microsoft.Graph.DeviceManagement'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Accounts 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Accounts'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Advisor 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Advisor'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Aks 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Aks'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_AnalysisServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.AnalysisServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_ApiManagement 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.ApiManagement'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_App 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.App'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_AppConfiguration 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.AppConfiguration'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_ApplicationInsights 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.ApplicationInsights'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_ArcResourceBridge 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.ArcResourceBridge'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Attestation 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Attestation'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Automanage 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Automanage'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Automation 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Automation'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Batch 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Batch'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Billing 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Billing'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Cdn 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Cdn'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_CloudService 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.CloudService'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_CognitiveServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.CognitiveServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Compute 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Compute'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_ConfidentialLedger 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.ConfidentialLedger'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_ContainerInstance 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.ContainerInstance'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_ContainerRegistry 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.ContainerRegistry'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_CosmosDB 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.CosmosDB'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_DataBoxEdge 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.DataBoxEdge'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Databricks 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Databricks'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_DataFactory 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.DataFactory'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_DataLakeAnalytics 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.DataLakeAnalytics'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_DataLakeStore 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.DataLakeStore'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_DataProtection 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.DataProtection'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_DataShare 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.DataShare'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_DeploymentManager 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.DeploymentManager'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_DesktopVirtualization 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.DesktopVirtualization'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_DevCenter 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.DevCenter'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_DevTestLabs 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.DevTestLabs'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Dns 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Dns'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_EventGrid 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.EventGrid'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_EventHub 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.EventHub'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_FrontDoor 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.FrontDoor'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Functions 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Functions'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_HDInsight 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.HDInsight'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_HealthcareApis 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.HealthcareApis'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_IotHub 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.IotHub'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_KeyVault 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.KeyVault'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Kusto 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Kusto'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_LoadTesting 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.LoadTesting'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_LogicApp 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.LogicApp'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_MachineLearning 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.MachineLearning'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_MachineLearningServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.MachineLearningServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Maintenance 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Maintenance'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_ManagedServiceIdentity 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.ManagedServiceIdentity'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_ManagedServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.ManagedServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_MarketplaceOrdering 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.MarketplaceOrdering'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Media 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Media'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Migrate 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Migrate'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Monitor 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Monitor'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_MySql 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.MySql'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Network 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Network'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_NetworkCloud 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.NetworkCloud'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_NotificationHubs 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.NotificationHubs'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_OperationalInsights 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.OperationalInsights'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_PolicyInsights 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.PolicyInsights'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_PostgreSql 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.PostgreSql'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_PowerBIEmbedded 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.PowerBIEmbedded'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_PrivateDns 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.PrivateDns'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_RecoveryServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.RecoveryServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_RedisCache 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.RedisCache'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_RedisEnterpriseCache 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.RedisEnterpriseCache'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Relay 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Relay'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_ResourceMover 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.ResourceMover'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Resources 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Resources'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Security 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Security'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_SecurityInsights 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.SecurityInsights'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_ServiceBus 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.ServiceBus'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_ServiceFabric 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.ServiceFabric'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_SignalR 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.SignalR'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Sql 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Sql'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_SqlVirtualMachine 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.SqlVirtualMachine'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_StackHCI 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.StackHCI'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Storage 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Storage'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_StorageMover 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.StorageMover'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_StorageSync 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.StorageSync'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_StreamAnalytics 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.StreamAnalytics'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Support 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Support'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Synapse 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Synapse'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_TrafficManager 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.TrafficManager'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_iOS_Update_Intune_Az_Websites 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Az.Websites'
  properties: {
    contentLink: {}
  }
}

resource iOS_Update_Intune_Microsoft_Graph_Intune 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: iOS_Update_Intune
  name: 'Microsoft.Graph.Intune'
  properties: {
    contentLink: {}
  }
}

resource Intune_iOS_App_ExpirationAlerts_AzureAutomationTutorialWithIdentity 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  location: 'eastus'
  name: 'AzureAutomationTutorialWithIdentity'
  properties: {
    description: ' An example runbook which gets all the ARM resources using the Managed Identity.'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource Intune_iOS_App_ExpirationAlerts_AzureAutomationTutorialWithIdentityGraphical 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  location: 'eastus'
  name: 'AzureAutomationTutorialWithIdentityGraphical'
  properties: {
    description: ' An example runbook which gets all the ARM resources using the Managed Identity.'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'GraphPowerShell'
  }
}

resource Intune_iOS_App_ExpirationAlerts_Check_Intune_iOS_Expiration 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  location: 'eastus'
  name: 'Check-Intune-iOS-Expiration'
  properties: {
    description: 'PS to check expiration dates for iOS apps'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell72'
  }
  tags: {
    'intune ios apps': 'expiration alert'
  }
}

resource iOS_Update_Intune_AzureAutomationTutorialWithIdentity 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: iOS_Update_Intune
  location: 'eastus'
  name: 'AzureAutomationTutorialWithIdentity'
  properties: {
    description: ' An example runbook which gets all the ARM resources using the Managed Identity.'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource iOS_Update_Intune_AzureAutomationTutorialWithIdentityGraphical 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: iOS_Update_Intune
  location: 'eastus'
  name: 'AzureAutomationTutorialWithIdentityGraphical'
  properties: {
    description: ' An example runbook which gets all the ARM resources using the Managed Identity.'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'GraphPowerShell'
  }
}

resource iOS_Update_Intune_RemindUsersToUpdateiOS 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: iOS_Update_Intune
  location: 'eastus'
  name: 'RemindUsersToUpdateiOS'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell72'
  }
}

resource Intune_iOS_App_ExpirationAlerts_PowerShell_5_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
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

resource Intune_iOS_App_ExpirationAlerts_PowerShell_7_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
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

resource Intune_iOS_App_ExpirationAlerts_PowerShell_7_2 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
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

resource Intune_iOS_App_ExpirationAlerts_Python_2_7 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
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

resource Intune_iOS_App_ExpirationAlerts_Python_3_10 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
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

resource Intune_iOS_App_ExpirationAlerts_Python_3_8 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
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

resource iOS_Update_Intune_PowerShell_5_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: iOS_Update_Intune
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

resource iOS_Update_Intune_PowerShell_7_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: iOS_Update_Intune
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

resource iOS_Update_Intune_PowerShell_7_2 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: iOS_Update_Intune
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

resource iOS_Update_Intune_Python_2_7 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: iOS_Update_Intune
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

resource iOS_Update_Intune_Python_3_10 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: iOS_Update_Intune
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

resource iOS_Update_Intune_Python_3_8 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: iOS_Update_Intune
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

resource Intune_iOS_App_ExpirationAlerts_iOS_App_Expiration_Alert 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: Intune_iOS_App_ExpirationAlerts
  name: 'iOS-App-Expiration-Alert'
  properties: {
    advancedSchedule: {
      monthlyOccurrences: [
        {
          day: 'Tuesday'
          occurrence: 1
        }
      ]
    }
    description: 'Sends email report on iOS app provisoning expirations dates'
    expiryTime: '9999-12-31T18:59:00-05:00'
    frequency: 'Month'
    interval: 1
    startTime: '2026-01-06T08:30:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource iOS_Update_Intune_hlpPW 'Microsoft.Automation/automationAccounts/variables@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'hlpPW'
  properties: {
    description: 'The account’s password added encrypted'
    isEncrypted: true
  }
}

resource iOS_Update_Intune_hlpUPN 'Microsoft.Automation/automationAccounts/variables@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'hlpUPN'
  properties: {
    description: 'The account’s UserPrincipalName'
    isEncrypted: false
    value: '"skatta-adm@pike.com"'
  }
}

resource iOS_Update_Intune_IntunePSAdmPW 'Microsoft.Automation/automationAccounts/variables@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'IntunePSAdmPW'
  properties: {
    description: 'The account’s password added encrypted'
    isEncrypted: true
  }
}

resource iOS_Update_Intune_IntunePSAdmUPN 'Microsoft.Automation/automationAccounts/variables@2024-10-23' = {
  parent: iOS_Update_Intune
  name: 'IntunePSAdmUPN'
  properties: {
    description: 'The account’s UserPrincipalName'
    isEncrypted: false
    value: '"skatta-adm@pike.com"'
  }
}

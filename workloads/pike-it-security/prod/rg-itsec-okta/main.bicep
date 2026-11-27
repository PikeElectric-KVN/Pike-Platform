// workloads/pike-it-security/prod/rg-itsec-okta/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-itsec-okta' (d6d77122-e24c-4324-872c-ef9856238764), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (2); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  microsoft.insights/actionGroups properties.logicAppReceivers
//   1  microsoft.insights/actionGroups properties.webhookReceivers
//
// Curated out of the export (63 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   25  automation-builtin-package: a module Azure ships with a runtime environment (PowerShell-5.1 and friends arrive with Azure, Azure.Storage, AuditPolicyDsc and ~50 more). The export writes them with an empty contentLink, which carries no configuration and can never match live -- and deploying an empty contentLink is worse than useless, because it describes a module with no content. A module somebody uploaded has a real contentLink uri and is kept, which is what this condition turns on
//   38  automation-job-history: a record of a past runbook execution, not configuration -- same shape as app-deployment-history. Found 2026-10-05 on rg-itsec-okta, where az group export also silently drops the job's actual runtime parameters (exported with no properties.parameters at all), so even a kept declaration could never match live

resource OktaPowershellAutomationAccount 'Microsoft.Automation/automationAccounts@2024-10-23' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'OktaPowershellAutomationAccount'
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

resource Okta_Job_Failures 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'Okta Job Failures'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: [
      {
        emailAddress: 'mgallian@pike.com'
        name: 'Email0_-EmailAction-'
        useCommonAlertSchema: true
      }
    ]
    enabled: true
    eventHubReceivers: []
    groupShortName: 'Job Failures'
    itsmReceivers: []
    smsReceivers: []
    voiceReceivers: []
  }
}

resource OktaPowershellAutomationAccount_Azure 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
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

resource OktaPowershellAutomationAccount_AzureClassicCertificate 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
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

resource OktaPowershellAutomationAccount_AzureServicePrincipal 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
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

resource OktaPowershellAutomationAccount_svc_1im_admin 'Microsoft.Automation/automationAccounts/credentials@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'svc_1im_admin'
  properties: {
    password: null
    userName: 'PIKE\\svc_1im_admin'
  }
}

resource OktaPowershellAutomationAccount_svc_okta_service_adm 'Microsoft.Automation/automationAccounts/credentials@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'svc_okta_service_adm'
  properties: {
    password: null
    userName: 'PIKE\\svc_okta_service_adm'
  }
}

resource OktaPowershellAutomationAccount_AAHybridWorkerGroup 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'AAHybridWorkerGroup'
  properties: {
    credential: {
      name: 'svc_okta_service_adm'
    }
  }
}

resource OktaPowershellAutomationAccount_AuditPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'AuditPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Accounts 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Accounts'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Advisor 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Advisor'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Aks 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Aks'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_AnalysisServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.AnalysisServices'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_ApiManagement 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ApiManagement'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_App 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.App'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_AppConfiguration 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.AppConfiguration'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_ApplicationInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ApplicationInsights'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_ArcResourceBridge 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ArcResourceBridge'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Attestation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Attestation'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Automanage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Automanage'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Automation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Automation'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Batch 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Batch'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Billing 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Billing'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Cdn 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Cdn'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_CloudService 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.CloudService'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_CognitiveServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.CognitiveServices'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Compute 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Compute'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_ConfidentialLedger 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ConfidentialLedger'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_ContainerInstance 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ContainerInstance'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_ContainerRegistry 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ContainerRegistry'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_CosmosDB 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.CosmosDB'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_DataBoxEdge 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DataBoxEdge'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Databricks 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Databricks'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_DataFactory 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DataFactory'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_DataLakeAnalytics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DataLakeAnalytics'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_DataLakeStore 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DataLakeStore'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_DataProtection 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DataProtection'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_DataShare 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DataShare'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_DeploymentManager 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DeploymentManager'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_DesktopVirtualization 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DesktopVirtualization'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_DevCenter 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DevCenter'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_DevTestLabs 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DevTestLabs'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Dns 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Dns'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_EventGrid 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.EventGrid'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_EventHub 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.EventHub'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_FrontDoor 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.FrontDoor'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Functions 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Functions'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_HDInsight 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.HDInsight'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_HealthcareApis 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.HealthcareApis'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_IotHub 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.IotHub'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_KeyVault 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.KeyVault'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Kusto 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Kusto'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_LoadTesting 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.LoadTesting'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_LogicApp 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.LogicApp'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_MachineLearning 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.MachineLearning'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_MachineLearningServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.MachineLearningServices'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Maintenance 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Maintenance'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_ManagedServiceIdentity 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ManagedServiceIdentity'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_ManagedServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ManagedServices'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_MarketplaceOrdering 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.MarketplaceOrdering'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Media 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Media'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Migrate 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Migrate'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Monitor 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Monitor'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_MySql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.MySql'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Network 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Network'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_NetworkCloud 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.NetworkCloud'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_NotificationHubs 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.NotificationHubs'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_OperationalInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.OperationalInsights'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_PolicyInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.PolicyInsights'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_PostgreSql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.PostgreSql'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_PowerBIEmbedded 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.PowerBIEmbedded'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_PrivateDns 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.PrivateDns'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_RecoveryServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.RecoveryServices'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_RedisCache 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.RedisCache'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_RedisEnterpriseCache 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.RedisEnterpriseCache'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Relay 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Relay'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_ResourceMover 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ResourceMover'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Resources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Resources'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Security 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Security'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_SecurityInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.SecurityInsights'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_ServiceBus 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ServiceBus'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_ServiceFabric 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ServiceFabric'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_SignalR 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.SignalR'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Sql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Sql'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_SqlVirtualMachine 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.SqlVirtualMachine'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_StackHCI 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.StackHCI'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Storage'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_StorageMover 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.StorageMover'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_StorageSync 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.StorageSync'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_StreamAnalytics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.StreamAnalytics'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Support 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Support'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Synapse 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Synapse'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_TrafficManager 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.TrafficManager'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Az_Websites 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Websites'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_modules_OktaPowershellAutomationAccount_Azure 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Azure'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Azure_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Azure.Storage'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_AzureRM_Automation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'AzureRM.Automation'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_AzureRM_Compute 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'AzureRM.Compute'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_AzureRM_Profile 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'AzureRM.Profile'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_AzureRM_Resources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'AzureRM.Resources'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_AzureRM_Sql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'AzureRM.Sql'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_AzureRM_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'AzureRM.Storage'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_ComputerManagementDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'ComputerManagementDsc'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_GPRegistryPolicyParser 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'GPRegistryPolicyParser'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Microsoft_PowerShell_Core 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Microsoft.PowerShell.Core'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Microsoft_PowerShell_Diagnostics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Microsoft.PowerShell.Diagnostics'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Microsoft_PowerShell_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Microsoft.PowerShell.Management'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Microsoft_PowerShell_Security 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Microsoft.PowerShell.Security'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Microsoft_PowerShell_Utility 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Microsoft.PowerShell.Utility'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Microsoft_WSMan_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Microsoft.WSMan.Management'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_Orchestrator_AssetManagement_Cmdlets 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Orchestrator.AssetManagement.Cmdlets'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_PSDscResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'PSDscResources'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_SecurityPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'SecurityPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_StateConfigCompositeResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'StateConfigCompositeResources'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_xDSCDomainjoin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'xDSCDomainjoin'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_xPowerShellExecutionPolicy 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'xPowerShellExecutionPolicy'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_xRemoteDesktopAdmin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'xRemoteDesktopAdmin'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Accounts 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Accounts'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Advisor 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Advisor'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Aks 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Aks'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_AnalysisServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.AnalysisServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_ApiManagement 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ApiManagement'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_App 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.App'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_AppConfiguration 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.AppConfiguration'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_ApplicationInsights 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ApplicationInsights'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_ArcResourceBridge 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ArcResourceBridge'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Attestation 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Attestation'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Automanage 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Automanage'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Automation 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Automation'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Batch 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Batch'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Billing 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Billing'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Cdn 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Cdn'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_CloudService 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.CloudService'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_CognitiveServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.CognitiveServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Compute 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Compute'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_ConfidentialLedger 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ConfidentialLedger'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_ContainerInstance 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ContainerInstance'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_ContainerRegistry 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ContainerRegistry'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_CosmosDB 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.CosmosDB'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_DataBoxEdge 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DataBoxEdge'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Databricks 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Databricks'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_DataFactory 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DataFactory'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_DataLakeAnalytics 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DataLakeAnalytics'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_DataLakeStore 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DataLakeStore'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_DataProtection 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DataProtection'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_DataShare 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DataShare'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_DeploymentManager 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DeploymentManager'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_DesktopVirtualization 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DesktopVirtualization'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_DevCenter 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DevCenter'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_DevTestLabs 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.DevTestLabs'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Dns 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Dns'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_EventGrid 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.EventGrid'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_EventHub 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.EventHub'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_FrontDoor 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.FrontDoor'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Functions 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Functions'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_HDInsight 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.HDInsight'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_HealthcareApis 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.HealthcareApis'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_IotHub 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.IotHub'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_KeyVault 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.KeyVault'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Kusto 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Kusto'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_LoadTesting 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.LoadTesting'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_LogicApp 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.LogicApp'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_MachineLearning 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.MachineLearning'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_MachineLearningServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.MachineLearningServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Maintenance 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Maintenance'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_ManagedServiceIdentity 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ManagedServiceIdentity'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_ManagedServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ManagedServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_MarketplaceOrdering 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.MarketplaceOrdering'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Media 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Media'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Migrate 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Migrate'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Monitor 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Monitor'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_MySql 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.MySql'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Network 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Network'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_NetworkCloud 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.NetworkCloud'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_NotificationHubs 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.NotificationHubs'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_OperationalInsights 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.OperationalInsights'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_PolicyInsights 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.PolicyInsights'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_PostgreSql 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.PostgreSql'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_PowerBIEmbedded 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.PowerBIEmbedded'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_PrivateDns 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.PrivateDns'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_RecoveryServices 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.RecoveryServices'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_RedisCache 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.RedisCache'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_RedisEnterpriseCache 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.RedisEnterpriseCache'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Relay 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Relay'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_ResourceMover 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ResourceMover'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Resources 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Resources'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Security 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Security'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_SecurityInsights 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.SecurityInsights'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_ServiceBus 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ServiceBus'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_ServiceFabric 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.ServiceFabric'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_SignalR 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.SignalR'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Sql 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Sql'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_SqlVirtualMachine 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.SqlVirtualMachine'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_StackHCI 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.StackHCI'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Storage 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Storage'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_StorageMover 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.StorageMover'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_StorageSync 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.StorageSync'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_StreamAnalytics 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.StreamAnalytics'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Support 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Support'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Synapse 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Synapse'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_TrafficManager 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.TrafficManager'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_powerShell72Modules_OktaPowershellAutomationAccount_Az_Websites 'Microsoft.Automation/automationAccounts/powerShell72Modules@2023-11-01' = {
  parent: OktaPowershellAutomationAccount
  name: 'Az.Websites'
  properties: {
    contentLink: {}
  }
}

resource OktaPowershellAutomationAccount_AzureAutomationTutorialWithIdentity 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  location: 'eastus'
  name: 'AzureAutomationTutorialWithIdentity'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource OktaPowershellAutomationAccount_AzureAutomationTutorialWithIdentityGraphical 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  location: 'eastus'
  name: 'AzureAutomationTutorialWithIdentityGraphical'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'GraphPowerShell'
  }
}

resource OktaPowershellAutomationAccount_CustomerEmailMonitor 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  location: 'eastus'
  name: 'CustomerEmailMonitor'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell72'
  }
}

resource OktaPowershellAutomationAccount_NinetyDay 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  location: 'eastus'
  name: 'NinetyDay'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell72'
  }
}

resource OktaPowershellAutomationAccount_Offboarding 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  location: 'eastus'
  name: 'Offboarding'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell72'
  }
}

resource OktaPowershellAutomationAccount_Onboarding 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  location: 'eastus'
  name: 'Onboarding'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell72'
  }
}

resource OktaPowershellAutomationAccount_Perceptive 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  location: 'eastus'
  name: 'Perceptive'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell72'
  }
}

resource OktaPowershellAutomationAccount_PowerShell_5_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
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

resource OktaPowershellAutomationAccount_PowerShell_7_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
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

resource OktaPowershellAutomationAccount_PowerShell_7_2 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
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

resource OktaPowershellAutomationAccount_Python_2_7 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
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

resource OktaPowershellAutomationAccount_Python_3_10 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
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

resource OktaPowershellAutomationAccount_Python_3_8 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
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

resource Microsoft_Automation_automationAccounts_webhooks_OktaPowershellAutomationAccount_CustomerEmailMonitor 'Microsoft.Automation/automationAccounts/webhooks@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'CustomerEmailMonitor'
  properties: {
    expiryTime: '2028-09-29T20:27:38.074+00:00'
    isEnabled: true
    parameters: {}
    runOn: 'AAHybridWorkerGroup'
    runbook: {
      name: 'CustomerEmailMonitor'
    }
  }
}

resource Microsoft_Automation_automationAccounts_webhooks_OktaPowershellAutomationAccount_NinetyDay 'Microsoft.Automation/automationAccounts/webhooks@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'NinetyDay'
  properties: {
    expiryTime: '2029-09-04T17:35:28+00:00'
    isEnabled: true
    parameters: {}
    runOn: 'AAHybridWorkerGroup'
    runbook: {
      name: 'NinetyDay'
    }
  }
}

resource OktaPowershellAutomationAccount_OffboardingWebhook 'Microsoft.Automation/automationAccounts/webhooks@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'OffboardingWebhook'
  properties: {
    expiryTime: '2029-09-03T14:39:09+00:00'
    isEnabled: true
    parameters: {}
    runOn: 'AAHybridWorkerGroup'
    runbook: {
      name: 'Offboarding'
    }
  }
}

resource OktaPowershellAutomationAccount_OnboardingWebhook 'Microsoft.Automation/automationAccounts/webhooks@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'OnboardingWebhook'
  properties: {
    expiryTime: '2029-09-03T14:32:55+00:00'
    isEnabled: true
    parameters: {}
    runOn: 'AAHybridWorkerGroup'
    runbook: {
      name: 'Onboarding'
    }
  }
}

resource Microsoft_Automation_automationAccounts_webhooks_OktaPowershellAutomationAccount_Perceptive 'Microsoft.Automation/automationAccounts/webhooks@2024-10-23' = {
  parent: OktaPowershellAutomationAccount
  name: 'Perceptive'
  properties: {
    expiryTime: '2029-09-04T15:33:18.784+00:00'
    isEnabled: true
    parameters: {}
    runOn: 'AAHybridWorkerGroup'
    runbook: {
      name: 'Perceptive'
    }
  }
}

resource OktaPowershellAutomationAccount_AAHybridWorkerGroup_28c85c9b_c75a_4ed6_b8f2_2a053ce843e3 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: OktaPowershellAutomationAccount_AAHybridWorkerGroup
  name: '28c85c9b-c75a-4ed6-b8f2-2a053ce843e3'
  properties: {
    vmResourceId: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourcegroups/rg-arc-itsec/providers/microsoft.hybridcompute/machines/dcv-oktaad-01'
  }
  dependsOn: [
    OktaPowershellAutomationAccount
  ]
}

resource OktaPowershellAutomationAccount_AAHybridWorkerGroup_545d5870_3807_4f34_9d11_ebf14b2fca4f 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: OktaPowershellAutomationAccount_AAHybridWorkerGroup
  name: '545d5870-3807-4f34-9d11-ebf14b2fca4f'
  properties: {
    vmResourceId: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourcegroups/rg-arc-itsec/providers/microsoft.hybridcompute/machines/dcv-oktaad-02'
  }
  dependsOn: [
    OktaPowershellAutomationAccount
  ]
}

resource Okta_Job_Failure 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  kind: 'LogAlert'
  location: 'eastus'
  name: 'Okta Job Failure'
  properties: {
    actions: {
      actionGroups: [
        Okta_Job_Failures.id
      ]
      actionProperties: {
        'Email.Subject': 'Okta Job Failures'
      }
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
          query: 'AzureDiagnostics\n| where Category == "JobStreams"\n| where Resource == \'OKTAPOWERSHELLAUTOMATIONACCOUNT\'\n| where StreamType_s == "Error"\n| summarize make_set(ResultDescription, 5) by RunbookName_s, JobId_g\n'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    displayName: 'Okta Job Failure'
    enabled: false
    evaluationFrequency: 'PT5M'
    scopes: [
      OktaPowershellAutomationAccount.id
    ]
    severity: 1
    targetResourceTypes: [
      'Microsoft.Automation/automationAccounts'
    ]
    windowSize: 'PT5M'
  }
}

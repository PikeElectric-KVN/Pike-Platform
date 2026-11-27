// workloads/microsoft-azure-enterprise/prod/RG-AzureCore/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'RG-AzureCore' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (4); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   4  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (1546 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  app-artifact: functions are deployed by the app's own pipeline. Covers deployment slots too -- a slot has its own functions child, and the export writes read-only fields on it
//   26  app-insights-default: default smart-detection rules
//   34  automation-builtin-package: a module Azure ships with a runtime environment (PowerShell-5.1 and friends arrive with Azure, Azure.Storage, AuditPolicyDsc and ~50 more). The export writes them with an empty contentLink, which carries no configuration and can never match live -- and deploying an empty contentLink is worse than useless, because it describes a module with no content. A module somebody uploaded has a real contentLink uri and is kept, which is what this condition turns on
//   1  key-vault-key: key material is generated in the vault and can't be expressed in code (the export omits kty and keyOps, so the template wouldn't even round-trip), and declaring a key resource creates a new key version rather than describing the existing one
//   1400  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   78  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   2  secret: secrets never belong in code; values are managed outside Git
//   4  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource AzureAutomationAccount 'Microsoft.Automation/automationAccounts@2024-10-23' = {
  location: 'eastus'
  name: 'AzureAutomationAccount'
  properties: {
    encryption: {
      identity: {}
      keySource: 'Microsoft.Automation'
    }
    sku: {
      name: 'Basic'
    }
  }
  tags: {
    application: 'OffBoarding'
  }
}

resource FA_Tools4EverFunction 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'FA-Tools4EverFunction'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'Redfield'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaWebAppExtensionCreate'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/DefaultResourceGroup-EUS/providers/Microsoft.OperationalInsights/workspaces/DefaultWorkspace-b0581a21-6e46-4017-b0f1-3530d11b35b3-EUS'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
  tags: {
    application: 'Tools4Ever'
  }
}

resource Tools4EverFunction 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'Tools4EverFunction'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'Redfield'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaWebAppExtensionCreate'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/defaultresourcegroup-eus/providers/microsoft.operationalinsights/workspaces/defaultworkspace-b0581a21-6e46-4017-b0f1-3530d11b35b3-eus'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
  tags: {
    application: 'Tools4Ever'
  }
}

resource kv_azurecore1 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-azurecore1'
  properties: {
    accessPolicies: [
      {
        objectId: 'a5db51f6-ec92-407d-8615-331d9ece1737'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: 'a900bda5-1d11-433f-9414-1ec5448ea388'
        permissions: {
          certificates: []
          keys: []
          secrets: [
            'Get'
            'Set'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
    ]
    enablePurgeProtection: true
    enableRbacAuthorization: true
    enableSoftDelete: true
    enabledForDeployment: true
    enabledForDiskEncryption: true
    enabledForTemplateDeployment: true
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: [
        {
          value: '3.141.139.141/32'
        }
        {
          value: '3.16.8.18/32'
        }
        {
          value: '3.21.179.77/32'
        }
      ]
      virtualNetworkRules: [
        {
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/pike-network-group/providers/microsoft.network/virtualnetworks/pike-network/subnets/sqlstage'
          ignoreMissingVnetServiceEndpoint: false
          resourceGroup: 'pike-network-group'
        }
        {
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/pike-network-group/providers/microsoft.network/virtualnetworks/pike-network/subnets/sqlproduction'
          ignoreMissingVnetServiceEndpoint: false
          resourceGroup: 'pike-network-group'
        }
        {
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/pike-network-group/providers/microsoft.network/virtualnetworks/pike-network/subnets/prod'
          ignoreMissingVnetServiceEndpoint: false
          resourceGroup: 'pike-network-group'
        }
      ]
    }
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kv-azurecore1.vault.azure.net/'
  }
}

resource hybridworkspace5128 'microsoft.operationalinsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'hybridworkspace5128'
  properties: {
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
      legacy: 2
      searchVersion: 1
    }
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
    retentionInDays: 31
    sku: {
      name: 'pernode'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource law_azurecoremonitoring 'microsoft.operationalinsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-azurecoremonitoring'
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
  tags: {
    application: 'Azure Core Monitoring'
  }
}

resource saazurecored 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'saazurecored'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: true
    encryption: {
      keySource: 'Microsoft.Storage'
      services: {
        blob: {
          enabled: true
          keyType: 'Account'
        }
        file: {
          enabled: true
          keyType: 'Account'
        }
      }
    }
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Deny'
      ipRules: [
        {
          action: 'Allow'
          value: '4.7.252.82'
        }
      ]
      ipv6Rules: []
      resourceAccessRules: []
      virtualNetworkRules: [
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-App'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-App-Dev'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-App-UAT'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-Data'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-Data-Dev'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-Data-UAT'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Dev'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Perimeter1'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/PerimeterDev'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/PerimeterProd'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/PerimeterStage'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Pike-AVDS-svnet'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Prod'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/SQLProduction'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/SQLStage'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Stage'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/UAT'
          resourceGroup: 'Pike-Network-Group'
        }
      ]
    }
    publicNetworkAccess: 'Enabled'
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
  tags: {
    application: 'Azure Core Monitoring'
  }
}

resource storageaccountrgazu9454 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'storageaccountrgazu9454'
  properties: {
    allowBlobPublicAccess: true
    encryption: {
      keySource: 'Microsoft.Storage'
      services: {
        blob: {
          enabled: true
          keyType: 'Account'
        }
        file: {
          enabled: true
          keyType: 'Account'
        }
      }
    }
    minimumTlsVersion: 'TLS1_0'
    networkAcls: {
      bypass: 'None'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
  tags: {
    application: 'Tools4Ever'
  }
}

resource ASP_RGAzureCore_9707 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'ASP-RGAzureCore-9707'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: false
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 0
    perSiteScaling: false
    reserved: false
    targetWorkerCount: 0
    targetWorkerSizeId: 0
    zoneRedundant: false
  }
  sku: {
    capacity: 0
    family: 'Y'
    name: 'Y1'
    size: 'Y1'
    tier: 'Dynamic'
  }
  tags: {
    application: 'Tools4Ever'
  }
}

resource ASP_RGAzureCore_9e81 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'ASP-RGAzureCore-9e81'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: false
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 0
    perSiteScaling: false
    reserved: false
    targetWorkerCount: 0
    targetWorkerSizeId: 0
    zoneRedundant: false
  }
  sku: {
    capacity: 0
    family: 'Y'
    name: 'Y1'
    size: 'Y1'
    tier: 'Dynamic'
  }
  tags: {
    application: 'Tools4Ever'
  }
}

resource failure_anomalies_fa_tools4everfunction 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - fa-tools4everfunction'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/luisbasicbot/providers/microsoft.insights/actiongroups/application insights smart detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      FA_Tools4EverFunction.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource failure_anomalies_tools4everfunction 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - tools4everfunction'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/luisbasicbot/providers/microsoft.insights/actiongroups/application insights smart detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      Tools4EverFunction.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource AzureAutomationAccount_AzureRunAsCertificate 'Microsoft.Automation/automationAccounts/certificates@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'AzureRunAsCertificate'
  properties: {
    base64Value: null
    description: 'This certificate is used to authenticate with the service principal that was automatically created for this account. For details on this service principal and certificate, or to recreate them, go to this account’s Settings. For example usage, see the tutorial runbook in this account.'
    isExportable: true
    thumbprint: 'C0B5E24B2F469488B9D9210BB8D8286FD5097CE9'
  }
}

// description and fieldDefinitionValues are real, live configuration (not
// secret material -- ApplicationId/TenantId/SubscriptionId identifiers and a
// certificate *thumbprint*, never the certificate or its private key), but
// `az group export` never retrieves either field on an
// automationAccounts/connections resource (confirmed: the raw export JSON for
// this resource group omits both). Values confirmed live via
// `az resource show` 2026-10-06. Same pattern recurs on
// RG_Automation-Repository's Run As connections.
resource AzureAutomationAccount_AzureRunAsConnection 'Microsoft.Automation/automationAccounts/connections@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'AzureRunAsConnection'
  properties: {
    connectionType: {
      name: 'AzureServicePrincipal'
    }
    description: 'This connection contains information about the service principal that was automatically created for this automation account. For details on this service principal and its certificate, or to recreate them, go to this account’s Settings. For example usage, see the tutorial runbook in this account.'
    fieldDefinitionValues: {
      ApplicationId: '40c97ea6-a2f2-4a2f-b237-fe08dcf49e70'
      CertificateThumbprint: 'C0B5E24B2F469488B9D9210BB8D8286FD5097CE9'
      SubscriptionId: 'b0581a21-6e46-4017-b0f1-3530d11b35b3'
      TenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
  }
}

resource AzureAutomationAccount_Azure 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: AzureAutomationAccount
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

resource AzureAutomationAccount_AzureClassicCertificate 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: AzureAutomationAccount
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

resource AzureAutomationAccount_AzureServicePrincipal 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: AzureAutomationAccount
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

resource AzureAutomationAccount_Automation_Test 'Microsoft.Automation/automationAccounts/credentials@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Automation Test'
  properties: {
    description: 'Temp acct to test automation'
    password: null
    userName: 'svc_automatetest@pike.com'
  }
}

resource AzureAutomationAccount_Infrastructure_Automation 'Microsoft.Automation/automationAccounts/credentials@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Infrastructure Automation'
  properties: {
    description: 'This account has On-Prem and Online Exchange credentials needed to run commands  needed to run offboarding automation '
    password: null
    userName: 'svc_InfraAutomate@pike.com'
  }
}

resource AzureAutomationAccount_Offboard_Automation 'Microsoft.Automation/automationAccounts/credentials@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Offboard Automation'
  properties: {
    description: 'Offboard automation'
    password: null
    userName: 'svc-testservice@pikeenterprises.onmicrosoft.com'
  }
}

resource AzureAutomationAccount_OffBoarding_Hybrid_Worker 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'OffBoarding-Hybrid-Worker'
  properties: {
    credential: {
      name: 'Infrastructure Automation'
    }
  }
}

resource AzureAutomationAccount_OnPremiseWorkers 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'OnPremiseWorkers'
  properties: {
    credential: {
      name: 'Infrastructure Automation'
    }
  }
}

resource AzureAutomationAccount_AuditPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'AuditPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Accounts 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Accounts'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Advisor 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Advisor'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Aks 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Aks'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_AnalysisServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.AnalysisServices'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_ApiManagement 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.ApiManagement'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_AppConfiguration 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.AppConfiguration'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_ApplicationInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.ApplicationInsights'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Automation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Automation'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Batch 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Batch'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Billing 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Billing'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Cdn 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Cdn'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_CognitiveServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.CognitiveServices'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Compute 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Compute'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_ContainerInstance 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.ContainerInstance'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_ContainerRegistry 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.ContainerRegistry'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_CosmosDB 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.CosmosDB'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_DataBoxEdge 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.DataBoxEdge'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Databricks 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Databricks'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_DataFactory 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.DataFactory'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_DataLakeAnalytics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.DataLakeAnalytics'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_DataLakeStore 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.DataLakeStore'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_DataShare 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.DataShare'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_DeploymentManager 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.DeploymentManager'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_DesktopVirtualization 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.DesktopVirtualization'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_DevTestLabs 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.DevTestLabs'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Dns 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Dns'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_EventGrid 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.EventGrid'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_EventHub 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.EventHub'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_FrontDoor 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.FrontDoor'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Functions 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Functions'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_HDInsight 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.HDInsight'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_HealthcareApis 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.HealthcareApis'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_IotHub 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.IotHub'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_KeyVault 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.KeyVault'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Kusto 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Kusto'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_LogicApp 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.LogicApp'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_MachineLearning 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.MachineLearning'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Maintenance 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Maintenance'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_ManagedServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.ManagedServices'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_MarketplaceOrdering 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.MarketplaceOrdering'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Media 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Media'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Migrate 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Migrate'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Monitor 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Monitor'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Network 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Network'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_NotificationHubs 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.NotificationHubs'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_OperationalInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.OperationalInsights'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_PolicyInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.PolicyInsights'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_PowerBIEmbedded 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.PowerBIEmbedded'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_PrivateDns 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.PrivateDns'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_RecoveryServices 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.RecoveryServices'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_RedisCache 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.RedisCache'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_RedisEnterpriseCache 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.RedisEnterpriseCache'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Relay 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Relay'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_ResourceMover 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.ResourceMover'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Resources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Resources'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Security 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Security'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_SecurityInsights 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.SecurityInsights'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_ServiceBus 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.ServiceBus'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_ServiceFabric 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.ServiceFabric'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_SignalR 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.SignalR'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Sql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Sql'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_SqlVirtualMachine 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.SqlVirtualMachine'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Storage'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_StorageSync 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.StorageSync'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_StreamAnalytics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.StreamAnalytics'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Support 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Support'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_TrafficManager 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.TrafficManager'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Az_Websites 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Az.Websites'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_modules_AzureAutomationAccount_Azure 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Azure'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Azure_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Azure.Storage'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_AzureAD 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'AzureAD'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_AzureRM_Automation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'AzureRM.Automation'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_AzureRM_Compute 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'AzureRM.Compute'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_AzureRM_KeyVault 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'AzureRM.KeyVault'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_AzureRM_profile 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'AzureRM.profile'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_AzureRM_Resources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'AzureRM.Resources'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_AzureRM_Sql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'AzureRM.Sql'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_AzureRM_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'AzureRM.Storage'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_ComputerManagementDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'ComputerManagementDsc'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_ExchangeOnlineManagement 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'ExchangeOnlineManagement'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_GPRegistryPolicyParser 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'GPRegistryPolicyParser'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_ImportExcel 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'ImportExcel'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Microsoft_Online_SharePoint_PowerShell 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Microsoft.Online.SharePoint.PowerShell'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Microsoft_PowerShell_Core 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Microsoft.PowerShell.Core'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Microsoft_PowerShell_Diagnostics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Microsoft.PowerShell.Diagnostics'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Microsoft_PowerShell_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Microsoft.PowerShell.Management'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Microsoft_PowerShell_Security 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Microsoft.PowerShell.Security'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Microsoft_PowerShell_Utility 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Microsoft.PowerShell.Utility'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Microsoft_WSMan_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Microsoft.WSMan.Management'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_OneDrive 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'OneDrive'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_Orchestrator_AssetManagement_Cmdlets 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'Orchestrator.AssetManagement.Cmdlets'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_PSDscResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'PSDscResources'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_SecurityPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'SecurityPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_StateConfigCompositeResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'StateConfigCompositeResources'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_xDSCDomainjoin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'xDSCDomainjoin'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_xPowerShellExecutionPolicy 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'xPowerShellExecutionPolicy'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_xRemoteDesktopAdmin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: AzureAutomationAccount
  name: 'xRemoteDesktopAdmin'
  properties: {
    contentLink: {}
  }
}

resource AzureAutomationAccount_AzureAutomationTutorial 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: AzureAutomationAccount
  location: 'eastus'
  name: 'AzureAutomationTutorial'
  properties: {
    description: ' An example runbook which gets all the ARM resources using the Run As Account (Service Principal).'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'GraphPowerShell'
  }
}

resource AzureAutomationAccount_AzureAutomationTutorialPython2 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: AzureAutomationAccount
  location: 'eastus'
  name: 'AzureAutomationTutorialPython2'
  properties: {
    description: ' An example runbook which gets all the ARM resources using the Run As Account (Service Principal).'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'Python2'
  }
}

resource AzureAutomationAccount_AzureAutomationTutorialScript 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: AzureAutomationAccount
  location: 'eastus'
  name: 'AzureAutomationTutorialScript'
  properties: {
    description: ' An example runbook which gets all the ARM resources using the Run As Account (Service Principal).'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource AzureAutomationAccount_Offboarding 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: AzureAutomationAccount
  location: 'eastus'
  name: 'Offboarding'
  properties: {
    description: 'Offboarding'
    logActivityTrace: 9
    logProgress: true
    logVerbose: true
    runbookType: 'PowerShell'
  }
  tags: {
    application: 'Offboarding'
  }
}

resource AzureAutomationAccount_Offboarding_remove_permission 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: AzureAutomationAccount
  location: 'eastus'
  name: 'Offboarding-remove-permission'
  properties: {
    description: 'Removes mailbox permission'
    logActivityTrace: 9
    logProgress: true
    logVerbose: true
    runbookType: 'PowerShell'
  }
  tags: {
    Automation: 'Off Boarding'
  }
}

resource AzureAutomationAccount_Offboarding_test 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: AzureAutomationAccount
  location: 'eastus'
  name: 'Offboarding-test'
  properties: {
    description: 'undefined'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource AzureAutomationAccount_Offboarding_with_hide_from_GAL 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: AzureAutomationAccount
  location: 'eastus'
  name: 'Offboarding-with-hide-from-GAL'
  properties: {
    description: 'converts mailboxes to shared, gives managers rights to mailbox, gives managers access to OneDrive and sents link to that OneDrive'
    logActivityTrace: 9
    logProgress: true
    logVerbose: true
    runbookType: 'PowerShell'
  }
}

resource AzureAutomationAccount_Update_ModulesInAutomationToLatestVersion 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: AzureAutomationAccount
  location: 'eastus'
  name: 'Update-ModulesInAutomationToLatestVersion'
  properties: {
    description: 'This Azure/OMS Automation runbook imports the latest version on PowerShell Gallery of all modules in an \r\nAutomation account. By connecting the runbook to an Automation schedule, you can ensure all modules in\r\nyour Automation account stay up to date.\r\nIf a new module to import is specified, it will import that module from the PowerShell Gallery\r\nafter all other modules are updated from the gallery.'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource AzureAutomationAccount_PowerShell_5_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: AzureAutomationAccount
  location: 'eastus'
  name: 'PowerShell-5.1'
  properties: {
    defaultPackages: {
      az: '6.4.0'
    }
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: PowerShell & Runtime version: 5.1. It automatically populates Packages defined for PowerShell 5.1 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'PowerShell'
      version: '5.1'
    }
  }
}

resource AzureAutomationAccount_PowerShell_7_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: AzureAutomationAccount
  location: 'eastus'
  name: 'PowerShell-7.1'
  properties: {
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: PowerShell & Runtime version: 7.1. It automatically populates Packages defined for PowerShell 7.1 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'PowerShell'
      version: '7.1'
    }
  }
}

resource AzureAutomationAccount_PowerShell_7_2 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: AzureAutomationAccount
  location: 'eastus'
  name: 'PowerShell-7.2'
  properties: {
    defaultPackages: {
      az: '8.3.0'
      'azure cli': '2.56.0'
    }
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: PowerShell & Runtime version: 7.2. It automatically populates Packages defined for PowerShell 7.2 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'PowerShell'
      version: '7.2'
    }
  }
}

resource AzureAutomationAccount_Python_2_7 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: AzureAutomationAccount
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

resource AzureAutomationAccount_Python_3_10 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: AzureAutomationAccount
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

resource AzureAutomationAccount_Python_3_8 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: AzureAutomationAccount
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

resource SecurityCenterFree_hybridWorkspace5128 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'SecurityCenterFree(hybridWorkspace5128)'
  plan: {
    name: 'SecurityCenterFree(hybridworkspace5128)'
    product: 'OMSGallery/SecurityCenterFree'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: []
    workspaceResourceId: hybridworkspace5128.id
  }
}

resource SecurityCenterFree_LAW_AzureCoreMonitoring 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'SecurityCenterFree(LAW-AzureCoreMonitoring)'
  plan: {
    name: 'SecurityCenterFree(law-azurecoremonitoring)'
    product: 'OMSGallery/SecurityCenterFree'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: []
    workspaceResourceId: law_azurecoremonitoring.id
  }
}

resource saazurecored_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: saazurecored
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
    staticWebsite: {
      enabled: false
    }
  }
  sku: {
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource storageaccountrgazu9454_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: storageaccountrgazu9454
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_saazurecored_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: saazurecored
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
  }
  sku: {
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_storageaccountrgazu9454_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: storageaccountrgazu9454
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Web_sites_Tools4EverFunction 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp'
  location: 'East US'
  name: 'Tools4EverFunction'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: 'CE6E3171CF895029701B30D8A1D260EEF430B1DC4C90F4766DFF785D6DE1BCBC'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'tools4everfunction.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'tools4everfunction.scm.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: false
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: ASP_RGAzureCore_9707.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: -1
    }
    storageAccountRequired: false
  }
  tags: {
    application: 'Tools4Ever'
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=3af89488-37d8-43c3-92b5-1e1dd19fea1f;IngestionEndpoint=https://eastus-1.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=886ab0a1-9407-499c-a382-2015df6640f7'
    'hidden-link: /app-insights-instrumentation-key': '3af89488-37d8-43c3-92b5-1e1dd19fea1f'
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/RG-AzureCore/providers/microsoft.insights/components/Tools4EverFunction'
  }
}

resource Tools4EverFunction_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_Tools4EverFunction
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    application: 'Tools4Ever'
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=3af89488-37d8-43c3-92b5-1e1dd19fea1f;IngestionEndpoint=https://eastus-1.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=886ab0a1-9407-499c-a382-2015df6640f7'
    'hidden-link: /app-insights-instrumentation-key': '3af89488-37d8-43c3-92b5-1e1dd19fea1f'
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/RG-AzureCore/providers/microsoft.insights/components/Tools4EverFunction'
  }
}

resource Tools4EverFunction_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_Tools4EverFunction
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    application: 'Tools4Ever'
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=3af89488-37d8-43c3-92b5-1e1dd19fea1f;IngestionEndpoint=https://eastus-1.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=886ab0a1-9407-499c-a382-2015df6640f7'
    'hidden-link: /app-insights-instrumentation-key': '3af89488-37d8-43c3-92b5-1e1dd19fea1f'
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/RG-AzureCore/providers/microsoft.insights/components/Tools4EverFunction'
  }
}

resource Tools4EverFunction_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_Tools4EverFunction
  location: 'East US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    autoHealEnabled: false
    azureStorageAccounts: {}
    cors: {
      allowedOrigins: [
        'https://functions.azure.com'
        'https://functions-staging.azure.com'
        'https://functions-next.azure.com'
      ]
      supportCredentials: false
    }
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
    ]
    detailedErrorLoggingEnabled: false
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'AllAllowed'
    functionAppScaleLimit: 0
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: false
    http20ProxyFlag: 0
    httpLoggingEnabled: false
    ipSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    managedServiceIdentityId: 3868
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: -1
    phpVersion: '5.6'
    powerShellVersion: '~7'
    preWarmedInstanceCount: 0
    publishingUsername: '$Tools4EverFunction'
    remoteDebuggingEnabled: false
    requestTracingEnabled: false
    scmIpSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    scmIpSecurityRestrictionsUseMain: false
    scmMinTlsVersion: '1.0'
    scmType: 'None'
    use32BitWorkerProcess: true
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: false
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    application: 'Tools4Ever'
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=3af89488-37d8-43c3-92b5-1e1dd19fea1f;IngestionEndpoint=https://eastus-1.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=886ab0a1-9407-499c-a382-2015df6640f7'
    'hidden-link: /app-insights-instrumentation-key': '3af89488-37d8-43c3-92b5-1e1dd19fea1f'
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/RG-AzureCore/providers/microsoft.insights/components/Tools4EverFunction'
  }
}

resource Tools4EverFunction_tools4everfunction_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_Tools4EverFunction
  location: 'East US'
  name: 'tools4everfunction.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'Tools4EverFunction'
  }
}

resource saazurecored_default_bootdiagnostics_opengearl_52b05b20_7153_4753_8b32_120746c406d4 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: saazurecored_default
  name: 'bootdiagnostics-opengearl-52b05b20-7153-4753-8b32-120746c406d4'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_vhds 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: saazurecored_default
  name: 'vhds'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Container'
  }
  dependsOn: [
    saazurecored
  ]
}

resource storageaccountrgazu9454_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: storageaccountrgazu9454_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    storageaccountrgazu9454
  ]
}

resource storageaccountrgazu9454_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: storageaccountrgazu9454_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    storageaccountrgazu9454
  ]
}

resource storageaccountrgazu9454_default_tools4everfunctiona45d 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_storageaccountrgazu9454_default
  name: 'tools4everfunctiona45d'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    storageaccountrgazu9454
  ]
}

resource saazurecored_default_SchemasTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/SchemasTable'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADDiagnosticInfrastructureLogsTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADDiagnosticInfrastructureLogsTable'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1HP10DV2S20250329 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1HP10DV2S20250329'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1HP10DV2S20250408 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1HP10DV2S20250408'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1HP10DV2S20250418 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1HP10DV2S20250418'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1HP10DV2S20250428 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1HP10DV2S20250428'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1HP10DV2S20250508 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1HP10DV2S20250508'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1HP10DV2S20250518 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1HP10DV2S20250518'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1HP10DV2S20250528 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1HP10DV2S20250528'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1HP10DV2S20250607 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1HP10DV2S20250607'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1HP10DV2S20250617 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1HP10DV2S20250617'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1HP10DV2S20250627 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1HP10DV2S20250627'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1HP10DV2S20250707 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1HP10DV2S20250707'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1HP10DV2S20250717 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1HP10DV2S20250717'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1HP10DV2S20250727 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1HP10DV2S20250727'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1HP10DV2S20250806 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1HP10DV2S20250806'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1MP10DV2S20250329 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1MP10DV2S20250329'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1MP10DV2S20250408 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1MP10DV2S20250408'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1MP10DV2S20250418 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1MP10DV2S20250418'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1MP10DV2S20250428 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1MP10DV2S20250428'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1MP10DV2S20250508 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1MP10DV2S20250508'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1MP10DV2S20250518 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1MP10DV2S20250518'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1MP10DV2S20250528 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1MP10DV2S20250528'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1MP10DV2S20250607 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1MP10DV2S20250607'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1MP10DV2S20250617 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1MP10DV2S20250617'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1MP10DV2S20250627 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1MP10DV2S20250627'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1MP10DV2S20250707 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1MP10DV2S20250707'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1MP10DV2S20250717 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1MP10DV2S20250717'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1MP10DV2S20250727 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1MP10DV2S20250727'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADMetricsPT1MP10DV2S20250806 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADMetricsPT1MP10DV2S20250806'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADPerformanceCountersTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADPerformanceCountersTable'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

resource saazurecored_default_WADWindowsEventLogsTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'saazurecored/default/WADWindowsEventLogsTable'
  properties: {}
  dependsOn: [
    saazurecored
  ]
}

// workloads/hcm-automations/prod/rg-hcm-automations-prod/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-hcm-automations-prod' (844758ea-a053-40b7-a212-dc15a40ab0a8), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (5); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   3  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//   1  microsoft.insights/actionGroups properties.logicAppReceivers
//   1  microsoft.insights/actionGroups properties.webhookReceivers
//
// Curated out of the export (743 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  app-artifact: functions are deployed by the app's own pipeline. Covers deployment slots too -- a slot has its own functions child, and the export writes read-only fields on it
//   1  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   13  app-insights-default: default smart-detection rules
//   686  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource Application_Insights_Smart_Detection 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'Application Insights Smart Detection'
  properties: {
    armRoleReceivers: [
      {
        name: 'Monitoring Contributor'
        roleId: '749f88d5-cbae-40b8-bcfc-e573ddc772fa'
        useCommonAlertSchema: true
      }
      {
        name: 'Monitoring Reader'
        roleId: '43d0d8ad-25c7-4714-9337-8ba259a9fe05'
        useCommonAlertSchema: true
      }
    ]
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: []
    enabled: true
    eventHubReceivers: []
    groupShortName: 'SmartDetect'
    itsmReceivers: []
    smsReceivers: []
    voiceReceivers: []
  }
}

resource log_hcm_automations_prod 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus2'
  name: 'log-hcm-automations-prod'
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
      name: 'PerGB2018'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
  tags: {
    'cost-center': 'HRIS'
    environment: 'prod'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
}

resource sthcmautoprod 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus2'
  name: 'sthcmautoprod'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    allowSharedKeyAccess: false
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
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    publicNetworkAccess: 'Enabled'
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
  tags: {
    'cost-center': 'HRIS'
    environment: 'prod'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
}

resource asp_hcm_automations_prod 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US 2'
  name: 'asp-hcm-automations-prod'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: false
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 1
    perSiteScaling: false
    reserved: true
    targetWorkerCount: 0
    targetWorkerSizeId: 0
    zoneRedundant: false
  }
  sku: {
    capacity: 0
    family: 'FC'
    name: 'FC1'
    size: 'FC1'
    tier: 'FlexConsumption'
  }
  tags: {
    'cost-center': 'HRIS'
    environment: 'prod'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
}

resource appi_hcm_automations_prod 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus2'
  name: 'appi-hcm-automations-prod'
  properties: {
    Application_Type: 'web'
    DisableLocalAuth: true
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: log_hcm_automations_prod.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
  tags: {
    'cost-center': 'HRIS'
    environment: 'prod'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
}

resource sthcmautoprod_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sthcmautoprod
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
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_sthcmautoprod_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sthcmautoprod
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource func_hcm_automations_prod_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_hcm_automations_prod
  location: 'East US 2'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'cost-center': 'HRIS'
    environment: 'prod'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
}

resource func_hcm_automations_prod_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_hcm_automations_prod
  location: 'East US 2'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'cost-center': 'HRIS'
    environment: 'prod'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
}

resource func_hcm_automations_prod_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: func_hcm_automations_prod
  location: 'East US 2'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    autoHealEnabled: false
    azureStorageAccounts: {}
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
    ftpsState: 'Disabled'
    functionAppScaleLimit: 100
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: true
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
    managedServiceIdentityId: 39464
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publicNetworkAccess: 'Enabled'
    publishingUsername: '$func-hcm-automations-prod'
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
    scmMinTlsVersion: '1.2'
    scmType: 'None'
    use32BitWorkerProcess: false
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
    'cost-center': 'HRIS'
    environment: 'prod'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
}

resource func_hcm_automations_prod_func_hcm_automations_prod_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: func_hcm_automations_prod
  location: 'East US 2'
  name: 'func-hcm-automations-prod.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'func-hcm-automations-prod'
  }
}

resource sthcmautoprod_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sthcmautoprod_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sthcmautoprod
  ]
}

resource sthcmautoprod_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sthcmautoprod_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sthcmautoprod
  ]
}

resource sthcmautoprod_default_deployment_package 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sthcmautoprod_default
  name: 'deployment-package'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sthcmautoprod
  ]
}

resource sthcmautoprod_default_que_hcm_automations_engineering_census_validation 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'sthcmautoprod/default/que-hcm-automations-engineering-census-validation'
  properties: {
    metadata: {}
  }
  dependsOn: [
    sthcmautoprod
  ]
}

resource func_hcm_automations_prod 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,linux'
  location: 'East US 2'
  name: 'func-hcm-automations-prod'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: 'CC9FF71D09A4E867825CF116A67B7F01841960CE90905A461F3F08DF378026B8'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    functionAppConfig: {
      deployment: {
        storage: {
          authentication: {
            type: 'SystemAssignedIdentity'
          }
          type: 'blobContainer'
          value: 'https://sthcmautoprod.blob.core.windows.net/deployment-package'
        }
      }
      runtime: {
        name: 'python'
        version: '3.11'
      }
      scaleAndConcurrency: {
        alwaysReady: [
          {
            instanceCount: 1
            name: 'http'
          }
        ]
        instanceMemoryMB: 2048
        maximumInstanceCount: 40
      }
    }
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'func-hcm-automations-prod.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'func-hcm-automations-prod.scm.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: true
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      backupRestoreTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: true
    scmSiteAlsoStopped: false
    serverFarmId: asp_hcm_automations_prod.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 100
      http20Enabled: true
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'cost-center': 'HRIS'
    environment: 'prod'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
  dependsOn: [
    sthcmautoprod
  ]
}

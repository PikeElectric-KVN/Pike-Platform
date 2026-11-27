// workloads/it-infrastructure/prod/rg-func-s1-maintenance-pause/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-func-s1-maintenance-pause' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (3); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   3  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (756 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   4  app-artifact: functions are deployed by the app's own pipeline. Covers deployment slots too -- a slot has its own functions child, and the export writes read-only fields on it
//   10  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   13  app-insights-default: default smart-detection rules
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   1  secret: secrets never belong in code; values are managed outside Git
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
    logicAppReceivers: []
    smsReceivers: []
    voiceReceivers: []
    webhookReceivers: []
  }
}

resource kv_it_s1_maintenance_pau 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-it-s1-maintenance-pau'
  properties: {
    accessPolicies: []
    enableRbacAuthorization: true
    enableSoftDelete: true
    enabledForDeployment: false
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kv-it-s1-maintenance-pau.vault.azure.net/'
  }
}

resource law_func_it_s1_maintenan 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-func-it-s1-maintenan'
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
      name: 'PerGB2018'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource safuncitmaintenancepause 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'safuncitmaintenancepause'
  properties: {
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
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
}

resource asp_func_it_s1_maintenance_pause 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'asp-func-it-s1-maintenance-pause'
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
}

resource insights_func_it_s1_main 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'insights-func-it-s1-main'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'Redfield'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: law_func_it_s1_maintenan.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource safuncitmaintenancepause_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: safuncitmaintenancepause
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

resource Microsoft_Storage_storageAccounts_fileServices_safuncitmaintenancepause_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: safuncitmaintenancepause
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
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource func_it_s1_maintenance_pause 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp'
  location: 'East US'
  name: 'func-it-s1-maintenance-pause'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: 'FE616BEEB837AD0B779F252F2DF955AC6360C63F86AA445A24C138AA97E72784'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'func-it-s1-maintenance-pause.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'func-it-s1-maintenance-pause.scm.azurewebsites.net'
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
      backupRestoreTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: asp_func_it_s1_maintenance_pause.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 200
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=1a797733-234f-4b9a-a962-4664967124cb;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=afc82204-f139-495a-9182-e7992bda9990'
    'hidden-link: /app-insights-instrumentation-key': '1a797733-234f-4b9a-a962-4664967124cb'
    'hidden-link: /app-insights-resource-id': '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-func-s1-maintenance-pause/providers/microsoft.insights/components/insights-func-it-s1-main'
  }
}

resource func_it_s1_maintenance_pause_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_it_s1_maintenance_pause
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=1a797733-234f-4b9a-a962-4664967124cb;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=afc82204-f139-495a-9182-e7992bda9990'
    'hidden-link: /app-insights-instrumentation-key': '1a797733-234f-4b9a-a962-4664967124cb'
    'hidden-link: /app-insights-resource-id': '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-func-s1-maintenance-pause/providers/microsoft.insights/components/insights-func-it-s1-main'
  }
}

resource func_it_s1_maintenance_pause_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_it_s1_maintenance_pause
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=1a797733-234f-4b9a-a962-4664967124cb;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=afc82204-f139-495a-9182-e7992bda9990'
    'hidden-link: /app-insights-instrumentation-key': '1a797733-234f-4b9a-a962-4664967124cb'
    'hidden-link: /app-insights-resource-id': '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-func-s1-maintenance-pause/providers/microsoft.insights/components/insights-func-it-s1-main'
  }
}

resource func_it_s1_maintenance_pause_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: func_it_s1_maintenance_pause
  location: 'East US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    autoHealEnabled: false
    azureStorageAccounts: {}
    cors: {
      allowedOrigins: [
        'https://portal.azure.com'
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
    ftpsState: 'FtpsOnly'
    functionAppScaleLimit: 200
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
    managedServiceIdentityId: 28170
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v8.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publishingUsername: '$func-it-s1-maintenance-pause'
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
    websiteTimeZone: 'Eastern Standard Time'
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=1a797733-234f-4b9a-a962-4664967124cb;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=afc82204-f139-495a-9182-e7992bda9990'
    'hidden-link: /app-insights-instrumentation-key': '1a797733-234f-4b9a-a962-4664967124cb'
    'hidden-link: /app-insights-resource-id': '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-func-s1-maintenance-pause/providers/microsoft.insights/components/insights-func-it-s1-main'
  }
}

resource func_it_s1_maintenance_pause_func_it_s1_maintenance_pause_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: func_it_s1_maintenance_pause
  location: 'East US'
  name: 'func-it-s1-maintenance-pause.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'func-it-s1-maintenance-pause'
  }
}

resource safuncitmaintenancepause_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: safuncitmaintenancepause_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    safuncitmaintenancepause
  ]
}

resource safuncitmaintenancepause_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: safuncitmaintenancepause_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    safuncitmaintenancepause
  ]
}

resource safuncitmaintenancepause_default_maintenance_pause 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: safuncitmaintenancepause_default
  name: 'maintenance-pause'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    safuncitmaintenancepause
  ]
}

resource safuncitmaintenancepause_default_func_it_s1_maintenance_pausedjq227xtjzguo 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_safuncitmaintenancepause_default
  name: 'func-it-s1-maintenance-pausedjq227xtjzguo'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    safuncitmaintenancepause
  ]
}

resource safuncitmaintenancepause_default_dev_maintenance 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'safuncitmaintenancepause/default/dev-maintenance'
  properties: {
    metadata: {}
  }
  dependsOn: [
    safuncitmaintenancepause
  ]
}

resource safuncitmaintenancepause_default_prtg_maintenance 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'safuncitmaintenancepause/default/prtg-maintenance'
  properties: {
    metadata: {}
  }
  dependsOn: [
    safuncitmaintenancepause
  ]
}

resource safuncitmaintenancepause_default_AzureFunctionsDiagnosticEvents202507 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncitmaintenancepause/default/AzureFunctionsDiagnosticEvents202507'
  properties: {}
  dependsOn: [
    safuncitmaintenancepause
  ]
}

resource safuncitmaintenancepause_default_AzureFunctionsDiagnosticEvents202508 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncitmaintenancepause/default/AzureFunctionsDiagnosticEvents202508'
  properties: {}
  dependsOn: [
    safuncitmaintenancepause
  ]
}

resource safuncitmaintenancepause_default_AzureFunctionsDiagnosticEvents202509 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncitmaintenancepause/default/AzureFunctionsDiagnosticEvents202509'
  properties: {}
  dependsOn: [
    safuncitmaintenancepause
  ]
}

resource safuncitmaintenancepause_default_AzureFunctionsDiagnosticEvents202510 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncitmaintenancepause/default/AzureFunctionsDiagnosticEvents202510'
  properties: {}
  dependsOn: [
    safuncitmaintenancepause
  ]
}

resource safuncitmaintenancepause_default_AzureFunctionsDiagnosticEvents202511 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncitmaintenancepause/default/AzureFunctionsDiagnosticEvents202511'
  properties: {}
  dependsOn: [
    safuncitmaintenancepause
  ]
}

resource safuncitmaintenancepause_default_AzureFunctionsDiagnosticEvents202512 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncitmaintenancepause/default/AzureFunctionsDiagnosticEvents202512'
  properties: {}
  dependsOn: [
    safuncitmaintenancepause
  ]
}

resource safuncitmaintenancepause_default_AzureFunctionsDiagnosticEvents202601 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncitmaintenancepause/default/AzureFunctionsDiagnosticEvents202601'
  properties: {}
  dependsOn: [
    safuncitmaintenancepause
  ]
}

resource safuncitmaintenancepause_default_AzureFunctionsDiagnosticEvents202602 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncitmaintenancepause/default/AzureFunctionsDiagnosticEvents202602'
  properties: {}
  dependsOn: [
    safuncitmaintenancepause
  ]
}

resource safuncitmaintenancepause_default_AzureFunctionsDiagnosticEvents202603 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncitmaintenancepause/default/AzureFunctionsDiagnosticEvents202603'
  properties: {}
  dependsOn: [
    safuncitmaintenancepause
  ]
}

resource safuncitmaintenancepause_default_AzureFunctionsDiagnosticEvents202604 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncitmaintenancepause/default/AzureFunctionsDiagnosticEvents202604'
  properties: {}
  dependsOn: [
    safuncitmaintenancepause
  ]
}

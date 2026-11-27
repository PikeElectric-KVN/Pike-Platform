// workloads/it-infrastructure/prod/rg-func-validemails/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-func-validemails' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (2); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   2  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (754 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   3  app-artifact: functions are deployed by the app's own pipeline. Covers deployment slots too -- a slot has its own functions child, and the export writes read-only fields on it
//   10  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   13  app-insights-default: default smart-detection rules
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource mi_func_validemails_edw_fabric 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  location: 'eastus'
  name: 'mi-func-validemails-edw-fabric'
  properties: {
    assignmentRestrictions: {
      providers: []
    }
    isolationScope: 'None'
  }
}

resource law_func_validemails 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-func-validemails'
  properties: {
    features: {
      enableLogAccessUsingOnlyResourcePermissions: false
      legacy: 0
      searchVersion: 1
    }
    forceCmkForQuery: true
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
}

resource safuncvalidemailsdistv7y 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'safuncvalidemailsdistv7y'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: true
    allowSharedKeyAccess: true
    defaultToOAuthAuthentication: false
    encryption: {
      identity: {}
      keySource: 'Microsoft.Storage'
      requireInfrastructureEncryption: true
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
    isLocalUserEnabled: false
    isSftpEnabled: false
    largeFileSharesState: 'Disabled'
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      bypass: 'AzureServices'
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

resource asp_func_validemails 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'asp-func-validemails'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: false
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 1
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

resource failure_anomalies_ai_func_validemails 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - ai-func-validemails'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourcegroups/rg-func-s1-maintenance-pause/providers/microsoft.insights/actiongroups/application insights smart detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      ai_func_validemails.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource ai_func_validemails 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'ai-func-validemails'
  properties: {
    Application_Type: 'web'
    DisableIpMasking: true
    DisableLocalAuth: false
    ForceCustomerStorageForProfiler: false
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 365
    SamplingPercentage: json('100')
    WorkspaceResourceId: law_func_validemails.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource safuncvalidemailsdistv7y_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: safuncvalidemailsdistv7y
  name: 'default'
  properties: {
    containerDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      days: 6
      enabled: true
    }
    isVersioningEnabled: false
    staticWebsite: {
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_safuncvalidemailsdistv7y_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: safuncvalidemailsdistv7y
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

resource func_validemails 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned, UserAssigned'
    userAssignedIdentities: {
      '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourcegroups/rg-func-validemails/providers/Microsoft.ManagedIdentity/userAssignedIdentities/mi-func-validemails-edw-fabric': {}
    }
  }
  kind: 'functionapp'
  location: 'East US'
  name: 'func-validemails'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Optional'
    containerSize: 1536
    customDomainVerificationId: 'FE616BEEB837AD0B779F252F2DF955AC6360C63F86AA445A24C138AA97E72784'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'func-validemails.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'func-validemails.scm.azurewebsites.net'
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
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: asp_func_validemails.id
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
    'hidden-link: /app-insights-resource-id': '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-func-validemails/providers/microsoft.insights/components/ai-func-validemails'
  }
}

resource func_validemails_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_validemails
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-func-validemails/providers/microsoft.insights/components/ai-func-validemails'
  }
}

resource func_validemails_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_validemails
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-func-validemails/providers/microsoft.insights/components/ai-func-validemails'
  }
}

resource func_validemails_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: func_validemails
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
    managedServiceIdentityId: 29181
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    powerShellVersion: '7.4'
    preWarmedInstanceCount: 0
    publicNetworkAccess: 'Enabled'
    publishingUsername: '$func-validemails'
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
    websiteTimeZone: 'Eastern Standard Time'
    xManagedServiceIdentityId: 59459
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-func-validemails/providers/microsoft.insights/components/ai-func-validemails'
  }
}

resource func_validemails_func_validemails_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: func_validemails
  location: 'East US'
  name: 'func-validemails.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'func-validemails'
  }
}

resource safuncvalidemailsdistv7y_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: safuncvalidemailsdistv7y_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    safuncvalidemailsdistv7y
  ]
}

resource safuncvalidemailsdistv7y_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: safuncvalidemailsdistv7y_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    safuncvalidemailsdistv7y
  ]
}

resource safuncvalidemailsdistv7y_default_AzureFunctionsDiagnosticEvents202507 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncvalidemailsdistv7y/default/AzureFunctionsDiagnosticEvents202507'
  properties: {}
  dependsOn: [
    safuncvalidemailsdistv7y
  ]
}

resource safuncvalidemailsdistv7y_default_AzureFunctionsDiagnosticEvents202508 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncvalidemailsdistv7y/default/AzureFunctionsDiagnosticEvents202508'
  properties: {}
  dependsOn: [
    safuncvalidemailsdistv7y
  ]
}

resource safuncvalidemailsdistv7y_default_AzureFunctionsDiagnosticEvents202509 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncvalidemailsdistv7y/default/AzureFunctionsDiagnosticEvents202509'
  properties: {}
  dependsOn: [
    safuncvalidemailsdistv7y
  ]
}

resource safuncvalidemailsdistv7y_default_AzureFunctionsDiagnosticEvents202510 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncvalidemailsdistv7y/default/AzureFunctionsDiagnosticEvents202510'
  properties: {}
  dependsOn: [
    safuncvalidemailsdistv7y
  ]
}

resource safuncvalidemailsdistv7y_default_AzureFunctionsDiagnosticEvents202511 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncvalidemailsdistv7y/default/AzureFunctionsDiagnosticEvents202511'
  properties: {}
  dependsOn: [
    safuncvalidemailsdistv7y
  ]
}

resource safuncvalidemailsdistv7y_default_AzureFunctionsDiagnosticEvents202512 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncvalidemailsdistv7y/default/AzureFunctionsDiagnosticEvents202512'
  properties: {}
  dependsOn: [
    safuncvalidemailsdistv7y
  ]
}

resource safuncvalidemailsdistv7y_default_AzureFunctionsDiagnosticEvents202601 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncvalidemailsdistv7y/default/AzureFunctionsDiagnosticEvents202601'
  properties: {}
  dependsOn: [
    safuncvalidemailsdistv7y
  ]
}

resource safuncvalidemailsdistv7y_default_AzureFunctionsDiagnosticEvents202602 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncvalidemailsdistv7y/default/AzureFunctionsDiagnosticEvents202602'
  properties: {}
  dependsOn: [
    safuncvalidemailsdistv7y
  ]
}

resource safuncvalidemailsdistv7y_default_AzureFunctionsDiagnosticEvents202603 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncvalidemailsdistv7y/default/AzureFunctionsDiagnosticEvents202603'
  properties: {}
  dependsOn: [
    safuncvalidemailsdistv7y
  ]
}

resource safuncvalidemailsdistv7y_default_AzureFunctionsDiagnosticEvents202604 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'safuncvalidemailsdistv7y/default/AzureFunctionsDiagnosticEvents202604'
  properties: {}
  dependsOn: [
    safuncvalidemailsdistv7y
  ]
}

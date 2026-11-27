// workloads/sandbox/nonprod/rg-pike-exchange-cleanup-dev-eus/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-pike-exchange-cleanup-dev-eus' (2b456635-429a-44af-9a5b-22912f404e38), in mode: adoption. Exports are a starting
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
// Curated out of the export (746 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  app-artifact: functions are deployed by the app's own pipeline. Covers deployment slots too -- a slot has its own functions child, and the export writes read-only fields on it
//   3  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   13  app-insights-default: default smart-detection rules
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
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
  tags: {
    version: '64b4ee5ee91b17289e076c51b8c14fc5de427923'
  }
}

resource func_pike_exchange_cleanup_dev_eus_deployment_identity 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  location: 'eastus'
  name: 'func-pike-exchange-cleanup-dev-eus-deployment-identity'
  properties: {
    assignmentRestrictions: {
      providers: []
    }
    isolationScope: 'None'
  }
  tags: {
    application: 'azfn-exchange-group-cleanup'
    architecture: 'serverless'
    criticality: 'medium'
    dataClassification: 'internal'
    environment: 'dev'
    landingZone: 'shared'
    managedBy: 'bicep'
    operationsTeam: 'platform'
    owner: 'PikeElectric'
    sourceRepository: 'PikeElectric/azfn-exchange-group-cleanup'
    version: '64b4ee5ee91b17289e076c51b8c14fc5de427923'
    workload: 'exchange-group-cleanup'
  }
}

resource law_pike_exchange_cleanup_dev_eus 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-pike-exchange-cleanup-dev-eus'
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
  tags: {
    application: 'azfn-exchange-group-cleanup'
    architecture: 'serverless'
    criticality: 'medium'
    dataClassification: 'internal'
    environment: 'dev'
    landingZone: 'shared'
    managedBy: 'bicep'
    operationsTeam: 'platform'
    owner: 'PikeElectric'
    sourceRepository: 'PikeElectric/azfn-exchange-group-cleanup'
    version: '64b4ee5ee91b17289e076c51b8c14fc5de427923'
    workload: 'exchange-group-cleanup'
  }
}

resource sapikeexclndveus01 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'sapikeexclndveus01'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    allowSharedKeyAccess: true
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
    application: 'azfn-exchange-group-cleanup'
    architecture: 'serverless'
    criticality: 'medium'
    dataClassification: 'internal'
    environment: 'dev'
    landingZone: 'shared'
    managedBy: 'bicep'
    operationsTeam: 'platform'
    owner: 'PikeElectric'
    sourceRepository: 'PikeElectric/azfn-exchange-group-cleanup'
    version: '64b4ee5ee91b17289e076c51b8c14fc5de427923'
    workload: 'exchange-group-cleanup'
  }
}

resource plan_pike_exchange_cleanup_dev_eus 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'plan-pike-exchange-cleanup-dev-eus'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: false
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 0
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
    application: 'azfn-exchange-group-cleanup'
    architecture: 'serverless'
    criticality: 'medium'
    dataClassification: 'internal'
    environment: 'dev'
    landingZone: 'shared'
    managedBy: 'bicep'
    operationsTeam: 'platform'
    owner: 'PikeElectric'
    sourceRepository: 'PikeElectric/azfn-exchange-group-cleanup'
    version: '64b4ee5ee91b17289e076c51b8c14fc5de427923'
    workload: 'exchange-group-cleanup'
  }
}

resource appi_pike_exchange_cleanup_dev_eus 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'appi-pike-exchange-cleanup-dev-eus'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: law_pike_exchange_cleanup_dev_eus.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
  tags: {
    application: 'azfn-exchange-group-cleanup'
    architecture: 'serverless'
    criticality: 'medium'
    dataClassification: 'internal'
    environment: 'dev'
    landingZone: 'shared'
    managedBy: 'bicep'
    operationsTeam: 'platform'
    owner: 'PikeElectric'
    sourceRepository: 'PikeElectric/azfn-exchange-group-cleanup'
    version: '64b4ee5ee91b17289e076c51b8c14fc5de427923'
    workload: 'exchange-group-cleanup'
  }
}

resource sapikeexclndveus01_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sapikeexclndveus01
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
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_sapikeexclndveus01_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sapikeexclndveus01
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

resource func_pike_exchange_cleanup_dev_eus_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_pike_exchange_cleanup_dev_eus
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
  tags: {
    application: 'azfn-exchange-group-cleanup'
    architecture: 'serverless'
    criticality: 'medium'
    dataClassification: 'internal'
    environment: 'dev'
    'hidden-link: /app-insights-resource-id': '/subscriptions/2b456635-429a-44af-9a5b-22912f404e38/resourceGroups/rg-pike-exchange-cleanup-dev-eus/providers/microsoft.insights/components/appi-pike-exchange-cleanup-dev-eus'
    landingZone: 'shared'
    managedBy: 'bicep'
    operationsTeam: 'platform'
    owner: 'PikeElectric'
    sourceRepository: 'PikeElectric/azfn-exchange-group-cleanup'
    version: '64b4ee5ee91b17289e076c51b8c14fc5de427923'
    workload: 'exchange-group-cleanup'
  }
}

resource func_pike_exchange_cleanup_dev_eus_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_pike_exchange_cleanup_dev_eus
  location: 'East US'
  name: 'scm'
  properties: {
    allow: false
  }
  tags: {
    application: 'azfn-exchange-group-cleanup'
    architecture: 'serverless'
    criticality: 'medium'
    dataClassification: 'internal'
    environment: 'dev'
    'hidden-link: /app-insights-resource-id': '/subscriptions/2b456635-429a-44af-9a5b-22912f404e38/resourceGroups/rg-pike-exchange-cleanup-dev-eus/providers/microsoft.insights/components/appi-pike-exchange-cleanup-dev-eus'
    landingZone: 'shared'
    managedBy: 'bicep'
    operationsTeam: 'platform'
    owner: 'PikeElectric'
    sourceRepository: 'PikeElectric/azfn-exchange-group-cleanup'
    version: '64b4ee5ee91b17289e076c51b8c14fc5de427923'
    workload: 'exchange-group-cleanup'
  }
}

resource func_pike_exchange_cleanup_dev_eus_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: func_pike_exchange_cleanup_dev_eus
  location: 'East US'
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
    managedServiceIdentityId: 43154
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publishingUsername: 'REDACTED'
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
    xManagedServiceIdentityId: 43155
  }
  tags: {
    application: 'azfn-exchange-group-cleanup'
    architecture: 'serverless'
    criticality: 'medium'
    dataClassification: 'internal'
    environment: 'dev'
    'hidden-link: /app-insights-resource-id': '/subscriptions/2b456635-429a-44af-9a5b-22912f404e38/resourceGroups/rg-pike-exchange-cleanup-dev-eus/providers/microsoft.insights/components/appi-pike-exchange-cleanup-dev-eus'
    landingZone: 'shared'
    managedBy: 'bicep'
    operationsTeam: 'platform'
    owner: 'PikeElectric'
    sourceRepository: 'PikeElectric/azfn-exchange-group-cleanup'
    version: '64b4ee5ee91b17289e076c51b8c14fc5de427923'
    workload: 'exchange-group-cleanup'
  }
}

resource func_pike_exchange_cleanup_dev_eus_func_pike_exchange_cleanup_dev_eus_gkhwg7g6bzb5c8gk_eastus_01_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: func_pike_exchange_cleanup_dev_eus
  location: 'East US'
  name: 'func-pike-exchange-cleanup-dev-eus-gkhwg7g6bzb5c8gk.eastus-01.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'func-pike-exchange-cleanup-dev-eus'
  }
}

resource sapikeexclndveus01_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sapikeexclndveus01_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sapikeexclndveus01
  ]
}

resource sapikeexclndveus01_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sapikeexclndveus01_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sapikeexclndveus01
  ]
}

resource sapikeexclndveus01_default_func_pike_exchange_cleanup_dev_eus_deployments 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sapikeexclndveus01_default
  name: 'func-pike-exchange-cleanup-dev-eus-deployments'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sapikeexclndveus01
  ]
}

resource sapikeexclndveus01_default_disabled_users_queue 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'sapikeexclndveus01/default/disabled-users-queue'
  properties: {
    metadata: {}
  }
  dependsOn: [
    sapikeexclndveus01
  ]
}

resource sapikeexclndveus01_default_disabled_users_queue_poison 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'sapikeexclndveus01/default/disabled-users-queue-poison'
  properties: {
    metadata: {}
  }
  dependsOn: [
    sapikeexclndveus01
  ]
}

resource sapikeexclndveus01_default_manual_cleanup_queue 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'sapikeexclndveus01/default/manual-cleanup-queue'
  properties: {
    metadata: {}
  }
  dependsOn: [
    sapikeexclndveus01
  ]
}

resource sapikeexclndveus01_default_run_summary_queue 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'sapikeexclndveus01/default/run-summary-queue'
  properties: {
    metadata: {}
  }
  dependsOn: [
    sapikeexclndveus01
  ]
}

resource func_pike_exchange_cleanup_dev_eus 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned, UserAssigned'
    userAssignedIdentities: {
      '/subscriptions/2b456635-429a-44af-9a5b-22912f404e38/resourcegroups/rg-pike-exchange-cleanup-dev-eus/providers/Microsoft.ManagedIdentity/userAssignedIdentities/func-pike-exchange-cleanup-dev-eus-deployment-identity': {}
    }
  }
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'func-pike-exchange-cleanup-dev-eus'
  properties: {
    autoGeneratedDomainNameLabelScope: 'SubscriptionReuse'
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '480B5AEE33C0B9CA92C6F5A7F708386F7593424FE70EDC86F296A1A6613C55F2'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    functionAppConfig: {
      deployment: {
        storage: {
          authentication: {
            type: 'UserAssignedIdentity'
            userAssignedIdentityResourceId: func_pike_exchange_cleanup_dev_eus_deployment_identity.id
          }
          type: 'blobContainer'
          value: 'https://sapikeexclndveus01.blob.core.windows.net/func-pike-exchange-cleanup-dev-eus-deployments'
        }
      }
      runtime: {
        name: 'python'
        version: '3.11'
      }
      scaleAndConcurrency: {
        instanceMemoryMB: 512
        maximumInstanceCount: 5
      }
    }
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'func-pike-exchange-cleanup-dev-eus-gkhwg7g6bzb5c8gk.eastus-01.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'func-pike-exchange-cleanup-dev-eus-gkhwg7g6bzb5c8gk.scm.eastus-01.azurewebsites.net'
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
    serverFarmId: plan_pike_exchange_cleanup_dev_eus.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 100
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    application: 'azfn-exchange-group-cleanup'
    architecture: 'serverless'
    criticality: 'medium'
    dataClassification: 'internal'
    environment: 'dev'
    'hidden-link: /app-insights-resource-id': '/subscriptions/2b456635-429a-44af-9a5b-22912f404e38/resourceGroups/rg-pike-exchange-cleanup-dev-eus/providers/microsoft.insights/components/appi-pike-exchange-cleanup-dev-eus'
    landingZone: 'shared'
    managedBy: 'bicep'
    operationsTeam: 'platform'
    owner: 'PikeElectric'
    sourceRepository: 'PikeElectric/azfn-exchange-group-cleanup'
    version: '64b4ee5ee91b17289e076c51b8c14fc5de427923'
    workload: 'exchange-group-cleanup'
  }
  dependsOn: [
    sapikeexclndveus01
  ]
}

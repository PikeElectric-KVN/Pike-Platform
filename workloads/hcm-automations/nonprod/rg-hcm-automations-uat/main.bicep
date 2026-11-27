// workloads/hcm-automations/nonprod/rg-hcm-automations-uat/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-hcm-automations-uat' (90f2161c-3a2e-4510-bd26-28fa111ad81f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (3); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   3  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (746 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   3  app-artifact: functions are deployed by the app's own pipeline
//   3  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   13  app-insights-default: default smart-detection rules
//   686  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource log_hcm_automations_uat 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus2'
  name: 'log-hcm-automations-uat'
  properties: {
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
      legacy: 0
      searchVersion: 1
    }
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
    retentionInDays: 90
    sku: {
      name: 'PerGB2018'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
  tags: {
    'cost-center': 'HRIS'
    environment: 'uat'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
}

resource sthcmautouat 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus2'
  name: 'sthcmautouat'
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
    name: 'Standard_LRS'
    tier: 'Standard'
  }
  tags: {
    'cost-center': 'HRIS'
    environment: 'uat'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
}

resource asp_hcm_automations_uat 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US 2'
  name: 'asp-hcm-automations-uat'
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
    'cost-center': 'HRIS'
    environment: 'uat'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
}

resource appi_hcm_automations_uat 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus2'
  name: 'appi-hcm-automations-uat'
  properties: {
    Application_Type: 'web'
    DisableLocalAuth: true
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: log_hcm_automations_uat.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
  tags: {
    'cost-center': 'HRIS'
    environment: 'uat'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
}

resource sthcmautouat_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sthcmautouat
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

resource Microsoft_Storage_storageAccounts_fileServices_sthcmautouat_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sthcmautouat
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

resource func_hcm_automations_uat_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_hcm_automations_uat
  location: 'East US 2'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'cost-center': 'HRIS'
    environment: 'uat'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
}

resource func_hcm_automations_uat_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_hcm_automations_uat
  location: 'East US 2'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'cost-center': 'HRIS'
    environment: 'uat'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
}

resource func_hcm_automations_uat_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: func_hcm_automations_uat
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
    managedServiceIdentityId: 47114
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publicNetworkAccess: 'Enabled'
    publishingUsername: '$func-hcm-automations-uat'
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
    environment: 'uat'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
}

resource func_hcm_automations_uat_func_hcm_automations_uat_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: func_hcm_automations_uat
  location: 'East US 2'
  name: 'func-hcm-automations-uat.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'func-hcm-automations-uat'
  }
}

resource sthcmautouat_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sthcmautouat_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sthcmautouat
  ]
}

resource sthcmautouat_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sthcmautouat_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sthcmautouat
  ]
}

resource sthcmautouat_default_deployment_package 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sthcmautouat_default
  name: 'deployment-package'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sthcmautouat
  ]
}

resource sthcmautouat_default_que_hcm_automations_engineering_census_validation 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'sthcmautouat/default/que-hcm-automations-engineering-census-validation'
  properties: {
    metadata: {}
  }
  dependsOn: [
    sthcmautouat
  ]
}

resource sthcmautouat_default_que_hcm_automations_weekly_hcm_validation 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'sthcmautouat/default/que-hcm-automations-weekly-hcm-validation'
  properties: {
    metadata: {}
  }
  dependsOn: [
    sthcmautouat
  ]
}

resource sthcmautouat_default_que_hcm_automations_weekly_hcm_validation_poison 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'sthcmautouat/default/que-hcm-automations-weekly-hcm-validation-poison'
  properties: {
    metadata: {}
  }
  dependsOn: [
    sthcmautouat
  ]
}

resource func_hcm_automations_uat 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,linux'
  location: 'East US 2'
  name: 'func-hcm-automations-uat'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '3E0D3C9E4613EC2C350DFE55C74EBC7B5934D8B9046BA42460FC000AEDBEBF07'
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
          value: 'https://sthcmautouat.blob.core.windows.net/deployment-package'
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
        name: 'func-hcm-automations-uat.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'func-hcm-automations-uat.scm.azurewebsites.net'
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
    serverFarmId: asp_hcm_automations_uat.id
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
    environment: 'uat'
    'hidden-link: /app-insights-resource-id': '/subscriptions/90f2161c-3a2e-4510-bd26-28fa111ad81f/resourceGroups/rg-hcm-automations-uat/providers/microsoft.insights/components/appi-hcm-automations-uat'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
  dependsOn: [
    sthcmautouat
  ]
}

// workloads/sandbox/nonprod/AiCostRg/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'AiCostRg' (bd0cc3b6-d6f2-42b8-9f71-32af1e864dbc), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (3); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   3  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (7 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  app-artifact: functions are deployed by the app's own pipeline. Covers deployment slots too -- a slot has its own functions child, and the export writes read-only fields on it
//   1  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits
//   3  system-rai-policy: a Microsoft-defined Responsible AI policy (Microsoft.Default, Microsoft.DefaultV2, Microsoft.MAIDefault). Under Cognitive Services accounts Azure rejects the whole deployment if one is declared -- "This is system policy which can't be updated" -- and under Machine Learning workspace connections it reports them as resources to create, which an adoption unit must never do. Matched on any type ending /raiPolicies, because both paths exist. Custom policies do not start with Microsoft. and are kept

resource PikeAiCost 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'AIServices'
  location: 'eastus'
  name: 'PikeAiCost'
  properties: {
    allowProjectManagement: true
    apiProperties: {}
    associatedProjects: [
      'PikeAiCostP1'
    ]
    customSubDomainName: 'pikeaicost'
    defaultProject: 'PikeAiCostP1'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'S0'
  }
}

resource aicostsa 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'aicostsa'
  properties: {
    accessTier: 'Hot'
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
}

resource ASP_AiCostRg_02e6 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'ASP-AiCostRg-02e6'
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
}

resource pike_ai_cost_report 'Microsoft.Web/staticSites@2024-11-01' = {
  location: 'East US 2'
  name: 'pike-ai-cost-report'
  properties: {
    allowConfigFileUpdates: true
    enterpriseGradeCdnStatus: 'Disabled'
    provider: 'SwaCli'
    stagingEnvironmentPolicy: 'Enabled'
  }
  sku: {
    name: 'Standard'
    tier: 'Standard'
  }
}

resource PikeAiCost_Default 'Microsoft.CognitiveServices/accounts/defenderForAISettings@2026-05-15-preview' = {
  parent: PikeAiCost
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource PikeAiCost_gpt_5_4_mini 'Microsoft.CognitiveServices/accounts/deployments@2026-05-15-preview' = {
  parent: PikeAiCost
  name: 'gpt-5.4-mini'
  properties: {
    currentCapacity: 100
    deploymentState: 'Running'
    model: {
      format: 'OpenAI'
      name: 'gpt-5.4-mini'
      version: '2026-03-17'
    }
    raiPolicyName: 'Microsoft.DefaultV2'
    versionUpgradeOption: 'OnceNewDefaultVersionAvailable'
  }
  sku: {
    capacity: 100
    name: 'GlobalStandard'
  }
}

resource PikeAiCost_PikeAiCostP1 'Microsoft.CognitiveServices/accounts/projects@2026-05-15-preview' = {
  parent: PikeAiCost
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'AIServices'
  location: 'eastus'
  name: 'PikeAiCostP1'
  properties: {
    description: 'Project using DeepSeek-V4-Flash'
    displayName: 'PikeAiCostP1'
  }
}

resource aicostsa_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: aicostsa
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

resource Microsoft_Storage_storageAccounts_fileServices_aicostsa_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: aicostsa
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

resource AzCostFunction_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: AzCostFunction
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
}

resource AzCostFunction_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: AzCostFunction
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
}

resource AzCostFunction_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: AzCostFunction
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
    ftpsState: 'FtpsOnly'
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
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publishingUsername: '$AzCostFunction'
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
}

resource AzCostFunction_azcostfunction_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: AzCostFunction
  location: 'East US'
  name: 'azcostfunction.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'AzCostFunction'
  }
}

resource pike_ai_cost_report_default 'Microsoft.Web/staticSites/basicAuth@2024-11-01' = {
  parent: pike_ai_cost_report
  location: 'East US 2'
  name: 'default'
  properties: {
    applicableEnvironmentsMode: 'SpecifiedEnvironments'
  }
}

resource aicostsa_default_app_package_azcostfunction_1592722 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: aicostsa_default
  name: 'app-package-azcostfunction-1592722'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    aicostsa
  ]
}

resource aicostsa_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: aicostsa_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    aicostsa
  ]
}

resource aicostsa_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: aicostsa_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    aicostsa
  ]
}

resource AzCostFunction 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'AzCostFunction'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '493FF58D041AD5615185F00EF2DFEB1A3F9CF81FE879E706B402C6E300C2A947'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    functionAppConfig: {
      deployment: {
        storage: {
          authentication: {
            storageAccountConnectionStringName: 'DEPLOYMENT_STORAGE_CONNECTION_STRING'
            type: 'StorageAccountConnectionString'
          }
          type: 'blobContainer'
          value: 'https://aicostsa.blob.core.windows.net/app-package-azcostfunction-1592722'
        }
      }
      runtime: {
        name: 'powershell'
        version: '7.4'
      }
      scaleAndConcurrency: {
        instanceMemoryMB: 2048
        maximumInstanceCount: 100
      }
    }
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'azcostfunction.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'azcostfunction.scm.azurewebsites.net'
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
    reserved: true
    scmSiteAlsoStopped: false
    serverFarmId: ASP_AiCostRg_02e6.id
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
  dependsOn: [
    aicostsa
  ]
}

// workloads/it-infrastructure/prod/rg-infra-aum-notifications-prod/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-infra-aum-notifications-prod' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (3); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   3  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (17 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  app-artifact: functions are deployed by the app's own pipeline. Covers deployment slots too -- a slot has its own functions child, and the export writes read-only fields on it
//   1  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   13  app-insights-default: default smart-detection rules
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource ai_infra_aum_notificatio 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'ai-infra-aum-notificatio'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-monitoring/providers/Microsoft.OperationalInsights/workspaces/law-it-infrastructure'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource sainfraaumnotificationsp 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'sainfraaumnotificationsp'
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

resource asp_func_infra_aum_notifications_prod 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'asp-func-infra-aum-notifications-prod'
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
}

resource failure_anomalies_ai_infra_aum_notificatio 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - ai-infra-aum-notificatio'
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
      ai_infra_aum_notificatio.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource sainfraaumnotificationsp_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sainfraaumnotificationsp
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

resource Microsoft_Storage_storageAccounts_fileServices_sainfraaumnotificationsp_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sainfraaumnotificationsp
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

resource func_infra_aum_notifications_prod_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_infra_aum_notifications_prod
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-aum-notifications-prod/providers/microsoft.insights/components/ai-infra-aum-notificatio'
  }
}

resource func_infra_aum_notifications_prod_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_infra_aum_notifications_prod
  location: 'East US'
  name: 'scm'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-aum-notifications-prod/providers/microsoft.insights/components/ai-infra-aum-notificatio'
  }
}

resource func_infra_aum_notifications_prod_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: func_infra_aum_notifications_prod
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
    managedServiceIdentityId: 19068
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
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-aum-notifications-prod/providers/microsoft.insights/components/ai-infra-aum-notificatio'
  }
}

resource func_infra_aum_notifications_prod_func_infra_aum_notifications_prod_aab4aqaaghcpecap_eastus_01_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: func_infra_aum_notifications_prod
  location: 'East US'
  name: 'func-infra-aum-notifications-prod-aab4aqaaghcpecap.eastus-01.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'func-infra-aum-notifications-prod'
  }
}

resource sainfraaumnotificationsp_default_app_package_func_infra_aum_notifications_prod 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sainfraaumnotificationsp_default
  name: 'app-package-func-infra-aum-notifications-prod'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sainfraaumnotificationsp
  ]
}

resource sainfraaumnotificationsp_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sainfraaumnotificationsp_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sainfraaumnotificationsp
  ]
}

resource sainfraaumnotificationsp_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sainfraaumnotificationsp_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sainfraaumnotificationsp
  ]
}

resource func_infra_aum_notifications_prod 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'func-infra-aum-notifications-prod'
  properties: {
    autoGeneratedDomainNameLabelScope: 'TenantReuse'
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
    functionAppConfig: {
      deployment: {
        storage: {
          authentication: {
            type: 'systemassignedidentity'
          }
          type: 'blobcontainer'
          value: 'https://sainfraaumnotificationsp.blob.core.windows.net/app-package-func-infra-aum-notifications-prod'
        }
      }
      runtime: {
        name: 'dotnet-isolated'
        version: '10.0'
      }
      scaleAndConcurrency: {
        alwaysReady: []
        instanceMemoryMB: 512
        maximumInstanceCount: 40
        triggers: {}
      }
    }
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'func-infra-aum-notifications-prod-aab4aqaaghcpecap.eastus-01.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'func-infra-aum-notifications-prod-aab4aqaaghcpecap.scm.eastus-01.azurewebsites.net'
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
    serverFarmId: asp_func_infra_aum_notifications_prod.id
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
    'hidden-link: /app-insights-resource-id': '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-aum-notifications-prod/providers/microsoft.insights/components/ai-infra-aum-notificatio'
  }
  dependsOn: [
    sainfraaumnotificationsp
  ]
}

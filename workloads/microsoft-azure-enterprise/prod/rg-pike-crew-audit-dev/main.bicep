// workloads/microsoft-azure-enterprise/prod/rg-pike-crew-audit-dev/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-pike-crew-audit-dev' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (2); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   2  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (751 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   10  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   13  app-insights-default: default smart-detection rules
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource la_pike_crew_audit_dev_hctmerkmha2vq 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'la-pike-crew-audit-dev-hctmerkmha2vq'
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

resource imgpikecrewauditdevhctme 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'imgpikecrewauditdevhctme'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: true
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

resource asp_pike_crew_audit_dev_hctmerkmha2vq 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'app'
  location: 'East US'
  name: 'asp-pike-crew-audit-dev-hctmerkmha2vq'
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
    capacity: 1
    family: 'B'
    name: 'B1'
    size: 'B1'
    tier: 'Basic'
  }
}

resource failure_anomalies_ai_pike_crew_audit_dev_hctmerkmha2vq 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - ai-pike-crew-audit-dev-hctmerkmha2vq'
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
      ai_pike_crew_audit_dev_hctmerkmha2vq.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource ai_pike_crew_audit_dev_hctmerkmha2vq 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'ai-pike-crew-audit-dev-hctmerkmha2vq'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: la_pike_crew_audit_dev_hctmerkmha2vq.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource imgpikecrewauditdevhctme_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: imgpikecrewauditdevhctme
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

resource Microsoft_Storage_storageAccounts_fileServices_imgpikecrewauditdevhctme_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: imgpikecrewauditdevhctme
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

resource pike_crew_audit_dev_hctmerkmha2vq 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'app'
  location: 'East US'
  name: 'pike-crew-audit-dev-hctmerkmha2vq'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: 'CE6E3171CF895029701B30D8A1D260EEF430B1DC4C90F4766DFF785D6DE1BCBC'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'pike-crew-audit-dev-hctmerkmha2vq.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'pike-crew-audit-dev-hctmerkmha2vq.scm.azurewebsites.net'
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
      applicationTraffic: true
      backupRestoreTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: asp_pike_crew_audit_dev_hctmerkmha2vq.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: true
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
    virtualNetworkSubnetId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-App'
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/rg-pike-crew-audit-dev/providers/microsoft.insights/components/ai-pike-crew-audit-dev-hctmerkmha2vq'
  }
}

resource pike_crew_audit_dev_hctmerkmha2vq_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: pike_crew_audit_dev_hctmerkmha2vq
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/rg-pike-crew-audit-dev/providers/microsoft.insights/components/ai-pike-crew-audit-dev-hctmerkmha2vq'
  }
}

resource pike_crew_audit_dev_hctmerkmha2vq_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: pike_crew_audit_dev_hctmerkmha2vq
  location: 'East US'
  name: 'scm'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/rg-pike-crew-audit-dev/providers/microsoft.insights/components/ai-pike-crew-audit-dev-hctmerkmha2vq'
  }
}

resource pike_crew_audit_dev_hctmerkmha2vq_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: pike_crew_audit_dev_hctmerkmha2vq
  location: 'East US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: true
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
      'hostingstart.html'
    ]
    detailedErrorLoggingEnabled: false
    elasticWebAppScaleLimit: 0
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'FtpsOnly'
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
    managedServiceIdentityId: 28501
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v8.0'
    numberOfWorkers: 1
    phpVersion: '5.6'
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
        preloadEnabled: true
        virtualPath: '/'
      }
    ]
    vnetName: 'a81c9297-612f-434c-a1cb-624cb52048b5_DMZ-App'
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: true
    webSocketsEnabled: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/rg-pike-crew-audit-dev/providers/microsoft.insights/components/ai-pike-crew-audit-dev-hctmerkmha2vq'
  }
}

resource pike_crew_audit_dev_hctmerkmha2vq_pike_crew_audit_dev_hctmerkmha2vq_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: pike_crew_audit_dev_hctmerkmha2vq
  location: 'East US'
  name: 'pike-crew-audit-dev-hctmerkmha2vq.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'pike-crew-audit-dev-hctmerkmha2vq'
  }
}

resource pike_crew_audit_dev_hctmerkmha2vq_Microsoft_ApplicationInsights_AzureWebSites 'Microsoft.Web/sites/siteextensions@2024-11-01' = {
  parent: pike_crew_audit_dev_hctmerkmha2vq
  location: 'East US'
  name: 'Microsoft.ApplicationInsights.AzureWebSites'
}

resource pike_crew_audit_dev_hctmerkmha2vq_a81c9297_612f_434c_a1cb_624cb52048b5_DMZ_App 'Microsoft.Web/sites/virtualNetworkConnections@2024-11-01' = {
  parent: pike_crew_audit_dev_hctmerkmha2vq
  location: 'East US'
  name: 'a81c9297-612f-434c-a1cb-624cb52048b5_DMZ-App'
  properties: {
    isSwift: true
    vnetResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-App'
  }
}

resource imgpikecrewauditdevhctme_default_images 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: imgpikecrewauditdevhctme_default
  name: 'images'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Blob'
  }
  dependsOn: [
    imgpikecrewauditdevhctme
  ]
}

resource imgpikecrewauditdevhctme_default_thumbnails 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: imgpikecrewauditdevhctme_default
  name: 'thumbnails'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Blob'
  }
  dependsOn: [
    imgpikecrewauditdevhctme
  ]
}

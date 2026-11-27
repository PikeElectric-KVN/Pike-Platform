// workloads/edw/nonprod/rg-edw-uat-fc/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-edw-uat-fc' (f8220797-80f4-49f2-8d85-092193eee049), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (7); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   7  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (34 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   3  app-artifact: functions are deployed by the app's own pipeline
//   12  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   13  app-insights-default: default smart-detection rules
//   6  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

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

resource fn_qb_ods_eng_uat_001 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'fn-qb-ods-eng-uat-001'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'Redfield'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaAIExtensionEnablementBlade'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/f8220797-80f4-49f2-8d85-092193eee049/resourcegroups/DefaultResourceGroup-EUS/providers/Microsoft.OperationalInsights/workspaces/DefaultWorkspace-f8220797-80f4-49f2-8d85-092193eee049-EUS'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource rgedwuateastus0018de2 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'rgedwuateastus0018de2'
  properties: {
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    defaultToOAuthAuthentication: true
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

resource rgedwuateastus0018e9c 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'rgedwuateastus0018e9c'
  properties: {
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    allowSharedKeyAccess: true
    defaultToOAuthAuthentication: true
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
    publicNetworkAccess: 'Enabled'
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
  tags: {
    usedBy: 'edw'
  }
}

resource rgedwuateastus0019f14 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'rgedwuateastus0019f14'
  properties: {
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    allowSharedKeyAccess: true
    defaultToOAuthAuthentication: true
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
    publicNetworkAccess: 'Enabled'
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
  tags: {
    'used by': 'edw team'
  }
}

resource ASP_rg_edw_uat_eastus_001 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'app'
  location: 'East US'
  name: 'ASP-rg-edw-uat-eastus-001'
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

resource ASP_rgedwuateastus001_be84 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'elastic'
  location: 'East US'
  name: 'ASP-rgedwuateastus001-be84'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: true
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 20
    perSiteScaling: false
    reserved: true
    targetWorkerCount: 0
    targetWorkerSizeId: 0
    zoneRedundant: false
  }
  sku: {
    capacity: 1
    family: 'EP'
    name: 'EP1'
    size: 'EP1'
    tier: 'ElasticPremium'
  }
  tags: {
    'used by': 'edw team'
  }
}

resource rgedwuateastus0018de2_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: rgedwuateastus0018de2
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

resource rgedwuateastus0018e9c_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: rgedwuateastus0018e9c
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

resource rgedwuateastus0019f14_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: rgedwuateastus0019f14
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

resource Microsoft_Storage_storageAccounts_fileServices_rgedwuateastus0018de2_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: rgedwuateastus0018de2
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

resource Microsoft_Storage_storageAccounts_fileServices_rgedwuateastus0018e9c_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: rgedwuateastus0018e9c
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

resource Microsoft_Storage_storageAccounts_fileServices_rgedwuateastus0019f14_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: rgedwuateastus0019f14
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

resource app_ar_notes_uat 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'app'
  location: 'East US'
  name: 'app-ar-notes-uat'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: 'CF2A457B5D70D4DD7A9C705EE2742D17806AF902FBEB6218E1EF0EEFBEC10442'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'app-ar-notes-uat.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'app-ar-notes-uat.scm.azurewebsites.net'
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
    serverFarmId: ASP_rg_edw_uat_eastus_001.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/microsoft.insights/components/app-ar-notes-uat'
  }
}

resource Microsoft_Web_sites_fn_qb_ods_eng_uat_001 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'fn-qb-ods-eng-uat-001'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: 'CF2A457B5D70D4DD7A9C705EE2742D17806AF902FBEB6218E1EF0EEFBEC10442'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'fn-qb-ods-eng-uat-001.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'fn-qb-ods-eng-uat-001.scm.azurewebsites.net'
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
    serverFarmId: ASP_rgedwuateastus001_be84.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      linuxFxVersion: 'Python|3.12'
      minimumElasticInstanceCount: 1
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/f8220797-80f4-49f2-8d85-092193eee049/resourceGroups/rg-edw-uat-fc/providers/microsoft.insights/components/fn-qb-ods-eng-uat-001'
    'used by': 'edw team'
  }
}

resource app_ar_notes_uat_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: app_ar_notes_uat
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/microsoft.insights/components/app-ar-notes-uat'
  }
}

resource app_ar_notes_uat_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: app_ar_notes_uat
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/microsoft.insights/components/app-ar-notes-uat'
  }
}

resource fn_qb_ods_eng_uat_001_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_fn_qb_ods_eng_uat_001
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/f8220797-80f4-49f2-8d85-092193eee049/resourceGroups/rg-edw-uat-fc/providers/microsoft.insights/components/fn-qb-ods-eng-uat-001'
    'used by': 'edw team'
  }
}

resource fn_qb_ods_eng_uat_001_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_fn_qb_ods_eng_uat_001
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/f8220797-80f4-49f2-8d85-092193eee049/resourceGroups/rg-edw-uat-fc/providers/microsoft.insights/components/fn-qb-ods-eng-uat-001'
    'used by': 'edw team'
  }
}

resource app_ar_notes_uat_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: app_ar_notes_uat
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
    managedServiceIdentityId: 74200
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publicNetworkAccess: 'Enabled'
    publishingUsername: '$app-ar-notes-uat'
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
    scmType: 'GitHubAction'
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
    'hidden-link: /app-insights-resource-id': '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/microsoft.insights/components/app-ar-notes-uat'
  }
}

resource fn_qb_ods_eng_uat_001_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_fn_qb_ods_eng_uat_001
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
    linuxFxVersion: 'Python|3.12'
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    managedServiceIdentityId: 28013
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 1
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 1
    publicNetworkAccess: 'Enabled'
    publishingUsername: '$fn-qb-ods-eng-uat-001'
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
    scmType: 'GitHubAction'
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
    'hidden-link: /app-insights-resource-id': '/subscriptions/f8220797-80f4-49f2-8d85-092193eee049/resourceGroups/rg-edw-uat-fc/providers/microsoft.insights/components/fn-qb-ods-eng-uat-001'
    'used by': 'edw team'
  }
}

resource app_ar_notes_uat_app_ar_notes_uat_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: app_ar_notes_uat
  location: 'East US'
  name: 'app-ar-notes-uat.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'app-ar-notes-uat'
  }
}

resource fn_qb_ods_eng_uat_001_fn_qb_ods_eng_uat_001_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_fn_qb_ods_eng_uat_001
  location: 'East US'
  name: 'fn-qb-ods-eng-uat-001.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'fn-qb-ods-eng-uat-001'
  }
}

resource rgedwuateastus0018de2_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgedwuateastus0018de2_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgedwuateastus0018de2
  ]
}

resource rgedwuateastus0018de2_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgedwuateastus0018de2_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgedwuateastus0018de2
  ]
}

resource rgedwuateastus0018e9c_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgedwuateastus0018e9c_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgedwuateastus0018e9c
  ]
}

resource rgedwuateastus0018e9c_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgedwuateastus0018e9c_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgedwuateastus0018e9c
  ]
}

resource rgedwuateastus0019f14_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgedwuateastus0019f14_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgedwuateastus0019f14
  ]
}

resource rgedwuateastus0019f14_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgedwuateastus0019f14_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgedwuateastus0019f14
  ]
}

resource rgedwuateastus0019f14_default_fnqbodsenguat001_applease 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgedwuateastus0019f14_default
  name: 'fnqbodsenguat001-applease'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgedwuateastus0019f14
  ]
}

resource rgedwuateastus0018de2_default_weekly_bid_uatb953 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_rgedwuateastus0018de2_default
  name: 'weekly-bid-uatb953'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    rgedwuateastus0018de2
  ]
}

resource rgedwuateastus0018e9c_default_fn_ar_notes_uat_002b1d2 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_rgedwuateastus0018e9c_default
  name: 'fn-ar-notes-uat-002b1d2'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    rgedwuateastus0018e9c
  ]
}

resource rgedwuateastus0019f14_default_fn_qb_ods_eng_uat_001_b43dc8af 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_rgedwuateastus0019f14_default
  name: 'fn-qb-ods-eng-uat-001-b43dc8af'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    rgedwuateastus0019f14
  ]
}

resource rgedwuateastus0019f14_default_fn_qb_ods_eng_uat_001_b43dc8af10e5 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_rgedwuateastus0019f14_default
  name: 'fn-qb-ods-eng-uat-001-b43dc8af10e5'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    rgedwuateastus0019f14
  ]
}

resource rgedwuateastus0019f14_default_fn_qb_ods_eng_uat_001b5a0 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_rgedwuateastus0019f14_default
  name: 'fn-qb-ods-eng-uat-001b5a0'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    rgedwuateastus0019f14
  ]
}

resource rgedwuateastus0018de2_default_flow492bceee1eff691jobtriggers00 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'rgedwuateastus0018de2/default/flow492bceee1eff691jobtriggers00'
  properties: {
    metadata: {}
  }
  dependsOn: [
    rgedwuateastus0018de2
  ]
}

resource rgedwuateastus0019f14_default_fnqbodsenguat001_control_00 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'rgedwuateastus0019f14/default/fnqbodsenguat001-control-00'
  properties: {
    metadata: {}
  }
  dependsOn: [
    rgedwuateastus0019f14
  ]
}

resource rgedwuateastus0019f14_default_fnqbodsenguat001_control_01 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'rgedwuateastus0019f14/default/fnqbodsenguat001-control-01'
  properties: {
    metadata: {}
  }
  dependsOn: [
    rgedwuateastus0019f14
  ]
}

resource rgedwuateastus0019f14_default_fnqbodsenguat001_control_02 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'rgedwuateastus0019f14/default/fnqbodsenguat001-control-02'
  properties: {
    metadata: {}
  }
  dependsOn: [
    rgedwuateastus0019f14
  ]
}

resource rgedwuateastus0019f14_default_fnqbodsenguat001_control_03 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'rgedwuateastus0019f14/default/fnqbodsenguat001-control-03'
  properties: {
    metadata: {}
  }
  dependsOn: [
    rgedwuateastus0019f14
  ]
}

resource rgedwuateastus0019f14_default_fnqbodsenguat001_workitems 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'rgedwuateastus0019f14/default/fnqbodsenguat001-workitems'
  properties: {
    metadata: {}
  }
  dependsOn: [
    rgedwuateastus0019f14
  ]
}

resource rgedwuateastus0018de2_default_AzureFunctionsScaleMetrics202501 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgedwuateastus0018de2/default/AzureFunctionsScaleMetrics202501'
  properties: {}
  dependsOn: [
    rgedwuateastus0018de2
  ]
}

resource rgedwuateastus0018de2_default_flow492bceee1eff691flowsubscriptions 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgedwuateastus0018de2/default/flow492bceee1eff691flowsubscriptions'
  properties: {}
  dependsOn: [
    rgedwuateastus0018de2
  ]
}

resource rgedwuateastus0018de2_default_flow492bceee1eff691jobdefinitions 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgedwuateastus0018de2/default/flow492bceee1eff691jobdefinitions'
  properties: {}
  dependsOn: [
    rgedwuateastus0018de2
  ]
}

resource rgedwuateastus0019f14_default_fnqbodsenguat001History 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgedwuateastus0019f14/default/fnqbodsenguat001History'
  properties: {}
  dependsOn: [
    rgedwuateastus0019f14
  ]
}

resource rgedwuateastus0019f14_default_fnqbodsenguat001Instances 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgedwuateastus0019f14/default/fnqbodsenguat001Instances'
  properties: {}
  dependsOn: [
    rgedwuateastus0019f14
  ]
}

resource rgedwuateastus0019f14_default_fnqbodsenguat001Partitions 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgedwuateastus0019f14/default/fnqbodsenguat001Partitions'
  properties: {}
  dependsOn: [
    rgedwuateastus0019f14
  ]
}

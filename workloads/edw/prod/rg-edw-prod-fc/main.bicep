// workloads/edw/prod/rg-edw-prod-fc/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-edw-prod-fc' (a8d4d386-7352-4ada-adfc-fb15f69403e6), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (5); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   5  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (109 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   3  app-artifact: functions are deployed by the app's own pipeline
//   5  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   39  app-insights-default: default smart-detection rules
//   58  secret: secrets never belong in code; values are managed outside Git
//   4  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource fcuedw 'Microsoft.Fabric/capacities@2023-11-01' = {
  location: 'North Central US'
  name: 'fcuedw'
  properties: {
    administration: {
      members: [
        'estanley@pike.com'
        'NKothakapu@pike.com'
        'rwitteman-adm@pike.com'
      ]
    }
  }
  sku: {
    name: 'F128'
    tier: 'Fabric'
  }
}

resource fcuedwprod 'Microsoft.Fabric/capacities@2023-11-01' = {
  location: 'North Central US'
  name: 'fcuedwprod'
  properties: {
    administration: {
      members: [
        'NKothakapu@pike.com'
        'SKatta-adm@pike.com'
      ]
    }
  }
  sku: {
    name: 'F256'
    tier: 'Fabric'
  }
  tags: {
    'used by': 'edw team'
  }
}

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

resource app_ar_notes_prod 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'app-ar-notes-prod'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'Redfield'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaWebAppExtensionCreate'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourcegroups/defaultresourcegroup-eus/providers/microsoft.operationalinsights/workspaces/defaultworkspace-47e828b0-eef6-4f8d-a8df-1078c92062ec-eus'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
  tags: {
    'used by': 'edw team'
  }
}

resource fn_ar_notes_prod_002 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'fn-ar-notes-prod-002'
  properties: {
    Application_Type: 'web'
    DisableLocalAuth: false
    Flow_Type: 'Redfield'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaWebAppExtensionCreate'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourcegroups/defaultresourcegroup-eus/providers/microsoft.operationalinsights/workspaces/defaultworkspace-47e828b0-eef6-4f8d-a8df-1078c92062ec-eus'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
  tags: {
    edw: 'AR Aging Notes'
  }
}

resource fn_qb_ods_eng_prod_001 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'fn-qb-ods-eng-prod-001'
  properties: {
    Application_Type: 'web'
    DisableLocalAuth: false
    Flow_Type: 'Redfield'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaWebAppExtensionCreate'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourcegroups/defaultresourcegroup-eus/providers/microsoft.operationalinsights/workspaces/defaultworkspace-47e828b0-eef6-4f8d-a8df-1078c92062ec-eus'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
  tags: {
    'used by': 'edw team'
  }
}

resource kv_fc_edw_prd 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-fc-edw-prd'
  properties: {
    accessPolicies: []
    enableRbacAuthorization: true
    enableSoftDelete: true
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: false
    networkAcls: {
      bypass: 'None'
      defaultAction: 'Allow'
      ipRules: []
      virtualNetworkRules: []
    }
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kv-fc-edw-prd.vault.azure.net/'
  }
  tags: {
    'used by': 'edw team'
  }
}

resource rgedwprodeastus001a989 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'rgedwprodeastus001a989'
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
    edw: 'AR Aging Notes'
  }
}

resource rgedwprodeastus001afe5 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'rgedwprodeastus001afe5'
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

resource ASP_rg_edw_prod_eastus_001 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'app'
  location: 'East US'
  name: 'ASP-rg-edw-prod-eastus-001'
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
  tags: {
    'used by': 'edw team'
  }
}

resource ASP_rgedwprodeastus001_904d 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'app'
  location: 'East US'
  name: 'ASP-rgedwprodeastus001-904d'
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
    family: 'Pv2'
    name: 'P1v2'
    size: 'P1v2'
    tier: 'PremiumV2'
  }
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
}

resource ASP_rgedwprodeastus001_a55f 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'elastic'
  location: 'East US'
  name: 'ASP-rgedwprodeastus001-a55f'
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
    edw: 'AR Aging Notes'
  }
}

resource rgedwprodeastus001a989_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: rgedwprodeastus001a989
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

resource rgedwprodeastus001afe5_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: rgedwprodeastus001afe5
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

resource Microsoft_Storage_storageAccounts_fileServices_rgedwprodeastus001a989_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: rgedwprodeastus001a989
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

resource Microsoft_Storage_storageAccounts_fileServices_rgedwprodeastus001afe5_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: rgedwprodeastus001afe5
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

resource Microsoft_Web_sites_app_ar_notes_prod 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'app'
  location: 'East US'
  name: 'app-ar-notes-prod'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: 'BCB53EC02E3A70F71E9A97E03C074C5FE0BADA857B71F7801DFE9E95B9B3F653'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'app-ar-notes-prod.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'app-ar-notes-prod.scm.azurewebsites.net'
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
    serverFarmId: ASP_rg_edw_prod_eastus_001.id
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
    'hidden-link: /app-insights-resource-id': '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/microsoft.insights/components/app-ar-notes-prod'
    'used by': 'edw team'
  }
}

resource Microsoft_Web_sites_fn_qb_ods_eng_prod_001 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'fn-qb-ods-eng-prod-001'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: 'BCB53EC02E3A70F71E9A97E03C074C5FE0BADA857B71F7801DFE9E95B9B3F653'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'fn-qb-ods-eng-prod-001.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'fn-qb-ods-eng-prod-001.scm.azurewebsites.net'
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
    serverFarmId: ASP_rgedwprodeastus001_a55f.id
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
    'hidden-link: /app-insights-resource-id': '/subscriptions/a8d4d386-7352-4ada-adfc-fb15f69403e6/resourceGroups/rg-edw-prod-fc/providers/microsoft.insights/components/fn-qb-ods-eng-prod-001'
    'used by': 'edw team'
  }
}

resource synapse_powerbi_refresh_prod 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'app'
  location: 'East US'
  name: 'synapse-powerbi-refresh-prod'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: 'BCB53EC02E3A70F71E9A97E03C074C5FE0BADA857B71F7801DFE9E95B9B3F653'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'synapse-powerbi-refresh-prod.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'synapse-powerbi-refresh-prod.scm.azurewebsites.net'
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
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: ASP_rgedwprodeastus001_904d.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: true
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
}

resource app_ar_notes_prod_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_app_ar_notes_prod
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/microsoft.insights/components/app-ar-notes-prod'
    'used by': 'edw team'
  }
}

resource app_ar_notes_prod_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_app_ar_notes_prod
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/microsoft.insights/components/app-ar-notes-prod'
    'used by': 'edw team'
  }
}

resource fn_qb_ods_eng_prod_001_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_fn_qb_ods_eng_prod_001
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/a8d4d386-7352-4ada-adfc-fb15f69403e6/resourceGroups/rg-edw-prod-fc/providers/microsoft.insights/components/fn-qb-ods-eng-prod-001'
    'used by': 'edw team'
  }
}

resource fn_qb_ods_eng_prod_001_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_fn_qb_ods_eng_prod_001
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/a8d4d386-7352-4ada-adfc-fb15f69403e6/resourceGroups/rg-edw-prod-fc/providers/microsoft.insights/components/fn-qb-ods-eng-prod-001'
    'used by': 'edw team'
  }
}

resource synapse_powerbi_refresh_prod_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: synapse_powerbi_refresh_prod
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
}

resource synapse_powerbi_refresh_prod_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: synapse_powerbi_refresh_prod
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
}

resource app_ar_notes_prod_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_app_ar_notes_prod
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
    ipSecurityRestrictionsDefaultAction: 'Allow'
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    managedServiceIdentityId: 62899
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publicNetworkAccess: 'Enabled'
    publishingUsername: '$app-ar-notes-prod'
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
    scmIpSecurityRestrictionsDefaultAction: 'Allow'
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
    'hidden-link: /app-insights-resource-id': '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/microsoft.insights/components/app-ar-notes-prod'
    'used by': 'edw team'
  }
}

resource fn_qb_ods_eng_prod_001_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_fn_qb_ods_eng_prod_001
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
    managedServiceIdentityId: 26793
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 1
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 1
    publicNetworkAccess: 'Enabled'
    publishingUsername: '$fn-qb-ods-eng-prod-001'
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
    'hidden-link: /app-insights-resource-id': '/subscriptions/a8d4d386-7352-4ada-adfc-fb15f69403e6/resourceGroups/rg-edw-prod-fc/providers/microsoft.insights/components/fn-qb-ods-eng-prod-001'
    'used by': 'edw team'
  }
}

resource synapse_powerbi_refresh_prod_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: synapse_powerbi_refresh_prod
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
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publishingUsername: '$synapse-powerbi-refresh-prod'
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
        preloadEnabled: true
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: true
    webSocketsEnabled: false
  }
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
}

resource app_ar_notes_prod_app_ar_notes_prod_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_app_ar_notes_prod
  location: 'East US'
  name: 'app-ar-notes-prod.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'app-ar-notes-prod'
  }
}

resource fn_qb_ods_eng_prod_001_fn_qb_ods_eng_prod_001_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_fn_qb_ods_eng_prod_001
  location: 'East US'
  name: 'fn-qb-ods-eng-prod-001.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'fn-qb-ods-eng-prod-001'
  }
}

resource synapse_powerbi_refresh_prod_synapse_powerbi_refresh_prod_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: synapse_powerbi_refresh_prod
  location: 'East US'
  name: 'synapse-powerbi-refresh-prod.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'synapse-powerbi-refresh-prod'
  }
}

resource rgedwprodeastus001a989_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgedwprodeastus001a989_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgedwprodeastus001a989
  ]
}

resource rgedwprodeastus001a989_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgedwprodeastus001a989_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgedwprodeastus001a989
  ]
}

resource rgedwprodeastus001afe5_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgedwprodeastus001afe5_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgedwprodeastus001afe5
  ]
}

resource rgedwprodeastus001afe5_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgedwprodeastus001afe5_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgedwprodeastus001afe5
  ]
}

resource rgedwprodeastus001afe5_default_fnqbodsengprod001_applease 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgedwprodeastus001afe5_default
  name: 'fnqbodsengprod001-applease'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgedwprodeastus001afe5
  ]
}

resource rgedwprodeastus001a989_default_fn_ar_notes_prod_002a3c0 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_rgedwprodeastus001a989_default
  name: 'fn-ar-notes-prod-002a3c0'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    rgedwprodeastus001a989
  ]
}

resource rgedwprodeastus001afe5_default_fn_qb_ods_eng_prod_001aafb 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_rgedwprodeastus001afe5_default
  name: 'fn-qb-ods-eng-prod-001aafb'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    rgedwprodeastus001afe5
  ]
}

resource rgedwprodeastus001afe5_default_fnqbodsengprod001_control_00 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'rgedwprodeastus001afe5/default/fnqbodsengprod001-control-00'
  properties: {
    metadata: {}
  }
  dependsOn: [
    rgedwprodeastus001afe5
  ]
}

resource rgedwprodeastus001afe5_default_fnqbodsengprod001_control_01 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'rgedwprodeastus001afe5/default/fnqbodsengprod001-control-01'
  properties: {
    metadata: {}
  }
  dependsOn: [
    rgedwprodeastus001afe5
  ]
}

resource rgedwprodeastus001afe5_default_fnqbodsengprod001_control_02 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'rgedwprodeastus001afe5/default/fnqbodsengprod001-control-02'
  properties: {
    metadata: {}
  }
  dependsOn: [
    rgedwprodeastus001afe5
  ]
}

resource rgedwprodeastus001afe5_default_fnqbodsengprod001_control_03 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'rgedwprodeastus001afe5/default/fnqbodsengprod001-control-03'
  properties: {
    metadata: {}
  }
  dependsOn: [
    rgedwprodeastus001afe5
  ]
}

resource rgedwprodeastus001afe5_default_fnqbodsengprod001_workitems 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'rgedwprodeastus001afe5/default/fnqbodsengprod001-workitems'
  properties: {
    metadata: {}
  }
  dependsOn: [
    rgedwprodeastus001afe5
  ]
}

resource rgedwprodeastus001afe5_default_fnqbodsengprod001History 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgedwprodeastus001afe5/default/fnqbodsengprod001History'
  properties: {}
  dependsOn: [
    rgedwprodeastus001afe5
  ]
}

resource rgedwprodeastus001afe5_default_fnqbodsengprod001Instances 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgedwprodeastus001afe5/default/fnqbodsengprod001Instances'
  properties: {}
  dependsOn: [
    rgedwprodeastus001afe5
  ]
}

resource rgedwprodeastus001afe5_default_fnqbodsengprod001Partitions 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgedwprodeastus001afe5/default/fnqbodsengprod001Partitions'
  properties: {}
  dependsOn: [
    rgedwprodeastus001afe5
  ]
}

// workloads/pike-it-security/prod/rg-iam/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-iam' (d6d77122-e24c-4324-872c-ef9856238764), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Update 2026-10-06: the what-if gate found two drifts on this unit's
// flow-runtime storage account (same Power Automate/Logic Apps flow
// schema). (1) A new table live that wasn't in this unit:
// flow<id><YYYYMMDD>t000000zactions rotates in roughly daily (same rolling
// shape as the WAD metrics and azure-functions-diagnostic-table families,
// one layer down in a different host). Confirmed via `az resource show` on
// the live table (empty properties, same shape as its already-codified
// 2026-09-30 through 2026-10-05 siblings) and added the 2026-10-06 one
// below. Likely to recur on every future what-if run as the flow rotates in
// yet another daily table -- worth a curation rule if it keeps happening,
// not added here per explicit instruction to add this one rather than
// invent a new rule. (2) The opposite problem on a different flow id:
// flow729a8ff1e64d75883712bdec81b3a2flows was declared here but no longer
// exists live (`az resource show` returned ResourceNotFound) -- that flow
// was apparently deleted/recreated under a new id since this unit was
// scaffolded, orphaning its old flows table. Removed the stale
// declaration; adoption mode codifies what's live, not what was live. See
// GAPS.md #86.
//
// Read-only back-references stripped (5); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   5  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (30 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   26  app-insights-default: default smart-detection rules
//   4  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource fa_customeremailmonitor 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'centralus'
  name: 'fa-customeremailmonitor'
  properties: {
    Application_Type: 'web'
    DisableLocalAuth: false
    Flow_Type: 'Redfield'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaWebAppExtensionCreate'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/DefaultResourceGroup-CUS/providers/Microsoft.OperationalInsights/workspaces/DefaultWorkspace-d6d77122-e24c-4324-872c-ef9856238764-CUS'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource la_iam_automations 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'centralus'
  name: 'la-iam-automations'
  properties: {
    Application_Type: 'web'
    DisableLocalAuth: false
    Flow_Type: 'Redfield'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaWebAppExtensionCreate'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/DefaultResourceGroup-CUS/providers/Microsoft.OperationalInsights/workspaces/DefaultWorkspace-d6d77122-e24c-4324-872c-ef9856238764-CUS'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource rgiam943e 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'centralus'
  name: 'rgiam943e'
  properties: {
    accessTier: 'Hot'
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
}

resource rgiamab7d 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'centralus'
  name: 'rgiamab7d'
  properties: {
    accessTier: 'Hot'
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
}

resource sharepointonline 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V2'
  location: 'centralus'
  name: 'sharepointonline'
  properties: {
    api: {
      description: 'SharePoint helps organizations share and collaborate with colleagues, partners, and customers. You can connect to SharePoint Online or to an on-premises SharePoint 2016 or 2019 farm using the On-Premises Data Gateway to manage documents and list items.'
      displayName: 'SharePoint'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1827/1.0.1827.4913/sharepointonline/icon.png'
      id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/providers/Microsoft.Web/locations/centralus/managedApis/sharepointonline'
      name: 'sharepointonline'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-10-05T06:00:02.7715398Z'
    createdTime: '2026-09-29T19:37:01.5743482Z'
    customParameterValues: {}
    displayName: 'mgallian@pike.com'
    nonSecretParameterValues: {}
    statuses: [
      {
        status: 'Connected'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-iam/providers/Microsoft.Web/connections/sharepointonline/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource ASP_rgiam_97ee 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'elastic'
  location: 'Central US'
  name: 'ASP-rgiam-97ee'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: true
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 20
    perSiteScaling: false
    reserved: false
    targetWorkerCount: 0
    targetWorkerSizeId: 0
    zoneRedundant: false
  }
  sku: {
    capacity: 1
    family: 'WS'
    name: 'WS1'
    size: 'WS1'
    tier: 'WorkflowStandard'
  }
}

resource ASP_rgiam_b0b3 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'Central US'
  name: 'ASP-rgiam-b0b3'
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

resource failure_anomalies_fa_customeremailmonitor 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - fa-customeremailmonitor'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourcegroups/rg-itsec-sentinel/providers/microsoft.insights/actiongroups/application insights smart detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      fa_customeremailmonitor.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource failure_anomalies_la_iam_automations 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - la-iam-automations'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourcegroups/rg-itsec-sentinel/providers/microsoft.insights/actiongroups/application insights smart detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      la_iam_automations.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource rgiam943e_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: rgiam943e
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

resource rgiamab7d_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: rgiamab7d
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

resource Microsoft_Storage_storageAccounts_fileServices_rgiam943e_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: rgiam943e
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

resource Microsoft_Storage_storageAccounts_fileServices_rgiamab7d_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: rgiamab7d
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

resource Microsoft_Web_sites_la_iam_automations 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,workflowapp'
  location: 'Central US'
  name: 'la-iam-automations'
  properties: {
    autoGeneratedDomainNameLabelScope: 'TenantReuse'
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '79D7B94045C657157337420D47321D9F423469AE2BD19326F1AA0F4C610A8366'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'la-iam-automations-dbccffc4bqbzg0d9.centralus-01.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'la-iam-automations-dbccffc4bqbzg0d9.scm.centralus-01.azurewebsites.net'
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
    serverFarmId: ASP_rgiam_97ee.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 1
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-iam/providers/Microsoft.Insights/components/la-iam-automations'
  }
}

resource fa_customeremailmonitor_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_fa_customeremailmonitor
  location: 'Central US'
  name: 'ftp'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-iam/providers/microsoft.insights/components/fa-customeremailmonitor'
  }
}

resource fa_customeremailmonitor_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_fa_customeremailmonitor
  location: 'Central US'
  name: 'scm'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-iam/providers/microsoft.insights/components/fa-customeremailmonitor'
  }
}

resource la_iam_automations_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_la_iam_automations
  location: 'Central US'
  name: 'ftp'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-iam/providers/Microsoft.Insights/components/la-iam-automations'
  }
}

resource la_iam_automations_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_la_iam_automations
  location: 'Central US'
  name: 'scm'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-iam/providers/Microsoft.Insights/components/la-iam-automations'
  }
}

resource fa_customeremailmonitor_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_fa_customeremailmonitor
  location: 'Central US'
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
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publicNetworkAccess: 'Enabled'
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
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-iam/providers/microsoft.insights/components/fa-customeremailmonitor'
  }
}

resource la_iam_automations_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_la_iam_automations
  location: 'Central US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    autoHealEnabled: false
    azureStorageAccounts: {}
    cors: {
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
    functionsRuntimeScaleMonitoringEnabled: true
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
    managedServiceIdentityId: 147466
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 1
    netFrameworkVersion: 'v8.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 1
    publicNetworkAccess: 'Enabled'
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
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-iam/providers/Microsoft.Insights/components/la-iam-automations'
  }
}

resource fa_customeremailmonitor_fa_customeremailmonitor_aab8ccejaeg0b4cj_centralus_01_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_fa_customeremailmonitor
  location: 'Central US'
  name: 'fa-customeremailmonitor-aab8ccejaeg0b4cj.centralus-01.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'fa-customeremailmonitor'
  }
}

resource la_iam_automations_la_iam_automations_dbccffc4bqbzg0d9_centralus_01_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_la_iam_automations
  location: 'Central US'
  name: 'la-iam-automations-dbccffc4bqbzg0d9.centralus-01.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'la-iam-automations'
  }
}

resource rgiam943e_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgiam943e_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgiam943e_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgiam943e
  ]
}

resource rgiamab7d_default_app_package_fa_customeremailmonitor_ddf166d 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgiamab7d_default
  name: 'app-package-fa-customeremailmonitor-ddf166d'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgiamab7d
  ]
}

resource rgiamab7d_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgiamab7d_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgiamab7d
  ]
}

resource rgiamab7d_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgiamab7d_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgiamab7d
  ]
}

resource rgiam943e_default_la_iam_automationsaf0b 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_rgiam943e_default
  name: 'la-iam-automationsaf0b'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758jobtriggers00 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758jobtriggers00'
  properties: {
    metadata: {}
  }
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_AzureFunctionsScaleMetrics202610 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/AzureFunctionsScaleMetrics202610'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758appinsights 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758appinsights'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758bd1681f84ab892620260930t000000zactions 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758bd1681f84ab892620260930t000000zactions'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758bd1681f84ab892620261001t000000zactions 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758bd1681f84ab892620261001t000000zactions'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758bd1681f84ab892620261002t000000zactions 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758bd1681f84ab892620261002t000000zactions'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758bd1681f84ab892620261003t000000zactions 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758bd1681f84ab892620261003t000000zactions'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758bd1681f84ab892620261004t000000zactions 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758bd1681f84ab892620261004t000000zactions'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758bd1681f84ab892620261005t000000zactions 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758bd1681f84ab892620261005t000000zactions'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758bd1681f84ab892620261006t000000zactions 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758bd1681f84ab892620261006t000000zactions'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758bd1681f84ab8926flows 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758bd1681f84ab8926flows'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758bd1681f84ab8926histories 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758bd1681f84ab8926histories'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758bd1681f84ab8926runs 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758bd1681f84ab8926runs'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758flowaccesskeys 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758flowaccesskeys'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758flowruntimecontext 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758flowruntimecontext'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758flows 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758flows'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758flowsubscriptions 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758flowsubscriptions'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758flowsubscriptionsummary 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758flowsubscriptionsummary'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758jobdefinitions 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758jobdefinitions'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource rgiam943e_default_flow729a8ff1e64d758roleinstances 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgiam943e/default/flow729a8ff1e64d758roleinstances'
  properties: {}
  dependsOn: [
    rgiam943e
  ]
}

resource Microsoft_Web_sites_fa_customeremailmonitor 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'functionapp,linux'
  location: 'Central US'
  name: 'fa-customeremailmonitor'
  properties: {
    autoGeneratedDomainNameLabelScope: 'TenantReuse'
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '79D7B94045C657157337420D47321D9F423469AE2BD19326F1AA0F4C610A8366'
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
          value: 'https://rgiamab7d.blob.core.windows.net/app-package-fa-customeremailmonitor-ddf166d'
        }
      }
      runtime: {
        name: 'powershell'
        version: '7.6'
      }
      scaleAndConcurrency: {
        instanceMemoryMB: 2048
        maximumInstanceCount: 100
      }
    }
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'fa-customeremailmonitor-aab8ccejaeg0b4cj.centralus-01.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'fa-customeremailmonitor-aab8ccejaeg0b4cj.scm.centralus-01.azurewebsites.net'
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
    serverFarmId: ASP_rgiam_b0b3.id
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
    'hidden-link: /app-insights-resource-id': '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-iam/providers/microsoft.insights/components/fa-customeremailmonitor'
  }
  dependsOn: [
    rgiamab7d
  ]
}

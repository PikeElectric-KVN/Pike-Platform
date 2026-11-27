// workloads/research-development/prod/it-alr-prd/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'it-alr-prd' (2fa45aec-148d-4cf7-b03e-5447c5a84162), in mode: adoption. Exports are a starting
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
//   2  app-artifact: functions are deployed by the app's own pipeline. Covers deployment slots too -- a slot has its own functions child, and the export writes read-only fields on it
//   10  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   13  app-insights-default: default smart-detection rules
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   1  secret: secrets never belong in code; values are managed outside Git
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource it_alr_prd_kv0012cjdunbf 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'it-alr-prd-kv0012cjdunbf'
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
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://it-alr-prd-kv0012cjdunbf.vault.azure.net/'
  }
}

resource it_alr_prd_la 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'it-alr-prd-la'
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
      name: 'pergb2018'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource italrprdst0012cjdunbfyhh 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'italrprdst0012cjdunbfyhh'
  properties: {
    allowBlobPublicAccess: true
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

resource it_alr_prd_asp001 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'it-alr-prd-asp001'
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

resource failure_anomalies_it_alr_prd_func001 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - it-alr-prd-func001'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourcegroups/rwitteman-sandbox/providers/microsoft.insights/actiongroups/application insights smart detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      it_alr_prd_func001.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource it_alr_prd_func001 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'it-alr-prd-func001'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'Redfield'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaAIExtensionEnablementBlade'
    RetentionInDays: 90
    WorkspaceResourceId: it_alr_prd_la.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource italrprdst0012cjdunbfyhh_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: italrprdst0012cjdunbfyhh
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

resource Microsoft_Storage_storageAccounts_fileServices_italrprdst0012cjdunbfyhh_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: italrprdst0012cjdunbfyhh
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

resource Microsoft_Web_sites_it_alr_prd_func001 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp'
  location: 'East US'
  name: 'it-alr-prd-func001'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '6608509ABDBC0762703DACFA76D1540D51CD1DBCC1D9AA5F4DCE3966D3DB645E'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'it-alr-prd-func001.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'it-alr-prd-func001.scm.azurewebsites.net'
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
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: it_alr_prd_asp001.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 200
      http20Enabled: false
      minimumElasticInstanceCount: 1
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=6154b8dc-d3dd-4dab-b13e-ad0ad298ac2f;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=8c8dca43-07fc-4290-ba2f-69776ca93a8d'
    'hidden-link: /app-insights-instrumentation-key': '6154b8dc-d3dd-4dab-b13e-ad0ad298ac2f'
    'hidden-link: /app-insights-resource-id': '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/it-alr-prd/providers/microsoft.insights/components/it-alr-prd-func001'
  }
}

resource it_alr_prd_func001_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_it_alr_prd_func001
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=6154b8dc-d3dd-4dab-b13e-ad0ad298ac2f;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=8c8dca43-07fc-4290-ba2f-69776ca93a8d'
    'hidden-link: /app-insights-instrumentation-key': '6154b8dc-d3dd-4dab-b13e-ad0ad298ac2f'
    'hidden-link: /app-insights-resource-id': '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/it-alr-prd/providers/microsoft.insights/components/it-alr-prd-func001'
  }
}

resource it_alr_prd_func001_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_it_alr_prd_func001
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=6154b8dc-d3dd-4dab-b13e-ad0ad298ac2f;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=8c8dca43-07fc-4290-ba2f-69776ca93a8d'
    'hidden-link: /app-insights-instrumentation-key': '6154b8dc-d3dd-4dab-b13e-ad0ad298ac2f'
    'hidden-link: /app-insights-resource-id': '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/it-alr-prd/providers/microsoft.insights/components/it-alr-prd-func001'
  }
}

resource it_alr_prd_func001_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_it_alr_prd_func001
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
    ftpsState: 'AllAllowed'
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
    managedServiceIdentityId: 36792
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 1
    netFrameworkVersion: 'v6.0'
    numberOfWorkers: 1
    powerShellVersion: '7.4'
    preWarmedInstanceCount: 0
    publishingUsername: '$it-alr-prd-func001'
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
    scmType: 'VSTSRM'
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
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=6154b8dc-d3dd-4dab-b13e-ad0ad298ac2f;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=8c8dca43-07fc-4290-ba2f-69776ca93a8d'
    'hidden-link: /app-insights-instrumentation-key': '6154b8dc-d3dd-4dab-b13e-ad0ad298ac2f'
    'hidden-link: /app-insights-resource-id': '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/it-alr-prd/providers/microsoft.insights/components/it-alr-prd-func001'
  }
}

resource it_alr_prd_func001_it_alr_prd_func001_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_it_alr_prd_func001
  location: 'East US'
  name: 'it-alr-prd-func001.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'it-alr-prd-func001'
  }
}

resource italrprdst0012cjdunbfyhh_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: italrprdst0012cjdunbfyhh_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    italrprdst0012cjdunbfyhh
  ]
}

resource italrprdst0012cjdunbfyhh_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: italrprdst0012cjdunbfyhh_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    italrprdst0012cjdunbfyhh
  ]
}

resource italrprdst0012cjdunbfyhh_default_it_alr_prd_func0012cjdunbfyhhjo 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_italrprdst0012cjdunbfyhh_default
  name: 'it-alr-prd-func0012cjdunbfyhhjo'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    italrprdst0012cjdunbfyhh
  ]
}

resource italrprdst0012cjdunbfyhh_default_jobs 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'italrprdst0012cjdunbfyhh/default/jobs'
  properties: {
    metadata: {}
  }
  dependsOn: [
    italrprdst0012cjdunbfyhh
  ]
}

resource italrprdst0012cjdunbfyhh_default_AzureFunctionsDiagnosticEvents202510 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'italrprdst0012cjdunbfyhh/default/AzureFunctionsDiagnosticEvents202510'
  properties: {}
  dependsOn: [
    italrprdst0012cjdunbfyhh
  ]
}

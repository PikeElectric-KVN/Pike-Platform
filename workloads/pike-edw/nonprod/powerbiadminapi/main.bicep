// workloads/pike-edw/nonprod/powerbiadminapi/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'powerbiadminapi' (92131074-5bf6-47e5-bd01-73b0ec091748), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (16 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  app-artifact: functions are deployed by the app's own pipeline
//   13  app-insights-default: default smart-detection rules
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource powerbiadminapi 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'powerbiadminapi'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/defaultresourcegroup-eus/providers/microsoft.operationalinsights/workspaces/defaultworkspace-92131074-5bf6-47e5-bd01-73b0ec091748-eus'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource Microsoft_Storage_storageAccounts_powerbiadminapi 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'powerbiadminapi'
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

resource ASP_powerbiadminapi_798f 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'ASP-powerbiadminapi-798f'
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
    family: 'Y'
    name: 'Y1'
    size: 'Y1'
    tier: 'Dynamic'
  }
}

resource failure_anomalies_powerbiadminapi 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - powerbiadminapi'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/pikeedwdev/providers/microsoft.insights/actiongroups/application insights smart detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      powerbiadminapi.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource powerbiadminapi_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_powerbiadminapi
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

resource Microsoft_Storage_storageAccounts_fileServices_powerbiadminapi_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_powerbiadminapi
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

resource Microsoft_Web_sites_powerbiadminapi 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'powerbiadminapi'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: '193C01480E4F1119BC22F9CE46D38267AB772D831FA460CA604238D45FCF9F37'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'powerbiadminapi.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'powerbiadminapi.scm.azurewebsites.net'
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
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: true
    scmSiteAlsoStopped: false
    serverFarmId: ASP_powerbiadminapi_798f.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 200
      http20Enabled: false
      linuxFxVersion: 'Python|3.9'
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=ade9207d-4d1e-4975-aede-c945c25c16fa;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/'
    'hidden-link: /app-insights-instrumentation-key': 'ade9207d-4d1e-4975-aede-c945c25c16fa'
    'hidden-link: /app-insights-resource-id': '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/powerbiadminapi/providers/microsoft.insights/components/powerbiadminapi'
  }
}

resource powerbiadminapi_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_powerbiadminapi
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=ade9207d-4d1e-4975-aede-c945c25c16fa;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/'
    'hidden-link: /app-insights-instrumentation-key': 'ade9207d-4d1e-4975-aede-c945c25c16fa'
    'hidden-link: /app-insights-resource-id': '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/powerbiadminapi/providers/microsoft.insights/components/powerbiadminapi'
  }
}

resource powerbiadminapi_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_powerbiadminapi
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=ade9207d-4d1e-4975-aede-c945c25c16fa;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/'
    'hidden-link: /app-insights-instrumentation-key': 'ade9207d-4d1e-4975-aede-c945c25c16fa'
    'hidden-link: /app-insights-resource-id': '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/powerbiadminapi/providers/microsoft.insights/components/powerbiadminapi'
  }
}

resource powerbiadminapi_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_powerbiadminapi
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
    linuxFxVersion: 'Python|3.9'
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publishingUsername: '$powerbiadminapi'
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
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=ade9207d-4d1e-4975-aede-c945c25c16fa;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/'
    'hidden-link: /app-insights-instrumentation-key': 'ade9207d-4d1e-4975-aede-c945c25c16fa'
    'hidden-link: /app-insights-resource-id': '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/powerbiadminapi/providers/microsoft.insights/components/powerbiadminapi'
  }
}

resource powerbiadminapi_powerbiadminapi_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_powerbiadminapi
  location: 'East US'
  name: 'powerbiadminapi.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'powerbiadminapi'
  }
}

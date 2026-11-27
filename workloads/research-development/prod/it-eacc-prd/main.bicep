// workloads/research-development/prod/it-eacc-prd/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'it-eacc-prd' (2fa45aec-148d-4cf7-b03e-5447c5a84162), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (4); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   2  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//   1  microsoft.insights/actionGroups properties.logicAppReceivers
//   1  microsoft.insights/actionGroups properties.webhookReceivers
//
// Curated out of the export (26 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  app-artifact: functions are deployed by the app's own pipeline. Covers deployment slots too -- a slot has its own functions child, and the export writes read-only fields on it
//   10  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   13  app-insights-default: default smart-detection rules
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource email_rob 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'email-rob'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: [
      {
        emailAddress: 'rwitteman@pike.com'
        name: 'Email Rob_-EmailAction-'
        useCommonAlertSchema: true
      }
    ]
    enabled: true
    eventHubReceivers: []
    groupShortName: 'Email Rob'
    itsmReceivers: []
    smsReceivers: []
    voiceReceivers: []
  }
}

resource it_eacc_prd_func001 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'it-eacc-prd-func001'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'Redfield'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaWebAppExtensionCreate'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourcegroups/defaultresourcegroup-eus/providers/microsoft.operationalinsights/workspaces/defaultworkspace-2fa45aec-148d-4cf7-b03e-5447c5a84162-eus'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource iteaccprdbf91 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'iteaccprdbf91'
  properties: {
    allowBlobPublicAccess: true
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

resource ASP_iteaccprd_9842 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'ASP-iteaccprd-9842'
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

resource failure_anomalies_it_eacc_prd_func001 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - it-eacc-prd-func001'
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
      it_eacc_prd_func001.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource iteaccprdbf91_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: iteaccprdbf91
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

resource Microsoft_Storage_storageAccounts_fileServices_iteaccprdbf91_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: iteaccprdbf91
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

resource Microsoft_Web_sites_it_eacc_prd_func001 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp'
  location: 'East US'
  name: 'it-eacc-prd-func001'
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
        name: 'it-eacc-prd-func001.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'it-eacc-prd-func001.scm.azurewebsites.net'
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
    serverFarmId: ASP_iteaccprd_9842.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 200
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=fa5e16fd-c906-4348-b3f6-ec0cc15432a8;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=fccce06e-b824-460e-b189-50c13638a829'
    'hidden-link: /app-insights-instrumentation-key': 'fa5e16fd-c906-4348-b3f6-ec0cc15432a8'
    'hidden-link: /app-insights-resource-id': '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/it-eacc-prd/providers/microsoft.insights/components/it-eacc-prd-func001'
  }
}

resource it_eacc_prd_func001_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_it_eacc_prd_func001
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=fa5e16fd-c906-4348-b3f6-ec0cc15432a8;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=fccce06e-b824-460e-b189-50c13638a829'
    'hidden-link: /app-insights-instrumentation-key': 'fa5e16fd-c906-4348-b3f6-ec0cc15432a8'
    'hidden-link: /app-insights-resource-id': '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/it-eacc-prd/providers/microsoft.insights/components/it-eacc-prd-func001'
  }
}

resource it_eacc_prd_func001_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_it_eacc_prd_func001
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=fa5e16fd-c906-4348-b3f6-ec0cc15432a8;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=fccce06e-b824-460e-b189-50c13638a829'
    'hidden-link: /app-insights-instrumentation-key': 'fa5e16fd-c906-4348-b3f6-ec0cc15432a8'
    'hidden-link: /app-insights-resource-id': '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/it-eacc-prd/providers/microsoft.insights/components/it-eacc-prd-func001'
  }
}

resource it_eacc_prd_func001_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_it_eacc_prd_func001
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
    managedServiceIdentityId: 41709
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v6.0'
    numberOfWorkers: 1
    powerShellVersion: '7.2'
    preWarmedInstanceCount: 0
    publicNetworkAccess: 'Enabled'
    publishingUsername: '$it-eacc-prd-func001'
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
        preloadEnabled: false
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
    websiteTimeZone: 'Eastern Standard Time'
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=fa5e16fd-c906-4348-b3f6-ec0cc15432a8;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=fccce06e-b824-460e-b189-50c13638a829'
    'hidden-link: /app-insights-instrumentation-key': 'fa5e16fd-c906-4348-b3f6-ec0cc15432a8'
    'hidden-link: /app-insights-resource-id': '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/it-eacc-prd/providers/microsoft.insights/components/it-eacc-prd-func001'
  }
}

resource it_eacc_prd_func001_it_eacc_prd_func001_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_it_eacc_prd_func001
  location: 'East US'
  name: 'it-eacc-prd-func001.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'it-eacc-prd-func001'
  }
}

resource exception_count_greater_than_0_for_it_eacc_prd_function 'microsoft.insights/metricalerts@2026-01-01' = {
  location: 'global'
  name: 'exception count greater than 0 for it-eacc-prd function'
  properties: {
    actions: [
      {
        actionGroupId: email_rob.id
        webHookProperties: {}
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: []
          metricName: 'exceptions/count'
          metricNamespace: 'microsoft.insights/components'
          name: 'Metric1'
          operator: 'GreaterThan'
          skipMetricValidation: false
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
    }
    enabled: true
    evaluationFrequency: 'PT5M'
    scopes: [
      it_eacc_prd_func001.id
    ]
    severity: 1
    targetResourceType: 'microsoft.insights/components'
    windowSize: 'PT5M'
  }
}

resource iteaccprdbf91_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: iteaccprdbf91_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    iteaccprdbf91
  ]
}

resource iteaccprdbf91_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: iteaccprdbf91_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    iteaccprdbf91
  ]
}

resource iteaccprdbf91_default_it_eacc_prd_func001905b 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_iteaccprdbf91_default
  name: 'it-eacc-prd-func001905b'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    iteaccprdbf91
  ]
}

resource iteaccprdbf91_default_it_eacc_prd_func001e857de 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_iteaccprdbf91_default
  name: 'it-eacc-prd-func001e857de'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    iteaccprdbf91
  ]
}

resource iteaccprdbf91_default_it_eacc_prd_func001e857de830c 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_iteaccprdbf91_default
  name: 'it-eacc-prd-func001e857de830c'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    iteaccprdbf91
  ]
}

resource iteaccprdbf91_default_AzureFunctionsDiagnosticEvents202507 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'iteaccprdbf91/default/AzureFunctionsDiagnosticEvents202507'
  properties: {}
  dependsOn: [
    iteaccprdbf91
  ]
}

resource iteaccprdbf91_default_AzureFunctionsDiagnosticEvents202508 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'iteaccprdbf91/default/AzureFunctionsDiagnosticEvents202508'
  properties: {}
  dependsOn: [
    iteaccprdbf91
  ]
}

resource iteaccprdbf91_default_AzureFunctionsDiagnosticEvents202509 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'iteaccprdbf91/default/AzureFunctionsDiagnosticEvents202509'
  properties: {}
  dependsOn: [
    iteaccprdbf91
  ]
}

resource iteaccprdbf91_default_AzureFunctionsDiagnosticEvents202510 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'iteaccprdbf91/default/AzureFunctionsDiagnosticEvents202510'
  properties: {}
  dependsOn: [
    iteaccprdbf91
  ]
}

resource iteaccprdbf91_default_AzureFunctionsDiagnosticEvents202511 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'iteaccprdbf91/default/AzureFunctionsDiagnosticEvents202511'
  properties: {}
  dependsOn: [
    iteaccprdbf91
  ]
}

resource iteaccprdbf91_default_AzureFunctionsDiagnosticEvents202512 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'iteaccprdbf91/default/AzureFunctionsDiagnosticEvents202512'
  properties: {}
  dependsOn: [
    iteaccprdbf91
  ]
}

resource iteaccprdbf91_default_AzureFunctionsDiagnosticEvents202601 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'iteaccprdbf91/default/AzureFunctionsDiagnosticEvents202601'
  properties: {}
  dependsOn: [
    iteaccprdbf91
  ]
}

resource iteaccprdbf91_default_AzureFunctionsDiagnosticEvents202602 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'iteaccprdbf91/default/AzureFunctionsDiagnosticEvents202602'
  properties: {}
  dependsOn: [
    iteaccprdbf91
  ]
}

resource iteaccprdbf91_default_AzureFunctionsDiagnosticEvents202603 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'iteaccprdbf91/default/AzureFunctionsDiagnosticEvents202603'
  properties: {}
  dependsOn: [
    iteaccprdbf91
  ]
}

resource iteaccprdbf91_default_AzureFunctionsDiagnosticEvents202604 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'iteaccprdbf91/default/AzureFunctionsDiagnosticEvents202604'
  properties: {}
  dependsOn: [
    iteaccprdbf91
  ]
}

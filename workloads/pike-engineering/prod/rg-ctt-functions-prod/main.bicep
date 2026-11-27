// workloads/pike-engineering/prod/rg-ctt-functions-prod/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-ctt-functions-prod' (6608dcae-39ef-4c90-9c34-6673f18bc746), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (5); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   5  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (19 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   10  app-artifact: functions are deployed by the app's own pipeline
//   3  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   4  secret: secrets never belong in code; values are managed outside Git
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource kv_ctt_quickbase_prod 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-ctt-quickbase-prod'
  properties: {
    accessPolicies: []
    enableRbacAuthorization: true
    enableSoftDelete: true
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: false
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kv-ctt-quickbase-prod.vault.azure.net/'
  }
}

resource sacttquickbaseprodtmnjt4 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'sacttquickbaseprodtmnjt4'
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

resource asp_func_ctt_quickbase_prod 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'asp-func-ctt-quickbase-prod'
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

resource sacttquickbaseprodtmnjt4_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sacttquickbaseprodtmnjt4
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

resource Microsoft_Storage_storageAccounts_fileServices_sacttquickbaseprodtmnjt4_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sacttquickbaseprodtmnjt4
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

resource func_ctt_quickbase_prod_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_ctt_quickbase_prod
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/6608dcae-39ef-4c90-9c34-6673f18bc746/resourceGroups/rg-monitoring/providers/microsoft.insights/components/ai-ctt-quickbase-prod-tm'
  }
}

resource func_ctt_quickbase_prod_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_ctt_quickbase_prod
  location: 'East US'
  name: 'scm'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/6608dcae-39ef-4c90-9c34-6673f18bc746/resourceGroups/rg-monitoring/providers/microsoft.insights/components/ai-ctt-quickbase-prod-tm'
  }
}

resource func_ctt_quickbase_prod_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: func_ctt_quickbase_prod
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
    managedServiceIdentityId: 37537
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
    vnetName: 'c7f3f08a-9bec-463e-a663-deef3db5ac05_func'
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/6608dcae-39ef-4c90-9c34-6673f18bc746/resourceGroups/rg-monitoring/providers/microsoft.insights/components/ai-ctt-quickbase-prod-tm'
  }
}

resource func_ctt_quickbase_prod_func_ctt_quickbase_prod_hkdjana5gheab5aw_eastus_01_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: func_ctt_quickbase_prod
  location: 'East US'
  name: 'func-ctt-quickbase-prod-hkdjana5gheab5aw.eastus-01.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'func-ctt-quickbase-prod'
  }
}

resource func_ctt_quickbase_prod_c7f3f08a_9bec_463e_a663_deef3db5ac05_func 'Microsoft.Web/sites/virtualNetworkConnections@2024-11-01' = {
  parent: func_ctt_quickbase_prod
  location: 'East US'
  name: 'c7f3f08a-9bec-463e-a663-deef3db5ac05_func'
  properties: {
    isSwift: true
    vnetResourceId: '/subscriptions/6608dcae-39ef-4c90-9c34-6673f18bc746/resourceGroups/rg-infrastructure-prod/providers/Microsoft.Network/virtualNetworks/vnet-ctt-quickbase-prod/subnets/func'
  }
}

resource sacttquickbaseprodtmnjt4_default_app_package_func_ctt_quickbase_prod 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sacttquickbaseprodtmnjt4_default
  name: 'app-package-func-ctt-quickbase-prod'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sacttquickbaseprodtmnjt4
  ]
}

resource sacttquickbaseprodtmnjt4_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sacttquickbaseprodtmnjt4_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sacttquickbaseprodtmnjt4
  ]
}

resource sacttquickbaseprodtmnjt4_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sacttquickbaseprodtmnjt4_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sacttquickbaseprodtmnjt4
  ]
}

resource sacttquickbaseprodtmnjt4_default_funccttquickbaseprod_applease 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sacttquickbaseprodtmnjt4_default
  name: 'funccttquickbaseprod-applease'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sacttquickbaseprodtmnjt4
  ]
}

resource sacttquickbaseprodtmnjt4_default_funccttquickbaseprod_largemessages 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sacttquickbaseprodtmnjt4_default
  name: 'funccttquickbaseprod-largemessages'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sacttquickbaseprodtmnjt4
  ]
}

resource sacttquickbaseprodtmnjt4_default_funccttquickbaseprod_control_00 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'sacttquickbaseprodtmnjt4/default/funccttquickbaseprod-control-00'
  properties: {
    metadata: {}
  }
  dependsOn: [
    sacttquickbaseprodtmnjt4
  ]
}

resource sacttquickbaseprodtmnjt4_default_funccttquickbaseprod_control_01 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'sacttquickbaseprodtmnjt4/default/funccttquickbaseprod-control-01'
  properties: {
    metadata: {}
  }
  dependsOn: [
    sacttquickbaseprodtmnjt4
  ]
}

resource sacttquickbaseprodtmnjt4_default_funccttquickbaseprod_control_02 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'sacttquickbaseprodtmnjt4/default/funccttquickbaseprod-control-02'
  properties: {
    metadata: {}
  }
  dependsOn: [
    sacttquickbaseprodtmnjt4
  ]
}

resource sacttquickbaseprodtmnjt4_default_funccttquickbaseprod_control_03 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'sacttquickbaseprodtmnjt4/default/funccttquickbaseprod-control-03'
  properties: {
    metadata: {}
  }
  dependsOn: [
    sacttquickbaseprodtmnjt4
  ]
}

resource sacttquickbaseprodtmnjt4_default_funccttquickbaseprod_workitems 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'sacttquickbaseprodtmnjt4/default/funccttquickbaseprod-workitems'
  properties: {
    metadata: {}
  }
  dependsOn: [
    sacttquickbaseprodtmnjt4
  ]
}

resource sacttquickbaseprodtmnjt4_default_AzureFunctionsDiagnosticEvents202608 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sacttquickbaseprodtmnjt4/default/AzureFunctionsDiagnosticEvents202608'
  properties: {}
  dependsOn: [
    sacttquickbaseprodtmnjt4
  ]
}

resource sacttquickbaseprodtmnjt4_default_funccttquickbaseprodHistory 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sacttquickbaseprodtmnjt4/default/funccttquickbaseprodHistory'
  properties: {}
  dependsOn: [
    sacttquickbaseprodtmnjt4
  ]
}

resource sacttquickbaseprodtmnjt4_default_funccttquickbaseprodInstances 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sacttquickbaseprodtmnjt4/default/funccttquickbaseprodInstances'
  properties: {}
  dependsOn: [
    sacttquickbaseprodtmnjt4
  ]
}

resource sacttquickbaseprodtmnjt4_default_funccttquickbaseprodPartitions 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sacttquickbaseprodtmnjt4/default/funccttquickbaseprodPartitions'
  properties: {}
  dependsOn: [
    sacttquickbaseprodtmnjt4
  ]
}

resource func_ctt_quickbase_prod 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'func-ctt-quickbase-prod'
  properties: {
    autoGeneratedDomainNameLabelScope: 'TenantReuse'
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: 'DACEF356C1F3CDC3E17E6D2961ED05C55C73CFDDF42B3F6DF195D2E56557B83E'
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
          value: 'https://sacttquickbaseprodtmnjt4.blob.core.windows.net/app-package-func-ctt-quickbase-prod'
        }
      }
      runtime: {
        name: 'python'
        version: '3.13'
      }
      scaleAndConcurrency: {
        instanceMemoryMB: 2048
        maximumInstanceCount: 40
      }
    }
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'func-ctt-quickbase-prod-hkdjana5gheab5aw.eastus-01.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'func-ctt-quickbase-prod-hkdjana5gheab5aw.scm.eastus-01.azurewebsites.net'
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
    serverFarmId: asp_func_ctt_quickbase_prod.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 100
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
    virtualNetworkSubnetId: '/subscriptions/6608dcae-39ef-4c90-9c34-6673f18bc746/resourceGroups/rg-infrastructure-prod/providers/Microsoft.Network/virtualNetworks/vnet-ctt-quickbase-prod/subnets/func'
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/6608dcae-39ef-4c90-9c34-6673f18bc746/resourceGroups/rg-monitoring/providers/microsoft.insights/components/ai-ctt-quickbase-prod-tm'
  }
  dependsOn: [
    sacttquickbaseprodtmnjt4
  ]
}

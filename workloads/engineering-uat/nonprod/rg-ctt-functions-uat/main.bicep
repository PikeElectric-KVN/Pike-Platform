// workloads/engineering-uat/nonprod/rg-ctt-functions-uat/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-ctt-functions-uat' (ab960d36-1dcc-4eb9-89f7-96378ee6c10c), in mode: adoption. Exports are a starting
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

resource kv_ctt_quickbase_uat 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-ctt-quickbase-uat'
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
    vaultUri: 'https://kv-ctt-quickbase-uat.vault.azure.net/'
  }
}

resource sacttquickbaseuatancl7rp 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'sacttquickbaseuatancl7rp'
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

resource asp_func_ctt_quickbase_uat 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'asp-func-ctt-quickbase-uat'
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

resource sacttquickbaseuatancl7rp_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sacttquickbaseuatancl7rp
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

resource Microsoft_Storage_storageAccounts_fileServices_sacttquickbaseuatancl7rp_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sacttquickbaseuatancl7rp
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

resource func_ctt_quickbase_uat_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_ctt_quickbase_uat
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/ab960d36-1dcc-4eb9-89f7-96378ee6c10c/resourceGroups/rg-monitoring/providers/microsoft.insights/components/ai-ctt-quickbase-uat-anc'
  }
}

resource func_ctt_quickbase_uat_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_ctt_quickbase_uat
  location: 'East US'
  name: 'scm'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/ab960d36-1dcc-4eb9-89f7-96378ee6c10c/resourceGroups/rg-monitoring/providers/microsoft.insights/components/ai-ctt-quickbase-uat-anc'
  }
}

resource func_ctt_quickbase_uat_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: func_ctt_quickbase_uat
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
    managedServiceIdentityId: 29111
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
    vnetName: 'b60c5c6b-d12c-4bbb-acc0-125c26d55f76_func'
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/ab960d36-1dcc-4eb9-89f7-96378ee6c10c/resourceGroups/rg-monitoring/providers/microsoft.insights/components/ai-ctt-quickbase-uat-anc'
  }
}

resource func_ctt_quickbase_uat_func_ctt_quickbase_uat_hkfsfcbhhmducvbj_eastus_01_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: func_ctt_quickbase_uat
  location: 'East US'
  name: 'func-ctt-quickbase-uat-hkfsfcbhhmducvbj.eastus-01.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'func-ctt-quickbase-uat'
  }
}

resource func_ctt_quickbase_uat_b60c5c6b_d12c_4bbb_acc0_125c26d55f76_func 'Microsoft.Web/sites/virtualNetworkConnections@2024-11-01' = {
  parent: func_ctt_quickbase_uat
  location: 'East US'
  name: 'b60c5c6b-d12c-4bbb-acc0-125c26d55f76_func'
  properties: {
    isSwift: true
    vnetResourceId: '/subscriptions/ab960d36-1dcc-4eb9-89f7-96378ee6c10c/resourceGroups/rg-infrastructure-uat/providers/Microsoft.Network/virtualNetworks/vnet-ctt-quickbase-uat/subnets/func'
  }
}

resource sacttquickbaseuatancl7rp_default_app_package_func_ctt_quickbase_uat 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sacttquickbaseuatancl7rp_default
  name: 'app-package-func-ctt-quickbase-uat'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sacttquickbaseuatancl7rp
  ]
}

resource sacttquickbaseuatancl7rp_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sacttquickbaseuatancl7rp_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sacttquickbaseuatancl7rp
  ]
}

resource sacttquickbaseuatancl7rp_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sacttquickbaseuatancl7rp_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sacttquickbaseuatancl7rp
  ]
}

resource sacttquickbaseuatancl7rp_default_funccttquickbaseuat_applease 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sacttquickbaseuatancl7rp_default
  name: 'funccttquickbaseuat-applease'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sacttquickbaseuatancl7rp
  ]
}

resource sacttquickbaseuatancl7rp_default_funccttquickbaseuat_largemessages 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sacttquickbaseuatancl7rp_default
  name: 'funccttquickbaseuat-largemessages'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sacttquickbaseuatancl7rp
  ]
}

resource sacttquickbaseuatancl7rp_default_funccttquickbaseuat_control_00 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'sacttquickbaseuatancl7rp/default/funccttquickbaseuat-control-00'
  properties: {
    metadata: {}
  }
  dependsOn: [
    sacttquickbaseuatancl7rp
  ]
}

resource sacttquickbaseuatancl7rp_default_funccttquickbaseuat_control_01 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'sacttquickbaseuatancl7rp/default/funccttquickbaseuat-control-01'
  properties: {
    metadata: {}
  }
  dependsOn: [
    sacttquickbaseuatancl7rp
  ]
}

resource sacttquickbaseuatancl7rp_default_funccttquickbaseuat_control_02 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'sacttquickbaseuatancl7rp/default/funccttquickbaseuat-control-02'
  properties: {
    metadata: {}
  }
  dependsOn: [
    sacttquickbaseuatancl7rp
  ]
}

resource sacttquickbaseuatancl7rp_default_funccttquickbaseuat_control_03 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'sacttquickbaseuatancl7rp/default/funccttquickbaseuat-control-03'
  properties: {
    metadata: {}
  }
  dependsOn: [
    sacttquickbaseuatancl7rp
  ]
}

resource sacttquickbaseuatancl7rp_default_funccttquickbaseuat_workitems 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'sacttquickbaseuatancl7rp/default/funccttquickbaseuat-workitems'
  properties: {
    metadata: {}
  }
  dependsOn: [
    sacttquickbaseuatancl7rp
  ]
}

resource sacttquickbaseuatancl7rp_default_AzureFunctionsDiagnosticEvents202604 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sacttquickbaseuatancl7rp/default/AzureFunctionsDiagnosticEvents202604'
  properties: {}
  dependsOn: [
    sacttquickbaseuatancl7rp
  ]
}

resource sacttquickbaseuatancl7rp_default_AzureFunctionsDiagnosticEvents202605 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sacttquickbaseuatancl7rp/default/AzureFunctionsDiagnosticEvents202605'
  properties: {}
  dependsOn: [
    sacttquickbaseuatancl7rp
  ]
}

resource sacttquickbaseuatancl7rp_default_AzureFunctionsDiagnosticEvents202608 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sacttquickbaseuatancl7rp/default/AzureFunctionsDiagnosticEvents202608'
  properties: {}
  dependsOn: [
    sacttquickbaseuatancl7rp
  ]
}

resource sacttquickbaseuatancl7rp_default_funccttquickbaseuatHistory 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sacttquickbaseuatancl7rp/default/funccttquickbaseuatHistory'
  properties: {}
  dependsOn: [
    sacttquickbaseuatancl7rp
  ]
}

resource sacttquickbaseuatancl7rp_default_funccttquickbaseuatInstances 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sacttquickbaseuatancl7rp/default/funccttquickbaseuatInstances'
  properties: {}
  dependsOn: [
    sacttquickbaseuatancl7rp
  ]
}

resource sacttquickbaseuatancl7rp_default_funccttquickbaseuatPartitions 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sacttquickbaseuatancl7rp/default/funccttquickbaseuatPartitions'
  properties: {}
  dependsOn: [
    sacttquickbaseuatancl7rp
  ]
}

resource func_ctt_quickbase_uat 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'func-ctt-quickbase-uat'
  properties: {
    autoGeneratedDomainNameLabelScope: 'TenantReuse'
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '9B498266483E59AF6DC69BAA23FE910E8DE10A6E9BFB5211D9AE250819E5D03C'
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
          value: 'https://sacttquickbaseuatancl7rp.blob.core.windows.net/app-package-func-ctt-quickbase-uat'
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
        name: 'func-ctt-quickbase-uat-hkfsfcbhhmducvbj.eastus-01.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'func-ctt-quickbase-uat-hkfsfcbhhmducvbj.scm.eastus-01.azurewebsites.net'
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
    serverFarmId: asp_func_ctt_quickbase_uat.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 100
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
    virtualNetworkSubnetId: '/subscriptions/ab960d36-1dcc-4eb9-89f7-96378ee6c10c/resourceGroups/rg-infrastructure-uat/providers/Microsoft.Network/virtualNetworks/vnet-ctt-quickbase-uat/subnets/func'
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/ab960d36-1dcc-4eb9-89f7-96378ee6c10c/resourceGroups/rg-monitoring/providers/microsoft.insights/components/ai-ctt-quickbase-uat-anc'
  }
  dependsOn: [
    sacttquickbaseuatancl7rp
  ]
}

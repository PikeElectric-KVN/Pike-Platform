// workloads/units-billing/nonprod/rg-units-billing-dev/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-units-billing-dev' (7641bcfa-bd27-4b91-a6d5-68df2afc87d0), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (4); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   4  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (751 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   3  app-artifact: functions are deployed by the app's own pipeline
//   3  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   13  app-insights-default: default smart-detection rules
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   4  secret: secrets never belong in code; values are managed outside Git
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource ag_units_billing_dev 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'ag-units-billing-dev'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: [
      {
        emailAddress: 'ahussain-ltimindtree@pike.com'
        name: 'email-0'
        useCommonAlertSchema: true
      }
    ]
    enabled: true
    eventHubReceivers: []
    groupShortName: 'units-billin'
    itsmReceivers: []
    logicAppReceivers: []
    smsReceivers: []
    voiceReceivers: []
    webhookReceivers: []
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

resource kv_units_billing_dev_fo4 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-units-billing-dev-fo4'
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
    softDeleteRetentionInDays: 7
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kv-units-billing-dev-fo4.vault.azure.net/'
  }
}

resource law_units_billing_dev 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-units-billing-dev'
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

resource stunitsbillingdevfo4tu5h 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'stunitsbillingdevfo4tu5h'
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

resource office365_units_billing_dev 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'office365-units-billing-dev'
  properties: {
    api: {
      brandColor: '#0078D4'
      description: 'Microsoft Office 365 is a cloud-based service that is designed to help meet your organization\'s needs for robust security, reliability, and user productivity.'
      displayName: 'Office 365 Outlook'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/office365/icon.png'
      id: '/subscriptions/7641bcfa-bd27-4b91-a6d5-68df2afc87d0/providers/Microsoft.Web/locations/eastus/managedApis/office365'
      name: 'office365'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-08-26T20:44:53.5796527Z'
    createdTime: '2026-08-21T11:15:40.5324156Z'
    customParameterValues: {}
    displayName: 'office365-units-billing-dev'
    nonSecretParameterValues: {}
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/7641bcfa-bd27-4b91-a6d5-68df2afc87d0/resourceGroups/rg-units-billing-dev/providers/Microsoft.Web/connections/office365-units-billing-dev/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource asp_func_units_billing_dev 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'asp-func-units-billing-dev'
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

resource ag_units_billing_dev_custom_notify 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'ag-units-billing-dev-custom-notify'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: []
    enabled: true
    eventHubReceivers: []
    groupShortName: 'units-billin'
    itsmReceivers: []
    logicAppReceivers: [
      {
        callbackUrl: 'https://prod-26.eastus.logic.azure.com:443/workflows/92eb16fb97e84caebaa4195c6827eac2?api-version=2019-05-01&sp=%2F%2F%2A&sv=1.0&sig=jngqAlRKgpZD-lVbrylCTNENwC3ZiADFkL8qEEz_rNM'
        name: 'customEmailLogicApp'
        resourceId: logic_units_billing_dev_notify.id
        useCommonAlertSchema: true
      }
    ]
    smsReceivers: []
    voiceReceivers: []
    webhookReceivers: []
  }
}

resource appi_units_billing_dev 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'appi-units-billing-dev'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'Bluefield'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: law_units_billing_dev.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource logic_units_billing_dev_notify 'Microsoft.Logic/workflows@2017-07-01' = {
  location: 'eastus'
  name: 'logic-units-billing-dev-notify'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Send_an_email_V2: {
          inputs: {
            body: {
              Body: '<p>AEP Job Units Job Completed Date -@{formatDateTime(convertTimeZone(utcNow(), \'UTC\', \'Eastern Standard Time\'), \'MM/dd/yyyy\')} executed @@{formatDateTime(convertTimeZone(utcNow(), \'UTC\', \'Eastern Standard Time\'), \'hh:mm tt\')}.<br>Note - ESS Jobs are also executed.</p>'
              Subject: 'AEP Job Units Job Completed'
              To: 'ahussain-ltimindtree@pike.com'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'office365\'][\'connectionId\']'
              }
            }
            method: 'post'
            path: '/v2/Mail'
          }
          type: 'ApiConnection'
        }
      }
      contentVersion: '1.0.0.0'
      outputs: {}
      parameters: {
        '$connections': {
          defaultValue: {}
          type: 'Object'
        }
      }
      triggers: {
        manual: {
          inputs: {
            schema: {}
          }
          kind: 'Http'
          type: 'Request'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          office365: {
            connectionId: office365_units_billing_dev.id
            connectionName: 'office365-units-billing-dev'
            id: '/subscriptions/7641bcfa-bd27-4b91-a6d5-68df2afc87d0/providers/Microsoft.Web/locations/eastus/managedApis/office365'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource stunitsbillingdevfo4tu5h_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: stunitsbillingdevfo4tu5h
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

resource Microsoft_Storage_storageAccounts_fileServices_stunitsbillingdevfo4tu5h_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: stunitsbillingdevfo4tu5h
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

resource func_units_billing_dev_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_units_billing_dev
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
}

resource func_units_billing_dev_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_units_billing_dev
  location: 'East US'
  name: 'scm'
  properties: {
    allow: false
  }
}

resource func_units_billing_dev_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: func_units_billing_dev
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
    managedServiceIdentityId: 31543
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
}

resource func_units_billing_dev_func_units_billing_dev_gxgagwgrbab0h7dd_eastus_01_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: func_units_billing_dev
  location: 'East US'
  name: 'func-units-billing-dev-gxgagwgrbab0h7dd.eastus-01.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'func-units-billing-dev'
  }
}

resource alert_units_billing_dev_run_completed 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'alert-units-billing-dev-run-completed'
  properties: {
    actions: {
      actionGroups: [
        ag_units_billing_dev_custom_notify.id
      ]
    }
    autoMitigate: false
    criteria: {
      allOf: [
        {
          operator: 'GreaterThan'
          query: 'dependencies | where name == "UnitBillingRun" | summarize Count = count()'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    description: 'Fires whenever a UnitBillingRun completes, success or failure - status notification only, not a problem alert. See Alert 1 (run-failed) for actual failure detection.'
    displayName: 'Unit Billing run completed (dev)'
    enabled: true
    evaluationFrequency: 'PT15M'
    scopes: [
      appi_units_billing_dev.id
    ]
    severity: 4
    windowSize: 'PT15M'
  }
}

resource alert_units_billing_dev_run_failed 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'alert-units-billing-dev-run-failed'
  properties: {
    actions: {
      actionGroups: [
        ag_units_billing_dev.id
      ]
    }
    criteria: {
      allOf: [
        {
          operator: 'GreaterThan'
          query: 'dependencies | where name == "UnitBillingRun" and success == false'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    description: 'Fires when UnitBillingRun completes with success = false.'
    displayName: 'Unit Billing run failed (dev)'
    enabled: true
    evaluationFrequency: 'PT15M'
    scopes: [
      appi_units_billing_dev.id
    ]
    severity: 2
    windowSize: 'PT15M'
  }
}

resource alert_units_billing_dev_run_missing 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'alert-units-billing-dev-run-missing'
  properties: {
    actions: {
      actionGroups: [
        ag_units_billing_dev.id
      ]
    }
    criteria: {
      allOf: [
        {
          operator: 'LessThan'
          query: 'dependencies | where name == "UnitBillingRun" and success == true | summarize Count = count()'
          threshold: json('1')
          timeAggregation: 'Count'
        }
      ]
    }
    description: 'Fires when no successful UnitBillingRun was recorded in the last 2 hours - catches silent failures (crash before telemetry, app failing to start) that the run-failed alert would miss.'
    displayName: 'Unit Billing run did not complete successfully (dev)'
    enabled: true
    evaluationFrequency: 'PT30M'
    scopes: [
      appi_units_billing_dev.id
    ]
    severity: 2
    windowSize: 'PT2H'
  }
}

resource stunitsbillingdevfo4tu5h_default_app_package_func_units_billing_dev 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stunitsbillingdevfo4tu5h_default
  name: 'app-package-func-units-billing-dev'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stunitsbillingdevfo4tu5h
  ]
}

resource stunitsbillingdevfo4tu5h_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stunitsbillingdevfo4tu5h_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stunitsbillingdevfo4tu5h
  ]
}

resource stunitsbillingdevfo4tu5h_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stunitsbillingdevfo4tu5h_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stunitsbillingdevfo4tu5h
  ]
}

resource stunitsbillingdevfo4tu5h_default_unitbilling_locks 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stunitsbillingdevfo4tu5h_default
  name: 'unitbilling-locks'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stunitsbillingdevfo4tu5h
  ]
}

resource func_units_billing_dev 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'func-units-billing-dev'
  properties: {
    autoGeneratedDomainNameLabelScope: 'TenantReuse'
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: 'D67DC99069ACC05F35F7DA67535034C51D7BFE4CA43F08AD1017EF1C408140FB'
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
          value: 'https://stunitsbillingdevfo4tu5h.blob.core.windows.net/app-package-func-units-billing-dev'
        }
      }
      runtime: {
        name: 'dotnet-isolated'
        version: '10.0'
      }
      scaleAndConcurrency: {
        instanceMemoryMB: 2048
        maximumInstanceCount: 100
      }
    }
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'func-units-billing-dev-gxgagwgrbab0h7dd.eastus-01.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'func-units-billing-dev-gxgagwgrbab0h7dd.scm.eastus-01.azurewebsites.net'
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
    serverFarmId: asp_func_units_billing_dev.id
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
  dependsOn: [
    stunitsbillingdevfo4tu5h
  ]
}

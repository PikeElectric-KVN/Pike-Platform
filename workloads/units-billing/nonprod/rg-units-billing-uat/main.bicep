// workloads/units-billing/nonprod/rg-units-billing-uat/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-units-billing-uat' (7641bcfa-bd27-4b91-a6d5-68df2afc87d0), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (4); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   4  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (756 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   3  app-artifact: functions are deployed by the app's own pipeline
//   3  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   13  app-insights-default: default smart-detection rules
//   2  inline-duplicate: also declared inline in its parent; the inline form is kept
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   7  secret: secrets never belong in code; values are managed outside Git
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource ag_units_billing_uat 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'ag-units-billing-uat'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: [
      {
        emailAddress: 'AHussain-LTIMindtree@pike.com'
        name: 'email-0'
        useCommonAlertSchema: true
      }
      {
        emailAddress: 'SKumar-LTIMindtree@pike.com'
        name: 'email-1'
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

resource kv_units_billing_uat_gqs 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-units-billing-uat-gqs'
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
    vaultUri: 'https://kv-units-billing-uat-gqs.vault.azure.net/'
  }
}

resource vnet_unitsbilling_uat 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-unitsbilling-uat'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.132.0/26'
      ]
    }
    dhcpOptions: {
      dnsServers: [
        '10.240.255.4'
      ]
    }
    enableDdosProtection: false
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-unitsbilling-uat', 'snet-func')
        name: 'snet-func'
        properties: {
          addressPrefix: '10.240.132.0/26'
          defaultOutboundAccess: false
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vnet-unitsbilling-uat','snet-func')}/delegations/delegation'
              name: 'delegation'
              properties: {
                serviceName: 'Microsoft.App/environments'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-unitsbilling-uat',
          'peer-to-hub'
        )
        name: 'peer-to-hub'
        properties: {
          allowForwardedTraffic: true
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.254.0/23'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
            resourceGroup: 'rg-hub-network'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.254.0/23'
            ]
          }
          useRemoteGateways: true
        }
      }
    ]
  }
}

resource law_units_billing_uat 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-units-billing-uat'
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

resource stunitsbillinguatgqspdvd 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'stunitsbillinguatgqspdvd'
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

resource office365_units_billing_uat 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'office365-units-billing-uat'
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
    changedTime: '2026-09-28T18:55:22.1178455Z'
    createdTime: '2026-08-27T01:40:12.7112408Z'
    customParameterValues: {}
    displayName: 'office365-units-billing-uat'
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
        requestUri: 'https://management.azure.com:443/subscriptions/7641bcfa-bd27-4b91-a6d5-68df2afc87d0/resourceGroups/rg-units-billing-uat/providers/Microsoft.Web/connections/office365-units-billing-uat/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource asp_func_units_billing_uat 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'asp-func-units-billing-uat'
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

resource ag_units_billing_uat_custom_notify 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'ag-units-billing-uat-custom-notify'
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
        callbackUrl: 'https://prod-13.eastus.logic.azure.com:443/workflows/5a4f286a787449f4b6468f19d0fc7930?api-version=2019-05-01&sp=%2F%2F%2A&sv=1.0&sig=iOvYQBStH0Le2yd1emxrTDF3A5P9YuYQG3dmStaktgs'
        name: 'customEmailLogicApp'
        resourceId: logic_units_billing_uat_notify.id
        useCommonAlertSchema: true
      }
    ]
    smsReceivers: []
    voiceReceivers: []
    webhookReceivers: []
  }
}

resource appi_units_billing_uat 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'appi-units-billing-uat'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'Bluefield'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: law_units_billing_uat.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource logic_units_billing_uat_notify 'Microsoft.Logic/workflows@2017-07-01' = {
  location: 'eastus'
  name: 'logic-units-billing-uat-notify'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Send_an_email_V2: {
          inputs: {
            body: {
              Body: '<p>AEP Job Units Job Completed Date -@{formatDateTime(convertTimeZone(utcNow(), \'UTC\', \'Eastern Standard Time\'), \'MM/dd/yyyy\')} executed @@{formatDateTime(convertTimeZone(utcNow(), \'UTC\', \'Eastern Standard Time\'), \'hh:mm tt\')}.<br>Note - ESS Jobs are also executed.</p>'
              Subject: 'AEP Job Units Job Completed'
              To: 'AHussain-LTIMindtree@pike.com,SKumar-LTIMindtree@pike.com'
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
            connectionId: office365_units_billing_uat.id
            connectionName: 'office365-units-billing-uat'
            id: '/subscriptions/7641bcfa-bd27-4b91-a6d5-68df2afc87d0/providers/Microsoft.Web/locations/eastus/managedApis/office365'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource stunitsbillinguatgqspdvd_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: stunitsbillinguatgqspdvd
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

resource Microsoft_Storage_storageAccounts_fileServices_stunitsbillinguatgqspdvd_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: stunitsbillinguatgqspdvd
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

resource func_units_billing_uat_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_units_billing_uat
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
}

resource func_units_billing_uat_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_units_billing_uat
  location: 'East US'
  name: 'scm'
  properties: {
    allow: false
  }
}

resource func_units_billing_uat_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: func_units_billing_uat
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
    managedServiceIdentityId: 44726
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publicNetworkAccess: 'Enabled'
    publishingUsername: 'REDACTED'
    remoteDebuggingEnabled: false
    remoteDebuggingVersion: 'VS2022'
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
    vnetName: 'bb05a0f5-f35b-4e7e-ab11-861457f30ae3_snet-func'
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: true
    webSocketsEnabled: false
  }
}

resource func_units_billing_uat_func_units_billing_uat_dchdbqckg0cpe8ak_eastus_01_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: func_units_billing_uat
  location: 'East US'
  name: 'func-units-billing-uat-dchdbqckg0cpe8ak.eastus-01.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'func-units-billing-uat'
  }
}

resource alert_units_billing_uat_run_completed 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'alert-units-billing-uat-run-completed'
  properties: {
    actions: {
      actionGroups: [
        ag_units_billing_uat_custom_notify.id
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
    displayName: 'Unit Billing run completed (uat)'
    enabled: true
    evaluationFrequency: 'PT15M'
    scopes: [
      appi_units_billing_uat.id
    ]
    severity: 4
    windowSize: 'PT15M'
  }
}

resource alert_units_billing_uat_run_failed 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'alert-units-billing-uat-run-failed'
  properties: {
    actions: {
      actionGroups: [
        ag_units_billing_uat.id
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
    displayName: 'Unit Billing run failed (uat)'
    enabled: true
    evaluationFrequency: 'PT15M'
    scopes: [
      appi_units_billing_uat.id
    ]
    severity: 2
    windowSize: 'PT15M'
  }
}

resource alert_units_billing_uat_run_missing 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'alert-units-billing-uat-run-missing'
  properties: {
    actions: {
      actionGroups: [
        ag_units_billing_uat.id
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
    displayName: 'Unit Billing run did not complete successfully (uat)'
    enabled: true
    evaluationFrequency: 'PT30M'
    scopes: [
      appi_units_billing_uat.id
    ]
    severity: 2
    windowSize: 'PT2H'
  }
}

resource stunitsbillinguatgqspdvd_default_app_package_func_units_billing_uat 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stunitsbillinguatgqspdvd_default
  name: 'app-package-func-units-billing-uat'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stunitsbillinguatgqspdvd
  ]
}

resource stunitsbillinguatgqspdvd_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stunitsbillinguatgqspdvd_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stunitsbillinguatgqspdvd
  ]
}

resource stunitsbillinguatgqspdvd_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stunitsbillinguatgqspdvd_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stunitsbillinguatgqspdvd
  ]
}

resource stunitsbillinguatgqspdvd_default_unitbilling_locks 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stunitsbillinguatgqspdvd_default
  name: 'unitbilling-locks'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stunitsbillinguatgqspdvd
  ]
}

resource func_units_billing_uat_bb05a0f5_f35b_4e7e_ab11_861457f30ae3_snet_func 'Microsoft.Web/sites/virtualNetworkConnections@2024-11-01' = {
  parent: func_units_billing_uat
  location: 'East US'
  name: 'bb05a0f5-f35b-4e7e-ab11-861457f30ae3_snet-func'
  properties: {
    isSwift: true
    vnetResourceId: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-unitsbilling-uat', 'snet-func')
  }
}

resource func_units_billing_uat 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'func-units-billing-uat'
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
          value: 'https://stunitsbillinguatgqspdvd.blob.core.windows.net/app-package-func-units-billing-uat'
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
        name: 'func-units-billing-uat-dchdbqckg0cpe8ak.eastus-01.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'func-units-billing-uat-dchdbqckg0cpe8ak.scm.eastus-01.azurewebsites.net'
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
    reserved: true
    scmSiteAlsoStopped: false
    serverFarmId: asp_func_units_billing_uat.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 100
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
    virtualNetworkSubnetId: resourceId(
      'Microsoft.Network/virtualNetworks/subnets',
      'vnet-unitsbilling-uat',
      'snet-func'
    )
  }
  dependsOn: [
    stunitsbillinguatgqspdvd
  ]
}

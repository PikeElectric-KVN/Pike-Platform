// workloads/research-development/prod/rw-whg/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rw-whg' (2fa45aec-148d-4cf7-b03e-5447c5a84162), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (4); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   4  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (17 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  app-artifact: functions are deployed by the app's own pipeline. Covers deployment slots too -- a slot has its own functions child, and the export writes read-only fields on it
//   13  app-insights-default: default smart-detection rules
//   1  azure-functions-diagnostic-table: a monthly diagnostic-events table (YYYYMM suffix) the Functions host creates and retires on its own schedule, not created by ARM. Found 2026-10-05 on rwwhgsa001 (Research and Development adoption): the export captured AzureFunctionsDiagnosticEvents202606, which the host had already rotated out by the time what-if ran minutes later, so the unit reported it as a resource to create -- the same host-managed-churn shape as log-analytics-builtin-table and avd-session-host
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource rwwhggroups 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'rwwhggroups'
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

resource rwwhgsa001 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'rwwhgsa001'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: true
    allowCrossTenantReplication: true
    allowSharedKeyAccess: true
    defaultToOAuthAuthentication: false
    dnsEndpointType: 'Standard'
    encryption: {
      keySource: 'Microsoft.Storage'
      requireInfrastructureEncryption: false
      services: {
        blob: {
          enabled: true
          keyType: 'Account'
        }
        file: {
          enabled: true
          keyType: 'Account'
        }
        queue: {
          enabled: true
          keyType: 'Account'
        }
        table: {
          enabled: true
          keyType: 'Account'
        }
      }
    }
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      bypass: 'AzureServices'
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

resource excelonlinebusiness 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'excelonlinebusiness'
  properties: {
    api: {
      brandColor: '#107C41'
      description: 'Excel Online (Business) connector lets you work with Excel files in document libraries supported by Microsoft Graph (OneDrive for Business, SharePoint Sites, and Office 365 Groups).'
      displayName: 'Excel Online (Business)'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1826/1.0.1826.4868/excelonlinebusiness/icon.png'
      id: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/providers/Microsoft.Web/locations/eastus/managedApis/excelonlinebusiness'
      name: 'excelonlinebusiness'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-09-22T08:30:00.2645464Z'
    createdTime: '2023-07-27T15:29:24.9355681Z'
    customParameterValues: {}
    displayName: 'rwitteman@pike.com'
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
        requestUri: 'https://management.azure.com:443/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/rw-whg/providers/Microsoft.Web/connections/excelonlinebusiness/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource microsoftforms 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'microsoftforms'
  properties: {
    api: {
      description: 'Microsoft Forms is a new part of Office 365 Education that allows teachers and students to quickly and easily create custom quizzes, surveys, questionnaires, registrations and more.'
      displayName: 'Microsoft Forms'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/microsoftforms/icon.png'
      id: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/providers/Microsoft.Web/locations/eastus/managedApis/microsoftforms'
      name: 'microsoftforms'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-09-18T04:29:12.7302704Z'
    createdTime: '2023-04-24T12:47:45.7408866Z'
    customParameterValues: {}
    displayName: 'rwitteman@pike.com'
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
        requestUri: 'https://management.azure.com:443/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/rw-whg/providers/Microsoft.Web/connections/microsoftforms/extensions/proxy/formapi/api/forms?api-version=2016-06-01'
      }
    ]
  }
}

resource ASP_rwwhg_befd 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'ASP-rwwhg-befd'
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

resource failure_anomalies_rwwhggroups 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - rwwhggroups'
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
      rwwhggroups.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource failed_whg_la_run 'microsoft.insights/metricalerts@2026-01-01' = {
  location: 'global'
  name: 'failed whg la run'
  properties: {
    actions: [
      {
        actionGroupId: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourcegroups/it-eacc-prd/providers/microsoft.insights/actiongroups/email-rob'
        webHookProperties: {}
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: []
          metricName: 'RunsFailed'
          metricNamespace: 'Microsoft.Logic/workflows'
          name: 'Metric1'
          operator: 'GreaterThan'
          skipMetricValidation: false
          threshold: json('0')
          timeAggregation: 'Total'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
    }
    enabled: true
    evaluationFrequency: 'PT1M'
    scopes: [
      rw_whg_la001.id
    ]
    severity: 1
    targetResourceRegion: 'eastus'
    targetResourceType: 'Microsoft.Logic/workflows'
    windowSize: 'PT5M'
  }
}

resource rwwhgsa001_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: rwwhgsa001
  name: 'default'
  properties: {
    changeFeed: {
      enabled: false
    }
    containerDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      days: 7
      enabled: true
    }
    isVersioningEnabled: false
    restorePolicy: {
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

resource Microsoft_Storage_storageAccounts_fileServices_rwwhgsa001_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: rwwhgsa001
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

resource azurequeues_1 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azurequeues-1'
  properties: {
    api: {
      brandColor: '#0072C6'
      description: 'Azure Queue storage provides cloud messaging between application components. Queue storage also supports managing asynchronous tasks and building process work flows.'
      displayName: 'Azure Queues'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1820/1.0.1820.4809/azurequeues/icon.png'
      id: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/providers/Microsoft.Web/locations/eastus/managedApis/azurequeues'
      name: 'azurequeues'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2023-04-24T12:58:01.5025281Z'
    createdTime: '2023-04-24T12:58:01.5025281Z'
    customParameterValues: {}
    displayName: 'https://rwwhgsa001.queue.core.windows.net/'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/rw-whg/providers/Microsoft.Web/connections/azurequeues-1/extensions/proxy/testConnection?api-version=2016-06-01'
      }
    ]
  }
  dependsOn: [
    rwwhgsa001
  ]
}

resource Microsoft_Web_sites_rwwhggroups 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'rwwhggroups'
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
        name: 'rwwhggroups.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'rwwhggroups.scm.azurewebsites.net'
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
    serverFarmId: ASP_rwwhg_befd.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 200
      http20Enabled: false
      linuxFxVersion: 'PowerShell|7.2'
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=2e0a4c38-1b42-4591-98f4-7790df69fa86;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/'
    'hidden-link: /app-insights-instrumentation-key': '2e0a4c38-1b42-4591-98f4-7790df69fa86'
    'hidden-link: /app-insights-resource-id': '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/rw-whg/providers/microsoft.insights/components/rwwhggroups'
  }
}

resource rwwhggroups_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_rwwhggroups
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=2e0a4c38-1b42-4591-98f4-7790df69fa86;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/'
    'hidden-link: /app-insights-instrumentation-key': '2e0a4c38-1b42-4591-98f4-7790df69fa86'
    'hidden-link: /app-insights-resource-id': '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/rw-whg/providers/microsoft.insights/components/rwwhggroups'
  }
}

resource rwwhggroups_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_rwwhggroups
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=2e0a4c38-1b42-4591-98f4-7790df69fa86;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/'
    'hidden-link: /app-insights-instrumentation-key': '2e0a4c38-1b42-4591-98f4-7790df69fa86'
    'hidden-link: /app-insights-resource-id': '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/rw-whg/providers/microsoft.insights/components/rwwhggroups'
  }
}

resource rwwhggroups_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_rwwhggroups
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
    linuxFxVersion: 'PowerShell|7.2'
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    managedServiceIdentityId: 19241
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publicNetworkAccess: 'Enabled'
    publishingUsername: '$rwwhggroups'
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
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=2e0a4c38-1b42-4591-98f4-7790df69fa86;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/'
    'hidden-link: /app-insights-instrumentation-key': '2e0a4c38-1b42-4591-98f4-7790df69fa86'
    'hidden-link: /app-insights-resource-id': '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourceGroups/rw-whg/providers/microsoft.insights/components/rwwhggroups'
  }
}

resource rwwhggroups_rwwhggroups_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_rwwhggroups
  location: 'East US'
  name: 'rwwhggroups.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'rwwhggroups'
  }
}

resource rw_groups_la 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'rw-groups-la'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        For_each: {
          actions: {
            'Put_a_message_on_a_queue_(V2)': {
              inputs: {
                body: '{ "groupId": "@{variables(\'groupId\')}", "id": "@{items(\'For_each\')?[\'Id\']}" }'
                host: {
                  connection: {
                    name: '@parameters(\'$connections\')[\'azurequeues\'][\'connectionId\']'
                  }
                }
                method: 'post'
                path: '/v2/storageAccounts/@{encodeURIComponent(encodeURIComponent(\'rwwhgsa001\'))}/queues/@{encodeURIComponent(\'whgformsubmission\')}/messages'
              }
              runAfter: {}
              type: 'ApiConnection'
            }
          }
          foreach: '@body(\'List_rows_present_in_a_table\')?[\'value\']'
          runAfter: {
            List_rows_present_in_a_table: [
              'Succeeded'
            ]
          }
          type: 'Foreach'
        }
        Initialize_variable: {
          inputs: {
            variables: [
              {
                name: 'groupId'
                type: 'string'
                value: '580d868c-21cd-47e5-a1d2-bda302cb5ed7'
              }
            ]
          }
          runAfter: {}
          type: 'InitializeVariable'
        }
        List_rows_present_in_a_table: {
          inputs: {
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'excelonlinebusiness\'][\'connectionId\']'
              }
            }
            method: 'get'
            path: '/drives/@{encodeURIComponent(\'b!Y8LLw067_ESqIqUed6la9yinUtvdYsVHieB9ik82PdSfj0Z0QzVcQLgX3dtmVuI7\')}/files/@{encodeURIComponent(encodeURIComponent(\'01ZL57B6UFPPZSZTAWZBDLFGNWZ4BVRO7L\'))}/tables/@{encodeURIComponent(\'{00000000-000C-0000-FFFF-FFFF00000000}\')}/items'
            queries: {
              source: 'me'
            }
          }
          metadata: {
            '01ZL57B6Q5WHROM37G2BGJR45HXIXFS6X6': '/Reports/20230809_AADAuthList.xlsx'
            '01ZL57B6R4BL3POEKGWBFKHQEFOOEH4HV7': '/Reports/20230829_AADAuthList.xlsx'
            '01ZL57B6UFPPZSZTAWZBDLFGNWZ4BVRO7L': '/Reports/20230911_AADAuthList.xlsx'
            '01ZL57B6WTHOTWJM3UHBAKO7UC7H6XHVRN': '/Reports/20230823_AADAuthList.xlsx'
            '01ZL57B6XB4E6D4T24DZF3PC5POI2RYZD6': '/Reports/20230719_AADAuthList.xlsx'
          }
          runAfter: {
            Initialize_variable: [
              'Succeeded'
            ]
          }
          runtimeConfiguration: {
            paginationPolicy: {
              minimumItemCount: 1000
            }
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
        Recurrence: {
          evaluatedRecurrence: {
            frequency: 'Month'
            interval: 3
            startTime: '2023-09-18T04:00:00'
            timeZone: 'Eastern Standard Time'
          }
          recurrence: {
            frequency: 'Month'
            interval: 3
            startTime: '2023-09-18T04:00:00'
            timeZone: 'Eastern Standard Time'
          }
          type: 'Recurrence'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          azurequeues: {
            connectionId: azurequeues_1.id
            connectionName: 'azurequeues-1'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/providers/Microsoft.Web/locations/eastus/managedApis/azurequeues'
          }
          excelonlinebusiness: {
            connectionId: excelonlinebusiness.id
            connectionName: 'excelonlinebusiness'
            id: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/providers/Microsoft.Web/locations/eastus/managedApis/excelonlinebusiness'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource rw_nudgegroup_la 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'rw-nudgegroup-la'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        For_each: {
          actions: {
            'Put_a_message_on_a_queue_(V2)': {
              inputs: {
                body: '{ "groupId": "@{variables(\'groupId\')}", "id": "@{items(\'For_each\')?[\'Id\']}" }'
                host: {
                  connection: {
                    name: '@parameters(\'$connections\')[\'azurequeues\'][\'connectionId\']'
                  }
                }
                method: 'post'
                path: '/v2/storageAccounts/@{encodeURIComponent(encodeURIComponent(\'rwwhgsa001\'))}/queues/@{encodeURIComponent(\'whgformsubmission\')}/messages'
              }
              type: 'ApiConnection'
            }
          }
          foreach: '@body(\'List_rows_present_in_a_table\')?[\'value\']'
          runAfter: {
            List_rows_present_in_a_table: [
              'Succeeded'
            ]
          }
          type: 'Foreach'
        }
        Initialize_variable: {
          inputs: {
            variables: [
              {
                name: 'groupId'
                type: 'string'
                value: '41b9071f-3b3a-4a75-b18a-ea2c4a023351'
              }
            ]
          }
          runAfter: {}
          type: 'InitializeVariable'
        }
        List_rows_present_in_a_table: {
          inputs: {
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'excelonlinebusiness\'][\'connectionId\']'
              }
            }
            method: 'get'
            path: '/drives/@{encodeURIComponent(\'b!Y8LLw067_ESqIqUed6la9yinUtvdYsVHieB9ik82PdSfj0Z0QzVcQLgX3dtmVuI7\')}/files/@{encodeURIComponent(encodeURIComponent(\'01ZL57B6VESKOGQHH55JG2BP5W5KBSYCR5\'))}/tables/@{encodeURIComponent(\'{00000000-000C-0000-FFFF-FFFF01000000}\')}/items'
            queries: {
              source: 'me'
            }
          }
          metadata: {
            '01ZL57B6Q5WHROM37G2BGJR45HXIXFS6X6': '/Reports/20230809_AADAuthList.xlsx'
            '01ZL57B6R4BL3POEKGWBFKHQEFOOEH4HV7': '/Reports/20230829_AADAuthList.xlsx'
            '01ZL57B6UFPPZSZTAWZBDLFGNWZ4BVRO7L': '/Reports/20230911_AADAuthList.xlsx'
            '01ZL57B6VESKOGQHH55JG2BP5W5KBSYCR5': '/Reports/20230911_E3Users.xlsx'
            '01ZL57B6WTHOTWJM3UHBAKO7UC7H6XHVRN': '/Reports/20230823_AADAuthList.xlsx'
            '01ZL57B6XB4E6D4T24DZF3PC5POI2RYZD6': '/Reports/20230719_AADAuthList.xlsx'
          }
          runAfter: {
            Initialize_variable: [
              'Succeeded'
            ]
          }
          runtimeConfiguration: {
            paginationPolicy: {
              minimumItemCount: 1000
            }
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
        Recurrence: {
          evaluatedRecurrence: {
            frequency: 'Month'
            interval: 3
            startTime: '2023-09-22T04:30:00'
            timeZone: 'Eastern Standard Time'
          }
          recurrence: {
            frequency: 'Month'
            interval: 3
            startTime: '2023-09-22T04:30:00'
            timeZone: 'Eastern Standard Time'
          }
          type: 'Recurrence'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          azurequeues: {
            connectionId: azurequeues_1.id
            connectionName: 'azurequeues-1'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/providers/Microsoft.Web/locations/eastus/managedApis/azurequeues'
          }
          excelonlinebusiness: {
            connectionId: excelonlinebusiness.id
            connectionName: 'excelonlinebusiness'
            id: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/providers/Microsoft.Web/locations/eastus/managedApis/excelonlinebusiness'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource rw_whg_la001 'Microsoft.Logic/workflows@2017-07-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'rw-whg-la001'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Condition: {
          actions: {
            'Put_a_message_on_a_queue_(V2)': {
              inputs: {
                body: '@variables(\'queueMessage\')'
                host: {
                  connection: {
                    name: '@parameters(\'$connections\')[\'azurequeues\'][\'connectionId\']'
                  }
                }
                method: 'post'
                path: '/v2/storageAccounts/@{encodeURIComponent(encodeURIComponent(\'https://rwwhgsa001.queue.core.windows.net\'))}/queues/@{encodeURIComponent(\'whgformsubmission\')}/messages'
              }
              runAfter: {
                Set_variable: [
                  'Succeeded'
                ]
              }
              type: 'ApiConnection'
            }
            Set_variable: {
              inputs: {
                name: 'queueMessage'
                value: '{ "emailAddress": "@{body(\'Get_response_details\')?[\'responder\']}", "groupId": "6a7dae3e-c13b-4b2d-b793-b21a3c2a3b70" }'
              }
              runAfter: {}
              type: 'SetVariable'
            }
          }
          expression: {
            and: [
              {
                equals: [
                  '@body(\'Get_response_details\')?[\'r940906b5317f4cdb80b571eaa5532438\']'
                  'Yes'
                ]
              }
            ]
          }
          runAfter: {
            Initialize_variable: [
              'Succeeded'
            ]
          }
          type: 'If'
        }
        Get_response_details: {
          inputs: {
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'microsoftforms\'][\'connectionId\']'
              }
            }
            method: 'get'
            path: '/formapi/api/forms(\'@{encodeURIComponent(\'T-S8n0zWfk-74BlHnDYni4W-51VczhpAmq1DM7aw3e5UNVpFRlc5SjFZWllMVzE3REVNQjk3VUowMi4u\')}\')/responses'
            queries: {
              response_id: '@triggerBody()?[\'resourceData\']?[\'responseId\']'
            }
          }
          runAfter: {}
          type: 'ApiConnection'
        }
        Initialize_variable: {
          inputs: {
            variables: [
              {
                name: 'queueMessage'
                type: 'string'
              }
            ]
          }
          runAfter: {
            Get_response_details: [
              'Succeeded'
            ]
          }
          type: 'InitializeVariable'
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
        When_a_new_response_is_submitted: {
          inputs: {
            body: {
              eventType: 'responseAdded'
              notificationUrl: '@{listCallbackUrl()}'
              source: 'ms-connector'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'microsoftforms\'][\'connectionId\']'
              }
            }
            path: '/formapi/api/forms/@{encodeURIComponent(\'T-S8n0zWfk-74BlHnDYni4W-51VczhpAmq1DM7aw3e5UNVpFRlc5SjFZWllMVzE3REVNQjk3VUowMi4u\')}/webhooks'
          }
          splitOn: '@triggerBody()?[\'value\']'
          type: 'ApiConnectionWebhook'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          azurequeues: {
            connectionId: azurequeues_1.id
            connectionName: 'azurequeues-1'
            connectionProperties: {
              authentication: {
                type: 'ManagedServiceIdentity'
              }
            }
            id: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/providers/Microsoft.Web/locations/eastus/managedApis/azurequeues'
          }
          microsoftforms: {
            connectionId: microsoftforms.id
            connectionName: 'microsoftforms'
            id: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/providers/Microsoft.Web/locations/eastus/managedApis/microsoftforms'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource rwwhgsa001_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rwwhgsa001_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rwwhgsa001
  ]
}

resource rwwhgsa001_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rwwhgsa001_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rwwhgsa001
  ]
}

resource rwwhgsa001_default_function_releases 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rwwhgsa001_default
  name: 'function-releases'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rwwhgsa001
  ]
}

resource rwwhgsa001_default_scm_releases 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rwwhgsa001_default
  name: 'scm-releases'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rwwhgsa001
  ]
}

resource rwwhgsa001_default_rwwhggroupsa361 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_rwwhgsa001_default
  name: 'rwwhggroupsa361'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    rwwhgsa001
  ]
}

resource rwwhgsa001_default_whgformsubmission 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'rwwhgsa001/default/whgformsubmission'
  properties: {
    metadata: {}
  }
  dependsOn: [
    rwwhgsa001
  ]
}

resource rwwhgsa001_default_whgformsubmission_poison 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'rwwhgsa001/default/whgformsubmission-poison'
  properties: {
    metadata: {}
  }
  dependsOn: [
    rwwhgsa001
  ]
}

// workloads/dynamics/prod/rg-logicapps-synapse/main.bicep
// DRAFT scaffolded 2026-09-29 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-logicapps-synapse' (adb5ae00-1d28-405c-a89e-118ce5fd5d21), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (95); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   95  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (18 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   13  app-insights-default: default smart-detection rules
//   3  inline-duplicate: also declared inline in its parent; the inline form is kept
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits
//
// Curated out after adoption (182 resources; Azure-managed runtime state, not
// configuration). Logic Apps Standard runtime storage for 'pikedynamicsla'
// under storage account 'rglogicappssynapsea31c', all named flow<hex>...:
//   85  blob containers flow<hex><yyyymmdd>t000000zcontent: run-history content, rotated daily by the runtime
//   96  tables flow<hex>...: run-history (<yyyymmdd>t000000zactions, rotated daily) plus runtime bookkeeping (flows, runs, histories, jobdefinitions, ...)
//    1  queue flow<hex>jobtriggers00: runtime job-trigger queue
// The runtime creates and deletes these itself; declaring them made the
// what-if gate try to re-create expired days (rule adoption-creates-resource).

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

resource pikedynamicsla 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'pikedynamicsla'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'Redfield'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaWebAppExtensionCreate'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/adb5ae00-1d28-405c-a89e-118ce5fd5d21/resourceGroups/DefaultResourceGroup-EUS/providers/Microsoft.OperationalInsights/workspaces/DefaultWorkspace-adb5ae00-1d28-405c-a89e-118ce5fd5d21-EUS'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource vnet_dynamics_la 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-dynamics-la'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.220.0/24'
      ]
    }
    enableDdosProtection: false
    encryption: {
      enabled: false
      enforcement: 'AllowUnencrypted'
    }
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-dynamics-la', 'default')
        name: 'default'
        properties: {
          addressPrefixes: [
            '10.240.220.0/24'
          ]
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vnet-dynamics-la','default')}/delegations/Microsoft.Web/serverFarms'
              name: 'Microsoft.Web/serverFarms'
              properties: {
                serviceName: 'Microsoft.Web/serverFarms'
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
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-dynamics-la', 'synapseprod')
        name: 'synapseprod'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.0.41.96/28'
              '10.0.42.0/24'
              '192.168.53.144/28'
              '192.168.53.96/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Network/virtualNetworks/vNet-edw-prod-eastus-001'
            resourceGroup: 'rg-edw-prod-eastus-001'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.0.41.96/28'
              '10.0.42.0/24'
              '192.168.53.144/28'
              '192.168.53.96/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-dynamics-la', 'pikenetwork')
        name: 'pikenetwork'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.40.0.0/16'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network'
            resourceGroup: 'Pike-Network-Group'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.40.0.0/16'
            ]
          }
          useRemoteGateways: false
        }
      }
    ]
  }
}

resource rglogicappssynapsea31c 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'rglogicappssynapsea31c'
  properties: {
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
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

resource commondataservice 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V2'
  location: 'eastus'
  name: 'commondataservice'
  properties: {
    api: {
      brandColor: '#637080'
      description: 'Provides access to the environment database in Microsoft Dataverse.'
      displayName: 'Microsoft Dataverse'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1818/1.0.1818.4788/commondataservice/icon-la.png'
      id: '/subscriptions/adb5ae00-1d28-405c-a89e-118ce5fd5d21/providers/Microsoft.Web/locations/eastus/managedApis/commondataservice'
      name: 'commondataservice'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-09-29T07:00:01.1123043Z'
    createdTime: '2024-07-18T13:35:32.3850854Z'
    customParameterValues: {}
    displayName: 'BCurtiss@pike.com'
    nonSecretParameterValues: {
      'token:grantType': 'code'
    }
    statuses: [
      {
        status: 'Connected'
      }
    ]
    testLinks: []
  }
}

resource sql 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V2'
  location: 'eastus'
  name: 'sql'
  properties: {
    api: {
      brandColor: '#ba141a'
      description: 'Microsoft SQL Server is a relational database management system developed by Microsoft. Connect to SQL Server to manage data. You can perform various actions such as create, update, get, and delete on rows in a table.'
      displayName: 'SQL Server'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1828/1.0.1828.4964/sql/icon.png'
      id: '/subscriptions/adb5ae00-1d28-405c-a89e-118ce5fd5d21/providers/Microsoft.Web/locations/eastus/managedApis/sql'
      name: 'sql'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2024-06-26T18:39:06.6929544Z'
    createdTime: '2024-06-26T18:39:06.6929544Z'
    customParameterValues: {}
    displayName: 'GoldDB_Connection'
    statuses: [
      {
        status: 'Ready'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/adb5ae00-1d28-405c-a89e-118ce5fd5d21/resourceGroups/rg-logicapps-synapse/providers/Microsoft.Web/connections/sql/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource ASP_rglogicappssynapse_9278 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'elastic'
  location: 'East US'
  name: 'ASP-rglogicappssynapse-9278'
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

resource rglogicappssynapsea31c_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: rglogicappssynapsea31c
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

resource Microsoft_Storage_storageAccounts_fileServices_rglogicappssynapsea31c_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: rglogicappssynapsea31c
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

resource pikedynamicsla_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_pikedynamicsla
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=4d95bc12-7a39-4696-a098-c9ffd15bf2c1;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=7f4f87bd-b3c2-4c9d-b8b7-67031f80e4b3'
    'hidden-link: /app-insights-instrumentation-key': '4d95bc12-7a39-4696-a098-c9ffd15bf2c1'
    'hidden-link: /app-insights-resource-id': '/subscriptions/adb5ae00-1d28-405c-a89e-118ce5fd5d21/resourceGroups/rg-logicapps-synapse/providers/microsoft.insights/components/pikedynamicsla'
  }
}

resource pikedynamicsla_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_pikedynamicsla
  location: 'East US'
  name: 'scm'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=4d95bc12-7a39-4696-a098-c9ffd15bf2c1;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=7f4f87bd-b3c2-4c9d-b8b7-67031f80e4b3'
    'hidden-link: /app-insights-instrumentation-key': '4d95bc12-7a39-4696-a098-c9ffd15bf2c1'
    'hidden-link: /app-insights-resource-id': '/subscriptions/adb5ae00-1d28-405c-a89e-118ce5fd5d21/resourceGroups/rg-logicapps-synapse/providers/microsoft.insights/components/pikedynamicsla'
  }
}

resource pikedynamicsla_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_pikedynamicsla
  location: 'East US'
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
    managedServiceIdentityId: 62106
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 1
    netFrameworkVersion: 'v6.0'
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
    vnetName: '4bd3e5aa-53bd-4446-a174-9442856adb9b_default'
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: true
    webSocketsEnabled: false
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=4d95bc12-7a39-4696-a098-c9ffd15bf2c1;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=7f4f87bd-b3c2-4c9d-b8b7-67031f80e4b3'
    'hidden-link: /app-insights-instrumentation-key': '4d95bc12-7a39-4696-a098-c9ffd15bf2c1'
    'hidden-link: /app-insights-resource-id': '/subscriptions/adb5ae00-1d28-405c-a89e-118ce5fd5d21/resourceGroups/rg-logicapps-synapse/providers/microsoft.insights/components/pikedynamicsla'
  }
}

resource pikedynamicsla_pikedynamicsla_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_pikedynamicsla
  location: 'East US'
  name: 'pikedynamicsla.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'pikedynamicsla'
  }
}

resource rglogicappssynapsea31c_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rglogicappssynapsea31c_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rglogicappssynapsea31c
  ]
}

resource rglogicappssynapsea31c_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rglogicappssynapsea31c_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rglogicappssynapsea31c
  ]
}









resource rglogicappssynapsea31c_default_pikedynamicsla8323 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_rglogicappssynapsea31c_default
  name: 'pikedynamicsla8323'
  properties: {
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    rglogicappssynapsea31c
  ]
}









resource Microsoft_Web_sites_pikedynamicsla 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,workflowapp'
  location: 'East US'
  name: 'pikedynamicsla'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '7AE2B96C3F715538CFF55128D2F3F7BE2E6F515FB09478F5DFB8AAC1F118BB3D'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'pikedynamicsla.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'pikedynamicsla.scm.azurewebsites.net'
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
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: ASP_rglogicappssynapse_9278.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 1
      numberOfWorkers: 1
    }
    storageAccountRequired: false
    virtualNetworkSubnetId: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-dynamics-la', 'default')
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=4d95bc12-7a39-4696-a098-c9ffd15bf2c1;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=7f4f87bd-b3c2-4c9d-b8b7-67031f80e4b3'
    'hidden-link: /app-insights-instrumentation-key': '4d95bc12-7a39-4696-a098-c9ffd15bf2c1'
    'hidden-link: /app-insights-resource-id': '/subscriptions/adb5ae00-1d28-405c-a89e-118ce5fd5d21/resourceGroups/rg-logicapps-synapse/providers/microsoft.insights/components/pikedynamicsla'
  }
}

resource pikedynamicsla_4bd3e5aa_53bd_4446_a174_9442856adb9b_default 'Microsoft.Web/sites/virtualNetworkConnections@2024-11-01' = {
  parent: Microsoft_Web_sites_pikedynamicsla
  location: 'East US'
  name: '4bd3e5aa-53bd-4446-a174-9442856adb9b_default'
  properties: {
    isSwift: true
    vnetResourceId: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-dynamics-la', 'default')
  }
}

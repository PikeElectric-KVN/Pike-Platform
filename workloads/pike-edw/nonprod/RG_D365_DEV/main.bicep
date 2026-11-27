// workloads/pike-edw/nonprod/RG_D365_DEV/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'RG_D365_DEV' (92131074-5bf6-47e5-bd01-73b0ec091748), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (22); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   22  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (118 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   7  app-artifact: functions are deployed by the app's own pipeline. Covers deployment slots too -- a slot has its own functions child, and the export writes read-only fields on it
//   53  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   26  app-insights-default: default smart-detection rules
//   3  secret: secrets never belong in code; values are managed outside Git
//   20  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits
//   9  system-rai-policy: a Microsoft-defined Responsible AI policy (Microsoft.Default, Microsoft.DefaultV2, Microsoft.MAIDefault). Under Cognitive Services accounts Azure rejects the whole deployment if one is declared -- "This is system policy which can't be updated" -- and under Machine Learning workspace connections it reports them as resources to create, which an adoption unit must never do. Matched on any type ending /raiPolicies, because both paths exist. Custom policies do not start with Microsoft. and are kept

resource failure_anomalies_processdxf 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - processdxf'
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
      '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/rg_d365_dev/providers/microsoft.insights/components/processdxf'
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource azuremld3651994151898 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  kind: 'AIServices'
  location: 'eastus'
  name: 'azuremld3651994151898'
  properties: {
    customSubDomainName: 'azuremld3651994151898'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'S0'
  }
}

resource testbricks 'Microsoft.Databricks/workspaces@2026-01-01' = {
  location: 'eastus'
  name: 'testbricks'
  properties: {
    authorizations: [
      {
        principalId: '9a74af6f-d153-4348-988a-e2672920bee9'
        roleDefinitionId: '8e3af657-a8ff-443c-a75c-2fe8c4bcb635'
      }
    ]
    computeMode: 'Hybrid'
    createdBy: {}
    defaultCatalog: {
      initialType: 'UnityCatalog'
    }
    managedResourceGroupId: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/databricks-rg-testbricks-ymiheeiaxwgek'
    parameters: {
      enableNoPublicIp: {
        type: 'Bool'
        value: false
      }
      prepareEncryption: {
        type: 'Bool'
        value: false
      }
      publicIpName: {
        type: 'String'
        value: 'nat-gw-public-ip'
      }
      requireInfrastructureEncryption: {
        type: 'Bool'
        value: false
      }
      storageAccountName: {
        type: 'String'
        value: 'dbstoragem2abegiyjtpuq'
      }
      storageAccountSkuName: {
        type: 'String'
        value: 'Standard_GRS'
      }
      vnetAddressPrefix: {
        type: 'String'
        value: '10.139'
      }
    }
    updatedBy: {}
  }
  sku: {
    name: 'premium'
  }
}

resource PikeAzureFunctionEmailAttachment20220313105838 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'PikeAzureFunctionEmailAttachment20220313105838'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'Redfield'
    IngestionMode: 'Disabled'
    Request_Source: 'AppServiceEnablementCreate'
    RetentionInDays: 90
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
  tags: {
    'hidden-link:/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/RG_D365_DEV/providers/Microsoft.Web/sites/PikeAzureFunctionEmailAttachment20220313105838': 'Resource'
  }
}

resource RetrieveParcelInfo 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'RetrieveParcelInfo'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'Disabled'
    Request_Source: 'IbizaWebAppExtensionCreate'
    RetentionInDays: 90
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource azuremld3650976033752 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'azuremld3650976033752'
  properties: {
    accessPolicies: [
      {
        objectId: '9bba28fe-40b6-49fd-ad4b-6278a95037a7'
        permissions: {
          certificates: [
            'all'
          ]
          keys: [
            'all'
          ]
          secrets: [
            'all'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
    ]
    enableRbacAuthorization: false
    enableSoftDelete: true
    enabledForDeployment: false
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://azuremld3650976033752.vault.azure.net/'
  }
}

resource pikepowerautomatedesktop 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'pikepowerautomatedesktop'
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
    vaultUri: 'https://pikepowerautomatedesktop.vault.azure.net/'
  }
}

resource rgdev365365 'Microsoft.ServiceBus/namespaces@2026-07-01-preview' = {
  location: 'eastus'
  name: 'rgdev365365'
  properties: {
    disableLocalAuth: false
    geoDataReplication: {
      locations: [
        {
          locationName: 'eastus'
          roleType: 'Primary'
        }
      ]
      maxReplicationLagDurationInSeconds: 0
    }
    ipAddressType: 'IPv4'
    minimumTlsVersion: '1.2'
    platformCapabilities: {
      confidentialCompute: {
        mode: 'Disabled'
      }
    }
    premiumMessagingPartitions: 0
    publicNetworkAccess: 'Enabled'
    zoneRedundant: true
  }
  sku: {
    name: 'Basic'
    tier: 'Basic'
  }
}

resource amlstore63o7a64niz7y 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'amlstore63o7a64niz7y'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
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
    isHnsEnabled: false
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

resource azuremld3656191587860 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'azuremld3656191587860'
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
    isHnsEnabled: false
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

resource d365pikestorage 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'd365pikestorage'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: true
    allowCrossTenantReplication: true
    allowSharedKeyAccess: true
    defaultToOAuthAuthentication: false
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
      bypass: 'AzureServices'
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

resource rgd365dev80f8 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'rgd365dev80f8'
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

resource rgd365dev8386 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'rgd365dev8386'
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

resource storageaccountrgd368c6c 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'storageaccountrgd368c6c'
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

resource storageaccountrgd3690db 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'centralus'
  name: 'storageaccountrgd3690db'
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

resource storageaccountrgd36a768 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'storageaccountrgd36a768'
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

resource storageaccountrgd36b628 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'storageaccountrgd36b628'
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

resource storageaccountrgd36beaa 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'storageaccountrgd36beaa'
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

resource ASP_RGD365DEV_8091 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'ASP-RGD365DEV-8091'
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

resource ASP_RGD365DEV_8742 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'ASP-RGD365DEV-8742'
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

resource ASP_RGD365DEV_8d28 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'ASP-RGD365DEV-8d28'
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

resource ASP_RGD365DEV_95ca 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'linux'
  location: 'East US'
  name: 'ASP-RGD365DEV-95ca'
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
    capacity: 1
    family: 'Pv3'
    name: 'P2v3'
    size: 'P2v3'
    tier: 'PremiumV3'
  }
}

resource ASP_RGD365DEV_aaae 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'ASP-RGD365DEV-aaae'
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

resource ASP_RGD365DEV_b2e1 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'ASP-RGD365DEV-b2e1'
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

resource failure_anomalies_pikeazurefunctionemailattachment20220313105838 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - pikeazurefunctionemailattachment20220313105838'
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
      PikeAzureFunctionEmailAttachment20220313105838.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource failure_anomalies_retrieveparcelinfo 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - retrieveparcelinfo'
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
      RetrieveParcelInfo.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource azuremld3651994151898_Default 'Microsoft.CognitiveServices/accounts/defenderForAISettings@2026-05-15-preview' = {
  parent: azuremld3651994151898
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource rgdev365365_RootManageSharedAccessKey 'Microsoft.ServiceBus/namespaces/authorizationrules@2026-07-01-preview' = {
  parent: rgdev365365
  location: 'eastus'
  name: 'RootManageSharedAccessKey'
  properties: {
    rights: [
      'Listen'
      'Manage'
      'Send'
    ]
  }
}

resource rgdev365365_default 'Microsoft.ServiceBus/namespaces/networkrulesets@2026-07-01-preview' = {
  parent: rgdev365365
  location: 'eastus'
  name: 'default'
  properties: {
    defaultAction: 'Allow'
    ipRules: []
    publicNetworkAccess: 'Enabled'
    trustedServiceAccessEnabled: false
    virtualNetworkRules: []
  }
}

resource rgdev365365_d365queue 'Microsoft.ServiceBus/namespaces/queues@2026-07-01-preview' = {
  parent: rgdev365365
  location: 'eastus'
  name: 'd365queue'
  properties: {
    autoDeleteOnIdle: 'P10675199DT2H48M5.4775807S'
    deadLetteringOnMessageExpiration: false
    defaultMessageTimeToLive: 'P14D'
    duplicateDetectionHistoryTimeWindow: 'PT10M'
    enableBatchedOperations: true
    enableExpress: false
    enablePartitioning: false
    lockDuration: 'PT1M'
    maxDeliveryCount: 10
    maxMessageSizeInKilobytes: 256
    maxSizeInMegabytes: 1024
    requiresDuplicateDetection: false
    requiresSession: false
    status: 'Active'
  }
}

resource amlstore63o7a64niz7y_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: amlstore63o7a64niz7y
  name: 'default'
  properties: {
    cors: {
      corsRules: [
        {
          allowedHeaders: [
            '*'
          ]
          allowedMethods: [
            'GET'
            'HEAD'
            'POST'
            'PUT'
            'DELETE'
            'OPTIONS'
            'PATCH'
          ]
          allowedOrigins: [
            'https://mlworkspace.azure.ai'
            'https://ml.azure.com'
            'https://*.ml.azure.com'
            'https://ai.azure.com'
            'https://*.ai.azure.com'
          ]
          exposedHeaders: [
            '*'
          ]
          maxAgeInSeconds: 1800
        }
      ]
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

resource azuremld3656191587860_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: azuremld3656191587860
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

resource d365pikestorage_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: d365pikestorage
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

resource rgd365dev80f8_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: rgd365dev80f8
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

resource rgd365dev8386_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: rgd365dev8386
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

resource storageaccountrgd368c6c_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: storageaccountrgd368c6c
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

resource storageaccountrgd3690db_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: storageaccountrgd3690db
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

resource storageaccountrgd36a768_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: storageaccountrgd36a768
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

resource storageaccountrgd36b628_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: storageaccountrgd36b628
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

resource storageaccountrgd36beaa_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: storageaccountrgd36beaa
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

resource Microsoft_Storage_storageAccounts_fileServices_amlstore63o7a64niz7y_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: amlstore63o7a64niz7y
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

resource Microsoft_Storage_storageAccounts_fileServices_azuremld3656191587860_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: azuremld3656191587860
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

resource Microsoft_Storage_storageAccounts_fileServices_d365pikestorage_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: d365pikestorage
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

resource Microsoft_Storage_storageAccounts_fileServices_rgd365dev80f8_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: rgd365dev80f8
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

resource Microsoft_Storage_storageAccounts_fileServices_rgd365dev8386_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: rgd365dev8386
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

resource Microsoft_Storage_storageAccounts_fileServices_storageaccountrgd368c6c_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: storageaccountrgd368c6c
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

resource Microsoft_Storage_storageAccounts_fileServices_storageaccountrgd3690db_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: storageaccountrgd3690db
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

resource Microsoft_Storage_storageAccounts_fileServices_storageaccountrgd36a768_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: storageaccountrgd36a768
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

resource Microsoft_Storage_storageAccounts_fileServices_storageaccountrgd36b628_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: storageaccountrgd36b628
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

resource Microsoft_Storage_storageAccounts_fileServices_storageaccountrgd36beaa_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: storageaccountrgd36beaa
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource CreateWorkorders 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'CreateWorkorders'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '193C01480E4F1119BC22F9CE46D38267AB772D831FA460CA604238D45FCF9F37'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'createworkorders.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'createworkorders.scm.azurewebsites.net'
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
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: ASP_RGD365DEV_8d28.id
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
}

resource edw_redis_ent_dev 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'edw-redis-ent-dev'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '193C01480E4F1119BC22F9CE46D38267AB772D831FA460CA604238D45FCF9F37'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'edw-redis-ent-dev.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'edw-redis-ent-dev.scm.azurewebsites.net'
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
    serverFarmId: ASP_RGD365DEV_95ca.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: true
      functionAppScaleLimit: 0
      http20Enabled: false
      linuxFxVersion: 'Python|3.11'
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=24f6a311-3f51-4774-9766-76d55e9bbe4e;IngestionEndpoint=https://eastus-0.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=636b664a-983f-4e1a-9959-882611a11074'
    'hidden-link: /app-insights-instrumentation-key': '24f6a311-3f51-4774-9766-76d55e9bbe4e'
    'hidden-link: /app-insights-resource-id': '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/EDW_DEV/providers/microsoft.insights/components/xmltojsonpikedev'
  }
}

resource Microsoft_Web_sites_PikeAzureFunctionEmailAttachment20220313105838 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'PikeAzureFunctionEmailAttachment20220313105838'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '193C01480E4F1119BC22F9CE46D38267AB772D831FA460CA604238D45FCF9F37'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'pikeazurefunctionemailattachment20220313105838.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'pikeazurefunctionemailattachment20220313105838.scm.azurewebsites.net'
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
    serverFarmId: ASP_RGD365DEV_8742.id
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
}

resource pike_MergeFiles 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'pike-MergeFiles'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '193C01480E4F1119BC22F9CE46D38267AB772D831FA460CA604238D45FCF9F37'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'pike-mergefiles.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'pike-mergefiles.scm.azurewebsites.net'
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
    serverFarmId: ASP_RGD365DEV_8742.id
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
}

resource Microsoft_Web_sites_RetrieveParcelInfo 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'RetrieveParcelInfo'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '193C01480E4F1119BC22F9CE46D38267AB772D831FA460CA604238D45FCF9F37'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'retrieveparcelinfo.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'retrieveparcelinfo.scm.azurewebsites.net'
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
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: ASP_RGD365DEV_8742.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: -1
    }
    storageAccountRequired: false
  }
}

resource sample202402 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'sample202402'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '193C01480E4F1119BC22F9CE46D38267AB772D831FA460CA604238D45FCF9F37'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'sample202402.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'sample202402.scm.azurewebsites.net'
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
    serverFarmId: ASP_RGD365DEV_b2e1.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 200
      http20Enabled: false
      linuxFxVersion: 'Python|3.11'
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
}

resource test2024122323 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'test2024122323'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '193C01480E4F1119BC22F9CE46D38267AB772D831FA460CA604238D45FCF9F37'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'test2024122323.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'test2024122323.scm.azurewebsites.net'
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
    serverFarmId: ASP_RGD365DEV_8091.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 200
      http20Enabled: false
      linuxFxVersion: 'Python|3.11'
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
}

resource CreateWorkorders_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: CreateWorkorders
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
}

resource CreateWorkorders_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: CreateWorkorders
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
}

resource edw_redis_ent_dev_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: edw_redis_ent_dev
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=24f6a311-3f51-4774-9766-76d55e9bbe4e;IngestionEndpoint=https://eastus-0.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=636b664a-983f-4e1a-9959-882611a11074'
    'hidden-link: /app-insights-instrumentation-key': '24f6a311-3f51-4774-9766-76d55e9bbe4e'
    'hidden-link: /app-insights-resource-id': '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/EDW_DEV/providers/microsoft.insights/components/xmltojsonpikedev'
  }
}

resource edw_redis_ent_dev_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: edw_redis_ent_dev
  location: 'East US'
  name: 'scm'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=24f6a311-3f51-4774-9766-76d55e9bbe4e;IngestionEndpoint=https://eastus-0.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=636b664a-983f-4e1a-9959-882611a11074'
    'hidden-link: /app-insights-instrumentation-key': '24f6a311-3f51-4774-9766-76d55e9bbe4e'
    'hidden-link: /app-insights-resource-id': '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/EDW_DEV/providers/microsoft.insights/components/xmltojsonpikedev'
  }
}

resource PikeAzureFunctionEmailAttachment20220313105838_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_PikeAzureFunctionEmailAttachment20220313105838
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
}

resource PikeAzureFunctionEmailAttachment20220313105838_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_PikeAzureFunctionEmailAttachment20220313105838
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
}

resource pike_MergeFiles_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: pike_MergeFiles
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
}

resource pike_MergeFiles_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: pike_MergeFiles
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
}

resource RetrieveParcelInfo_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_RetrieveParcelInfo
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
}

resource RetrieveParcelInfo_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_RetrieveParcelInfo
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
}

resource sample202402_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: sample202402
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
}

resource sample202402_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: sample202402
  location: 'East US'
  name: 'scm'
  properties: {
    allow: false
  }
}

resource test2024122323_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: test2024122323
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
}

resource test2024122323_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: test2024122323
  location: 'East US'
  name: 'scm'
  properties: {
    allow: false
  }
}

resource CreateWorkorders_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: CreateWorkorders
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
      'hostingstart.html'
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
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 1
    netFrameworkVersion: 'v6.0'
    numberOfWorkers: 1
    phpVersion: '5.6'
    preWarmedInstanceCount: 0
    publishingUsername: '$CreateWorkorders'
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
    scmMinTlsVersion: '1.0'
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
  }
}

resource edw_redis_ent_dev_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: edw_redis_ent_dev
  location: 'East US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: true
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
    functionAppScaleLimit: 0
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
    linuxFxVersion: 'Python|3.11'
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
        preloadEnabled: true
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=24f6a311-3f51-4774-9766-76d55e9bbe4e;IngestionEndpoint=https://eastus-0.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=636b664a-983f-4e1a-9959-882611a11074'
    'hidden-link: /app-insights-instrumentation-key': '24f6a311-3f51-4774-9766-76d55e9bbe4e'
    'hidden-link: /app-insights-resource-id': '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/EDW_DEV/providers/microsoft.insights/components/xmltojsonpikedev'
  }
}

resource PikeAzureFunctionEmailAttachment20220313105838_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_PikeAzureFunctionEmailAttachment20220313105838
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
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publishingUsername: '$PikeAzureFunctionEmailAttachment20220313105838'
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
    scmMinTlsVersion: '1.0'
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
  }
}

resource pike_MergeFiles_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: pike_MergeFiles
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
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publishingUsername: '$pike-MergeFiles'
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
    scmMinTlsVersion: '1.0'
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
  }
}

resource RetrieveParcelInfo_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_RetrieveParcelInfo
  location: 'East US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    autoHealEnabled: false
    azureStorageAccounts: {}
    cors: {
      allowedOrigins: [
        'https://functions.azure.com'
        'https://functions-staging.azure.com'
        'https://functions-next.azure.com'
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
    functionAppScaleLimit: 0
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
    numberOfWorkers: -1
    preWarmedInstanceCount: 0
    publishingUsername: '$RetrieveParcelInfo'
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
    scmMinTlsVersion: '1.0'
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
  }
}

resource sample202402_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: sample202402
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
    linuxFxVersion: 'Python|3.11'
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
}

resource test2024122323_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: test2024122323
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
    linuxFxVersion: 'Python|3.11'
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
}

resource CreateWorkorders_createworkorders_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: CreateWorkorders
  location: 'East US'
  name: 'createworkorders.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'CreateWorkorders'
  }
}

resource edw_redis_ent_dev_edw_redis_ent_dev_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: edw_redis_ent_dev
  location: 'East US'
  name: 'edw-redis-ent-dev.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'edw-redis-ent-dev'
  }
}

resource PikeAzureFunctionEmailAttachment20220313105838_pikeazurefunctionemailattachment20220313105838_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_PikeAzureFunctionEmailAttachment20220313105838
  location: 'East US'
  name: 'pikeazurefunctionemailattachment20220313105838.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'PikeAzureFunctionEmailAttachment20220313105838'
  }
}

resource pike_MergeFiles_pike_mergefiles_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: pike_MergeFiles
  location: 'East US'
  name: 'pike-mergefiles.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'pike-MergeFiles'
  }
}

resource RetrieveParcelInfo_retrieveparcelinfo_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_RetrieveParcelInfo
  location: 'East US'
  name: 'retrieveparcelinfo.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'RetrieveParcelInfo'
  }
}

resource sample202402_sample202402_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: sample202402
  location: 'East US'
  name: 'sample202402.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'sample202402'
  }
}

resource test2024122323_test2024122323_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: test2024122323
  location: 'East US'
  name: 'test2024122323.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'test2024122323'
  }
}

resource azure_ml_d365 'Microsoft.MachineLearningServices/workspaces@2026-05-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'Hub'
  location: 'eastus'
  name: 'azure-ml-d365'
  properties: {
    discoveryUrl: 'https://eastus.api.azureml.ms/discovery'
    enableDataIsolation: true
    enableServiceSideCMKEncryption: false
    friendlyName: 'Azure ml d365'
    hbiWorkspace: false
    keyVault: azuremld3650976033752.id
    managedNetwork: {
      enableNetworkMonitor: false
      isolationMode: 'Disabled'
      managedNetworkKind: 'V1'
    }
    publicNetworkAccess: 'Enabled'
    storageAccount: azuremld3656191587860.id
    systemDatastoresAuthMode: 'accesskey'
    v1LegacyMode: false
    workspaceHubConfig: {
      defaultWorkspaceResourceGroup: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/RG_D365_DEV'
    }
  }
  sku: {
    name: 'Basic'
    tier: 'Basic'
  }
  tags: {
    __SYSTEM__AIServices_azuremld3651994151898: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/RG_D365_DEV/providers/Microsoft.CognitiveServices/accounts/azuremld3651994151898'
    __SYSTEM__AzureOpenAI_azuremld3651994151898_aoai: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/RG_D365_DEV/providers/Microsoft.CognitiveServices/accounts/azuremld3651994151898'
  }
}

resource azure_ml_d365_azuremld3651994151898 'Microsoft.MachineLearningServices/workspaces/connections@2026-05-01' = {
  parent: azure_ml_d365
  name: 'azuremld3651994151898'
  properties: {
    authType: 'ApiKey'
    category: 'AIServices'
    createdByWorkspaceArmId: azure_ml_d365.id
    group: 'AzureAI'
    isDefault: false
    isSharedToAll: true
    metadata: {
      ApiType: 'Azure'
      ApiVersion: '2023-07-01-preview'
      DeploymentApiVersion: '2023-10-01-preview'
      ResourceId: azuremld3651994151898.id
    }
    peRequirement: 'NotRequired'
    peStatus: 'NotApplicable'
    sharedUserList: []
    target: 'https://azuremld3651994151898.openai.azure.com/'
    useWorkspaceManagedIdentity: true
  }
}

resource azure_ml_d365_azuremld3651994151898_aoai 'Microsoft.MachineLearningServices/workspaces/connections@2026-05-01' = {
  parent: azure_ml_d365
  name: 'azuremld3651994151898_aoai'
  properties: {
    authType: 'ApiKey'
    category: 'AzureOpenAI'
    createdByWorkspaceArmId: azure_ml_d365.id
    group: 'AzureAI'
    isDefault: false
    isSharedToAll: true
    metadata: {
      ApiType: 'Azure'
      ApiVersion: '2023-07-01-preview'
      DeploymentApiVersion: '2023-10-01-preview'
      ResourceId: azuremld3651994151898.id
    }
    peRequirement: 'NotRequired'
    peStatus: 'NotApplicable'
    sharedUserList: []
    target: 'https://azuremld3651994151898.openai.azure.com/'
    useWorkspaceManagedIdentity: true
  }
}

resource rgdev365365_d365queue_d365queuesharedpolicy 'Microsoft.ServiceBus/namespaces/queues/authorizationrules@2026-07-01-preview' = {
  parent: rgdev365365_d365queue
  location: 'eastus'
  name: 'd365queuesharedpolicy'
  properties: {
    rights: [
      'Manage'
      'Listen'
      'Send'
    ]
  }
  dependsOn: [
    rgdev365365
  ]
}

resource amlstore63o7a64niz7y_default_azureml 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: amlstore63o7a64niz7y_default
  name: 'azureml'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    amlstore63o7a64niz7y
  ]
}

resource amlstore63o7a64niz7y_default_azureml_blobstore_06d1ddb9_545a_44c7_abf2_12da4da413b5 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: amlstore63o7a64niz7y_default
  name: 'azureml-blobstore-06d1ddb9-545a-44c7-abf2-12da4da413b5'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    amlstore63o7a64niz7y
  ]
}

resource d365pikestorage_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: d365pikestorage_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: d365pikestorage_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_dummy_messages 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: d365pikestorage_default
  name: 'dummy-messages'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_temp_pdf 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: d365pikestorage_default
  name: 'temp-pdf'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    d365pikestorage
  ]
}

resource rgd365dev80f8_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgd365dev80f8_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgd365dev80f8
  ]
}

resource rgd365dev80f8_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgd365dev80f8_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgd365dev80f8
  ]
}

resource rgd365dev80f8_default_scm_releases 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgd365dev80f8_default
  name: 'scm-releases'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgd365dev80f8
  ]
}

resource rgd365dev8386_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgd365dev8386_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgd365dev8386
  ]
}

resource rgd365dev8386_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgd365dev8386_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgd365dev8386
  ]
}

resource rgd365dev8386_default_scm_releases 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rgd365dev8386_default
  name: 'scm-releases'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rgd365dev8386
  ]
}

resource storageaccountrgd368c6c_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: storageaccountrgd368c6c_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    storageaccountrgd368c6c
  ]
}

resource storageaccountrgd368c6c_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: storageaccountrgd368c6c_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    storageaccountrgd368c6c
  ]
}

resource storageaccountrgd3690db_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: storageaccountrgd3690db_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    storageaccountrgd3690db
  ]
}

resource storageaccountrgd3690db_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: storageaccountrgd3690db_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    storageaccountrgd3690db
  ]
}

resource storageaccountrgd36a768_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: storageaccountrgd36a768_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    storageaccountrgd36a768
  ]
}

resource storageaccountrgd36a768_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: storageaccountrgd36a768_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    storageaccountrgd36a768
  ]
}

resource storageaccountrgd36b628_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: storageaccountrgd36b628_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    storageaccountrgd36b628
  ]
}

resource storageaccountrgd36b628_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: storageaccountrgd36b628_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    storageaccountrgd36b628
  ]
}

resource storageaccountrgd36beaa_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: storageaccountrgd36beaa_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    storageaccountrgd36beaa
  ]
}

resource storageaccountrgd36beaa_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: storageaccountrgd36beaa_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    storageaccountrgd36beaa
  ]
}

resource amlstore63o7a64niz7y_default_azureml_filestore_06d1ddb9_545a_44c7_abf2_12da4da413b5 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_amlstore63o7a64niz7y_default
  name: 'azureml-filestore-06d1ddb9-545a-44c7-abf2-12da4da413b5'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    amlstore63o7a64niz7y
  ]
}

resource amlstore63o7a64niz7y_default_code_391ff5ac_6576_460f_ba4d_7e03433c68b6 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_amlstore63o7a64niz7y_default
  name: 'code-391ff5ac-6576-460f-ba4d-7e03433c68b6'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    amlstore63o7a64niz7y
  ]
}

resource d365pikestorage_default_pikeazurefunctionemailattachment20220313105838 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_d365pikestorage_default
  name: 'pikeazurefunctionemailattachment20220313105838'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_pike_mergefiles 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_d365pikestorage_default
  name: 'pike-mergefiles'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_test 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_d365pikestorage_default
  name: 'test'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 5120
  }
  dependsOn: [
    d365pikestorage
  ]
}

resource rgd365dev80f8_default_sample2024028015 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_rgd365dev80f8_default
  name: 'sample2024028015'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    rgd365dev80f8
  ]
}

resource rgd365dev8386_default_test2024122323904a 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_rgd365dev8386_default
  name: 'test2024122323904a'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    rgd365dev8386
  ]
}

resource storageaccountrgd368c6c_default_mergepikefilesb70f 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_storageaccountrgd368c6c_default
  name: 'mergepikefilesb70f'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    storageaccountrgd368c6c
  ]
}

resource storageaccountrgd3690db_default_processwob12b 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_storageaccountrgd3690db_default
  name: 'processwob12b'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    storageaccountrgd3690db
  ]
}

resource storageaccountrgd36a768_default_pike_merge_filesada9 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_storageaccountrgd36a768_default
  name: 'pike-merge-filesada9'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    storageaccountrgd36a768
  ]
}

resource storageaccountrgd36b628_default_createworkorders_21f9eb3d 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_storageaccountrgd36b628_default
  name: 'createworkorders-21f9eb3d'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    storageaccountrgd36b628
  ]
}

resource storageaccountrgd36b628_default_createworkorders_21f9eb3d6dde 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_storageaccountrgd36b628_default
  name: 'createworkorders-21f9eb3d6dde'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    storageaccountrgd36b628
  ]
}

resource storageaccountrgd36b628_default_createworkordersb712 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_storageaccountrgd36b628_default
  name: 'createworkordersb712'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    storageaccountrgd36b628
  ]
}

resource storageaccountrgd36beaa_default_retrieveparcelinfob061 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_storageaccountrgd36beaa_default
  name: 'retrieveparcelinfob061'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    storageaccountrgd36beaa
  ]
}

resource storageaccountrgd3690db_default_flow5a1d43e9e38668bjobtriggers00 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'storageaccountrgd3690db/default/flow5a1d43e9e38668bjobtriggers00'
  properties: {
    metadata: {}
  }
  dependsOn: [
    storageaccountrgd3690db
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202111 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202111'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202112 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202112'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202201 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202201'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202202 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202202'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202203 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202203'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202204 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202204'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202205 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202205'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202206 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202206'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202207 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202207'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202208 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202208'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202209 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202209'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202210 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202210'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202211 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202211'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202212 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202212'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202301 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202301'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202302 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202302'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202303 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202303'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202304 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202304'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202305 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202305'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202306 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202306'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202307 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202307'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202308 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202308'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202309 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202309'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202310 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202310'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202311 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202311'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202312 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202312'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202401 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202401'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202402 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202402'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202403 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202403'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202404 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202404'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202405 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202405'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202406 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202406'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202407 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202407'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202408 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202408'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202409 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202409'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202410 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202410'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202411 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202411'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202412 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202412'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202501 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202501'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202502 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202502'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202503 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202503'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202504 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202504'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202505 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202505'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202506 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202506'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202507 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202507'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202508 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202508'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202509 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202509'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202510 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202510'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202511 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202511'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202512 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202512'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202601 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202601'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202602 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202602'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202603 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202603'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202604 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202604'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202605 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202605'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202606 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202606'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202607 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202607'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202608 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202608'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogs202609 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogs202609'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource d365pikestorage_default_AzureWebJobsHostLogscommon 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'd365pikestorage/default/AzureWebJobsHostLogscommon'
  properties: {}
  dependsOn: [
    d365pikestorage
  ]
}

resource rgd365dev80f8_default_AzureFunctionsDiagnosticEvents202505 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgd365dev80f8/default/AzureFunctionsDiagnosticEvents202505'
  properties: {}
  dependsOn: [
    rgd365dev80f8
  ]
}

resource rgd365dev8386_default_AzureFunctionsDiagnosticEvents202505 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'rgd365dev8386/default/AzureFunctionsDiagnosticEvents202505'
  properties: {}
  dependsOn: [
    rgd365dev8386
  ]
}

resource storageaccountrgd3690db_default_flow5a1d43e9e38668b159651eb9400708flows 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'storageaccountrgd3690db/default/flow5a1d43e9e38668b159651eb9400708flows'
  properties: {}
  dependsOn: [
    storageaccountrgd3690db
  ]
}

resource storageaccountrgd3690db_default_flow5a1d43e9e38668bflowaccesskeys 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'storageaccountrgd3690db/default/flow5a1d43e9e38668bflowaccesskeys'
  properties: {}
  dependsOn: [
    storageaccountrgd3690db
  ]
}

resource storageaccountrgd3690db_default_flow5a1d43e9e38668bflowruntimecontext 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'storageaccountrgd3690db/default/flow5a1d43e9e38668bflowruntimecontext'
  properties: {}
  dependsOn: [
    storageaccountrgd3690db
  ]
}

resource storageaccountrgd3690db_default_flow5a1d43e9e38668bflows 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'storageaccountrgd3690db/default/flow5a1d43e9e38668bflows'
  properties: {}
  dependsOn: [
    storageaccountrgd3690db
  ]
}

resource storageaccountrgd3690db_default_flow5a1d43e9e38668bflowsubscriptions 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'storageaccountrgd3690db/default/flow5a1d43e9e38668bflowsubscriptions'
  properties: {}
  dependsOn: [
    storageaccountrgd3690db
  ]
}

resource storageaccountrgd3690db_default_flow5a1d43e9e38668bflowsubscriptionsummary 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'storageaccountrgd3690db/default/flow5a1d43e9e38668bflowsubscriptionsummary'
  properties: {}
  dependsOn: [
    storageaccountrgd3690db
  ]
}

resource storageaccountrgd3690db_default_flow5a1d43e9e38668bjobdefinitions 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'storageaccountrgd3690db/default/flow5a1d43e9e38668bjobdefinitions'
  properties: {}
  dependsOn: [
    storageaccountrgd3690db
  ]
}

resource createworkorders_DEV 'Microsoft.Web/sites/slots@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US'
  name: 'createworkorders/DEV'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '193C01480E4F1119BC22F9CE46D38267AB772D831FA460CA604238D45FCF9F37'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'createworkorders-dev.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'createworkorders-dev.scm.azurewebsites.net'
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
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: ASP_RGD365DEV_8d28.id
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
  dependsOn: [
    CreateWorkorders
  ]
}

resource createworkorders_DEV_ftp 'Microsoft.Web/sites/slots/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: createworkorders_DEV
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
  dependsOn: [
    CreateWorkorders
  ]
}

resource createworkorders_DEV_scm 'Microsoft.Web/sites/slots/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: createworkorders_DEV
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  dependsOn: [
    CreateWorkorders
  ]
}

resource createworkorders_DEV_web 'Microsoft.Web/sites/slots/config@2024-11-01' = {
  parent: createworkorders_DEV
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
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 1
    netFrameworkVersion: 'v6.0'
    numberOfWorkers: 1
    phpVersion: '5.6'
    preWarmedInstanceCount: 0
    publishingUsername: '$createworkorders__DEV'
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
    scmMinTlsVersion: '1.0'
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
  }
  dependsOn: [
    CreateWorkorders
  ]
}

resource createworkorders_DEV_createworkorders_dev_azurewebsites_net 'Microsoft.Web/sites/slots/hostNameBindings@2024-11-01' = {
  parent: createworkorders_DEV
  location: 'East US'
  name: 'createworkorders-dev.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'createworkorders(DEV)'
  }
  dependsOn: [
    CreateWorkorders
  ]
}

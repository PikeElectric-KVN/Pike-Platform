// workloads/pike-edw/nonprod/Dev2/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Dev2' (92131074-5bf6-47e5-bd01-73b0ec091748), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (20); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   20  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (23 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   13  app-insights-default: default smart-detection rules
//   10  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource failure_anomalies_convertcsvtojsonappinsights 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - convertcsvtojsonappinsights'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/pikeedwdev/providers/microsoft.insights/actiongroups/application%20insights%20smart%20detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/dev2/providers/microsoft.insights/components/convertcsvtojsonappinsights'
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource failure_anomalies_piketeamcsv2jsonconvertappinsights 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - piketeamcsv2jsonconvertappinsights'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/pikeedwdev/providers/microsoft.insights/actiongroups/application%20insights%20smart%20detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/dev2/providers/microsoft.insights/components/piketeamcsv2jsonconvertappinsights'
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource failure_anomalies_piketeamdevopsappservice 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - piketeamdevopsappservice'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/pikeedwdev/providers/microsoft.insights/actiongroups/application%20insights%20smart%20detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/dev2/providers/microsoft.insights/components/piketeamdevopsappservice'
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource failure_anomalies_piketeamdevopswebutilityv2 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - piketeamdevopswebutilityv2'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/pikeedwdev/providers/microsoft.insights/actiongroups/application%20insights%20smart%20detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/dev2/providers/microsoft.insights/components/piketeamdevopswebutilityv2'
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource ContentModeratorProto 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  kind: 'ContentModerator'
  location: 'eastus'
  name: 'ContentModeratorProto'
  properties: {
    customSubDomainName: 'contentmoderatorproto'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'F0'
  }
}

resource AzureIOSApp 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'centralindia'
  name: 'AzureIOSApp'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'Disabled'
    Request_Source: 'IbizaWebAppExtensionCreate'
    RetentionInDays: 90
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource hdinsightstorage 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'hdinsightstorage'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: true
    allowSharedKeyAccess: true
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
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource pikeedwd365devdls 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus2'
  name: 'pikeedwd365devdls'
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
    isHnsEnabled: true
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
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
  tags: {
    'ms-resource-usage': 'azure-cloud-shell'
  }
}

resource sqlvalqzbgmljlulu6 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus2'
  name: 'sqlvalqzbgmljlulu6'
  properties: {
    accessTier: 'Hot'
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

resource storageaccountdev2886d 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus2'
  name: 'storageaccountdev2886d'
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

resource storageaccountdev2af5b 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus2'
  name: 'storageaccountdev2af5b'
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

resource azureblob 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus2'
  name: 'azureblob'
  properties: {
    api: {
      brandColor: '#804998'
      description: 'Microsoft Azure Storage provides a massively scalable, durable, and highly available storage for data on the cloud, and serves as the data storage solution for modern applications. Connect to Blob Storage to perform various operations such as create, update, get and delete on blobs in your Azure Storage account.'
      displayName: 'Azure Blob Storage'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/azureblob/icon.png'
      id: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/providers/Microsoft.Web/locations/eastus2/managedApis/azureblob'
      name: 'azureblob'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2020-02-26T16:13:10.5373877Z'
    createdTime: '2020-02-26T16:13:10.5373877Z'
    customParameterValues: {}
    displayName: 'piketeamadlsdev'
    nonSecretParameterValues: {
      accountName: 'piketeamadlsdev'
    }
    statuses: [
      {
        status: 'Connected'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/Dev2/providers/Microsoft.Web/connections/azureblob/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource cloudmersiveconvert 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus2'
  name: 'cloudmersiveconvert'
  properties: {
    api: {
      brandColor: '#a8bc7a'
      description: 'Convert API lets you effortlessly convert file formats and types.'
      displayName: 'Cloudmersive Document Conversion'
      iconUri: 'https://conn-afd-prod-endpoint-bmc9bqahasf3grgk.b01.azurefd.net/releases/v1.0.1780/1.0.1780.4444/CloudmersiveConvert/icon.png'
      id: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/providers/Microsoft.Web/locations/eastus2/managedApis/cloudmersiveconvert'
      name: 'cloudmersiveconvert'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2020-02-26T18:02:36.4537604Z'
    createdTime: '2020-02-26T18:02:36.4537604Z'
    customParameterValues: {}
    displayName: 'csvtojson'
    nonSecretParameterValues: {}
    statuses: [
      {
        status: 'Connected'
      }
    ]
    testLinks: []
  }
}

resource ASP_Dev2_827e 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US 2'
  name: 'ASP-Dev2-827e'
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

resource ASP_Dev2_a58a 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'East US 2'
  name: 'ASP-Dev2-a58a'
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

resource failure_anomalies_azureiosapp 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - azureiosapp'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/pikeedwdev/providers/microsoft.insights/actiongroups/application%20insights%20smart%20detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      AzureIOSApp.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource _8f799060_0004_47fe_a758_b61150a5f2b2_dashboard 'Microsoft.Portal/dashboards@2025-04-01-preview' = {
  location: 'centralindia'
  name: '8f799060-0004-47fe-a758-b61150a5f2b2-dashboard'
  properties: {
    lenses: [
      {
        order: 0
        parts: [
          {
            metadata: {
              asset: {
                idInputName: 'id'
                type: 'ApplicationInsights'
              }
              defaultMenuItemId: 'overview'
              inputs: [
                {
                  name: 'id'
                  value: AzureIOSApp.id
                }
                {
                  name: 'Version'
                  value: '1.0'
                }
              ]
              type: 'Extension/AppInsightsExtension/PartType/AspNetOverviewPinnedPart'
            }
            position: {
              colSpan: 2
              rowSpan: 1
              x: 0
              y: 0
            }
          }
          {
            metadata: {
              asset: {
                idInputName: 'ComponentId'
                type: 'ApplicationInsights'
              }
              defaultMenuItemId: 'ProactiveDetection'
              inputs: [
                {
                  name: 'ComponentId'
                  value: {
                    Name: 'AzureIOSApp'
                    ResourceGroup: 'Dev2'
                    SubscriptionId: '92131074-5bf6-47e5-bd01-73b0ec091748'
                  }
                }
                {
                  name: 'Version'
                  value: '1.0'
                }
              ]
              type: 'Extension/AppInsightsExtension/PartType/ProactiveDetectionAsyncPart'
            }
            position: {
              colSpan: 1
              rowSpan: 1
              x: 2
              y: 0
            }
          }
          {
            metadata: {
              asset: {
                idInputName: 'ComponentId'
                type: 'ApplicationInsights'
              }
              inputs: [
                {
                  name: 'ComponentId'
                  value: {
                    Name: 'AzureIOSApp'
                    ResourceGroup: 'Dev2'
                    SubscriptionId: '92131074-5bf6-47e5-bd01-73b0ec091748'
                  }
                }
                {
                  name: 'ResourceId'
                  value: AzureIOSApp.id
                }
              ]
              type: 'Extension/AppInsightsExtension/PartType/QuickPulseButtonSmallPart'
            }
            position: {
              colSpan: 1
              rowSpan: 1
              x: 3
              y: 0
            }
          }
          {
            metadata: {
              asset: {
                idInputName: 'ComponentId'
                type: 'ApplicationInsights'
              }
              inputs: [
                {
                  name: 'ComponentId'
                  value: {
                    Name: 'AzureIOSApp'
                    ResourceGroup: 'Dev2'
                    SubscriptionId: '92131074-5bf6-47e5-bd01-73b0ec091748'
                  }
                }
                {
                  name: 'TimeContext'
                  value: {
                    createdTime: '2018-05-04T01:20:33.345Z'
                    durationMs: 86400000
                    endTime: null
                    grain: 1
                    isInitialTime: true
                    useDashboardTimeRange: false
                  }
                }
                {
                  name: 'Version'
                  value: '1.0'
                }
              ]
              type: 'Extension/AppInsightsExtension/PartType/AvailabilityNavButtonPart'
            }
            position: {
              colSpan: 1
              rowSpan: 1
              x: 4
              y: 0
            }
          }
          {
            metadata: {
              asset: {
                idInputName: 'ComponentId'
                type: 'ApplicationInsights'
              }
              inputs: [
                {
                  name: 'ComponentId'
                  value: {
                    Name: 'AzureIOSApp'
                    ResourceGroup: 'Dev2'
                    SubscriptionId: '92131074-5bf6-47e5-bd01-73b0ec091748'
                  }
                }
                {
                  name: 'TimeContext'
                  value: {
                    createdTime: '2018-05-08T18:47:35.237Z'
                    durationMs: 86400000
                    endTime: null
                    grain: 1
                    isInitialTime: true
                    useDashboardTimeRange: false
                  }
                }
                {
                  name: 'ConfigurationId'
                  value: '78ce933e-e864-4b05-a27b-71fd55a6afad'
                }
              ]
              type: 'Extension/AppInsightsExtension/PartType/AppMapButtonPart'
            }
            position: {
              colSpan: 1
              rowSpan: 1
              x: 5
              y: 0
            }
          }
          {
            metadata: {
              inputs: []
              settings: {
                content: {
                  settings: {
                    content: '# Usage'
                    subtitle: ''
                    title: ''
                  }
                }
              }
              type: 'Extension[azure]/HubsExtension/PartType/MarkdownPart'
            }
            position: {
              colSpan: 3
              rowSpan: 1
              x: 0
              y: 1
            }
          }
          {
            metadata: {
              asset: {
                idInputName: 'ComponentId'
                type: 'ApplicationInsights'
              }
              inputs: [
                {
                  name: 'ComponentId'
                  value: {
                    Name: 'AzureIOSApp'
                    ResourceGroup: 'Dev2'
                    SubscriptionId: '92131074-5bf6-47e5-bd01-73b0ec091748'
                  }
                }
                {
                  name: 'TimeContext'
                  value: {
                    createdTime: '2018-05-04T01:22:35.782Z'
                    durationMs: 86400000
                    endTime: null
                    grain: 1
                    isInitialTime: true
                    useDashboardTimeRange: false
                  }
                }
              ]
              type: 'Extension/AppInsightsExtension/PartType/UsageUsersOverviewPart'
            }
            position: {
              colSpan: 1
              rowSpan: 1
              x: 3
              y: 1
            }
          }
          {
            metadata: {
              inputs: []
              settings: {
                content: {
                  settings: {
                    content: '# Reliability'
                    subtitle: ''
                    title: ''
                  }
                }
              }
              type: 'Extension[azure]/HubsExtension/PartType/MarkdownPart'
            }
            position: {
              colSpan: 3
              rowSpan: 1
              x: 4
              y: 1
            }
          }
          {
            metadata: {
              asset: {
                idInputName: 'ResourceId'
                type: 'ApplicationInsights'
              }
              defaultMenuItemId: 'failures'
              inputs: [
                {
                  name: 'ResourceId'
                  value: AzureIOSApp.id
                }
                {
                  isOptional: true
                  name: 'DataModel'
                  value: {
                    timeContext: {
                      createdTime: '2018-05-04T23:42:40.072Z'
                      durationMs: 86400000
                      grain: 1
                      isInitialTime: false
                      useDashboardTimeRange: false
                    }
                    version: '1.0.0'
                  }
                }
                {
                  isOptional: true
                  name: 'ConfigurationId'
                  value: '8a02f7bf-ac0f-40e1-afe9-f0e72cfee77f'
                }
              ]
              isAdapter: true
              type: 'Extension/AppInsightsExtension/PartType/CuratedBladeFailuresPinnedPart'
            }
            position: {
              colSpan: 1
              rowSpan: 1
              x: 7
              y: 1
            }
          }
          {
            metadata: {
              inputs: []
              settings: {
                content: {
                  settings: {
                    content: '# Responsiveness\r\n'
                    subtitle: ''
                    title: ''
                  }
                }
              }
              type: 'Extension[azure]/HubsExtension/PartType/MarkdownPart'
            }
            position: {
              colSpan: 3
              rowSpan: 1
              x: 8
              y: 1
            }
          }
          {
            metadata: {
              asset: {
                idInputName: 'ResourceId'
                type: 'ApplicationInsights'
              }
              defaultMenuItemId: 'performance'
              inputs: [
                {
                  name: 'ResourceId'
                  value: AzureIOSApp.id
                }
                {
                  isOptional: true
                  name: 'DataModel'
                  value: {
                    timeContext: {
                      createdTime: '2018-05-04T23:43:37.804Z'
                      durationMs: 86400000
                      grain: 1
                      isInitialTime: false
                      useDashboardTimeRange: false
                    }
                    version: '1.0.0'
                  }
                }
                {
                  isOptional: true
                  name: 'ConfigurationId'
                  value: '2a8ede4f-2bee-4b9c-aed9-2db0e8a01865'
                }
              ]
              isAdapter: true
              type: 'Extension/AppInsightsExtension/PartType/CuratedBladePerformancePinnedPart'
            }
            position: {
              colSpan: 1
              rowSpan: 1
              x: 11
              y: 1
            }
          }
          {
            metadata: {
              inputs: []
              settings: {
                content: {
                  settings: {
                    content: '# Browser'
                    subtitle: ''
                    title: ''
                  }
                }
              }
              type: 'Extension[azure]/HubsExtension/PartType/MarkdownPart'
            }
            position: {
              colSpan: 3
              rowSpan: 1
              x: 12
              y: 1
            }
          }
          {
            metadata: {
              asset: {
                idInputName: 'ComponentId'
                type: 'ApplicationInsights'
              }
              defaultMenuItemId: 'browser'
              inputs: [
                {
                  name: 'ComponentId'
                  value: {
                    Name: 'AzureIOSApp'
                    ResourceGroup: 'Dev2'
                    SubscriptionId: '92131074-5bf6-47e5-bd01-73b0ec091748'
                  }
                }
                {
                  name: 'MetricsExplorerJsonDefinitionId'
                  value: 'BrowserPerformanceTimelineMetrics'
                }
                {
                  name: 'TimeContext'
                  value: {
                    createdTime: '2018-05-08T12:16:27.534Z'
                    durationMs: 86400000
                    grain: 1
                    isInitialTime: false
                    useDashboardTimeRange: false
                  }
                }
                {
                  name: 'CurrentFilter'
                  value: {
                    eventTypes: [
                      4
                      1
                      3
                      5
                      2
                      6
                      13
                    ]
                    isPermissive: false
                    typeFacets: {}
                  }
                }
                {
                  name: 'id'
                  value: {
                    Name: 'AzureIOSApp'
                    ResourceGroup: 'Dev2'
                    SubscriptionId: '92131074-5bf6-47e5-bd01-73b0ec091748'
                  }
                }
                {
                  name: 'Version'
                  value: '1.0'
                }
              ]
              type: 'Extension/AppInsightsExtension/PartType/MetricsExplorerBladePinnedPart'
            }
            position: {
              colSpan: 1
              rowSpan: 1
              x: 15
              y: 1
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'options'
                  value: {
                    chart: {
                      metrics: [
                        {
                          aggregationType: 5
                          metricVisualization: {
                            color: '#47BDF5'
                            displayName: 'Sessions'
                          }
                          name: 'sessions/count'
                          namespace: 'microsoft.insights/components/kusto'
                          resourceMetadata: {
                            id: AzureIOSApp.id
                          }
                        }
                        {
                          aggregationType: 5
                          metricVisualization: {
                            color: '#7E58FF'
                            displayName: 'Users'
                          }
                          name: 'users/count'
                          namespace: 'microsoft.insights/components/kusto'
                          resourceMetadata: {
                            id: AzureIOSApp.id
                          }
                        }
                      ]
                      openBladeOnClick: {
                        destinationBlade: {
                          bladeName: 'ResourceMenuBlade'
                          extensionName: 'HubsExtension'
                          parameters: {
                            id: AzureIOSApp.id
                            menuid: 'segmentationUsers'
                          }
                        }
                        openBlade: true
                      }
                      title: 'Unique sessions and users'
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
                {
                  isOptional: true
                  name: 'sharedTimeRange'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 0
              y: 2
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'options'
                  value: {
                    chart: {
                      metrics: [
                        {
                          aggregationType: 7
                          metricVisualization: {
                            color: '#EC008C'
                            displayName: 'Failed requests'
                          }
                          name: 'requests/failed'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: AzureIOSApp.id
                          }
                        }
                      ]
                      openBladeOnClick: {
                        destinationBlade: {
                          bladeName: 'ResourceMenuBlade'
                          extensionName: 'HubsExtension'
                          parameters: {
                            id: AzureIOSApp.id
                            menuid: 'failures'
                          }
                        }
                        openBlade: true
                      }
                      title: 'Failed requests'
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 3
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
                {
                  isOptional: true
                  name: 'sharedTimeRange'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 4
              y: 2
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'options'
                  value: {
                    chart: {
                      metrics: [
                        {
                          aggregationType: 4
                          metricVisualization: {
                            color: '#00BCF2'
                            displayName: 'Server response time'
                          }
                          name: 'requests/duration'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: AzureIOSApp.id
                          }
                        }
                      ]
                      openBladeOnClick: {
                        destinationBlade: {
                          bladeName: 'ResourceMenuBlade'
                          extensionName: 'HubsExtension'
                          parameters: {
                            id: AzureIOSApp.id
                            menuid: 'performance'
                          }
                        }
                        openBlade: true
                      }
                      title: 'Server response time'
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
                {
                  isOptional: true
                  name: 'sharedTimeRange'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 8
              y: 2
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'options'
                  value: {
                    chart: {
                      metrics: [
                        {
                          aggregationType: 4
                          metricVisualization: {
                            color: '#7E58FF'
                            displayName: 'Page load network connect time'
                          }
                          name: 'browserTimings/networkDuration'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: AzureIOSApp.id
                          }
                        }
                        {
                          aggregationType: 4
                          metricVisualization: {
                            color: '#44F1C8'
                            displayName: 'Client processing time'
                          }
                          name: 'browserTimings/processingDuration'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: AzureIOSApp.id
                          }
                        }
                        {
                          aggregationType: 4
                          metricVisualization: {
                            color: '#EB9371'
                            displayName: 'Send request time'
                          }
                          name: 'browserTimings/sendDuration'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: AzureIOSApp.id
                          }
                        }
                        {
                          aggregationType: 4
                          metricVisualization: {
                            color: '#0672F1'
                            displayName: 'Receiving response time'
                          }
                          name: 'browserTimings/receiveDuration'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: AzureIOSApp.id
                          }
                        }
                      ]
                      title: 'Average page load time breakdown'
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 3
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
                {
                  isOptional: true
                  name: 'sharedTimeRange'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 12
              y: 2
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'options'
                  value: {
                    chart: {
                      metrics: [
                        {
                          aggregationType: 4
                          metricVisualization: {
                            color: '#47BDF5'
                            displayName: 'Availability'
                          }
                          name: 'availabilityResults/availabilityPercentage'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: AzureIOSApp.id
                          }
                        }
                      ]
                      openBladeOnClick: {
                        destinationBlade: {
                          bladeName: 'ResourceMenuBlade'
                          extensionName: 'HubsExtension'
                          parameters: {
                            id: AzureIOSApp.id
                            menuid: 'availability'
                          }
                        }
                        openBlade: true
                      }
                      title: 'Average availability'
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 3
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
                {
                  isOptional: true
                  name: 'sharedTimeRange'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 0
              y: 5
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'options'
                  value: {
                    chart: {
                      metrics: [
                        {
                          aggregationType: 7
                          metricVisualization: {
                            color: '#47BDF5'
                            displayName: 'Server exceptions'
                          }
                          name: 'exceptions/server'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: AzureIOSApp.id
                          }
                        }
                        {
                          aggregationType: 7
                          metricVisualization: {
                            color: '#7E58FF'
                            displayName: 'Dependency failures'
                          }
                          name: 'dependencies/failed'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: AzureIOSApp.id
                          }
                        }
                      ]
                      title: 'Server exceptions and Dependency failures'
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
                {
                  isOptional: true
                  name: 'sharedTimeRange'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 4
              y: 5
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'options'
                  value: {
                    chart: {
                      metrics: [
                        {
                          aggregationType: 4
                          metricVisualization: {
                            color: '#47BDF5'
                            displayName: 'Processor time'
                          }
                          name: 'performanceCounters/processorCpuPercentage'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: AzureIOSApp.id
                          }
                        }
                        {
                          aggregationType: 4
                          metricVisualization: {
                            color: '#7E58FF'
                            displayName: 'Process CPU'
                          }
                          name: 'performanceCounters/processCpuPercentage'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: AzureIOSApp.id
                          }
                        }
                      ]
                      title: 'Average processor and process CPU utilization'
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
                {
                  isOptional: true
                  name: 'sharedTimeRange'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 8
              y: 5
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'options'
                  value: {
                    chart: {
                      metrics: [
                        {
                          aggregationType: 7
                          metricVisualization: {
                            color: '#47BDF5'
                            displayName: 'Browser exceptions'
                          }
                          name: 'exceptions/browser'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: AzureIOSApp.id
                          }
                        }
                      ]
                      title: 'Browser exceptions'
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
                {
                  isOptional: true
                  name: 'sharedTimeRange'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 12
              y: 5
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'options'
                  value: {
                    chart: {
                      metrics: [
                        {
                          aggregationType: 7
                          metricVisualization: {
                            color: '#47BDF5'
                            displayName: 'Availability test results count'
                          }
                          name: 'availabilityResults/count'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: AzureIOSApp.id
                          }
                        }
                      ]
                      title: 'Availability test results count'
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
                {
                  isOptional: true
                  name: 'sharedTimeRange'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 0
              y: 8
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'options'
                  value: {
                    chart: {
                      metrics: [
                        {
                          aggregationType: 4
                          metricVisualization: {
                            color: '#47BDF5'
                            displayName: 'Process IO rate'
                          }
                          name: 'performanceCounters/processIOBytesPerSecond'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: AzureIOSApp.id
                          }
                        }
                      ]
                      title: 'Average process I/O rate'
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
                {
                  isOptional: true
                  name: 'sharedTimeRange'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 4
              y: 8
            }
          }
          {
            metadata: {
              inputs: [
                {
                  name: 'options'
                  value: {
                    chart: {
                      metrics: [
                        {
                          aggregationType: 4
                          metricVisualization: {
                            color: '#47BDF5'
                            displayName: 'Available memory'
                          }
                          name: 'performanceCounters/memoryAvailableBytes'
                          namespace: 'microsoft.insights/components'
                          resourceMetadata: {
                            id: AzureIOSApp.id
                          }
                        }
                      ]
                      title: 'Average available memory'
                      visualization: {
                        axisVisualization: {
                          x: {
                            axisType: 2
                            isVisible: true
                          }
                          y: {
                            axisType: 1
                            isVisible: true
                          }
                        }
                        chartType: 2
                        legendVisualization: {
                          hideSubtitle: false
                          isVisible: true
                          position: 2
                        }
                      }
                    }
                  }
                }
                {
                  isOptional: true
                  name: 'sharedTimeRange'
                }
              ]
              settings: {}
              type: 'Extension/HubsExtension/PartType/MonitorChartPart'
            }
            position: {
              colSpan: 4
              rowSpan: 3
              x: 8
              y: 8
            }
          }
        ]
      }
    ]
  }
  tags: {
    'hidden-title': 'AzureIOSApp Dashboard'
  }
}

resource hdinsightstorage_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: hdinsightstorage
  name: 'default'
  properties: {
    changeFeed: {
      enabled: false
    }
    containerDeleteRetentionPolicy: {
      enabled: false
    }
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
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
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource pikeedwd365devdls_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikeedwd365devdls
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
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource sqlvalqzbgmljlulu6_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sqlvalqzbgmljlulu6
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

resource storageaccountdev2886d_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: storageaccountdev2886d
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

resource storageaccountdev2af5b_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: storageaccountdev2af5b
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

resource Microsoft_Storage_storageAccounts_fileServices_hdinsightstorage_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: hdinsightstorage
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
    shareDeleteRetentionPolicy: {
      days: 0
      enabled: false
    }
  }
  sku: {
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_pikeedwd365devdls_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikeedwd365devdls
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
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_sqlvalqzbgmljlulu6_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sqlvalqzbgmljlulu6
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

resource Microsoft_Storage_storageAccounts_fileServices_storageaccountdev2886d_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: storageaccountdev2886d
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

resource Microsoft_Storage_storageAccounts_fileServices_storageaccountdev2af5b_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: storageaccountdev2af5b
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

resource hdinsightstorage_default_adfjobs 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: hdinsightstorage_default
  name: 'adfjobs'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    hdinsightstorage
  ]
}

resource hdinsightstorage_default_adfpikeedwdevtestadf_bcfbb2ef_e586_4e41_94c_20210818143538 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: hdinsightstorage_default
  name: 'adfpikeedwdevtestadf-bcfbb2ef-e586-4e41-94c-20210818143538'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    hdinsightstorage
  ]
}

resource hdinsightstorage_default_adfpikeedwdevtestadf_bcfbb2ef_e586_4e41_94c_20210819133502 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: hdinsightstorage_default
  name: 'adfpikeedwdevtestadf-bcfbb2ef-e586-4e41-94c-20210819133502'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    hdinsightstorage
  ]
}

resource hdinsightstorage_default_hive 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: hdinsightstorage_default
  name: 'hive'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    hdinsightstorage
  ]
}

resource pikeedwd365devdls_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeedwd365devdls_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeedwd365devdls
  ]
}

resource pikeedwd365devdls_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeedwd365devdls_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeedwd365devdls
  ]
}

resource pikeedwd365devdls_default_commondataservice_dynamicsfsde_org16aa49d8 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeedwd365devdls_default
  name: 'commondataservice-dynamicsfsde-org16aa49d8'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeedwd365devdls
  ]
}

resource pikeedwd365devdls_default_copyactivity_logs 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeedwd365devdls_default
  name: 'copyactivity-logs'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeedwd365devdls
  ]
}

resource pikeedwd365devdls_default_dynamicscdmadfdwstage 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeedwd365devdls_default
  name: 'dynamicscdmadfdwstage'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeedwd365devdls
  ]
}

resource pikeedwd365devdls_default_edw 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeedwd365devdls_default
  name: 'edw'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeedwd365devdls
  ]
}

resource pikeedwd365devdls_default_logs 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeedwd365devdls_default
  name: 'logs'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeedwd365devdls
  ]
}

resource pikeedwd365devdls_default_powerbi 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeedwd365devdls_default
  name: 'powerbi'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeedwd365devdls
  ]
}

resource pikeedwd365devdls_default_power_bi_backup 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeedwd365devdls_default
  name: 'power-bi-backup'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeedwd365devdls
  ]
}

resource pikeedwd365devdls_default_power_platform_dataflows 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeedwd365devdls_default
  name: 'power-platform-dataflows'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeedwd365devdls
  ]
}

resource pikeedwd365devdls_default_streamdftest 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeedwd365devdls_default
  name: 'streamdftest'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeedwd365devdls
  ]
}

resource sqlvalqzbgmljlulu6_default_vulnerability_assessment 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sqlvalqzbgmljlulu6_default
  name: 'vulnerability-assessment'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sqlvalqzbgmljlulu6
  ]
}

resource storageaccountdev2886d_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: storageaccountdev2886d_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    storageaccountdev2886d
  ]
}

resource storageaccountdev2886d_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: storageaccountdev2886d_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    storageaccountdev2886d
  ]
}

resource storageaccountdev2af5b_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: storageaccountdev2af5b_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    storageaccountdev2af5b
  ]
}

resource storageaccountdev2af5b_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: storageaccountdev2af5b_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    storageaccountdev2af5b
  ]
}

resource pikeedwd365devdls_default_cloudshell 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_pikeedwd365devdls_default
  name: 'cloudshell'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 6
  }
  dependsOn: [
    pikeedwd365devdls
  ]
}

resource pikeedwd365devdls_default_functionapp120200716161559 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_pikeedwd365devdls_default
  name: 'functionapp120200716161559'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    pikeedwd365devdls
  ]
}

resource storageaccountdev2886d_default_piketeamdevopsappservice9583 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_storageaccountdev2886d_default
  name: 'piketeamdevopsappservice9583'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    storageaccountdev2886d
  ]
}

resource storageaccountdev2af5b_default_piketeamdevopswebutilityv29770 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_storageaccountdev2af5b_default
  name: 'piketeamdevopswebutilityv29770'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    storageaccountdev2af5b
  ]
}

resource pikeedwd365devdls_default_AzureWebJobsHostLogs202007 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikeedwd365devdls/default/AzureWebJobsHostLogs202007'
  properties: {}
  dependsOn: [
    pikeedwd365devdls
  ]
}

resource pikeedwd365devdls_default_AzureWebJobsHostLogscommon 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'pikeedwd365devdls/default/AzureWebJobsHostLogscommon'
  properties: {}
  dependsOn: [
    pikeedwd365devdls
  ]
}

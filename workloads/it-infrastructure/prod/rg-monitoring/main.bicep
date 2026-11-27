// workloads/it-infrastructure/prod/rg-monitoring/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-monitoring' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (735 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   690  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   45  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource ag_email 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'ag-email'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: [
      {
        emailAddress: 'rwitteman@pike.com'
        name: 'Rob_-EmailAction-'
        useCommonAlertSchema: false
      }
    ]
    enabled: true
    eventHubReceivers: []
    groupShortName: 'Email'
    itsmReceivers: []
    logicAppReceivers: []
    smsReceivers: []
    voiceReceivers: []
    webhookReceivers: []
  }
}

resource a3670f90_8454_4372_9c62_cc5226b530e0 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: 'a3670f90-8454-4372-9c62-cc5226b530e0'
  properties: {
    category: 'workbook'
    displayName: 'File Server Metrics'
    serializedData: null
    sourceId: 'azure monitor'
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'File Server Metrics'
  }
}

resource law_it_infrastructure 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-it-infrastructure'
  properties: {
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
      legacy: 0
      searchVersion: 1
    }
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
    retentionInDays: 365
    sku: {
      name: 'pergb2018'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource CLT_Resource_Bridge 'microsoft.insights/activitylogalerts@2026-01-01' = {
  location: 'global'
  name: 'CLT Resource Bridge'
  properties: {
    actions: {
      actionGroups: [
        {
          actionGroupId: ag_email.id
          webhookProperties: {}
        }
      ]
    }
    condition: {
      allOf: [
        {
          equals: 'ResourceHealth'
          field: 'category'
        }
        {
          anyOf: [
            {
              equals: 'Unavailable'
              field: 'properties.currentHealthStatus'
            }
            {
              equals: 'Degraded'
              field: 'properties.currentHealthStatus'
            }
          ]
        }
        {
          anyOf: [
            {
              equals: 'Active'
              field: 'status'
            }
          ]
        }
        {
          anyOf: [
            {
              equals: 'Available'
              field: 'properties.previousHealthStatus'
            }
          ]
        }
        {
          anyOf: [
            {
              equals: 'rg-arc-vcenter'
              field: 'resourceGroup'
            }
          ]
        }
        {
          anyOf: [
            {
              equals: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourcegroups/rg-arc-vcenter/providers/microsoft.resourceconnector/appliances/clt-resourcebridge'
              field: 'resourceId'
            }
          ]
        }
        {
          anyOf: [
            {
              equals: 'microsoft.resourceconnector/appliances'
              field: 'resourceType'
            }
          ]
        }
      ]
    }
    enabled: true
    scopes: [
      '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f'
    ]
  }
}

resource it_infra_azure_arc_offline 'microsoft.insights/activitylogalerts@2026-01-01' = {
  location: 'global'
  name: 'it-infra-azure-arc-offline'
  properties: {
    actions: {
      actionGroups: [
        {
          actionGroupId: ag_email.id
          webhookProperties: {}
        }
      ]
    }
    condition: {
      allOf: [
        {
          equals: 'ResourceHealth'
          field: 'category'
        }
        {
          anyOf: [
            {
              equals: 'Degraded'
              field: 'properties.currentHealthStatus'
            }
            {
              equals: 'Unavailable'
              field: 'properties.currentHealthStatus'
            }
          ]
        }
        {
          anyOf: [
            {
              equals: 'Available'
              field: 'properties.previousHealthStatus'
            }
          ]
        }
        {
          anyOf: [
            {
              equals: 'microsoft.hybridcompute/machines'
              field: 'resourceType'
            }
          ]
        }
      ]
    }
    enabled: true
    scopes: [
      '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f'
    ]
  }
}

resource ct_dcr_1697344978 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  location: 'eastus'
  name: 'ct-dcr-1697344978'
  properties: {
    dataFlows: [
      {
        destinations: [
          'Microsoft-CT-Dest'
        ]
        streams: [
          'Microsoft-ConfigurationChange'
          'Microsoft-ConfigurationChangeV2'
          'Microsoft-ConfigurationData'
        ]
      }
    ]
    dataSources: {
      extensions: [
        {
          extensionName: 'ChangeTracking-Windows'
          extensionSettings: {
            enableFiles: true
            enableInventory: true
            enableRegistry: true
            enableServices: true
            enableSoftware: true
            fileSettings: {
              fileCollectionFrequency: 2700
            }
            inventorySettings: {
              inventoryCollectionFrequency: 36000
            }
            registrySettings: {
              registryCollectionFrequency: 3000
              registryInfo: [
                {
                  description: ''
                  enabled: false
                  groupTag: 'Recommended'
                  keyName: 'HKEY_LOCAL_MACHINE\\Software\\Microsoft\\Windows\\CurrentVersion\\Group Policy\\Scripts\\Startup'
                  name: 'Registry_1'
                  recurse: true
                  valueName: ''
                }
                {
                  description: ''
                  enabled: false
                  groupTag: 'Recommended'
                  keyName: 'HKEY_LOCAL_MACHINE\\Software\\Microsoft\\Windows\\CurrentVersion\\Group Policy\\Scripts\\Shutdown'
                  name: 'Registry_2'
                  recurse: true
                  valueName: ''
                }
                {
                  description: ''
                  enabled: false
                  groupTag: 'Recommended'
                  keyName: 'HKEY_LOCAL_MACHINE\\SOFTWARE\\Wow6432Node\\Microsoft\\Windows\\CurrentVersion\\Run'
                  name: 'Registry_3'
                  recurse: true
                  valueName: ''
                }
                {
                  description: ''
                  enabled: false
                  groupTag: 'Recommended'
                  keyName: 'HKEY_LOCAL_MACHINE\\SOFTWARE\\Microsoft\\Active Setup\\Installed Components'
                  name: 'Registry_4'
                  recurse: true
                  valueName: ''
                }
                {
                  description: ''
                  enabled: false
                  groupTag: 'Recommended'
                  keyName: 'HKEY_LOCAL_MACHINE\\Software\\Classes\\Directory\\ShellEx\\ContextMenuHandlers'
                  name: 'Registry_5'
                  recurse: true
                  valueName: ''
                }
                {
                  description: ''
                  enabled: false
                  groupTag: 'Recommended'
                  keyName: 'HKEY_LOCAL_MACHINE\\Software\\Classes\\Directory\\Background\\ShellEx\\ContextMenuHandlers'
                  name: 'Registry_6'
                  recurse: true
                  valueName: ''
                }
                {
                  description: ''
                  enabled: false
                  groupTag: 'Recommended'
                  keyName: 'HKEY_LOCAL_MACHINE\\Software\\Classes\\Directory\\Shellex\\CopyHookHandlers'
                  name: 'Registry_7'
                  recurse: true
                  valueName: ''
                }
                {
                  description: ''
                  enabled: false
                  groupTag: 'Recommended'
                  keyName: 'HKEY_LOCAL_MACHINE\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\ShellIconOverlayIdentifiers'
                  name: 'Registry_8'
                  recurse: true
                  valueName: ''
                }
                {
                  description: ''
                  enabled: false
                  groupTag: 'Recommended'
                  keyName: 'HKEY_LOCAL_MACHINE\\Software\\Wow6432Node\\Microsoft\\Windows\\CurrentVersion\\Explorer\\ShellIconOverlayIdentifiers'
                  name: 'Registry_9'
                  recurse: true
                  valueName: ''
                }
                {
                  description: ''
                  enabled: false
                  groupTag: 'Recommended'
                  keyName: 'HKEY_LOCAL_MACHINE\\Software\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Browser Helper Objects'
                  name: 'Registry_10'
                  recurse: true
                  valueName: ''
                }
                {
                  description: ''
                  enabled: false
                  groupTag: 'Recommended'
                  keyName: 'HKEY_LOCAL_MACHINE\\Software\\Wow6432Node\\Microsoft\\Windows\\CurrentVersion\\Explorer\\Browser Helper Objects'
                  name: 'Registry_11'
                  recurse: true
                  valueName: ''
                }
                {
                  description: ''
                  enabled: false
                  groupTag: 'Recommended'
                  keyName: 'HKEY_LOCAL_MACHINE\\Software\\Microsoft\\Internet Explorer\\Extensions'
                  name: 'Registry_12'
                  recurse: true
                  valueName: ''
                }
                {
                  description: ''
                  enabled: false
                  groupTag: 'Recommended'
                  keyName: 'HKEY_LOCAL_MACHINE\\Software\\Wow6432Node\\Microsoft\\Internet Explorer\\Extensions'
                  name: 'Registry_13'
                  recurse: true
                  valueName: ''
                }
                {
                  description: ''
                  enabled: false
                  groupTag: 'Recommended'
                  keyName: 'HKEY_LOCAL_MACHINE\\Software\\Microsoft\\Windows NT\\CurrentVersion\\Drivers32'
                  name: 'Registry_14'
                  recurse: true
                  valueName: ''
                }
                {
                  description: ''
                  enabled: false
                  groupTag: 'Recommended'
                  keyName: 'HKEY_LOCAL_MACHINE\\Software\\Wow6432Node\\Microsoft\\Windows NT\\CurrentVersion\\Drivers32'
                  name: 'Registry_15'
                  recurse: true
                  valueName: ''
                }
                {
                  description: ''
                  enabled: false
                  groupTag: 'Recommended'
                  keyName: 'HKEY_LOCAL_MACHINE\\System\\CurrentControlSet\\Control\\Session Manager\\KnownDlls'
                  name: 'Registry_16'
                  recurse: true
                  valueName: ''
                }
                {
                  description: ''
                  enabled: false
                  groupTag: 'Recommended'
                  keyName: 'HKEY_LOCAL_MACHINE\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion\\Winlogon\\Notify'
                  name: 'Registry_17'
                  recurse: true
                  valueName: ''
                }
              ]
            }
            servicesSettings: {
              serviceCollectionFrequency: 1800
            }
            softwareSettings: {
              softwareCollectionFrequency: 1800
            }
          }
          name: 'CTDataSource-Windows'
          streams: [
            'Microsoft-ConfigurationChange'
            'Microsoft-ConfigurationChangeV2'
            'Microsoft-ConfigurationData'
          ]
        }
        {
          extensionName: 'ChangeTracking-Linux'
          extensionSettings: {
            enableFiles: true
            enableInventory: true
            enableRegistry: false
            enableServices: true
            enableSoftware: true
            fileSettings: {
              fileCollectionFrequency: 900
              fileInfo: [
                {
                  destinationPath: '/etc/.*.conf'
                  enabled: true
                  groupTag: 'Recommended'
                  links: 'Follow'
                  maxContentsReturnable: 5000000
                  maxOutputSize: 500000
                  name: 'ChangeTrackingLinuxPath_default'
                  pathType: 'File'
                  recurse: true
                  type: 'File'
                  useSudo: true
                }
              ]
            }
            inventorySettings: {
              inventoryCollectionFrequency: 36000
            }
            servicesSettings: {
              serviceCollectionFrequency: 300
            }
            softwareSettings: {
              softwareCollectionFrequency: 300
            }
          }
          name: 'CTDataSource-Linux'
          streams: [
            'Microsoft-ConfigurationChange'
            'Microsoft-ConfigurationChangeV2'
            'Microsoft-ConfigurationData'
          ]
        }
      ]
    }
    description: 'Data collection rule for ct.'
    destinations: {
      logAnalytics: [
        {
          name: 'Microsoft-CT-Dest'
          workspaceResourceId: law_it_infrastructure.id
        }
      ]
    }
  }
}

resource dcr_fileservers_smbmetrics 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  kind: 'Windows'
  location: 'eastus'
  name: 'dcr-fileservers-smbmetrics'
  properties: {
    dataFlows: [
      {
        destinations: [
          'la--942037782'
        ]
        outputStream: 'Microsoft-Perf'
        streams: [
          'Microsoft-Perf'
        ]
        transformKql: 'source'
      }
    ]
    dataSources: {
      performanceCounters: [
        {
          counterSpecifiers: [
            '\\SMB Server Shares(*)\\Avg. Bytes/Read'
            '\\SMB Server Shares(*)\\Avg. Bytes/Write'
            '\\SMB Server Shares(*)\\Avg. Data Bytes/Request'
            '\\SMB Server Shares(*)\\Avg. Data Queue Length'
            '\\SMB Server Shares(*)\\Avg. Read Queue Length'
            '\\SMB Server Shares(*)\\Avg. sec/Data Request'
            '\\SMB Server Shares(*)\\Avg. sec/Read'
            '\\SMB Server Shares(*)\\Avg. sec/Write'
            '\\SMB Server Shares(*)\\Avg. Write Queue Length'
            '\\SMB Server Shares(*)\\Data Bytes/sec'
            '\\SMB Server Shares(*)\\Data Requests/sec'
            '\\SMB Server Shares(*)\\Metadata Requests/sec'
            '\\SMB Server Shares(*)\\Read Bytes/sec'
            '\\SMB Server Shares(*)\\Read Requests/sec'
            '\\SMB Server Shares(*)\\Requests/sec'
            '\\SMB Server Shares(*)\\Write Bytes/sec'
            '\\SMB Server Shares(*)\\Write Requests/sec'
          ]
          name: 'perfCounterDataSource30'
          samplingFrequencyInSeconds: 30
          streams: [
            'Microsoft-Perf'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'la--942037782'
          workspaceResourceId: law_it_infrastructure.id
        }
      ]
    }
    streamDeclarations: {}
  }
}

resource domain_controller_security 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  kind: 'Windows'
  location: 'eastus'
  name: 'domain-controller-security'
  properties: {
    dataFlows: [
      {
        destinations: [
          'la--942037782'
        ]
        outputStream: 'Microsoft-Event'
        streams: [
          'Microsoft-Event'
        ]
        transformKql: 'source'
      }
    ]
    dataSources: {
      windowsEventLogs: [
        {
          name: 'eventLogsDataSource'
          streams: [
            'Microsoft-Event'
          ]
          xPathQueries: [
            'Security!*[System[(EventID=4720)]]'
            'Security!*[System[(EventID=4738)]]'
            'Security!*[System[(EventID=4726)]]'
            'Security!*[System[(EventID=4741)]]'
            'Security!*[System[(EventID=4742)]]'
            'Security!*[System[(EventID=4743)]]'
            'Security!*[System[(EventID=4727)]]'
            'Security!*[System[(EventID=4735)]]'
            'Security!*[System[(EventID=4734)]]'
            'Security!*[System[(EventID=4728 or EventID=4732)]]'
            'Security!*[System[(EventID=4729 or EventID=4733)]]'
            'Security!*[System[(EventID=4740)]]'
            'Security!*[System[(EventID=4723 or EventID=4724)]]'
            'Security!*[System[(EventID=4719)]]'
            'Security!*[System[(EventID=4755 or EventID=4756 or EventID=4757)]]'
            'Security!*[System[(EventID=4704 or EventID=4705 or EventID=4706)]]'
            'Security!*[System[(EventID=4754 or EventID=4755 or EventID=4756)]]'
            'Security!*[System[(EventID=4744 or EventID=4745 or EventID=4746)]]'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'la--942037782'
          workspaceResourceId: law_it_infrastructure.id
        }
      ]
    }
  }
}

resource IT_File_Sync_Server_Offline 'Microsoft.Insights/metricAlerts@2026-01-01' = {
  location: 'global'
  name: 'IT File Sync Server Offline'
  properties: {
    actions: [
      {
        actionGroupId: ag_email.id
        webHookProperties: {}
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: [
            {
              name: 'ServerName'
              operator: 'Include'
              values: [
                '*'
              ]
            }
          ]
          metricName: 'StorageSyncServerHeartbeat'
          metricNamespace: 'microsoft.storagesync/storagesyncservices'
          name: 'Metric1'
          operator: 'LessThan'
          threshold: json('1')
          timeAggregation: 'Maximum'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
    }
    enabled: true
    evaluationFrequency: 'PT5M'
    scopes: [
      '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-it-fileshares/providers/Microsoft.StorageSync/storageSyncServices/afs-it-fileshares'
    ]
    severity: 0
    targetResourceRegion: 'eastus'
    targetResourceType: 'Microsoft.StorageSync/storageSyncServices'
    windowSize: 'PT15M'
  }
}

resource Domain_Controller_Missed_Heartbeat 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  kind: 'LogAlert'
  location: 'eastus'
  name: 'Domain Controller Missed Heartbeat'
  properties: {
    actions: {
      actionGroups: [
        '/subscriptions/2FA45AEC-148D-4CF7-B03E-5447C5A84162/resourceGroups/it-eacc-prd/providers/microsoft.insights/actionGroups/email-rob'
      ]
      actionProperties: {}
      customProperties: {}
    }
    autoMitigate: true
    criteria: {
      allOf: [
        {
          dimensions: [
            {
              name: 'Computer'
              operator: 'Include'
              values: [
                '*'
              ]
            }
          ]
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'Heartbeat\n| summarize LastHeartbeat = max(TimeGenerated) by Computer, ResourceId\n| where LastHeartbeat < ago(2m)\n| project Computer, LastHeartbeat, ResourceId\n'
          resourceIdColumn: 'ResourceId'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    displayName: 'Domain Controller Missed Heartbeat'
    enabled: false
    evaluationFrequency: 'PT1M'
    overrideQueryTimeRange: 'P2D'
    scopes: [
      law_it_infrastructure.id
    ]
    severity: 3
    targetResourceTypes: [
      'microsoft.operationalinsights/workspaces'
    ]
    windowSize: 'PT1M'
  }
}

resource ChangeTracking_law_it_infrastructure 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'eastus'
  name: 'ChangeTracking(law-it-infrastructure)'
  plan: {
    name: 'ChangeTracking(law-it-infrastructure)'
    product: 'OMSGallery/ChangeTracking'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId(
        'Microsoft.OperationalInsights/workspaces/views',
        'law-it-infrastructure',
        'ChangeTracking(law-it-infrastructure)'
      )
    ]
    workspaceResourceId: law_it_infrastructure.id
  }
}

resource LogicAppsManagement_law_it_infrastructure 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'eastus'
  name: 'LogicAppsManagement(law-it-infrastructure)'
  plan: {
    name: 'LogicAppsManagement(law-it-infrastructure)'
    product: 'OMSGallery/LogicAppsManagement'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId(
        'Microsoft.OperationalInsights/workspaces/views',
        'law-it-infrastructure',
        'LogicAppsManagement(law-it-infrastructure)'
      )
    ]
    workspaceResourceId: law_it_infrastructure.id
  }
}

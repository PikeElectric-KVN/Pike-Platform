// workloads/microsoft-azure-enterprise/prod/eng-avd-monitoring/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'eng-avd-monitoring' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (728 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits
//
// Excluded by hand, not by the scaffolder (2026-10-05): the data collection
// rule 'MSVMI-eng-avd' (Microsoft.Insights/dataCollectionRules). Its live
// 'perfCounterDataSource10' feeds the Microsoft-InsightsMetrics stream at a
// 10-second sampling frequency; current ARM preflight validation requires
// exactly 60 seconds for that stream and rejects the deploy outright
// (what-if-error, not overridable) regardless of apiVersion (tried
// 2022-06-01 and 2024-03-11, same rejection both times). This is not an
// export/decompile artifact -- the live resource itself predates a
// since-tightened validation rule, so it cannot currently be re-deployed
// unchanged. Fixing it (raising the sampling frequency to 60s) is a real
// change to a live, in-use VM Insights data collection rule and must not
// happen silently as a side effect of adoption. Flagged for the cloud team;
// re-add this resource once it is remediated live, same sequencing as
// docs/runbooks/credential-in-code-remediation.md.

resource _7114340b_0ca1_45d2_b429_ce0fcccf22f7 'microsoft.insights/workbooks@2023-06-01' = {
  identity: {
    type: 'None'
  }
  kind: 'shared'
  location: 'eastus'
  name: '7114340b-0ca1-45d2-b429-ce0fcccf22f7'
  properties: {
    category: 'wvd-insights'
    displayName: 'Check Configuration'
    serializedData: null
    sourceId: 'microsoft_azure_wvd'
    version: 'Notebook/1.0'
  }
  tags: {
    'hidden-title': 'Check Configuration'
  }
}

resource eng_avd_monitoring_la 'microsoft.operationalinsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'eng-avd-monitoring-la'
  properties: {
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
      legacy: 2
      searchVersion: 1
    }
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
    retentionInDays: 180
    sku: {
      name: 'pergb2018'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource engavdhosts3a5d8f6e 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'engavdhosts3a5d8f6e'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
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

resource microsoft_avdi_eastus 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  kind: 'Windows'
  location: 'eastus'
  name: 'microsoft-avdi-eastus'
  properties: {
    dataFlows: [
      {
        destinations: [
          'la-workspace'
        ]
        streams: [
          'Microsoft-Perf'
          'Microsoft-Event'
        ]
      }
    ]
    dataSources: {
      performanceCounters: [
        {
          counterSpecifiers: [
            '\\LogicalDisk(C:)\\Avg. Disk Queue Length'
            '\\LogicalDisk(C:)\\Current Disk Queue Length'
            '\\Memory\\Available Mbytes'
            '\\Memory\\Page Faults/sec'
            '\\Memory\\Pages/sec'
            '\\Memory\\% Committed Bytes In Use'
            '\\PhysicalDisk(*)\\Avg. Disk Queue Length'
            '\\PhysicalDisk(*)\\Avg. Disk sec/Read'
            '\\PhysicalDisk(*)\\Avg. Disk sec/Transfer'
            '\\PhysicalDisk(*)\\Avg. Disk sec/Write'
            '\\Processor Information(_Total)\\% Processor Time'
            '\\User Input Delay per Process(*)\\Max Input Delay'
            '\\User Input Delay per Session(*)\\Max Input Delay'
            '\\RemoteFX Network(*)\\Current TCP RTT'
            '\\RemoteFX Network(*)\\Current UDP Bandwidth'
          ]
          name: 'perfCounterDataSource30'
          samplingFrequencyInSeconds: 30
          streams: [
            'Microsoft-Perf'
          ]
        }
        {
          counterSpecifiers: [
            '\\LogicalDisk(C:)\\% Free Space'
            '\\LogicalDisk(C:)\\Avg. Disk sec/Transfer'
          ]
          name: 'perfCounterDataSource60'
          samplingFrequencyInSeconds: 60
          streams: [
            'Microsoft-Perf'
          ]
        }
      ]
      windowsEventLogs: [
        {
          name: 'eventLogsDataSource'
          streams: [
            'Microsoft-Event'
          ]
          xPathQueries: [
            'Microsoft-Windows-TerminalServices-RemoteConnectionManager/Admin!*[System[(Level=2 or Level=3 or Level=4 or Level=0)]]'
            'Microsoft-Windows-TerminalServices-LocalSessionManager/Operational!*[System[(Level=2 or Level=3 or Level=4 or Level=0)]]'
            'System!*'
            'Microsoft-FSLogix-Apps/Operational!*[System[(Level=2 or Level=3 or Level=4 or Level=0)]]'
            'Application!*[System[(Level=2 or Level=3)]]'
            'Microsoft-FSLogix-Apps/Admin!*[System[(Level=2 or Level=3 or Level=4 or Level=0)]]'
          ]
        }
      ]
    }
    destinations: {
      logAnalytics: [
        {
          name: 'la-workspace'
          workspaceResourceId: eng_avd_monitoring_la.id
        }
      ]
    }
  }
}

resource engavdhosts3a5d8f6e_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: engavdhosts3a5d8f6e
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

resource Microsoft_Storage_storageAccounts_fileServices_engavdhosts3a5d8f6e_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: engavdhosts3a5d8f6e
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

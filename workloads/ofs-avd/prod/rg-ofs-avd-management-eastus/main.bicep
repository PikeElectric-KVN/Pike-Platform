// workloads/ofs-avd/prod/rg-ofs-avd-management-eastus/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-ofs-avd-management-eastus' (e8537a9a-e27d-4822-a7df-25e29b488d04), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (735 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   9  avd-session-host: a registration created when a VM joins the host pool; its state is runtime telemetry (sessions, heartbeat, agent version) and the fleet is managed by the host pool and scaling plans, not by code
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource hp_ofs_avd_eastus 'Microsoft.DesktopVirtualization/hostpools@2026-04-01-preview' = {
  identity: {
    type: 'None'
  }
  location: 'eastus'
  name: 'hp-ofs-avd-eastus'
  properties: {
    agentUpdate: {
      maintenanceWindowTimeZone: 'Eastern Standard Time'
      maintenanceWindows: [
        {
          dayOfWeek: 'Saturday'
          hour: 19
        }
      ]
      type: 'Scheduled'
      useSessionHostLocalTime: false
    }
    allowRDPShortPathWithPrivateLink: 'Disabled'
    customRdpProperty: 'drivestoredirect:s:;audiomode:i:0;videoplaybackmode:i:1;redirectclipboard:i:1;redirectprinters:i:1;devicestoredirect:s:*;redirectcomports:i:0;redirectsmartcards:i:1;usbdevicestoredirect:s:*;enablecredsspsupport:i:1;redirectwebauthn:i:1;use multimon:i:1;enablerdsaadauth:i:1;'
    deploymentScope: 'Geographical'
    directUDP: 'Default'
    friendlyName: 'OFS'
    hostPoolType: 'Pooled'
    loadBalancerType: 'BreadthFirst'
    managedPrivateUDP: 'Default'
    managementType: 'Standard'
    maxSessionLimit: 10
    preferredAppGroupType: 'Desktop'
    publicNetworkAccess: 'Enabled'
    publicUDP: 'Default'
    relayUDP: 'Default'
    ring: 1
    startVMOnConnect: true
    validationEnvironment: false
  }
}

resource law_ofs_avd 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-ofs-avd'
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
      name: 'pergb2018'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource dag_ofs_avd_eastus 'Microsoft.DesktopVirtualization/applicationgroups@2026-04-01-preview' = {
  kind: 'Desktop'
  location: 'eastus'
  name: 'dag-ofs-avd-eastus'
  properties: {
    applicationGroupType: 'Desktop'
    friendlyName: 'Desktop'
    hostPoolArmPath: hp_ofs_avd_eastus.id
  }
}

resource ws_ofs_avd_eastus 'Microsoft.DesktopVirtualization/workspaces@2026-04-01-preview' = {
  location: 'eastus'
  name: 'ws-ofs-avd-eastus'
  properties: {
    applicationGroupReferences: [
      dag_ofs_avd_eastus.id
    ]
    deploymentScope: 'Geographical'
    friendlyName: 'OFS'
    publicNetworkAccess: 'Enabled'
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
          'law-ofs-avd'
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
          name: 'law-ofs-avd'
          workspaceResourceId: law_ofs_avd.id
        }
      ]
    }
  }
}

resource OFS_AVD_Host_Unavailable 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  kind: 'LogAlert'
  location: 'eastus'
  name: 'OFS AVD Host Unavailable'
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
              name: 'SessionHostName'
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
          query: 'WVDAgentHealthStatus\n| summarize LatestStatus = arg_max(TimeGenerated, Status) by SessionHostName\n| where Status =~ "Unavailable"\n\n'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    displayName: 'OFS AVD Host Unavailable'
    enabled: true
    evaluationFrequency: 'PT5M'
    scopes: [
      hp_ofs_avd_eastus.id
    ]
    severity: 0
    targetResourceTypes: [
      'Microsoft.DesktopVirtualization/hostpools'
    ]
    windowSize: 'PT5M'
  }
}

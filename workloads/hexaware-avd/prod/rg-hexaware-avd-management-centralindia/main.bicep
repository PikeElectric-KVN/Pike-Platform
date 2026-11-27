// workloads/hexaware-avd/prod/rg-hexaware-avd-management-centralindia/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-hexaware-avd-management-centralindia' (9e9fee84-0d2e-418e-b70d-44b491a4ee7b), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (843 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   118  avd-session-host: a registration created when a VM joins the host pool; its state is runtime telemetry (sessions, heartbeat, agent version) and the fleet is managed by the host pool and scaling plans, not by code
//   686  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource hp_hexaware_avd_centralindia 'Microsoft.DesktopVirtualization/hostpools@2026-04-01-preview' = {
  identity: {
    type: 'None'
  }
  location: 'centralindia'
  name: 'hp-hexaware-avd-centralindia'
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
    customRdpProperty: 'drivestoredirect:s:;audiomode:i:0;videoplaybackmode:i:1;redirectclipboard:i:0;redirectprinters:i:0;devicestoredirect:s:;redirectcomports:i:0;redirectsmartcards:i:1;usbdevicestoredirect:s:*;enablecredsspsupport:i:1;redirectwebauthn:i:1;use multimon:i:1;enablerdsaadauth:i:1;'
    deploymentScope: 'Geographical'
    directUDP: 'Default'
    friendlyName: 'Hexaware'
    hostPoolType: 'Personal'
    loadBalancerType: 'Persistent'
    managedPrivateUDP: 'Default'
    managementType: 'Standard'
    maxSessionLimit: 999999
    personalDesktopAssignmentType: 'Automatic'
    preferredAppGroupType: 'Desktop'
    publicNetworkAccess: 'Enabled'
    publicUDP: 'Default'
    relayUDP: 'Default'
    ring: 1
    startVMOnConnect: true
    validationEnvironment: false
  }
}

resource VM_Allocation_Failure 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  kind: 'LogAlert'
  location: 'centralindia'
  name: 'VM Allocation Failure'
  properties: {
    actions: {
      actionGroups: [
        '/subscriptions/DD3B0DF5-64B5-4957-91D9-460799751DE0/resourceGroups/rg-monitoring/providers/microsoft.insights/actionGroups/ag-vm-start-failure-webhook'
      ]
      actionProperties: {}
      customProperties: {}
    }
    autoMitigate: false
    criteria: {
      allOf: [
        {
          dimensions: [
            {
              name: 'VMName'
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
          operator: 'GreaterThanOrEqual'
          query: 'AzureActivity\r\n| where OperationNameValue =~ "MICROSOFT.COMPUTE/VIRTUALMACHINES/START/ACTION" and ActivityStatusValue == "Failure"\r\n| where Properties_d has "sufficient capacity"\r\n| project\r\n    TimeGenerated,\r\n    SubscriptionId,\r\n    ResourceGroup,\r\n    VMName = tostring(Properties_d.resource),\r\n    _ResourceId\r\n\r\n'
          resourceIdColumn: '_ResourceId'
          threshold: json('1')
          timeAggregation: 'Count'
        }
      ]
    }
    displayName: 'VM Allocation Failure'
    enabled: true
    evaluationFrequency: 'PT5M'
    scopes: [
      '/subscriptions/9e9fee84-0d2e-418e-b70d-44b491a4ee7b'
    ]
    severity: 1
    targetResourceTypes: []
    windowSize: 'PT5M'
  }
}

resource law_hexaware_avd 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'centralindia'
  name: 'law-hexaware-avd'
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

resource dag_hexaware_avd_centralindia 'Microsoft.DesktopVirtualization/applicationgroups@2026-04-01-preview' = {
  kind: 'Desktop'
  location: 'centralindia'
  name: 'dag-hexaware-avd-centralindia'
  properties: {
    applicationGroupType: 'Desktop'
    friendlyName: 'Desktop - centralindia'
    hostPoolArmPath: hp_hexaware_avd_centralindia.id
  }
}

resource sp_hexaware_avd_centralindia 'Microsoft.DesktopVirtualization/scalingplans@2026-04-01-preview' = {
  location: 'centralindia'
  name: 'sp-hexaware-avd-centralindia'
  properties: {
    hostPoolReferences: [
      {
        hostPoolArmPath: hp_hexaware_avd_centralindia.id
        scalingPlanEnabled: true
      }
    ]
    hostPoolType: 'Personal'
    schedules: []
    timeZone: 'Eastern Standard Time'
  }
}

resource sp_hexaware_avd_centralindia_weekday_schedule 'Microsoft.DesktopVirtualization/scalingplans/personalSchedules@2026-04-01-preview' = {
  parent: sp_hexaware_avd_centralindia
  name: 'weekday_schedule'
  properties: {
    daysOfWeek: [
      'Monday'
      'Tuesday'
      'Wednesday'
      'Thursday'
      'Friday'
    ]
    offPeakActionOnDisconnect: 'None'
    offPeakActionOnLogoff: 'Deallocate'
    offPeakMinutesToWaitOnDisconnect: 60
    offPeakMinutesToWaitOnLogoff: 30
    offPeakStartTime: {
      hour: 22
      minute: 0
    }
    offPeakStartVMOnConnect: 'Enable'
    peakActionOnDisconnect: 'None'
    peakActionOnLogoff: 'Deallocate'
    peakMinutesToWaitOnDisconnect: 120
    peakMinutesToWaitOnLogoff: 30
    peakStartTime: {
      hour: 8
      minute: 0
    }
    peakStartVMOnConnect: 'Enable'
    rampDownActionOnDisconnect: 'None'
    rampDownActionOnLogoff: 'Deallocate'
    rampDownMinutesToWaitOnDisconnect: 60
    rampDownMinutesToWaitOnLogoff: 30
    rampDownStartTime: {
      hour: 18
      minute: 0
    }
    rampDownStartVMOnConnect: 'Enable'
    rampUpActionOnDisconnect: 'None'
    rampUpActionOnLogoff: 'Deallocate'
    rampUpAutoStartHosts: 'None'
    rampUpMinutesToWaitOnDisconnect: 60
    rampUpMinutesToWaitOnLogoff: 30
    rampUpStartTime: {
      hour: 7
      minute: 0
    }
    rampUpStartVMOnConnect: 'Enable'
  }
}

resource sp_hexaware_avd_centralindia_weekend_schedule 'Microsoft.DesktopVirtualization/scalingplans/personalSchedules@2026-04-01-preview' = {
  parent: sp_hexaware_avd_centralindia
  name: 'weekend_schedule'
  properties: {
    daysOfWeek: [
      'Saturday'
      'Sunday'
    ]
    offPeakActionOnDisconnect: 'None'
    offPeakActionOnLogoff: 'Deallocate'
    offPeakMinutesToWaitOnDisconnect: 60
    offPeakMinutesToWaitOnLogoff: 30
    offPeakStartTime: {
      hour: 22
      minute: 0
    }
    offPeakStartVMOnConnect: 'Enable'
    peakActionOnDisconnect: 'None'
    peakActionOnLogoff: 'Deallocate'
    peakMinutesToWaitOnDisconnect: 120
    peakMinutesToWaitOnLogoff: 30
    peakStartTime: {
      hour: 8
      minute: 0
    }
    peakStartVMOnConnect: 'Enable'
    rampDownActionOnDisconnect: 'None'
    rampDownActionOnLogoff: 'Deallocate'
    rampDownMinutesToWaitOnDisconnect: 60
    rampDownMinutesToWaitOnLogoff: 30
    rampDownStartTime: {
      hour: 18
      minute: 0
    }
    rampDownStartVMOnConnect: 'Enable'
    rampUpActionOnDisconnect: 'None'
    rampUpActionOnLogoff: 'Deallocate'
    rampUpAutoStartHosts: 'None'
    rampUpMinutesToWaitOnDisconnect: 60
    rampUpMinutesToWaitOnLogoff: 30
    rampUpStartTime: {
      hour: 7
      minute: 0
    }
    rampUpStartVMOnConnect: 'Enable'
  }
}

resource ws_hexaware_avd_centralindia 'Microsoft.DesktopVirtualization/workspaces@2026-04-01-preview' = {
  location: 'centralindia'
  name: 'ws-hexaware-avd-centralindia'
  properties: {
    applicationGroupReferences: [
      dag_hexaware_avd_centralindia.id
    ]
    deploymentScope: 'Geographical'
    friendlyName: 'Hexaware - centralindia'
    publicNetworkAccess: 'Enabled'
  }
}

resource microsoft_avdi_eastus 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  kind: 'Windows'
  location: 'centralindia'
  name: 'microsoft-avdi-eastus'
  properties: {
    dataFlows: [
      {
        destinations: [
          'law-hexaware-avd'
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
          name: 'law-hexaware-avd'
          workspaceResourceId: law_hexaware_avd.id
        }
      ]
    }
  }
}

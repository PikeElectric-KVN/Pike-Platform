// workloads/vigilant-avd/prod/rg-vigilant-avd-management-eastus/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-vigilant-avd-management-eastus' (0ba0a302-a202-40f5-99d6-88c944033141), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (759 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   33  avd-session-host: a registration created when a VM joins the host pool; its state is runtime telemetry (sessions, heartbeat, agent version) and the fleet is managed by the host pool and scaling plans, not by code
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource hp_vigilant_avd_eastus 'Microsoft.DesktopVirtualization/hostpools@2026-04-01-preview' = {
  identity: {
    type: 'None'
  }
  location: 'eastus'
  name: 'hp-vigilant-avd-eastus'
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
    friendlyName: 'Vigilant'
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

resource law_vigilant_avd 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-vigilant-avd'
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

resource dag_vigilant_avd_eastus 'Microsoft.DesktopVirtualization/applicationgroups@2026-04-01-preview' = {
  kind: 'Desktop'
  location: 'eastus'
  name: 'dag-vigilant-avd-eastus'
  properties: {
    applicationGroupType: 'Desktop'
    friendlyName: 'Desktop - eastus'
    hostPoolArmPath: hp_vigilant_avd_eastus.id
  }
}

resource sp_vigilant_avd_eastus 'Microsoft.DesktopVirtualization/scalingplans@2026-04-01-preview' = {
  location: 'eastus'
  name: 'sp-vigilant-avd-eastus'
  properties: {
    hostPoolReferences: [
      {
        hostPoolArmPath: hp_vigilant_avd_eastus.id
        scalingPlanEnabled: true
      }
    ]
    hostPoolType: 'Personal'
    schedules: []
    timeZone: 'Eastern Standard Time'
  }
}

resource sp_vigilant_avd_eastus_weekday_schedule 'Microsoft.DesktopVirtualization/scalingplans/personalSchedules@2026-04-01-preview' = {
  parent: sp_vigilant_avd_eastus
  name: 'weekday_schedule'
  properties: {
    daysOfWeek: [
      'Monday'
      'Tuesday'
      'Wednesday'
      'Thursday'
      'Friday'
    ]
    offPeakActionOnDisconnect: 'Deallocate'
    offPeakActionOnLogoff: 'Deallocate'
    offPeakMinutesToWaitOnDisconnect: 60
    offPeakMinutesToWaitOnLogoff: 30
    offPeakStartTime: {
      hour: 22
      minute: 0
    }
    offPeakStartVMOnConnect: 'Enable'
    peakActionOnDisconnect: 'Deallocate'
    peakActionOnLogoff: 'Deallocate'
    peakMinutesToWaitOnDisconnect: 120
    peakMinutesToWaitOnLogoff: 30
    peakStartTime: {
      hour: 8
      minute: 0
    }
    peakStartVMOnConnect: 'Enable'
    rampDownActionOnDisconnect: 'Deallocate'
    rampDownActionOnLogoff: 'Deallocate'
    rampDownMinutesToWaitOnDisconnect: 60
    rampDownMinutesToWaitOnLogoff: 30
    rampDownStartTime: {
      hour: 18
      minute: 0
    }
    rampDownStartVMOnConnect: 'Enable'
    rampUpActionOnDisconnect: 'Deallocate'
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

resource sp_vigilant_avd_eastus_weekend_schedule 'Microsoft.DesktopVirtualization/scalingplans/personalSchedules@2026-04-01-preview' = {
  parent: sp_vigilant_avd_eastus
  name: 'weekend_schedule'
  properties: {
    daysOfWeek: [
      'Saturday'
      'Sunday'
    ]
    offPeakActionOnDisconnect: 'Deallocate'
    offPeakActionOnLogoff: 'Deallocate'
    offPeakMinutesToWaitOnDisconnect: 60
    offPeakMinutesToWaitOnLogoff: 30
    offPeakStartTime: {
      hour: 22
      minute: 0
    }
    offPeakStartVMOnConnect: 'Enable'
    peakActionOnDisconnect: 'Deallocate'
    peakActionOnLogoff: 'Deallocate'
    peakMinutesToWaitOnDisconnect: 120
    peakMinutesToWaitOnLogoff: 30
    peakStartTime: {
      hour: 8
      minute: 0
    }
    peakStartVMOnConnect: 'Enable'
    rampDownActionOnDisconnect: 'Deallocate'
    rampDownActionOnLogoff: 'Deallocate'
    rampDownMinutesToWaitOnDisconnect: 60
    rampDownMinutesToWaitOnLogoff: 30
    rampDownStartTime: {
      hour: 18
      minute: 0
    }
    rampDownStartVMOnConnect: 'Enable'
    rampUpActionOnDisconnect: 'Deallocate'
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

resource ws_vigilant_avd_eastus 'Microsoft.DesktopVirtualization/workspaces@2026-04-01-preview' = {
  location: 'eastus'
  name: 'ws-vigilant-avd-eastus'
  properties: {
    applicationGroupReferences: [
      dag_vigilant_avd_eastus.id
    ]
    deploymentScope: 'Geographical'
    friendlyName: 'Vigilant - eastus'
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
          'law-vigilant-avd'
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
          name: 'law-vigilant-avd'
          workspaceResourceId: law_vigilant_avd.id
        }
      ]
    }
  }
}

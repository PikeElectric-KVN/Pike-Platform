// workloads/shared-services/prod/rg-entra-logs/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-entra-logs' (dd3b0df5-64b5-4957-91d9-460799751de0), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource eh_pike_entra 'Microsoft.EventHub/namespaces@2026-07-01-preview' = {
  location: 'eastus'
  name: 'eh-pike-entra'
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
    isAutoInflateEnabled: false
    kafkaEnabled: true
    maximumThroughputUnits: 0
    minimumTlsVersion: '1.2'
    platformCapabilities: {
      confidentialCompute: {
        mode: 'Disabled'
      }
    }
    publicNetworkAccess: 'Enabled'
    zoneRedundant: true
  }
  sku: {
    capacity: 1
    name: 'Standard'
    tier: 'Standard'
  }
}

resource eh_pike_entra_RootManageSharedAccessKey 'Microsoft.EventHub/namespaces/authorizationrules@2026-07-01-preview' = {
  parent: eh_pike_entra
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

resource eh_pike_entra_insights_logs_auditlogs 'Microsoft.EventHub/namespaces/eventhubs@2026-07-01-preview' = {
  parent: eh_pike_entra
  location: 'eastus'
  name: 'insights-logs-auditlogs'
  properties: {
    messageRetentionInDays: 7
    messageTimestampDescription: {
      timestampType: 'LogAppend'
    }
    partitionCount: 4
    retentionDescription: {
      cleanupPolicy: 'Delete'
      retentionTimeInHours: 168
    }
    status: 'Active'
  }
}

resource eh_pike_entra_default 'Microsoft.EventHub/namespaces/networkrulesets@2026-07-01-preview' = {
  parent: eh_pike_entra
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

resource eh_pike_entra_insights_logs_auditlogs_Default 'Microsoft.EventHub/namespaces/eventhubs/consumergroups@2026-07-01-preview' = {
  parent: eh_pike_entra_insights_logs_auditlogs
  location: 'eastus'
  name: '$Default'
  properties: {}
  dependsOn: [
    eh_pike_entra
  ]
}

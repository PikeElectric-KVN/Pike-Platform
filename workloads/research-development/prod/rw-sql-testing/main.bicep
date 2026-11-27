// workloads/research-development/prod/rw-sql-testing/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rw-sql-testing' (2fa45aec-148d-4cf7-b03e-5447c5a84162), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource failure_anomalies_rw_sql_testing_d29862d5 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - rw-sql-testing-d29862d5'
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
      '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourcegroups/rw-sql-testing/providers/microsoft.insights/components/rw-sql-testing-d29862d5'
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource rwsql20230315_2 'Microsoft.Sql/servers@2025-02-01-preview' = {
  kind: 'v12.0'
  location: 'eastus'
  name: 'rwsql20230315-2'
  properties: {
    administratorLogin: 'rwsql'
    administrators: {
      administratorType: 'ActiveDirectory'
      login: 'rwitteman-adm@pike.com'
      principalType: 'Group'
      sid: '41568dc1-1082-47f3-a006-d2f59f828283'
      tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
    minimalTlsVersion: '1.2'
    publicNetworkAccess: 'Enabled'
    restrictOutboundNetworkAccess: 'Disabled'
    retentionDays: 7
    version: '12.0'
  }
}

resource rwsql20230315_2_ActiveDirectory 'Microsoft.Sql/servers/administrators@2025-02-01-preview' = {
  parent: rwsql20230315_2
  name: 'ActiveDirectory'
  properties: {
    administratorType: 'ActiveDirectory'
    login: 'rwitteman-adm@pike.com'
    sid: '41568dc1-1082-47f3-a006-d2f59f828283'
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
}

resource rwsql20230315_2_Default 'Microsoft.Sql/servers/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: rwsql20230315_2
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource rwsql20230315_2_CreateIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: rwsql20230315_2
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource rwsql20230315_2_DbParameterization 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: rwsql20230315_2
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource rwsql20230315_2_DefragmentIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: rwsql20230315_2
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource rwsql20230315_2_DropIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: rwsql20230315_2
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource rwsql20230315_2_ForceLastGoodPlan 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: rwsql20230315_2
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
}

resource Microsoft_Sql_servers_auditingPolicies_rwsql20230315_2_Default 'Microsoft.Sql/servers/auditingPolicies@2014-04-01' = {
  parent: rwsql20230315_2
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
}

resource Microsoft_Sql_servers_auditingSettings_rwsql20230315_2_Default 'Microsoft.Sql/servers/auditingSettings@2025-02-01-preview' = {
  parent: rwsql20230315_2
  name: 'default'
  properties: {
    auditActionsAndGroups: []
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    isStorageSecondaryKeyInUse: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource Microsoft_Sql_servers_azureADOnlyAuthentications_rwsql20230315_2_Default 'Microsoft.Sql/servers/azureADOnlyAuthentications@2025-02-01-preview' = {
  parent: rwsql20230315_2
  name: 'Default'
  properties: {
    azureADOnlyAuthentication: false
  }
}

resource Microsoft_Sql_servers_connectionPolicies_rwsql20230315_2_default 'Microsoft.Sql/servers/connectionPolicies@2025-02-01-preview' = {
  parent: rwsql20230315_2
  location: 'eastus'
  name: 'default'
  properties: {
    connectionType: 'Default'
  }
}

resource rwsql20230315_2_rwsql 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: rwsql20230315_2
  kind: 'v12.0,user'
  location: 'eastus'
  name: 'rwsql'
  properties: {
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_Default'
    maxSizeBytes: 2147483648
    readScale: 'Disabled'
    requestedBackupStorageRedundancy: 'Local'
    zoneRedundant: false
  }
  sku: {
    capacity: 5
    name: 'Basic'
    tier: 'Basic'
  }
  tags: {
    Environment: 'rw-testing'
  }
}

resource rwsql20230315_2_master_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  name: 'rwsql20230315-2/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_rwsql20230315_2_master_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  location: 'East US'
  name: 'rwsql20230315-2/master/Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_rwsql20230315_2_master_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  name: 'rwsql20230315-2/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_rwsql20230315_2_master_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  name: 'rwsql20230315-2/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_rwsql20230315_2_master_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  name: 'rwsql20230315-2/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource rwsql20230315_2_master_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  name: 'rwsql20230315-2/master/Current'
  properties: {}
  dependsOn: [
    rwsql20230315_2
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_rwsql20230315_2_master_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  name: 'rwsql20230315-2/master/Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_rwsql20230315_2_master_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  name: 'rwsql20230315-2/master/Current'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_rwsql20230315_2_master_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  name: 'rwsql20230315-2/master/Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource Microsoft_Sql_servers_devOpsAuditingSettings_rwsql20230315_2_Default 'Microsoft.Sql/servers/devOpsAuditingSettings@2025-02-01-preview' = {
  parent: rwsql20230315_2
  name: 'Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource rwsql20230315_2_current 'Microsoft.Sql/servers/encryptionProtector@2025-02-01-preview' = {
  parent: rwsql20230315_2
  kind: 'servicemanaged'
  name: 'current'
  properties: {
    autoRotationEnabled: false
    serverKeyName: 'ServiceManaged'
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_extendedAuditingSettings_rwsql20230315_2_Default 'Microsoft.Sql/servers/extendedAuditingSettings@2025-02-01-preview' = {
  parent: rwsql20230315_2
  name: 'default'
  properties: {
    auditActionsAndGroups: []
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    isStorageSecondaryKeyInUse: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource rwsql20230315_2_AllowAllWindowsAzureIps 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: rwsql20230315_2
  name: 'AllowAllWindowsAzureIps'
  properties: {
    endIpAddress: '0.0.0.0'
    startIpAddress: '0.0.0.0'
  }
}

resource rwsql20230315_2_ClientIPAddress_2023_10_27_11_30_18 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: rwsql20230315_2
  name: 'ClientIPAddress_2023-10-27_11-30-18'
  properties: {
    endIpAddress: '104.218.24.19'
    startIpAddress: '104.218.24.19'
  }
}

resource rwsql20230315_2_ClientIPAddress_2023_11_07_09_49_17 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: rwsql20230315_2
  name: 'ClientIPAddress_2023-11-07_09-49-17'
  properties: {
    endIpAddress: '104.218.24.255'
    startIpAddress: '104.218.24.0'
  }
}

resource rwsql20230315_2_pike_clt 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: rwsql20230315_2
  name: 'pike-clt'
  properties: {
    endIpAddress: '208.104.247.50'
    startIpAddress: '208.104.247.50'
  }
}

resource rwsql20230315_2_rob_home 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: rwsql20230315_2
  name: 'rob-home'
  properties: {
    endIpAddress: '208.104.104.74'
    startIpAddress: '208.104.104.74'
  }
}

resource rwsql20230315_2_ServiceManaged 'Microsoft.Sql/servers/keys@2025-02-01-preview' = {
  parent: rwsql20230315_2
  kind: 'servicemanaged'
  name: 'ServiceManaged'
  properties: {
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_securityAlertPolicies_rwsql20230315_2_Default 'Microsoft.Sql/servers/securityAlertPolicies@2025-02-01-preview' = {
  parent: rwsql20230315_2
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
}

resource Microsoft_Sql_servers_sqlVulnerabilityAssessments_rwsql20230315_2_Default 'Microsoft.Sql/servers/sqlVulnerabilityAssessments@2025-02-01-preview' = {
  parent: rwsql20230315_2
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource Microsoft_Sql_servers_vulnerabilityAssessments_rwsql20230315_2_Default 'Microsoft.Sql/servers/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: rwsql20230315_2
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
    storageContainerPath: null
  }
}

resource rwsql20230315_2_rwsql_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: rwsql20230315_2_rwsql
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource rwsql20230315_2_rwsql_CreateIndex 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: rwsql20230315_2_rwsql
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource rwsql20230315_2_rwsql_DbParameterization 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: rwsql20230315_2_rwsql
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource rwsql20230315_2_rwsql_DefragmentIndex 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: rwsql20230315_2_rwsql
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource rwsql20230315_2_rwsql_DropIndex 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: rwsql20230315_2_rwsql
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource rwsql20230315_2_rwsql_ForceLastGoodPlan 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: rwsql20230315_2_rwsql
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_rwsql20230315_2_rwsql_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: rwsql20230315_2_rwsql
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_rwsql20230315_2_rwsql_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: rwsql20230315_2_rwsql
  name: 'default'
  properties: {
    auditActionsAndGroups: []
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    isStorageSecondaryKeyInUse: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource Microsoft_Sql_servers_databases_backupLongTermRetentionPolicies_rwsql20230315_2_rwsql_default 'Microsoft.Sql/servers/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: rwsql20230315_2_rwsql
  name: 'default'
  properties: {
    monthlyRetention: 'P3M'
    timeBasedImmutability: 'Disabled'
    weekOfYear: 52
    weeklyRetention: 'P4W'
    yearlyRetention: 'P1Y'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource Microsoft_Sql_servers_databases_backupShortTermRetentionPolicies_rwsql20230315_2_rwsql_default 'Microsoft.Sql/servers/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: rwsql20230315_2_rwsql
  name: 'default'
  properties: {
    diffBackupIntervalInHours: 24
    retentionDays: 7
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_rwsql20230315_2_rwsql_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: rwsql20230315_2_rwsql
  name: 'default'
  properties: {
    auditActionsAndGroups: []
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    isStorageSecondaryKeyInUse: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_rwsql20230315_2_rwsql_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: rwsql20230315_2_rwsql
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource rwsql20230315_2_rwsql_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: rwsql20230315_2_rwsql
  name: 'Current'
  properties: {}
  dependsOn: [
    rwsql20230315_2
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_rwsql20230315_2_rwsql_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: rwsql20230315_2_rwsql
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_rwsql20230315_2_rwsql_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: rwsql20230315_2_rwsql
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_rwsql20230315_2_rwsql_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: rwsql20230315_2_rwsql
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    rwsql20230315_2
  ]
}

// workloads/pike-edw/prod/rg-edw-sql-sl-prod/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-edw-sql-sl-prod' (47e828b0-eef6-4f8d-a8df-1078c92062ec), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (727 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   688  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource la_edw_sql_sl_prod 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'la-edw-sql-sl-prod'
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
      name: 'PerGB2018'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource edw_sql_sl_prod 'Microsoft.Sql/servers@2025-02-01-preview' = {
  kind: 'v12.0'
  location: 'eastus'
  name: 'edw-sql-sl-prod'
  properties: {
    administratorLogin: 'CloudSAe2017eec'
    administrators: {
      administratorType: 'ActiveDirectory'
      azureADOnlyAuthentication: true
      login: 'Azure SQL DBAs'
      principalType: 'Group'
      sid: '41cd111f-1f67-42ea-b721-930d22c23710'
      tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
    minimalTlsVersion: '1.2'
    publicNetworkAccess: 'Enabled'
    restrictOutboundNetworkAccess: 'Disabled'
    retentionDays: 7
    version: '12.0'
  }
}

resource pikeengineering_database_space_used_percentage 'microsoft.insights/metricalerts@2026-01-01' = {
  location: 'global'
  name: 'pikeengineering database space used percentage'
  properties: {
    actions: [
      {
        actionGroupId: '/subscriptions/47E828B0-EEF6-4F8D-A8DF-1078C92062EC/resourceGroups/rg-edw-prod-eastus-001/providers/microsoft.insights/actionGroups/edwoperationsprod'
        webHookProperties: {}
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: []
          metricName: 'storage_percent'
          metricNamespace: 'Microsoft.Sql/servers/databases'
          name: 'Metric1'
          operator: 'GreaterThan'
          skipMetricValidation: false
          threshold: json('90')
          timeAggregation: 'Minimum'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.MultipleResourceMultipleMetricCriteria'
    }
    enabled: true
    evaluationFrequency: 'PT1H'
    scopes: [
      edw_sql_sl_prod_pikeengineering.id
    ]
    severity: 2
    targetResourceRegion: 'eastus'
    targetResourceType: 'Microsoft.Sql/servers/databases'
    windowSize: 'PT1H'
  }
}

resource edw_sql_sl_prod_ActiveDirectory 'Microsoft.Sql/servers/administrators@2025-02-01-preview' = {
  parent: edw_sql_sl_prod
  name: 'ActiveDirectory'
  properties: {
    administratorType: 'ActiveDirectory'
    login: 'Azure SQL DBAs'
    sid: '41cd111f-1f67-42ea-b721-930d22c23710'
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
}

resource edw_sql_sl_prod_Default 'Microsoft.Sql/servers/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_prod
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource edw_sql_sl_prod_CreateIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: edw_sql_sl_prod
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource edw_sql_sl_prod_DbParameterization 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: edw_sql_sl_prod
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource edw_sql_sl_prod_DefragmentIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: edw_sql_sl_prod
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource edw_sql_sl_prod_DropIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: edw_sql_sl_prod
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource edw_sql_sl_prod_ForceLastGoodPlan 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: edw_sql_sl_prod
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
}

resource Microsoft_Sql_servers_auditingPolicies_edw_sql_sl_prod_Default 'Microsoft.Sql/servers/auditingPolicies@2014-04-01' = {
  parent: edw_sql_sl_prod
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
}

resource Microsoft_Sql_servers_auditingSettings_edw_sql_sl_prod_Default 'Microsoft.Sql/servers/auditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_prod
  name: 'default'
  properties: {
    auditActionsAndGroups: [
      'SUCCESSFUL_DATABASE_AUTHENTICATION_GROUP'
      'FAILED_DATABASE_AUTHENTICATION_GROUP'
      'BATCH_COMPLETED_GROUP'
    ]
    isAzureMonitorTargetEnabled: true
    isManagedIdentityInUse: false
    retentionDays: 0
    state: 'Enabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource Microsoft_Sql_servers_azureADOnlyAuthentications_edw_sql_sl_prod_Default 'Microsoft.Sql/servers/azureADOnlyAuthentications@2025-02-01-preview' = {
  parent: edw_sql_sl_prod
  name: 'Default'
  properties: {
    azureADOnlyAuthentication: true
  }
}

resource Microsoft_Sql_servers_connectionPolicies_edw_sql_sl_prod_default 'Microsoft.Sql/servers/connectionPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_prod
  location: 'eastus'
  name: 'default'
  properties: {
    connectionType: 'Default'
  }
}

resource edw_sql_sl_prod_fleetwave 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: edw_sql_sl_prod
  kind: 'v12.0,user,vcore,serverless'
  location: 'eastus'
  name: 'fleetwave'
  properties: {
    autoPauseDelay: 60
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_Default'
    maxSizeBytes: 161061273600
    minCapacity: json('2')
    readScale: 'Disabled'
    requestedBackupStorageRedundancy: 'Local'
    zoneRedundant: false
  }
  sku: {
    capacity: 16
    family: 'Gen5'
    name: 'GP_S_Gen5_16'
    tier: 'GeneralPurpose'
  }
}

resource edw_sql_sl_prod_pikeengineering 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: edw_sql_sl_prod
  kind: 'v12.0,user,vcore,serverless'
  location: 'eastus'
  name: 'pikeengineering'
  properties: {
    autoPauseDelay: 60
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_EastUS_DB_2'
    maxSizeBytes: 214748364800
    minCapacity: json('1')
    readScale: 'Disabled'
    requestedBackupStorageRedundancy: 'Local'
    zoneRedundant: false
  }
  sku: {
    capacity: 8
    family: 'Gen5'
    name: 'GP_S_Gen5_8'
    tier: 'GeneralPurpose'
  }
}

resource edw_sql_sl_prod_master_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  name: 'edw-sql-sl-prod/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_edw_sql_sl_prod_master_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  location: 'East US'
  name: 'edw-sql-sl-prod/master/Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_edw_sql_sl_prod_master_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  name: 'edw-sql-sl-prod/master/Default'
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
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_edw_sql_sl_prod_master_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  name: 'edw-sql-sl-prod/master/Default'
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
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_edw_sql_sl_prod_master_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  name: 'edw-sql-sl-prod/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource edw_sql_sl_prod_master_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  name: 'edw-sql-sl-prod/master/Current'
  properties: {}
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_edw_sql_sl_prod_master_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  name: 'edw-sql-sl-prod/master/Default'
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
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_edw_sql_sl_prod_master_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  name: 'edw-sql-sl-prod/master/Current'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_edw_sql_sl_prod_master_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  name: 'edw-sql-sl-prod/master/Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_devOpsAuditingSettings_edw_sql_sl_prod_Default 'Microsoft.Sql/servers/devOpsAuditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_prod
  name: 'Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource edw_sql_sl_prod_current 'Microsoft.Sql/servers/encryptionProtector@2025-02-01-preview' = {
  parent: edw_sql_sl_prod
  kind: 'servicemanaged'
  name: 'current'
  properties: {
    autoRotationEnabled: false
    serverKeyName: 'ServiceManaged'
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_extendedAuditingSettings_edw_sql_sl_prod_Default 'Microsoft.Sql/servers/extendedAuditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_prod
  name: 'default'
  properties: {
    auditActionsAndGroups: [
      'SUCCESSFUL_DATABASE_AUTHENTICATION_GROUP'
      'FAILED_DATABASE_AUTHENTICATION_GROUP'
      'BATCH_COMPLETED_GROUP'
    ]
    isAzureMonitorTargetEnabled: true
    isManagedIdentityInUse: false
    retentionDays: 0
    state: 'Enabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource edw_sql_sl_prod_AllowAllWindowsAzureIps 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: edw_sql_sl_prod
  name: 'AllowAllWindowsAzureIps'
  properties: {
    endIpAddress: '0.0.0.0'
    startIpAddress: '0.0.0.0'
  }
}

resource edw_sql_sl_prod_ServiceManaged 'Microsoft.Sql/servers/keys@2025-02-01-preview' = {
  parent: edw_sql_sl_prod
  kind: 'servicemanaged'
  name: 'ServiceManaged'
  properties: {
    serverKeyType: 'ServiceManaged'
  }
}

resource edw_sql_sl_prod_edw_sql_sl_prod_pe_9e6841ae_d554_418b_87b0_b80fb1670fc4 'Microsoft.Sql/servers/privateEndpointConnections@2025-02-01-preview' = {
  parent: edw_sql_sl_prod
  name: 'edw-sql-sl-prod-pe-9e6841ae-d554-418b-87b0-b80fb1670fc4'
  properties: {
    privateEndpoint: {
      id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/rg-edw-prod-eastus-001/providers/Microsoft.Network/privateEndpoints/edw-sql-sl-prod-pe'
      resourceGroup: 'rg-edw-prod-eastus-001'
    }
    privateLinkServiceConnectionState: {
      description: 'Auto-approved'
      status: 'Approved'
    }
  }
}

resource Microsoft_Sql_servers_securityAlertPolicies_edw_sql_sl_prod_Default 'Microsoft.Sql/servers/securityAlertPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_prod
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

resource Microsoft_Sql_servers_sqlVulnerabilityAssessments_edw_sql_sl_prod_Default 'Microsoft.Sql/servers/sqlVulnerabilityAssessments@2025-02-01-preview' = {
  parent: edw_sql_sl_prod
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource Microsoft_Sql_servers_vulnerabilityAssessments_edw_sql_sl_prod_Default 'Microsoft.Sql/servers/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: edw_sql_sl_prod
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
    storageContainerPath: null
  }
}

resource edw_sql_sl_prod_fleetwave_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_fleetwave
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource edw_sql_sl_prod_pikeengineering_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_pikeengineering
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource edw_sql_sl_prod_pikeengineering_CreateIndex 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: edw_sql_sl_prod_pikeengineering
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource edw_sql_sl_prod_pikeengineering_DbParameterization 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: edw_sql_sl_prod_pikeengineering
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource edw_sql_sl_prod_pikeengineering_DefragmentIndex 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: edw_sql_sl_prod_pikeengineering
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource edw_sql_sl_prod_pikeengineering_DropIndex 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: edw_sql_sl_prod_pikeengineering
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource edw_sql_sl_prod_pikeengineering_ForceLastGoodPlan 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: edw_sql_sl_prod_pikeengineering
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_edw_sql_sl_prod_fleetwave_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: edw_sql_sl_prod_fleetwave
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_edw_sql_sl_prod_pikeengineering_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: edw_sql_sl_prod_pikeengineering
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_edw_sql_sl_prod_fleetwave_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_fleetwave
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_edw_sql_sl_prod_pikeengineering_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_pikeengineering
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
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_backupLongTermRetentionPolicies_edw_sql_sl_prod_fleetwave_default 'Microsoft.Sql/servers/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_fleetwave
  name: 'default'
  properties: {
    monthlyRetention: 'PT0S'
    timeBasedImmutability: 'Disabled'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_backupLongTermRetentionPolicies_edw_sql_sl_prod_pikeengineering_default 'Microsoft.Sql/servers/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_pikeengineering
  name: 'default'
  properties: {
    monthlyRetention: 'PT0S'
    timeBasedImmutability: 'Disabled'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_backupShortTermRetentionPolicies_edw_sql_sl_prod_fleetwave_default 'Microsoft.Sql/servers/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_fleetwave
  name: 'default'
  properties: {
    diffBackupIntervalInHours: 12
    retentionDays: 7
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_backupShortTermRetentionPolicies_edw_sql_sl_prod_pikeengineering_default 'Microsoft.Sql/servers/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_pikeengineering
  name: 'default'
  properties: {
    diffBackupIntervalInHours: 12
    retentionDays: 7
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_edw_sql_sl_prod_fleetwave_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_fleetwave
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_edw_sql_sl_prod_pikeengineering_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_pikeengineering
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
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_edw_sql_sl_prod_fleetwave_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_fleetwave
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_edw_sql_sl_prod_pikeengineering_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_pikeengineering
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource edw_sql_sl_prod_fleetwave_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_fleetwave
  name: 'Current'
  properties: {}
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource edw_sql_sl_prod_pikeengineering_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_pikeengineering
  name: 'Current'
  properties: {}
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_edw_sql_sl_prod_fleetwave_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_fleetwave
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
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_edw_sql_sl_prod_pikeengineering_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_pikeengineering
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
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_edw_sql_sl_prod_fleetwave_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_fleetwave
  name: 'Current'
  properties: {
    scanState: 'Complete'
    state: 'Enabled'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_edw_sql_sl_prod_pikeengineering_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_pikeengineering
  name: 'Current'
  properties: {
    scanState: 'Complete'
    state: 'Enabled'
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_edw_sql_sl_prod_fleetwave_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_fleetwave
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_edw_sql_sl_prod_pikeengineering_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: edw_sql_sl_prod_pikeengineering
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    edw_sql_sl_prod
  ]
}

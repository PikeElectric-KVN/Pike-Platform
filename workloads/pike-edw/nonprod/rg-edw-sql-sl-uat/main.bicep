// workloads/pike-edw/nonprod/rg-edw-sql-sl-uat/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-edw-sql-sl-uat' (92131074-5bf6-47e5-bd01-73b0ec091748), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (727 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   688  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource la_edw_sql_sl_uat 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'la-edw-sql-sl-uat'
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

resource edw_sql_sl_uat 'Microsoft.Sql/servers@2025-02-01-preview' = {
  kind: 'v12.0'
  location: 'eastus'
  name: 'edw-sql-sl-uat'
  properties: {
    administratorLogin: 'CloudSAe8ec6a60'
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

resource edw_sql_sl_uat_pe 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'edw-sql-sl-uat-pe'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'edw-sql-sl-uat-pe-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'edw-sql-sl-uat-pe',
          'edw-sql-sl-uat-pe'
        )
        name: 'edw-sql-sl-uat-pe'
        properties: {
          groupIds: [
            'sqlServer'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-approved'
            status: 'Approved'
          }
          privateLinkServiceId: edw_sql_sl_uat.id
        }
      }
    ]
    subnet: {
      id: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/Microsoft.Network/virtualNetworks/vNet-edw-uat-eastus-001/subnets/sNet-edw-uat-eastus-002'
      resourceGroup: 'rg-edw-uat-eastus-001'
    }
  }
}

resource edw_sql_sl_uat_pe_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: edw_sql_sl_uat_pe
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-database-windows-net'
        properties: {
          privateDnsZoneId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/core-shared/providers/Microsoft.Network/privateDnsZones/privatelink.database.windows.net'
        }
      }
    ]
  }
}

resource SQLAuditing_la_edw_sql_sl_uat 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'eastus'
  name: 'SQLAuditing[la-edw-sql-sl-uat]'
  plan: {
    name: 'SQLAuditing[la-edw-sql-sl-uat]'
    product: 'SQLAuditing'
    promotionCode: ''
    publisher: 'Microsoft'
    version: '1.0'
  }
  properties: {
    containedResources: [
      resourceId('Microsoft.OperationalInsights/workspaces/views', 'la-edw-sql-sl-uat', 'SQLSecurityInsights')
      resourceId('Microsoft.OperationalInsights/workspaces/views', 'la-edw-sql-sl-uat', 'SQLAccessToSensitiveData')
    ]
    referencedResources: []
    workspaceResourceId: la_edw_sql_sl_uat.id
  }
}

resource edw_sql_sl_uat_ActiveDirectory 'Microsoft.Sql/servers/administrators@2025-02-01-preview' = {
  parent: edw_sql_sl_uat
  name: 'ActiveDirectory'
  properties: {
    administratorType: 'ActiveDirectory'
    login: 'Azure SQL DBAs'
    sid: '41cd111f-1f67-42ea-b721-930d22c23710'
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
}

resource edw_sql_sl_uat_Default 'Microsoft.Sql/servers/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_uat
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource edw_sql_sl_uat_CreateIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: edw_sql_sl_uat
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource edw_sql_sl_uat_DbParameterization 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: edw_sql_sl_uat
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource edw_sql_sl_uat_DefragmentIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: edw_sql_sl_uat
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource edw_sql_sl_uat_DropIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: edw_sql_sl_uat
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource edw_sql_sl_uat_ForceLastGoodPlan 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: edw_sql_sl_uat
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
}

resource Microsoft_Sql_servers_auditingPolicies_edw_sql_sl_uat_Default 'Microsoft.Sql/servers/auditingPolicies@2014-04-01' = {
  parent: edw_sql_sl_uat
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
}

resource Microsoft_Sql_servers_auditingSettings_edw_sql_sl_uat_Default 'Microsoft.Sql/servers/auditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_uat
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

resource Microsoft_Sql_servers_azureADOnlyAuthentications_edw_sql_sl_uat_Default 'Microsoft.Sql/servers/azureADOnlyAuthentications@2025-02-01-preview' = {
  parent: edw_sql_sl_uat
  name: 'Default'
  properties: {
    azureADOnlyAuthentication: true
  }
}

resource Microsoft_Sql_servers_connectionPolicies_edw_sql_sl_uat_default 'Microsoft.Sql/servers/connectionPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_uat
  location: 'eastus'
  name: 'default'
  properties: {
    connectionType: 'Default'
  }
}

resource edw_sql_sl_uat_fleetwave 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: edw_sql_sl_uat
  kind: 'v12.0,user,vcore,serverless'
  location: 'eastus'
  name: 'fleetwave'
  properties: {
    autoPauseDelay: 60
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_Default'
    maxSizeBytes: 322122547200
    minCapacity: json('0.5')
    readScale: 'Disabled'
    requestedBackupStorageRedundancy: 'Local'
    zoneRedundant: false
  }
  sku: {
    capacity: 4
    family: 'Gen5'
    name: 'GP_S_Gen5_4'
    tier: 'GeneralPurpose'
  }
}

resource edw_sql_sl_uat_pikeengineering 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: edw_sql_sl_uat
  kind: 'v12.0,user,vcore,serverless'
  location: 'eastus'
  name: 'pikeengineering'
  properties: {
    autoPauseDelay: 60
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_EastUS_DB_2'
    maxSizeBytes: 193273528320 // 180 GiB, codified live 2026-11-02 (was 150 GiB)
    minCapacity: json('0.5')
    readScale: 'Disabled'
    requestedBackupStorageRedundancy: 'Local'
    zoneRedundant: false
  }
  sku: {
    capacity: 4
    family: 'Gen5'
    name: 'GP_S_Gen5_4'
    tier: 'GeneralPurpose'
  }
}

resource edw_sql_sl_uat_master_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  name: 'edw-sql-sl-uat/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_edw_sql_sl_uat_master_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  location: 'East US'
  name: 'edw-sql-sl-uat/master/Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_edw_sql_sl_uat_master_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  name: 'edw-sql-sl-uat/master/Default'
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
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_edw_sql_sl_uat_master_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  name: 'edw-sql-sl-uat/master/Default'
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
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_edw_sql_sl_uat_master_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  name: 'edw-sql-sl-uat/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource edw_sql_sl_uat_master_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  name: 'edw-sql-sl-uat/master/Current'
  properties: {}
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_edw_sql_sl_uat_master_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  name: 'edw-sql-sl-uat/master/Default'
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
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_edw_sql_sl_uat_master_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  name: 'edw-sql-sl-uat/master/Current'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_edw_sql_sl_uat_master_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  name: 'edw-sql-sl-uat/master/Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_devOpsAuditingSettings_edw_sql_sl_uat_Default 'Microsoft.Sql/servers/devOpsAuditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_uat
  name: 'Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource edw_sql_sl_uat_current 'Microsoft.Sql/servers/encryptionProtector@2025-02-01-preview' = {
  parent: edw_sql_sl_uat
  kind: 'servicemanaged'
  name: 'current'
  properties: {
    autoRotationEnabled: false
    serverKeyName: 'ServiceManaged'
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_extendedAuditingSettings_edw_sql_sl_uat_Default 'Microsoft.Sql/servers/extendedAuditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_uat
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

resource edw_sql_sl_uat_AllowAllWindowsAzureIps 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: edw_sql_sl_uat
  name: 'AllowAllWindowsAzureIps'
  properties: {
    endIpAddress: '0.0.0.0'
    startIpAddress: '0.0.0.0'
  }
}

resource edw_sql_sl_uat_ServiceManaged 'Microsoft.Sql/servers/keys@2025-02-01-preview' = {
  parent: edw_sql_sl_uat
  kind: 'servicemanaged'
  name: 'ServiceManaged'
  properties: {
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_securityAlertPolicies_edw_sql_sl_uat_Default 'Microsoft.Sql/servers/securityAlertPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_uat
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

resource Microsoft_Sql_servers_sqlVulnerabilityAssessments_edw_sql_sl_uat_Default 'Microsoft.Sql/servers/sqlVulnerabilityAssessments@2025-02-01-preview' = {
  parent: edw_sql_sl_uat
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource Microsoft_Sql_servers_vulnerabilityAssessments_edw_sql_sl_uat_Default 'Microsoft.Sql/servers/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: edw_sql_sl_uat
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
    storageContainerPath: null
  }
}

resource edw_sql_sl_uat_fleetwave_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_fleetwave
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource edw_sql_sl_uat_pikeengineering_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_pikeengineering
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_edw_sql_sl_uat_fleetwave_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: edw_sql_sl_uat_fleetwave
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_edw_sql_sl_uat_pikeengineering_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: edw_sql_sl_uat_pikeengineering
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_edw_sql_sl_uat_fleetwave_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_fleetwave
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_edw_sql_sl_uat_pikeengineering_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_pikeengineering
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
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_backupLongTermRetentionPolicies_edw_sql_sl_uat_fleetwave_default 'Microsoft.Sql/servers/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_fleetwave
  name: 'default'
  properties: {
    monthlyRetention: 'PT0S'
    timeBasedImmutability: 'Disabled'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_backupLongTermRetentionPolicies_edw_sql_sl_uat_pikeengineering_default 'Microsoft.Sql/servers/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_pikeengineering
  name: 'default'
  properties: {
    monthlyRetention: 'PT0S'
    timeBasedImmutability: 'Disabled'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_backupShortTermRetentionPolicies_edw_sql_sl_uat_fleetwave_default 'Microsoft.Sql/servers/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_fleetwave
  name: 'default'
  properties: {
    diffBackupIntervalInHours: 12
    retentionDays: 7
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_backupShortTermRetentionPolicies_edw_sql_sl_uat_pikeengineering_default 'Microsoft.Sql/servers/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_pikeengineering
  name: 'default'
  properties: {
    diffBackupIntervalInHours: 12
    retentionDays: 7
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_edw_sql_sl_uat_fleetwave_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_fleetwave
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_edw_sql_sl_uat_pikeengineering_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_pikeengineering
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
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_edw_sql_sl_uat_fleetwave_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_fleetwave
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_edw_sql_sl_uat_pikeengineering_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_pikeengineering
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource edw_sql_sl_uat_fleetwave_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_fleetwave
  name: 'Current'
  properties: {}
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource edw_sql_sl_uat_pikeengineering_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_pikeengineering
  name: 'Current'
  properties: {}
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_edw_sql_sl_uat_fleetwave_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_fleetwave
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
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_edw_sql_sl_uat_pikeengineering_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_pikeengineering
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
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_edw_sql_sl_uat_fleetwave_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_fleetwave
  name: 'Current'
  properties: {
    scanState: 'Complete'
    state: 'Enabled'
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_edw_sql_sl_uat_pikeengineering_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_pikeengineering
  name: 'Current'
  properties: {
    scanState: 'Complete'
    state: 'Enabled'
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_edw_sql_sl_uat_fleetwave_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_fleetwave
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_edw_sql_sl_uat_pikeengineering_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: edw_sql_sl_uat_pikeengineering
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    edw_sql_sl_uat
  ]
}

resource edw_sql_sl_uat_edw_sql_sl_uat_pe_51d315b1_7bd2_488a_8893_24af03c73d02 'Microsoft.Sql/servers/privateEndpointConnections@2025-02-01-preview' = {
  parent: edw_sql_sl_uat
  name: 'edw-sql-sl-uat-pe-51d315b1-7bd2-488a-8893-24af03c73d02'
  properties: {
    privateEndpoint: {
      id: edw_sql_sl_uat_pe.id
    }
    privateLinkServiceConnectionState: {
      description: 'Auto-approved'
      status: 'Approved'
    }
  }
}

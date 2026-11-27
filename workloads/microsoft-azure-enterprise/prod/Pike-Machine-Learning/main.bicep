// workloads/microsoft-azure-enterprise/prod/Pike-Machine-Learning/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Pike-Machine-Learning' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (2 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource pikeml 'Microsoft.Sql/servers@2025-02-01-preview' = {
  kind: 'v12.0'
  location: 'eastus2'
  name: 'pikeml'
  properties: {
    administratorLogin: 'pikesa'
    minimalTlsVersion: '1.2'
    publicNetworkAccess: 'Enabled'
    restrictOutboundNetworkAccess: 'Disabled'
    retentionDays: 7
    version: '12.0'
  }
}

resource pikemlstorage 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'australiaeast'
  name: 'pikemlstorage'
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
    supportsHttpsTrafficOnly: false
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
  tags: {
    mlteamAccount: 'PikeML'
  }
}

resource pikeml_Default 'Microsoft.Sql/servers/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: pikeml
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource pikeml_CreateIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: pikeml
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource pikeml_DbParameterization 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: pikeml
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource pikeml_DefragmentIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: pikeml
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource pikeml_DropIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: pikeml
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource pikeml_ForceLastGoodPlan 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: pikeml
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
}

resource Microsoft_Sql_servers_auditingPolicies_pikeml_Default 'Microsoft.Sql/servers/auditingPolicies@2014-04-01' = {
  parent: pikeml
  location: 'East US 2'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
}

resource Microsoft_Sql_servers_auditingSettings_pikeml_Default 'Microsoft.Sql/servers/auditingSettings@2025-02-01-preview' = {
  parent: pikeml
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

resource Microsoft_Sql_servers_connectionPolicies_pikeml_default 'Microsoft.Sql/servers/connectionPolicies@2025-02-01-preview' = {
  parent: pikeml
  location: 'eastus2'
  name: 'default'
  properties: {
    connectionType: 'Default'
  }
}

resource pikeml_RPA 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: pikeml
  kind: 'v12.0,user'
  location: 'eastus2'
  name: 'RPA'
  properties: {
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_Default'
    maxSizeBytes: 268435456000
    readScale: 'Disabled'
    requestedBackupStorageRedundancy: 'Geo'
    zoneRedundant: false
  }
  sku: {
    capacity: 10
    name: 'S0'
    tier: 'Standard'
  }
}

resource pikeml_master_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  name: 'pikeml/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    pikeml
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_pikeml_master_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  location: 'East US 2'
  name: 'pikeml/master/Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    pikeml
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_pikeml_master_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  name: 'pikeml/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    pikeml
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_pikeml_master_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  name: 'pikeml/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    pikeml
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_pikeml_master_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  name: 'pikeml/master/Default'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    pikeml
  ]
}

resource pikeml_master_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  name: 'pikeml/master/Current'
  properties: {}
  dependsOn: [
    pikeml
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_pikeml_master_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  name: 'pikeml/master/Default'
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
    pikeml
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_pikeml_master_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  name: 'pikeml/master/Current'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    pikeml
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_pikeml_master_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  name: 'pikeml/master/Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    pikeml
  ]
}

resource Microsoft_Sql_servers_devOpsAuditingSettings_pikeml_Default 'Microsoft.Sql/servers/devOpsAuditingSettings@2025-02-01-preview' = {
  parent: pikeml
  name: 'Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource pikeml_current 'Microsoft.Sql/servers/encryptionProtector@2025-02-01-preview' = {
  parent: pikeml
  kind: 'servicemanaged'
  name: 'current'
  properties: {
    autoRotationEnabled: false
    serverKeyName: 'ServiceManaged'
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_extendedAuditingSettings_pikeml_Default 'Microsoft.Sql/servers/extendedAuditingSettings@2025-02-01-preview' = {
  parent: pikeml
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

resource pikeml_AllowAllWindowsAzureIps 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: pikeml
  name: 'AllowAllWindowsAzureIps'
  properties: {
    endIpAddress: '0.0.0.0'
    startIpAddress: '0.0.0.0'
  }
}

resource pikeml_ClientIPAddress_2018_04_10_08_05_36 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: pikeml
  name: 'ClientIPAddress_2018-04-10_08:05:36'
  properties: {
    endIpAddress: '40.69.230.4'
    startIpAddress: '40.69.230.4'
  }
}

resource pikeml_ClientIPAddress_2018_05_11_01_08_26 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: pikeml
  name: 'ClientIPAddress_2018-05-11_01:08:26'
  properties: {
    endIpAddress: '98.27.30.145'
    startIpAddress: '98.27.30.145'
  }
}

resource pikeml_ClientIPAddress_2020_04_02_12_30_00 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: pikeml
  name: 'ClientIPAddress_2020-04-02_12:30:00'
  properties: {
    endIpAddress: '45.18.35.78'
    startIpAddress: '45.18.35.78'
  }
}

resource pikeml_ServiceManaged 'Microsoft.Sql/servers/keys@2025-02-01-preview' = {
  parent: pikeml
  kind: 'servicemanaged'
  name: 'ServiceManaged'
  properties: {
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_securityAlertPolicies_pikeml_Default 'Microsoft.Sql/servers/securityAlertPolicies@2025-02-01-preview' = {
  parent: pikeml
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

resource Microsoft_Sql_servers_sqlVulnerabilityAssessments_pikeml_Default 'Microsoft.Sql/servers/sqlVulnerabilityAssessments@2025-02-01-preview' = {
  parent: pikeml
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource Microsoft_Sql_servers_vulnerabilityAssessments_pikeml_Default 'Microsoft.Sql/servers/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: pikeml
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
    storageContainerPath: null
  }
}

resource pikemlstorage_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikemlstorage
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

resource Microsoft_Storage_storageAccounts_fileServices_pikemlstorage_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikemlstorage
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

resource pikeml_RPA_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: pikeml_RPA
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    pikeml
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_pikeml_RPA_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: pikeml_RPA
  location: 'East US 2'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    pikeml
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_pikeml_RPA_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: pikeml_RPA
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    pikeml
  ]
}

resource Microsoft_Sql_servers_databases_backupLongTermRetentionPolicies_pikeml_RPA_default 'Microsoft.Sql/servers/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: pikeml_RPA
  name: 'default'
  properties: {
    monthlyRetention: 'PT0S'
    timeBasedImmutability: 'Disabled'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    pikeml
  ]
}

resource Microsoft_Sql_servers_databases_backupShortTermRetentionPolicies_pikeml_RPA_default 'Microsoft.Sql/servers/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: pikeml_RPA
  name: 'default'
  properties: {
    diffBackupIntervalInHours: 24
    retentionDays: 35
  }
  dependsOn: [
    pikeml
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_pikeml_RPA_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: pikeml_RPA
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    pikeml
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_pikeml_RPA_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: pikeml_RPA
  name: 'Default'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    pikeml
  ]
}

resource pikeml_RPA_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: pikeml_RPA
  name: 'Current'
  properties: {}
  dependsOn: [
    pikeml
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_pikeml_RPA_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: pikeml_RPA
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
    pikeml
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_pikeml_RPA_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: pikeml_RPA
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    pikeml
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_pikeml_RPA_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: pikeml_RPA
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    pikeml
  ]
}

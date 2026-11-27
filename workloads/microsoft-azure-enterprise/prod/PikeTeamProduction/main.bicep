// workloads/microsoft-azure-enterprise/prod/PikeTeamProduction/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'PikeTeamProduction' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (10); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   10  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (12 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   12  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource SendEmail 'Microsoft.Logic/workflows@2017-07-01' = {
  location: 'eastus2'
  name: 'SendEmail'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Send_an_email: {
          inputs: {
            body: {
              Body: '@triggerBody()?[\'message\']'
              Subject: '@{triggerBody()?[\'Subject\']}Production Pipelines'
              To: 'PikeTeamELTProd@pike.com'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'office365\'][\'connectionId\']'
              }
            }
            method: 'post'
            path: '/Mail'
          }
          runAfter: {}
          type: 'ApiConnection'
        }
      }
      contentVersion: '1.0.0.0'
      outputs: {}
      parameters: {
        '$connections': {
          defaultValue: {}
          type: 'Object'
        }
      }
      triggers: {
        manual: {
          inputs: {
            schema: {
              properties: {
                Subject: {
                  type: 'string'
                }
                dataFactoryName: {
                  type: 'string'
                }
                message: {
                  type: 'string'
                }
                receiver: {
                  type: 'string'
                }
              }
              type: 'object'
            }
          }
          kind: 'Http'
          type: 'Request'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          office365: {
            connectionId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeTeamProduction/providers/Microsoft.Web/connections/office365'
            connectionName: 'office365'
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Web/locations/eastus2/managedApis/office365'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource piketeamprod 'Microsoft.Sql/servers@2025-02-01-preview' = {
  kind: 'v12.0'
  location: 'eastus2'
  name: 'piketeamprod'
  properties: {
    administratorLogin: 'prodadmin'
    minimalTlsVersion: '1.2'
    publicNetworkAccess: 'Enabled'
    restrictOutboundNetworkAccess: 'Disabled'
    retentionDays: 7
    version: '12.0'
  }
}

resource piketeamprodblob 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus2'
  name: 'piketeamprodblob'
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
      bypass: 'AzureServices'
      defaultAction: 'Deny'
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
}

resource piketeamproductiondiag 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'piketeamproductiondiag'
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
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource piketeamprodzonar 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus2'
  name: 'piketeamprodzonar'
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
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource teamprodasdw 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus2'
  name: 'teamprodasdw'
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
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource teamprodaudit 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus2'
  name: 'teamprodaudit'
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
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource teamprodwebservice 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus2'
  name: 'teamprodwebservice'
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
}

resource piketeamprod_Default 'Microsoft.Sql/servers/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: piketeamprod
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource piketeamprod_CreateIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: piketeamprod
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource piketeamprod_DbParameterization 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: piketeamprod
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource piketeamprod_DefragmentIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: piketeamprod
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource piketeamprod_DropIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: piketeamprod
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource piketeamprod_ForceLastGoodPlan 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: piketeamprod
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
}

resource Microsoft_Sql_servers_auditingPolicies_piketeamprod_Default 'Microsoft.Sql/servers/auditingPolicies@2014-04-01' = {
  parent: piketeamprod
  location: 'East US 2'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
}

resource Microsoft_Sql_servers_auditingSettings_piketeamprod_Default 'Microsoft.Sql/servers/auditingSettings@2025-02-01-preview' = {
  parent: piketeamprod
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

resource Microsoft_Sql_servers_connectionPolicies_piketeamprod_default 'Microsoft.Sql/servers/connectionPolicies@2025-02-01-preview' = {
  parent: piketeamprod
  location: 'eastus2'
  name: 'default'
  properties: {
    connectionType: 'Default'
  }
}

resource piketeamprod_piketeamprodasdw 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: piketeamprod
  kind: 'v12.0,user,datawarehouse,gen2'
  location: 'eastus2'
  name: 'piketeamprodasdw'
  properties: {
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_Default'
    maxSizeBytes: 263882790666240
    readScale: 'Disabled'
    requestedBackupStorageRedundancy: 'Geo'
  }
  sku: {
    capacity: 13500
    name: 'DW1500c'
    tier: 'DataWarehouse'
  }
}

resource piketeamprod_master_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  name: 'piketeamprod/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    piketeamprod
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_piketeamprod_master_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  location: 'East US 2'
  name: 'piketeamprod/master/Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    piketeamprod
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_piketeamprod_master_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  name: 'piketeamprod/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    piketeamprod
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_piketeamprod_master_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  name: 'piketeamprod/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    piketeamprod
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_piketeamprod_master_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  name: 'piketeamprod/master/Default'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    piketeamprod
  ]
}

resource piketeamprod_master_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  name: 'piketeamprod/master/Current'
  properties: {}
  dependsOn: [
    piketeamprod
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_piketeamprod_master_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  name: 'piketeamprod/master/Default'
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
    piketeamprod
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_piketeamprod_master_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  name: 'piketeamprod/master/Current'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    piketeamprod
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_piketeamprod_master_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  name: 'piketeamprod/master/Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    piketeamprod
  ]
}

resource Microsoft_Sql_servers_devOpsAuditingSettings_piketeamprod_Default 'Microsoft.Sql/servers/devOpsAuditingSettings@2025-02-01-preview' = {
  parent: piketeamprod
  name: 'Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource piketeamprod_current 'Microsoft.Sql/servers/encryptionProtector@2025-02-01-preview' = {
  parent: piketeamprod
  kind: 'servicemanaged'
  name: 'current'
  properties: {
    autoRotationEnabled: false
    serverKeyName: 'ServiceManaged'
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_extendedAuditingSettings_piketeamprod_Default 'Microsoft.Sql/servers/extendedAuditingSettings@2025-02-01-preview' = {
  parent: piketeamprod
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

resource piketeamprod_all 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: piketeamprod
  name: 'all'
  properties: {
    endIpAddress: '255.255.255.255'
    startIpAddress: '0.0.0.0'
  }
}

resource piketeamprod_AllowAllWindowsAzureIps 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: piketeamprod
  name: 'AllowAllWindowsAzureIps'
  properties: {
    endIpAddress: '0.0.0.0'
    startIpAddress: '0.0.0.0'
  }
}

resource piketeamprod_ServiceManaged 'Microsoft.Sql/servers/keys@2025-02-01-preview' = {
  parent: piketeamprod
  kind: 'servicemanaged'
  name: 'ServiceManaged'
  properties: {
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_securityAlertPolicies_piketeamprod_Default 'Microsoft.Sql/servers/securityAlertPolicies@2025-02-01-preview' = {
  parent: piketeamprod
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

resource Microsoft_Sql_servers_sqlVulnerabilityAssessments_piketeamprod_Default 'Microsoft.Sql/servers/sqlVulnerabilityAssessments@2025-02-01-preview' = {
  parent: piketeamprod
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource Microsoft_Sql_servers_vulnerabilityAssessments_piketeamprod_Default 'Microsoft.Sql/servers/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: piketeamprod
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
    storageContainerPath: null
  }
}

resource piketeamprodblob_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: piketeamprodblob
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      days: 14
      enabled: true
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource piketeamproductiondiag_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: piketeamproductiondiag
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

resource piketeamprodzonar_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: piketeamprodzonar
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      days: 14
      enabled: true
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource teamprodasdw_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: teamprodasdw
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

resource teamprodaudit_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: teamprodaudit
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

resource teamprodwebservice_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: teamprodwebservice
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

resource Microsoft_Storage_storageAccounts_fileServices_piketeamprodblob_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: piketeamprodblob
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

resource Microsoft_Storage_storageAccounts_fileServices_piketeamproductiondiag_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: piketeamproductiondiag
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

resource Microsoft_Storage_storageAccounts_fileServices_piketeamprodzonar_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: piketeamprodzonar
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

resource Microsoft_Storage_storageAccounts_fileServices_teamprodasdw_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: teamprodasdw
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

resource Microsoft_Storage_storageAccounts_fileServices_teamprodaudit_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: teamprodaudit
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

resource Microsoft_Storage_storageAccounts_fileServices_teamprodwebservice_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: teamprodwebservice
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

resource piketeamprod_piketeamprodasdw_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: piketeamprod_piketeamprodasdw
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    piketeamprod
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_piketeamprod_piketeamprodasdw_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: piketeamprod_piketeamprodasdw
  location: 'East US 2'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    piketeamprod
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_piketeamprod_piketeamprodasdw_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: piketeamprod_piketeamprodasdw
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    piketeamprod
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_piketeamprod_piketeamprodasdw_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: piketeamprod_piketeamprodasdw
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    piketeamprod
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_piketeamprod_piketeamprodasdw_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: piketeamprod_piketeamprodasdw
  name: 'Default'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    piketeamprod
  ]
}

resource piketeamprod_piketeamprodasdw_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: piketeamprod_piketeamprodasdw
  name: 'Current'
  properties: {}
  dependsOn: [
    piketeamprod
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_piketeamprod_piketeamprodasdw_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: piketeamprod_piketeamprodasdw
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
    piketeamprod
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_piketeamprod_piketeamprodasdw_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: piketeamprod_piketeamprodasdw
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    piketeamprod
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_piketeamprod_piketeamprodasdw_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: piketeamprod_piketeamprodasdw
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    piketeamprod
  ]
}

resource piketeamprodblob_default_bootdiagnostics_dcvteamir_b7f9edcb_f65c_4e00_8586_76b5a7779801 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamprodblob_default
  name: 'bootdiagnostics-dcvteamir-b7f9edcb-f65c-4e00-8586-76b5a7779801'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    piketeamprodblob
  ]
}

resource piketeamproductiondiag_default_bootdiagnostics_dcvteamir_6d884722_8973_445b_b714_2982b6e9cc2d 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamproductiondiag_default
  name: 'bootdiagnostics-dcvteamir-6d884722-8973-445b-b714-2982b6e9cc2d'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    piketeamproductiondiag
  ]
}

resource piketeamprodzonar_default_weathercsv 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamprodzonar_default
  name: 'weathercsv'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Container'
  }
  dependsOn: [
    piketeamprodzonar
  ]
}

resource piketeamprodzonar_default_zonarmileage 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamprodzonar_default
  name: 'zonarmileage'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Container'
  }
  dependsOn: [
    piketeamprodzonar
  ]
}

resource piketeamprodzonar_default_zonarpathcsv 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamprodzonar_default
  name: 'zonarpathcsv'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Container'
  }
  dependsOn: [
    piketeamprodzonar
  ]
}

resource piketeamprodzonar_default_zonarpto 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamprodzonar_default
  name: 'zonarpto'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Container'
  }
  dependsOn: [
    piketeamprodzonar
  ]
}

resource teamprodasdw_default_sqldbauditlogs 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: teamprodasdw_default
  name: 'sqldbauditlogs'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    teamprodasdw
  ]
}

resource teamprodaudit_default_sqldbauditlogs 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: teamprodaudit_default
  name: 'sqldbauditlogs'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    teamprodaudit
  ]
}

resource teamprodwebservice_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: teamprodwebservice_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    teamprodwebservice
  ]
}

resource teamprodwebservice_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: teamprodwebservice_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    teamprodwebservice
  ]
}

resource teamprodwebservice_default_piketeamprodwebserviceutility861c 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_teamprodwebservice_default
  name: 'piketeamprodwebserviceutility861c'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    teamprodwebservice
  ]
}

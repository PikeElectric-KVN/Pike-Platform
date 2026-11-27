// workloads/microsoft-azure-enterprise/prod/PikeTEAMPreProd/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'PikeTEAMPreProd' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (8); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   8  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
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
              Subject: 'PreProd Pipelines - @{triggerBody()?[\'Subject\']}'
              To: 'PikeTeamELTPreProd@pike.com'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'office365_1\'][\'connectionId\']'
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
          office365_1: {
            connectionId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeTEAMPreProd/providers/Microsoft.Web/connections/office365-1'
            connectionName: 'office365-1'
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Web/locations/eastus2/managedApis/office365'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource piketeampreprod 'Microsoft.Sql/servers@2025-02-01-preview' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'v12.0'
  location: 'eastus2'
  name: 'piketeampreprod'
  properties: {
    administratorLogin: 'preprodadmin'
    minimalTlsVersion: '1.2'
    publicNetworkAccess: 'Enabled'
    restrictOutboundNetworkAccess: 'Disabled'
    retentionDays: 7
    version: '12.0'
  }
}

resource piketeampreprodblob 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus2'
  name: 'piketeampreprodblob'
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

resource piketeampreprodzonar 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus2'
  name: 'piketeampreprodzonar'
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

resource preprodasdw 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus2'
  name: 'preprodasdw'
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

resource preprodteamaudit 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus2'
  name: 'preprodteamaudit'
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

resource sqlvagwwrjswffn2qo 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus2'
  name: 'sqlvagwwrjswffn2qo'
  properties: {
    accessTier: 'Hot'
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

resource teampreprodwebservice 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus2'
  name: 'teampreprodwebservice'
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

resource piketeampreprod_Default 'Microsoft.Sql/servers/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: piketeampreprod
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource piketeampreprod_CreateIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: piketeampreprod
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource piketeampreprod_DbParameterization 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: piketeampreprod
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource piketeampreprod_DefragmentIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: piketeampreprod
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource piketeampreprod_DropIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: piketeampreprod
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource piketeampreprod_ForceLastGoodPlan 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: piketeampreprod
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
}

resource Microsoft_Sql_servers_auditingPolicies_piketeampreprod_Default 'Microsoft.Sql/servers/auditingPolicies@2014-04-01' = {
  parent: piketeampreprod
  location: 'East US 2'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
}

resource Microsoft_Sql_servers_auditingSettings_piketeampreprod_Default 'Microsoft.Sql/servers/auditingSettings@2025-02-01-preview' = {
  parent: piketeampreprod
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

resource Microsoft_Sql_servers_connectionPolicies_piketeampreprod_default 'Microsoft.Sql/servers/connectionPolicies@2025-02-01-preview' = {
  parent: piketeampreprod
  location: 'eastus2'
  name: 'default'
  properties: {
    connectionType: 'Default'
  }
}

resource piketeampreprod_piketeampreprodasdw 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: piketeampreprod
  kind: 'v12.0,user,datawarehouse,gen2'
  location: 'eastus2'
  name: 'piketeampreprodasdw'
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

resource piketeampreprod_master_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  name: 'piketeampreprod/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    piketeampreprod
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_piketeampreprod_master_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  location: 'East US 2'
  name: 'piketeampreprod/master/Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    piketeampreprod
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_piketeampreprod_master_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  name: 'piketeampreprod/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    piketeampreprod
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_piketeampreprod_master_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  name: 'piketeampreprod/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    piketeampreprod
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_piketeampreprod_master_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  name: 'piketeampreprod/master/Default'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    piketeampreprod
  ]
}

resource piketeampreprod_master_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  name: 'piketeampreprod/master/Current'
  properties: {}
  dependsOn: [
    piketeampreprod
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_piketeampreprod_master_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  name: 'piketeampreprod/master/Default'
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
    piketeampreprod
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_piketeampreprod_master_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  name: 'piketeampreprod/master/Current'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    piketeampreprod
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_piketeampreprod_master_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  name: 'piketeampreprod/master/Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    piketeampreprod
  ]
}

resource Microsoft_Sql_servers_devOpsAuditingSettings_piketeampreprod_Default 'Microsoft.Sql/servers/devOpsAuditingSettings@2025-02-01-preview' = {
  parent: piketeampreprod
  name: 'Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource piketeampreprod_current 'Microsoft.Sql/servers/encryptionProtector@2025-02-01-preview' = {
  parent: piketeampreprod
  kind: 'servicemanaged'
  name: 'current'
  properties: {
    autoRotationEnabled: false
    serverKeyName: 'ServiceManaged'
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_extendedAuditingSettings_piketeampreprod_Default 'Microsoft.Sql/servers/extendedAuditingSettings@2025-02-01-preview' = {
  parent: piketeampreprod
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

resource piketeampreprod_all 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: piketeampreprod
  name: 'all'
  properties: {
    endIpAddress: '255.255.255.255'
    startIpAddress: '0.0.0.0'
  }
}

resource piketeampreprod_AllowAllWindowsAzureIps 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: piketeampreprod
  name: 'AllowAllWindowsAzureIps'
  properties: {
    endIpAddress: '0.0.0.0'
    startIpAddress: '0.0.0.0'
  }
}

resource piketeampreprod_ServiceManaged 'Microsoft.Sql/servers/keys@2025-02-01-preview' = {
  parent: piketeampreprod
  kind: 'servicemanaged'
  name: 'ServiceManaged'
  properties: {
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_securityAlertPolicies_piketeampreprod_Default 'Microsoft.Sql/servers/securityAlertPolicies@2025-02-01-preview' = {
  parent: piketeampreprod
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

resource Microsoft_Sql_servers_sqlVulnerabilityAssessments_piketeampreprod_Default 'Microsoft.Sql/servers/sqlVulnerabilityAssessments@2025-02-01-preview' = {
  parent: piketeampreprod
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource Microsoft_Sql_servers_vulnerabilityAssessments_piketeampreprod_Default 'Microsoft.Sql/servers/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: piketeampreprod
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
    storageContainerPath: null
  }
}

resource piketeampreprodblob_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: piketeampreprodblob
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

resource piketeampreprodzonar_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: piketeampreprodzonar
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

resource preprodasdw_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: preprodasdw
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

resource preprodteamaudit_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: preprodteamaudit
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

resource sqlvagwwrjswffn2qo_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sqlvagwwrjswffn2qo
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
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

resource teampreprodwebservice_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: teampreprodwebservice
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

resource Microsoft_Storage_storageAccounts_fileServices_piketeampreprodblob_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: piketeampreprodblob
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

resource Microsoft_Storage_storageAccounts_fileServices_piketeampreprodzonar_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: piketeampreprodzonar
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

resource Microsoft_Storage_storageAccounts_fileServices_preprodasdw_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: preprodasdw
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

resource Microsoft_Storage_storageAccounts_fileServices_preprodteamaudit_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: preprodteamaudit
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

resource Microsoft_Storage_storageAccounts_fileServices_sqlvagwwrjswffn2qo_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sqlvagwwrjswffn2qo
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

resource Microsoft_Storage_storageAccounts_fileServices_teampreprodwebservice_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: teampreprodwebservice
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

resource piketeampreprod_piketeampreprodasdw_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: piketeampreprod_piketeampreprodasdw
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    piketeampreprod
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_piketeampreprod_piketeampreprodasdw_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: piketeampreprod_piketeampreprodasdw
  location: 'East US 2'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    piketeampreprod
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_piketeampreprod_piketeampreprodasdw_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: piketeampreprod_piketeampreprodasdw
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    piketeampreprod
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_piketeampreprod_piketeampreprodasdw_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: piketeampreprod_piketeampreprodasdw
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    piketeampreprod
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_piketeampreprod_piketeampreprodasdw_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: piketeampreprod_piketeampreprodasdw
  name: 'Default'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    piketeampreprod
  ]
}

resource piketeampreprod_piketeampreprodasdw_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: piketeampreprod_piketeampreprodasdw
  name: 'Current'
  properties: {}
  dependsOn: [
    piketeampreprod
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_piketeampreprod_piketeampreprodasdw_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: piketeampreprod_piketeampreprodasdw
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
    piketeampreprod
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_piketeampreprod_piketeampreprodasdw_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: piketeampreprod_piketeampreprodasdw
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    piketeampreprod
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_piketeampreprod_piketeampreprodasdw_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: piketeampreprod_piketeampreprodasdw
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    piketeampreprod
  ]
}

resource piketeampreprodzonar_default_weathercsv 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeampreprodzonar_default
  name: 'weathercsv'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Container'
  }
  dependsOn: [
    piketeampreprodzonar
  ]
}

resource piketeampreprodzonar_default_zonarmileage 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeampreprodzonar_default
  name: 'zonarmileage'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Container'
  }
  dependsOn: [
    piketeampreprodzonar
  ]
}

resource piketeampreprodzonar_default_zonarpathcsv 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeampreprodzonar_default
  name: 'zonarpathcsv'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Container'
  }
  dependsOn: [
    piketeampreprodzonar
  ]
}

resource piketeampreprodzonar_default_zonarpto 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeampreprodzonar_default
  name: 'zonarpto'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Container'
  }
  dependsOn: [
    piketeampreprodzonar
  ]
}

resource preprodasdw_default_sqldbauditlogs 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: preprodasdw_default
  name: 'sqldbauditlogs'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    preprodasdw
  ]
}

resource preprodteamaudit_default_sqldbauditlogs 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: preprodteamaudit_default
  name: 'sqldbauditlogs'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    preprodteamaudit
  ]
}

resource teampreprodwebservice_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: teampreprodwebservice_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    teampreprodwebservice
  ]
}

resource teampreprodwebservice_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: teampreprodwebservice_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    teampreprodwebservice
  ]
}

resource teampreprodwebservice_default_piketeampreprodwebserviceutilitya101 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_teampreprodwebservice_default
  name: 'piketeampreprodwebserviceutilitya101'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    teampreprodwebservice
  ]
}

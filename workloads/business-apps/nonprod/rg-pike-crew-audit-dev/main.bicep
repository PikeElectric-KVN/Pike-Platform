// workloads/business-apps/nonprod/rg-pike-crew-audit-dev/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-pike-crew-audit-dev' (55eb9f42-4a67-4017-a010-8930460a44f8), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (3); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   3  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (751 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   10  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   13  app-insights-default: default smart-detection rules
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource Application_Insights_Smart_Detection 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'Application Insights Smart Detection'
  properties: {
    armRoleReceivers: [
      {
        name: 'Monitoring Contributor'
        roleId: '749f88d5-cbae-40b8-bcfc-e573ddc772fa'
        useCommonAlertSchema: true
      }
      {
        name: 'Monitoring Reader'
        roleId: '43d0d8ad-25c7-4714-9337-8ba259a9fe05'
        useCommonAlertSchema: true
      }
    ]
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: []
    enabled: true
    eventHubReceivers: []
    groupShortName: 'SmartDetect'
    itsmReceivers: []
    logicAppReceivers: []
    smsReceivers: []
    voiceReceivers: []
    webhookReceivers: []
  }
}

resource ai_pike_crew_audit_dev 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'ai-pike-crew-audit-dev'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/55eb9f42-4a67-4017-a010-8930460a44f8/resourceGroups/rg-monitoring-dev/providers/Microsoft.OperationalInsights/workspaces/law-businessapps-dev-eastus'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource la_pike_crew_audit_dev 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'la-pike-crew-audit-dev'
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

resource sql_pike_crew_audit_dev 'Microsoft.Sql/servers@2025-02-01-preview' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'v12.0'
  location: 'eastus'
  name: 'sql-pike-crew-audit-dev'
  properties: {
    administratorLogin: 'CloudSA5d398d06'
    administrators: {
      administratorType: 'ActiveDirectory'
      azureADOnlyAuthentication: false
      login: 'Azure SQL DBAs'
      principalType: 'Group'
      sid: '41cd111f-1f67-42ea-b721-930d22c23710'
      tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
    minimalTlsVersion: '1.2'
    publicNetworkAccess: 'Disabled'
    restrictOutboundNetworkAccess: 'Disabled'
    retentionDays: 7
    version: '12.0'
  }
}

resource imgpikecrewauditdev6pjtz 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'imgpikecrewauditdev6pjtz'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: true
    allowCrossTenantReplication: false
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

resource asp_pike_crew_audit_dev_6pjtzn5bhsqwa 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'app'
  location: 'East US'
  name: 'asp-pike-crew-audit-dev-6pjtzn5bhsqwa'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: false
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 1
    perSiteScaling: false
    reserved: false
    targetWorkerCount: 0
    targetWorkerSizeId: 0
    zoneRedundant: false
  }
  sku: {
    capacity: 1
    family: 'B'
    name: 'B1'
    size: 'B1'
    tier: 'Basic'
  }
}

resource sql_pike_crew_audit_dev_pe 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'sql-pike-crew-audit-dev-pe'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'sql-pike-crew-audit-dev-pe-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'sql-pike-crew-audit-dev-pe',
          'sql-pike-crew-audit-dev-pe'
        )
        name: 'sql-pike-crew-audit-dev-pe'
        properties: {
          groupIds: [
            'sqlServer'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-approved'
            status: 'Approved'
          }
          privateLinkServiceId: sql_pike_crew_audit_dev.id
        }
      }
    ]
    subnet: {
      id: '/subscriptions/55eb9f42-4a67-4017-a010-8930460a44f8/resourceGroups/rg-infrastructure-dev/providers/Microsoft.Network/virtualNetworks/vnet-businessapps-dev-eastus/subnets/data'
      resourceGroup: 'rg-infrastructure-dev'
    }
  }
}

resource sql_pike_crew_audit_dev_pe_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: sql_pike_crew_audit_dev_pe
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

resource sql_pike_crew_audit_dev_ActiveDirectory 'Microsoft.Sql/servers/administrators@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev
  name: 'ActiveDirectory'
  properties: {
    administratorType: 'ActiveDirectory'
    login: 'Azure SQL DBAs'
    sid: '41cd111f-1f67-42ea-b721-930d22c23710'
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
}

resource sql_pike_crew_audit_dev_Default 'Microsoft.Sql/servers/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource sql_pike_crew_audit_dev_CreateIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: sql_pike_crew_audit_dev
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource sql_pike_crew_audit_dev_DbParameterization 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: sql_pike_crew_audit_dev
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource sql_pike_crew_audit_dev_DefragmentIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: sql_pike_crew_audit_dev
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource sql_pike_crew_audit_dev_DropIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: sql_pike_crew_audit_dev
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource sql_pike_crew_audit_dev_ForceLastGoodPlan 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: sql_pike_crew_audit_dev
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
}

resource Microsoft_Sql_servers_auditingPolicies_sql_pike_crew_audit_dev_Default 'Microsoft.Sql/servers/auditingPolicies@2014-04-01' = {
  parent: sql_pike_crew_audit_dev
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
}

resource Microsoft_Sql_servers_auditingSettings_sql_pike_crew_audit_dev_Default 'Microsoft.Sql/servers/auditingSettings@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev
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

resource Microsoft_Sql_servers_azureADOnlyAuthentications_sql_pike_crew_audit_dev_Default 'Microsoft.Sql/servers/azureADOnlyAuthentications@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev
  name: 'Default'
  properties: {
    azureADOnlyAuthentication: false
  }
}

resource Microsoft_Sql_servers_connectionPolicies_sql_pike_crew_audit_dev_default 'Microsoft.Sql/servers/connectionPolicies@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev
  location: 'eastus'
  name: 'default'
  properties: {
    connectionType: 'Default'
  }
}

resource sql_pike_crew_audit_dev_CrewAudit 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev
  kind: 'v12.0,user,vcore,serverless'
  location: 'eastus'
  name: 'CrewAudit'
  properties: {
    autoPauseDelay: 60
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/55eb9f42-4a67-4017-a010-8930460a44f8/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_Default'
    maxSizeBytes: 34359738368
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

resource sql_pike_crew_audit_dev_master_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  name: 'sql-pike-crew-audit-dev/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_pike_crew_audit_dev
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_sql_pike_crew_audit_dev_master_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  location: 'East US'
  name: 'sql-pike-crew-audit-dev/master/Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    sql_pike_crew_audit_dev
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_sql_pike_crew_audit_dev_master_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  name: 'sql-pike-crew-audit-dev/master/Default'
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
    sql_pike_crew_audit_dev
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_sql_pike_crew_audit_dev_master_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  name: 'sql-pike-crew-audit-dev/master/Default'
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
    sql_pike_crew_audit_dev
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_sql_pike_crew_audit_dev_master_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  name: 'sql-pike-crew-audit-dev/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_pike_crew_audit_dev
  ]
}

resource sql_pike_crew_audit_dev_master_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  name: 'sql-pike-crew-audit-dev/master/Current'
  properties: {}
  dependsOn: [
    sql_pike_crew_audit_dev
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_sql_pike_crew_audit_dev_master_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  name: 'sql-pike-crew-audit-dev/master/Default'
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
    sql_pike_crew_audit_dev
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_sql_pike_crew_audit_dev_master_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  name: 'sql-pike-crew-audit-dev/master/Current'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_pike_crew_audit_dev
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_sql_pike_crew_audit_dev_master_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  name: 'sql-pike-crew-audit-dev/master/Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    sql_pike_crew_audit_dev
  ]
}

resource Microsoft_Sql_servers_devOpsAuditingSettings_sql_pike_crew_audit_dev_Default 'Microsoft.Sql/servers/devOpsAuditingSettings@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev
  name: 'Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource sql_pike_crew_audit_dev_current 'Microsoft.Sql/servers/encryptionProtector@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev
  kind: 'servicemanaged'
  name: 'current'
  properties: {
    autoRotationEnabled: false
    serverKeyName: 'ServiceManaged'
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_extendedAuditingSettings_sql_pike_crew_audit_dev_Default 'Microsoft.Sql/servers/extendedAuditingSettings@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev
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

resource sql_pike_crew_audit_dev_ServiceManaged 'Microsoft.Sql/servers/keys@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev
  kind: 'servicemanaged'
  name: 'ServiceManaged'
  properties: {
    serverKeyType: 'ServiceManaged'
  }
}

resource sql_pike_crew_audit_dev_7a3d64b4_7f93_4491_b1fc_85fbedb32921_CrewAudit_pe_a2e58146_74b7_4201_bb2e_f8821152e233 'Microsoft.Sql/servers/privateEndpointConnections@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev
  name: '7a3d64b4-7f93-4491-b1fc-85fbedb32921.CrewAudit-pe-a2e58146-74b7-4201-bb2e-f8821152e233'
  properties: {
    privateEndpoint: {
      id: '/subscriptions/f06d3ce5-64bb-4f92-ac39-4f984be50fe9/resourceGroups/vnet-f06d3ce5-NorthCentralUS-15-rg/providers/Microsoft.Network/privateEndpoints/7a3d64b4-7f93-4491-b1fc-85fbedb32921.CrewAudit-pe'
      resourceGroup: 'vnet-f06d3ce5-NorthCentralUS-15-rg'
    }
    privateLinkServiceConnectionState: {
      description: null
      status: 'Approved'
    }
  }
}

resource sql_pike_crew_audit_dev_df_pike_dba_ep_adf_crew_audit_dev_8b2548af_b0f1_4527_8aa2_b0bc10bf8461 'Microsoft.Sql/servers/privateEndpointConnections@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev
  name: 'df-pike-dba.ep-adf-crew-audit-dev-8b2548af-b0f1-4527-8aa2-b0bc10bf8461'
  properties: {
    privateEndpoint: {
      id: '/subscriptions/769b6f23-efdb-4209-b6af-6a37f2658a70/resourceGroups/vnet-769b6f23-eastus-56-rg/providers/Microsoft.Network/privateEndpoints/df-pike-dba.ep-adf-crew-audit-dev'
      resourceGroup: 'vnet-769b6f23-eastus-56-rg'
    }
    privateLinkServiceConnectionState: {
      description: null
      status: 'Approved'
    }
  }
}

resource Microsoft_Sql_servers_securityAlertPolicies_sql_pike_crew_audit_dev_Default 'Microsoft.Sql/servers/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev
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

resource Microsoft_Sql_servers_sqlVulnerabilityAssessments_sql_pike_crew_audit_dev_Default 'Microsoft.Sql/servers/sqlVulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource Microsoft_Sql_servers_vulnerabilityAssessments_sql_pike_crew_audit_dev_Default 'Microsoft.Sql/servers/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
    storageContainerPath: null
  }
}

resource imgpikecrewauditdev6pjtz_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: imgpikecrewauditdev6pjtz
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

resource Microsoft_Storage_storageAccounts_fileServices_imgpikecrewauditdev6pjtz_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: imgpikecrewauditdev6pjtz
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource pike_crew_audit_dev 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'app'
  location: 'East US'
  name: 'pike-crew-audit-dev'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: '029D28FC695968E187AC9625116D04506ABFCBA7638CEA42EF99B11EA894CF49'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'pike-crew-audit-dev.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'pike-crew-audit-dev.scm.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: true
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      backupRestoreTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: asp_pike_crew_audit_dev_6pjtzn5bhsqwa.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: true
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
    virtualNetworkSubnetId: '/subscriptions/55eb9f42-4a67-4017-a010-8930460a44f8/resourceGroups/rg-infrastructure-dev/providers/Microsoft.Network/virtualNetworks/vnet-businessapps-dev-eastus/subnets/app'
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/55eb9f42-4a67-4017-a010-8930460a44f8/resourceGroups/rg-pike-crew-audit-dev/providers/microsoft.insights/components/ai-pike-crew-audit-dev'
  }
}

resource pike_crew_audit_dev_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: pike_crew_audit_dev
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/55eb9f42-4a67-4017-a010-8930460a44f8/resourceGroups/rg-pike-crew-audit-dev/providers/microsoft.insights/components/ai-pike-crew-audit-dev'
  }
}

resource pike_crew_audit_dev_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: pike_crew_audit_dev
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/55eb9f42-4a67-4017-a010-8930460a44f8/resourceGroups/rg-pike-crew-audit-dev/providers/microsoft.insights/components/ai-pike-crew-audit-dev'
  }
}

resource pike_crew_audit_dev_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: pike_crew_audit_dev
  location: 'East US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: true
    autoHealEnabled: false
    azureStorageAccounts: {}
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
      'hostingstart.html'
    ]
    detailedErrorLoggingEnabled: false
    elasticWebAppScaleLimit: 0
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'FtpsOnly'
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: false
    http20ProxyFlag: 0
    httpLoggingEnabled: false
    ipSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    managedServiceIdentityId: 29494
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v8.0'
    numberOfWorkers: 1
    phpVersion: '5.6'
    preWarmedInstanceCount: 0
    publishingUsername: '$pike-crew-audit-dev'
    remoteDebuggingEnabled: false
    requestTracingEnabled: false
    scmIpSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    scmIpSecurityRestrictionsUseMain: false
    scmMinTlsVersion: '1.2'
    scmType: 'None'
    use32BitWorkerProcess: false
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: true
        virtualPath: '/'
      }
    ]
    vnetName: 'd9b42caf-86f2-4346-9bb4-7ed8d63a35ba_app'
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/55eb9f42-4a67-4017-a010-8930460a44f8/resourceGroups/rg-pike-crew-audit-dev/providers/microsoft.insights/components/ai-pike-crew-audit-dev'
  }
}

resource pike_crew_audit_dev_pike_crew_audit_dev_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: pike_crew_audit_dev
  location: 'East US'
  name: 'pike-crew-audit-dev.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'pike-crew-audit-dev'
  }
}

resource pike_crew_audit_dev_d9b42caf_86f2_4346_9bb4_7ed8d63a35ba_app 'Microsoft.Web/sites/virtualNetworkConnections@2024-11-01' = {
  parent: pike_crew_audit_dev
  location: 'East US'
  name: 'd9b42caf-86f2-4346-9bb4-7ed8d63a35ba_app'
  properties: {
    isSwift: true
    vnetResourceId: '/subscriptions/55eb9f42-4a67-4017-a010-8930460a44f8/resourceGroups/rg-infrastructure-dev/providers/Microsoft.Network/virtualNetworks/vnet-businessapps-dev-eastus/subnets/app'
  }
}

resource sql_pike_crew_audit_dev_CrewAudit_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev_CrewAudit
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_pike_crew_audit_dev
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_sql_pike_crew_audit_dev_CrewAudit_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: sql_pike_crew_audit_dev_CrewAudit
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    sql_pike_crew_audit_dev
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_sql_pike_crew_audit_dev_CrewAudit_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev_CrewAudit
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
    sql_pike_crew_audit_dev
  ]
}

resource Microsoft_Sql_servers_databases_backupLongTermRetentionPolicies_sql_pike_crew_audit_dev_CrewAudit_default 'Microsoft.Sql/servers/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev_CrewAudit
  name: 'default'
  properties: {
    monthlyRetention: 'PT0S'
    timeBasedImmutability: 'Disabled'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_pike_crew_audit_dev
  ]
}

resource Microsoft_Sql_servers_databases_backupShortTermRetentionPolicies_sql_pike_crew_audit_dev_CrewAudit_default 'Microsoft.Sql/servers/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev_CrewAudit
  name: 'default'
  properties: {
    diffBackupIntervalInHours: 12
    retentionDays: 7
  }
  dependsOn: [
    sql_pike_crew_audit_dev
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_sql_pike_crew_audit_dev_CrewAudit_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev_CrewAudit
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
    sql_pike_crew_audit_dev
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_sql_pike_crew_audit_dev_CrewAudit_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev_CrewAudit
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_pike_crew_audit_dev
  ]
}

resource sql_pike_crew_audit_dev_CrewAudit_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev_CrewAudit
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_pike_crew_audit_dev
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_sql_pike_crew_audit_dev_CrewAudit_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev_CrewAudit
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
    sql_pike_crew_audit_dev
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_sql_pike_crew_audit_dev_CrewAudit_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev_CrewAudit
  name: 'Current'
  properties: {
    scanState: 'Complete'
    state: 'Enabled'
  }
  dependsOn: [
    sql_pike_crew_audit_dev
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_sql_pike_crew_audit_dev_CrewAudit_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev_CrewAudit
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    sql_pike_crew_audit_dev
  ]
}

resource sql_pike_crew_audit_dev_sql_pike_crew_audit_dev_pe_c4404a18_a63e_4533_8f72_327eb4430d1b 'Microsoft.Sql/servers/privateEndpointConnections@2025-02-01-preview' = {
  parent: sql_pike_crew_audit_dev
  name: 'sql-pike-crew-audit-dev-pe-c4404a18-a63e-4533-8f72-327eb4430d1b'
  properties: {
    privateEndpoint: {
      id: sql_pike_crew_audit_dev_pe.id
    }
    privateLinkServiceConnectionState: {
      description: 'Auto-approved'
      status: 'Approved'
    }
  }
}

resource imgpikecrewauditdev6pjtz_default_audits 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: imgpikecrewauditdev6pjtz_default
  name: 'audits'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Blob'
  }
  dependsOn: [
    imgpikecrewauditdev6pjtz
  ]
}

resource imgpikecrewauditdev6pjtz_default_images 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: imgpikecrewauditdev6pjtz_default
  name: 'images'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Blob'
  }
  dependsOn: [
    imgpikecrewauditdev6pjtz
  ]
}

resource imgpikecrewauditdev6pjtz_default_thumbnails 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: imgpikecrewauditdev6pjtz_default
  name: 'thumbnails'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Blob'
  }
  dependsOn: [
    imgpikecrewauditdev6pjtz
  ]
}

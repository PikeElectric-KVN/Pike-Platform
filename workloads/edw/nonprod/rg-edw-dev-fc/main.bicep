// workloads/edw/nonprod/rg-edw-dev-fc/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-edw-dev-fc' (f8220797-80f4-49f2-8d85-092193eee049), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (13 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   3  app-artifact: functions are deployed by the app's own pipeline
//   10  app-deployment-history: a record of a past deploy (Kudu), not configuration

resource edw_sql_sl_dev 'Microsoft.Sql/servers@2025-02-01-preview' = {
  kind: 'v12.0'
  location: 'eastus'
  name: 'edw-sql-sl-dev'
  properties: {
    administratorLogin: 'CloudSAac8227a0'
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

resource ASP_vNetDevTestEDW 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'app'
  location: 'East US'
  name: 'ASP-vNetDevTestEDW'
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

resource ASP_vNetDevTestEDW_b12d 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'elastic'
  location: 'East US'
  name: 'ASP-vNetDevTestEDW-b12d'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: true
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 20
    perSiteScaling: false
    reserved: true
    targetWorkerCount: 0
    targetWorkerSizeId: 0
    zoneRedundant: false
  }
  sku: {
    capacity: 1
    family: 'EP'
    name: 'EP1'
    size: 'EP1'
    tier: 'ElasticPremium'
  }
}

resource edw_sql_sl_dev_ActiveDirectory 'Microsoft.Sql/servers/administrators@2025-02-01-preview' = {
  parent: edw_sql_sl_dev
  name: 'ActiveDirectory'
  properties: {
    administratorType: 'ActiveDirectory'
    login: 'Azure SQL DBAs'
    sid: '41cd111f-1f67-42ea-b721-930d22c23710'
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
}

resource edw_sql_sl_dev_Default 'Microsoft.Sql/servers/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource edw_sql_sl_dev_CreateIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: edw_sql_sl_dev
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource edw_sql_sl_dev_DbParameterization 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: edw_sql_sl_dev
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource edw_sql_sl_dev_DefragmentIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: edw_sql_sl_dev
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource edw_sql_sl_dev_DropIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: edw_sql_sl_dev
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource edw_sql_sl_dev_ForceLastGoodPlan 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: edw_sql_sl_dev
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
}

resource Microsoft_Sql_servers_auditingPolicies_edw_sql_sl_dev_Default 'Microsoft.Sql/servers/auditingPolicies@2014-04-01' = {
  parent: edw_sql_sl_dev
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
}

resource Microsoft_Sql_servers_auditingSettings_edw_sql_sl_dev_Default 'Microsoft.Sql/servers/auditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_dev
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

resource Microsoft_Sql_servers_azureADOnlyAuthentications_edw_sql_sl_dev_Default 'Microsoft.Sql/servers/azureADOnlyAuthentications@2025-02-01-preview' = {
  parent: edw_sql_sl_dev
  name: 'Default'
  properties: {
    azureADOnlyAuthentication: true
  }
}

resource Microsoft_Sql_servers_connectionPolicies_edw_sql_sl_dev_default 'Microsoft.Sql/servers/connectionPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_dev
  location: 'eastus'
  name: 'default'
  properties: {
    connectionType: 'Default'
  }
}

resource edw_sql_sl_dev_fleetwave 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: edw_sql_sl_dev
  kind: 'v12.0,user,vcore,serverless'
  location: 'eastus'
  name: 'fleetwave'
  properties: {
    autoPauseDelay: 60
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/f8220797-80f4-49f2-8d85-092193eee049/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_Default'
    maxSizeBytes: 128849018880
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

resource edw_sql_sl_dev_pikeengineering 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: edw_sql_sl_dev
  kind: 'v12.0,user,vcore,serverless'
  location: 'eastus'
  name: 'pikeengineering'
  properties: {
    autoPauseDelay: 60
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/f8220797-80f4-49f2-8d85-092193eee049/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_Default'
    maxSizeBytes: 161061273600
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

resource edw_sql_sl_dev_master_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  name: 'edw-sql-sl-dev/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_edw_sql_sl_dev_master_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  location: 'East US'
  name: 'edw-sql-sl-dev/master/Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_edw_sql_sl_dev_master_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  name: 'edw-sql-sl-dev/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_edw_sql_sl_dev_master_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  name: 'edw-sql-sl-dev/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_edw_sql_sl_dev_master_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  name: 'edw-sql-sl-dev/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource edw_sql_sl_dev_master_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  name: 'edw-sql-sl-dev/master/Current'
  properties: {}
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_edw_sql_sl_dev_master_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  name: 'edw-sql-sl-dev/master/Default'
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
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_edw_sql_sl_dev_master_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  name: 'edw-sql-sl-dev/master/Current'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_edw_sql_sl_dev_master_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  name: 'edw-sql-sl-dev/master/Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_devOpsAuditingSettings_edw_sql_sl_dev_Default 'Microsoft.Sql/servers/devOpsAuditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_dev
  name: 'Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource edw_sql_sl_dev_current 'Microsoft.Sql/servers/encryptionProtector@2025-02-01-preview' = {
  parent: edw_sql_sl_dev
  kind: 'servicemanaged'
  name: 'current'
  properties: {
    autoRotationEnabled: false
    serverKeyName: 'ServiceManaged'
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_extendedAuditingSettings_edw_sql_sl_dev_Default 'Microsoft.Sql/servers/extendedAuditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_dev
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

resource edw_sql_sl_dev_AllowAllWindowsAzureIps 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: edw_sql_sl_dev
  name: 'AllowAllWindowsAzureIps'
  properties: {
    endIpAddress: '0.0.0.0'
    startIpAddress: '0.0.0.0'
  }
}

resource edw_sql_sl_dev_ServiceManaged 'Microsoft.Sql/servers/keys@2025-02-01-preview' = {
  parent: edw_sql_sl_dev
  kind: 'servicemanaged'
  name: 'ServiceManaged'
  properties: {
    serverKeyType: 'ServiceManaged'
  }
}

resource edw_sql_sl_dev_edw_sql_sl_dev_pe_a8511cf5_513a_4dd1_95f1_273c395a6982 'Microsoft.Sql/servers/privateEndpointConnections@2025-02-01-preview' = {
  parent: edw_sql_sl_dev
  name: 'edw-sql-sl-dev-pe-a8511cf5-513a-4dd1-95f1-273c395a6982'
  properties: {
    privateEndpoint: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.Network/privateEndpoints/edw-sql-sl-dev-pe'
      resourceGroup: 'vNet-DevTest-EDW'
    }
    privateLinkServiceConnectionState: {
      description: 'Auto-approved'
      status: 'Approved'
    }
  }
}

resource Microsoft_Sql_servers_securityAlertPolicies_edw_sql_sl_dev_Default 'Microsoft.Sql/servers/securityAlertPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_dev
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

resource Microsoft_Sql_servers_sqlVulnerabilityAssessments_edw_sql_sl_dev_Default 'Microsoft.Sql/servers/sqlVulnerabilityAssessments@2025-02-01-preview' = {
  parent: edw_sql_sl_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource Microsoft_Sql_servers_vulnerabilityAssessments_edw_sql_sl_dev_Default 'Microsoft.Sql/servers/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: edw_sql_sl_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
    storageContainerPath: null
  }
}

resource app_ar_notes_dev 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'app'
  location: 'East US'
  name: 'app-ar-notes-dev'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: 'CF2A457B5D70D4DD7A9C705EE2742D17806AF902FBEB6218E1EF0EEFBEC10442'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'app-ar-notes-dev.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'app-ar-notes-dev.scm.azurewebsites.net'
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
    serverFarmId: ASP_vNetDevTestEDW.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/microsoft.insights/components/app-ar-notes-dev'
  }
}

resource fn_edw_syn_dev_001 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'fn-edw-syn-dev-001'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: 'CF2A457B5D70D4DD7A9C705EE2742D17806AF902FBEB6218E1EF0EEFBEC10442'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'fn-edw-syn-dev-001.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'fn-edw-syn-dev-001.scm.azurewebsites.net'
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
    reserved: true
    scmSiteAlsoStopped: false
    serverFarmId: ASP_vNetDevTestEDW_b12d.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      linuxFxVersion: 'PYTHON|3.12'
      minimumElasticInstanceCount: 1
      numberOfWorkers: 1
    }
    sshEnabled: true
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/microsoft.insights/components/fn-edw-syn-dev-001'
  }
}

resource app_ar_notes_dev_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: app_ar_notes_dev
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/microsoft.insights/components/app-ar-notes-dev'
  }
}

resource app_ar_notes_dev_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: app_ar_notes_dev
  location: 'East US'
  name: 'scm'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/microsoft.insights/components/app-ar-notes-dev'
  }
}

resource fn_edw_syn_dev_001_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: fn_edw_syn_dev_001
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/microsoft.insights/components/fn-edw-syn-dev-001'
  }
}

resource fn_edw_syn_dev_001_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: fn_edw_syn_dev_001
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/microsoft.insights/components/fn-edw-syn-dev-001'
  }
}

resource app_ar_notes_dev_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: app_ar_notes_dev
  location: 'East US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    autoHealEnabled: false
    azureStorageAccounts: {}
    cors: {
      allowedOrigins: [
        'http://localhost:5152'
        'https://login.windows.net'
      ]
      supportCredentials: false
    }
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
    managedServiceIdentityId: 65177
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publicNetworkAccess: 'Enabled'
    publishingUsername: 'REDACTED'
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
    use32BitWorkerProcess: true
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: false
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/microsoft.insights/components/app-ar-notes-dev'
  }
}

resource fn_edw_syn_dev_001_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: fn_edw_syn_dev_001
  location: 'East US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    autoHealEnabled: false
    azureStorageAccounts: {}
    cors: {
      allowedOrigins: [
        'https://portal.azure.com'
      ]
      supportCredentials: false
    }
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
    ]
    detailedErrorLoggingEnabled: false
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'FtpsOnly'
    functionAppScaleLimit: 0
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
    linuxFxVersion: 'PYTHON|3.12'
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    managedServiceIdentityId: 22984
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 1
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 1
    publicNetworkAccess: 'Enabled'
    publishingUsername: '$fn-edw-syn-dev-001'
    remoteDebuggingEnabled: false
    remoteDebuggingVersion: 'VS2022'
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
    scmType: 'GitHubAction'
    use32BitWorkerProcess: false
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: false
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/microsoft.insights/components/fn-edw-syn-dev-001'
  }
}

resource app_ar_notes_dev_app_ar_notes_dev_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: app_ar_notes_dev
  location: 'East US'
  name: 'app-ar-notes-dev.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'app-ar-notes-dev'
  }
}

resource fn_edw_syn_dev_001_fn_edw_syn_dev_001_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: fn_edw_syn_dev_001
  location: 'East US'
  name: 'fn-edw-syn-dev-001.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'fn-edw-syn-dev-001'
  }
}

resource edw_sql_sl_dev_fleetwave_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_fleetwave
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource edw_sql_sl_dev_pikeengineering_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_pikeengineering
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_edw_sql_sl_dev_fleetwave_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: edw_sql_sl_dev_fleetwave
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_edw_sql_sl_dev_pikeengineering_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: edw_sql_sl_dev_pikeengineering
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_edw_sql_sl_dev_fleetwave_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_fleetwave
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_edw_sql_sl_dev_pikeengineering_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_pikeengineering
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_backupLongTermRetentionPolicies_edw_sql_sl_dev_fleetwave_default 'Microsoft.Sql/servers/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_fleetwave
  name: 'default'
  properties: {
    monthlyRetention: 'PT0S'
    timeBasedImmutability: 'Disabled'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_backupLongTermRetentionPolicies_edw_sql_sl_dev_pikeengineering_default 'Microsoft.Sql/servers/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_pikeengineering
  name: 'default'
  properties: {
    monthlyRetention: 'PT0S'
    timeBasedImmutability: 'Disabled'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_backupShortTermRetentionPolicies_edw_sql_sl_dev_fleetwave_default 'Microsoft.Sql/servers/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_fleetwave
  name: 'default'
  properties: {
    diffBackupIntervalInHours: 12
    retentionDays: 7
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_backupShortTermRetentionPolicies_edw_sql_sl_dev_pikeengineering_default 'Microsoft.Sql/servers/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_pikeengineering
  name: 'default'
  properties: {
    diffBackupIntervalInHours: 12
    retentionDays: 7
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_edw_sql_sl_dev_fleetwave_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_fleetwave
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_edw_sql_sl_dev_pikeengineering_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_pikeengineering
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_edw_sql_sl_dev_fleetwave_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_fleetwave
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_edw_sql_sl_dev_pikeengineering_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_pikeengineering
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource edw_sql_sl_dev_fleetwave_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_fleetwave
  name: 'Current'
  properties: {}
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource edw_sql_sl_dev_pikeengineering_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_pikeengineering
  name: 'Current'
  properties: {}
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_edw_sql_sl_dev_fleetwave_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_fleetwave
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
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_edw_sql_sl_dev_pikeengineering_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_pikeengineering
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
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_edw_sql_sl_dev_fleetwave_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_fleetwave
  name: 'Current'
  properties: {
    scanState: 'Complete'
    state: 'Enabled'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_edw_sql_sl_dev_pikeengineering_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_pikeengineering
  name: 'Current'
  properties: {
    scanState: 'Complete'
    state: 'Enabled'
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_edw_sql_sl_dev_fleetwave_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_fleetwave
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_edw_sql_sl_dev_pikeengineering_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: edw_sql_sl_dev_pikeengineering
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    edw_sql_sl_dev
  ]
}

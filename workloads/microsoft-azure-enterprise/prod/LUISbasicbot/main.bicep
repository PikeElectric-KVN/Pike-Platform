// workloads/microsoft-azure-enterprise/prod/LUISbasicbot/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'LUISbasicbot' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (2); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  microsoft.insights/actionGroups properties.logicAppReceivers
//   1  microsoft.insights/actionGroups properties.webhookReceivers
//
// Curated out of the export (26 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   26  app-insights-default: default smart-detection rules

resource Application_Insights_Smart_Detection 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'Application Insights Smart Detection'
  properties: {
    armRoleReceivers: [
      {
        name: 'Monitoring Contributor'
        roleId: '749f88d5-cbae-40b8-bcfc-e573ddc772fa'
        useCommonAlertSchema: false
      }
      {
        name: 'Monitoring Reader'
        roleId: '43d0d8ad-25c7-4714-9337-8ba259a9fe05'
        useCommonAlertSchema: false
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
    smsReceivers: []
    voiceReceivers: []
  }
}

resource LUISbasicbotiezo7p 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'southcentralus'
  name: 'LUISbasicbotiezo7p'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'Disabled'
    RetentionInDays: 90
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/LUISbasicbot/providers/Microsoft.Web/sites/LUISbasicbot': 'Resource'
  }
}

resource SchoolD 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'centralus'
  name: 'SchoolD'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaWebAppExtensionCreate'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/ai_schoold_c5595219-a6c5-47c3-814e-c15c4079e375_managed/providers/Microsoft.OperationalInsights/workspaces/managed-SchoolD-ws'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource schoolsddbserver 'Microsoft.Sql/servers@2025-02-01-preview' = {
  kind: 'v12.0'
  location: 'centralus'
  name: 'schoolsddbserver'
  properties: {
    administratorLogin: 'Shaiks'
    minimalTlsVersion: '1.2'
    publicNetworkAccess: 'Enabled'
    restrictOutboundNetworkAccess: 'Disabled'
    retentionDays: 7
    version: '12.0'
  }
}

resource ASP_LUISbasicbot_8964 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'app'
  location: 'Central US'
  name: 'ASP-LUISbasicbot-8964'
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
    family: 'Pv2'
    name: 'P1v2'
    size: 'P1v2'
    tier: 'PremiumV2'
  }
}

resource EmpInfoPike 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'api'
  location: 'South Central US'
  name: 'EmpInfoPike'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: 'CE6E3171CF895029701B30D8A1D260EEF430B1DC4C90F4766DFF785D6DE1BCBC'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'empinfopike.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'empinfopike.scm.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: false
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeBot'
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
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeBot': 'empty'
  }
}

resource failure_anomalies_schoold 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - schoold'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/luisbasicbot/providers/microsoft.insights/actiongroups/application%20insights%20smart%20detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      SchoolD.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource schoolsddbserver_Default 'Microsoft.Sql/servers/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: schoolsddbserver
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource schoolsddbserver_CreateIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: schoolsddbserver
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource schoolsddbserver_DbParameterization 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: schoolsddbserver
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource schoolsddbserver_DefragmentIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: schoolsddbserver
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource schoolsddbserver_DropIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: schoolsddbserver
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource schoolsddbserver_ForceLastGoodPlan 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: schoolsddbserver
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
}

resource Microsoft_Sql_servers_auditingPolicies_schoolsddbserver_Default 'Microsoft.Sql/servers/auditingPolicies@2014-04-01' = {
  parent: schoolsddbserver
  location: 'Central US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
}

resource Microsoft_Sql_servers_auditingSettings_schoolsddbserver_Default 'Microsoft.Sql/servers/auditingSettings@2025-02-01-preview' = {
  parent: schoolsddbserver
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

resource Microsoft_Sql_servers_connectionPolicies_schoolsddbserver_default 'Microsoft.Sql/servers/connectionPolicies@2025-02-01-preview' = {
  parent: schoolsddbserver
  location: 'centralus'
  name: 'default'
  properties: {
    connectionType: 'Default'
  }
}

resource schoolsddbserver_SchoolsD_db 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: schoolsddbserver
  kind: 'v12.0,user'
  location: 'centralus'
  name: 'SchoolsD_db'
  properties: {
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_Default'
    maxSizeBytes: 1073741824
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

resource schoolsddbserver_master_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  name: 'schoolsddbserver/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    schoolsddbserver
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_schoolsddbserver_master_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  location: 'Central US'
  name: 'schoolsddbserver/master/Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    schoolsddbserver
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_schoolsddbserver_master_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  name: 'schoolsddbserver/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    schoolsddbserver
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_schoolsddbserver_master_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  name: 'schoolsddbserver/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    schoolsddbserver
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_schoolsddbserver_master_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  name: 'schoolsddbserver/master/Default'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    schoolsddbserver
  ]
}

resource schoolsddbserver_master_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  name: 'schoolsddbserver/master/Current'
  properties: {}
  dependsOn: [
    schoolsddbserver
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_schoolsddbserver_master_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  name: 'schoolsddbserver/master/Default'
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
    schoolsddbserver
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_schoolsddbserver_master_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  name: 'schoolsddbserver/master/Current'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    schoolsddbserver
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_schoolsddbserver_master_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  name: 'schoolsddbserver/master/Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    schoolsddbserver
  ]
}

resource Microsoft_Sql_servers_devOpsAuditingSettings_schoolsddbserver_Default 'Microsoft.Sql/servers/devOpsAuditingSettings@2025-02-01-preview' = {
  parent: schoolsddbserver
  name: 'Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource schoolsddbserver_current 'Microsoft.Sql/servers/encryptionProtector@2025-02-01-preview' = {
  parent: schoolsddbserver
  kind: 'servicemanaged'
  name: 'current'
  properties: {
    autoRotationEnabled: false
    serverKeyName: 'ServiceManaged'
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_extendedAuditingSettings_schoolsddbserver_Default 'Microsoft.Sql/servers/extendedAuditingSettings@2025-02-01-preview' = {
  parent: schoolsddbserver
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

resource schoolsddbserver_AllowAllWindowsAzureIps 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: schoolsddbserver
  name: 'AllowAllWindowsAzureIps'
  properties: {
    endIpAddress: '0.0.0.0'
    startIpAddress: '0.0.0.0'
  }
}

resource schoolsddbserver_ClientIPAddress_2019_06_21_04_16_44 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: schoolsddbserver
  name: 'ClientIPAddress_2019-06-21_04:16:44'
  properties: {
    endIpAddress: '183.82.214.196'
    startIpAddress: '183.82.214.196'
  }
}

resource schoolsddbserver_ssdf 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: schoolsddbserver
  name: 'ssdf'
  properties: {
    endIpAddress: '157.44.241.103'
    startIpAddress: '157.44.241.103'
  }
}

resource schoolsddbserver_ServiceManaged 'Microsoft.Sql/servers/keys@2025-02-01-preview' = {
  parent: schoolsddbserver
  kind: 'servicemanaged'
  name: 'ServiceManaged'
  properties: {
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_securityAlertPolicies_schoolsddbserver_Default 'Microsoft.Sql/servers/securityAlertPolicies@2025-02-01-preview' = {
  parent: schoolsddbserver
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

resource Microsoft_Sql_servers_sqlVulnerabilityAssessments_schoolsddbserver_Default 'Microsoft.Sql/servers/sqlVulnerabilityAssessments@2025-02-01-preview' = {
  parent: schoolsddbserver
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource Microsoft_Sql_servers_vulnerabilityAssessments_schoolsddbserver_Default 'Microsoft.Sql/servers/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: schoolsddbserver
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
    storageContainerPath: null
  }
}

resource Microsoft_Web_sites_SchoolD 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'app'
  location: 'Central US'
  name: 'SchoolD'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: 'CE6E3171CF895029701B30D8A1D260EEF430B1DC4C90F4766DFF785D6DE1BCBC'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'schoold.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'schoold.scm.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: false
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: ASP_LUISbasicbot_8964.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: true
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=aa816f0b-0a02-4c71-8c25-f471166741ff;IngestionEndpoint=https://centralus-3.in.applicationinsights.azure.com/;LiveEndpoint=https://centralus.livediagnostics.monitor.azure.com/;ApplicationId=c5595219-a6c5-47c3-814e-c15c4079e375'
    'hidden-link: /app-insights-instrumentation-key': 'aa816f0b-0a02-4c71-8c25-f471166741ff'
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/LUISbasicbot/providers/microsoft.insights/components/SchoolD'
  }
}

resource SchoolsD 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'app'
  location: 'Central US'
  name: 'SchoolsD'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: 'CE6E3171CF895029701B30D8A1D260EEF430B1DC4C90F4766DFF785D6DE1BCBC'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'schoolsd.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'schoolsd.scm.azurewebsites.net'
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
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: ASP_LUISbasicbot_8964.id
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
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/LUISbasicbot/providers/Microsoft.Web/serverfarms/ASP-LUISbasicbot-8964': 'empty'
  }
}

resource EmpInfoPike_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: EmpInfoPike
  location: 'South Central US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeBot': 'empty'
  }
}

resource EmpInfoPike_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: EmpInfoPike
  location: 'South Central US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeBot': 'empty'
  }
}

resource SchoolD_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_SchoolD
  location: 'Central US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=aa816f0b-0a02-4c71-8c25-f471166741ff;IngestionEndpoint=https://centralus-3.in.applicationinsights.azure.com/;LiveEndpoint=https://centralus.livediagnostics.monitor.azure.com/;ApplicationId=c5595219-a6c5-47c3-814e-c15c4079e375'
    'hidden-link: /app-insights-instrumentation-key': 'aa816f0b-0a02-4c71-8c25-f471166741ff'
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/LUISbasicbot/providers/microsoft.insights/components/SchoolD'
  }
}

resource SchoolD_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_SchoolD
  location: 'Central US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=aa816f0b-0a02-4c71-8c25-f471166741ff;IngestionEndpoint=https://centralus-3.in.applicationinsights.azure.com/;LiveEndpoint=https://centralus.livediagnostics.monitor.azure.com/;ApplicationId=c5595219-a6c5-47c3-814e-c15c4079e375'
    'hidden-link: /app-insights-instrumentation-key': 'aa816f0b-0a02-4c71-8c25-f471166741ff'
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/LUISbasicbot/providers/microsoft.insights/components/SchoolD'
  }
}

resource SchoolsD_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: SchoolsD
  location: 'Central US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/LUISbasicbot/providers/Microsoft.Web/serverfarms/ASP-LUISbasicbot-8964': 'empty'
  }
}

resource SchoolsD_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: SchoolsD
  location: 'Central US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/LUISbasicbot/providers/Microsoft.Web/serverfarms/ASP-LUISbasicbot-8964': 'empty'
  }
}

resource EmpInfoPike_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: EmpInfoPike
  location: 'South Central US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    apiDefinition: {
      url: 'https://empinfopike.azurewebsites.net/swagger/docs/v1'
    }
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
    ftpsState: 'AllAllowed'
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
    minTlsVersion: '1.0'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    phpVersion: '5.6'
    preWarmedInstanceCount: 0
    publishingUsername: '$EmpInfoPike'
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
    scmMinTlsVersion: '1.0'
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
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeBot': 'empty'
  }
}

resource SchoolD_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_SchoolD
  location: 'Central US'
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
    ftpsState: 'AllAllowed'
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
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    phpVersion: '5.6'
    preWarmedInstanceCount: 0
    publishingUsername: '$SchoolD'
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
    scmMinTlsVersion: '1.0'
    scmType: 'None'
    use32BitWorkerProcess: true
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: true
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=aa816f0b-0a02-4c71-8c25-f471166741ff;IngestionEndpoint=https://centralus-3.in.applicationinsights.azure.com/;LiveEndpoint=https://centralus.livediagnostics.monitor.azure.com/;ApplicationId=c5595219-a6c5-47c3-814e-c15c4079e375'
    'hidden-link: /app-insights-instrumentation-key': 'aa816f0b-0a02-4c71-8c25-f471166741ff'
    'hidden-link: /app-insights-resource-id': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/LUISbasicbot/providers/microsoft.insights/components/SchoolD'
  }
}

resource SchoolsD_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: SchoolsD
  location: 'Central US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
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
    ftpsState: 'AllAllowed'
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
    managedServiceIdentityId: 21403
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    phpVersion: '5.6'
    preWarmedInstanceCount: 0
    publishingUsername: '$SchoolsD'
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
    scmMinTlsVersion: '1.0'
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
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/LUISbasicbot/providers/Microsoft.Web/serverfarms/ASP-LUISbasicbot-8964': 'empty'
  }
}

resource EmpInfoPike_empinfopike_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: EmpInfoPike
  location: 'South Central US'
  name: 'empinfopike.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'EmpInfoPike'
  }
}

resource SchoolD_schoold_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_SchoolD
  location: 'Central US'
  name: 'schoold.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'SchoolD'
  }
}

resource SchoolsD_schoolsd_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: SchoolsD
  location: 'Central US'
  name: 'schoolsd.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'SchoolsD'
  }
}

resource schoolsddbserver_SchoolsD_db_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: schoolsddbserver_SchoolsD_db
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    schoolsddbserver
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_schoolsddbserver_SchoolsD_db_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: schoolsddbserver_SchoolsD_db
  location: 'Central US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    schoolsddbserver
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_schoolsddbserver_SchoolsD_db_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: schoolsddbserver_SchoolsD_db
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    schoolsddbserver
  ]
}

resource Microsoft_Sql_servers_databases_backupLongTermRetentionPolicies_schoolsddbserver_SchoolsD_db_default 'Microsoft.Sql/servers/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: schoolsddbserver_SchoolsD_db
  name: 'default'
  properties: {
    monthlyRetention: 'PT0S'
    timeBasedImmutability: 'Disabled'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    schoolsddbserver
  ]
}

resource Microsoft_Sql_servers_databases_backupShortTermRetentionPolicies_schoolsddbserver_SchoolsD_db_default 'Microsoft.Sql/servers/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: schoolsddbserver_SchoolsD_db
  name: 'default'
  properties: {
    diffBackupIntervalInHours: 12
    retentionDays: 35
  }
  dependsOn: [
    schoolsddbserver
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_schoolsddbserver_SchoolsD_db_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: schoolsddbserver_SchoolsD_db
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    schoolsddbserver
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_schoolsddbserver_SchoolsD_db_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: schoolsddbserver_SchoolsD_db
  name: 'Default'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    schoolsddbserver
  ]
}

resource schoolsddbserver_SchoolsD_db_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: schoolsddbserver_SchoolsD_db
  name: 'Current'
  properties: {}
  dependsOn: [
    schoolsddbserver
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_schoolsddbserver_SchoolsD_db_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: schoolsddbserver_SchoolsD_db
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
    schoolsddbserver
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_schoolsddbserver_SchoolsD_db_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: schoolsddbserver_SchoolsD_db
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    schoolsddbserver
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_schoolsddbserver_SchoolsD_db_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: schoolsddbserver_SchoolsD_db
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    schoolsddbserver
  ]
}

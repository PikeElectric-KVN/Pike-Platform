// workloads/electriccode/prod/MARC-UAT/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'MARC-UAT' (7e8ce1e2-5b16-4b88-b2b4-b81f7712ee5f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (14 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   3  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   3  key-vault-key: key material is generated in the vault and can't be expressed in code (the export omits kty and keyOps, so the template wouldn't even round-trip), and declaring a key resource creates a new key version rather than describing the existing one
//   8  secret: secrets never belong in code; values are managed outside Git

resource marc_service_uat_fd_policy 'Microsoft.Cdn/profiles@2025-12-01' = {
  kind: 'frontdoor'
  location: 'Global'
  name: 'marc-service-uat-fd-policy'
  properties: {
    originResponseTimeoutSeconds: 60
  }
  sku: {
    name: 'Standard_AzureFrontDoor'
  }
  tags: {
    Environment: 'MARC'
  }
}

resource marc_website_uat_fd_policy 'Microsoft.Cdn/profiles@2025-12-01' = {
  kind: 'frontdoor'
  location: 'Global'
  name: 'marc-website-uat-fd-policy'
  properties: {
    originResponseTimeoutSeconds: 60
  }
  sku: {
    name: 'Standard_AzureFrontDoor'
  }
  tags: {
    Environment: 'MARC'
  }
}

resource marc_uat_keyvault 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'marc-uat-keyvault'
  properties: {
    accessPolicies: [
      {
        objectId: '6790ff34-f708-43a8-82c9-bb618ea8f1b5'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '35c18489-be4f-4177-9545-7424bb0dc349'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '568ab9f3-f8fa-48dc-94c3-9f8d9f8eff9f'
        permissions: {
          certificates: []
          keys: []
          secrets: [
            'Get'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: 'ad0b406d-d744-490b-b948-97d310334b87'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '9120a0fc-dfb9-4751-b3b7-a61969cc5ee3'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '41568dc1-1082-47f3-a006-d2f59f828283'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: []
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
    ]
    enablePurgeProtection: true
    enableRbacAuthorization: false
    enableSoftDelete: true
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: false
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://marc-uat-keyvault.vault.azure.net/'
  }
  tags: {
    Environment: 'MARC'
  }
}

resource MARCServiceWAFPolicyUAT 'Microsoft.Network/frontdoorwebapplicationfirewallpolicies@2025-11-01' = {
  location: 'Global'
  name: 'MARCServiceWAFPolicyUAT'
  properties: {
    customRules: {
      rules: []
    }
    managedRules: {
      exceptionsList: {
        exceptions: []
      }
      managedRuleSets: []
    }
    policySettings: {
      customBlockResponseStatusCode: 403
      enabledState: 'Enabled'
      mode: 'Prevention'
      requestBodyCheck: 'Disabled'
    }
  }
  sku: {
    name: 'Standard_AzureFrontDoor'
  }
}

resource MARCWebsiteWAFPolicyUAT 'Microsoft.Network/frontdoorwebapplicationfirewallpolicies@2025-11-01' = {
  location: 'Global'
  name: 'MARCWebsiteWAFPolicyUAT'
  properties: {
    customRules: {
      rules: []
    }
    managedRules: {
      exceptionsList: {
        exceptions: []
      }
      managedRuleSets: []
    }
    policySettings: {
      customBlockResponseStatusCode: 403
      enabledState: 'Enabled'
      mode: 'Prevention'
      requestBodyCheck: 'Disabled'
    }
  }
  sku: {
    name: 'Standard_AzureFrontDoor'
  }
}

resource marcuat 'Microsoft.Sql/servers@2025-02-01-preview' = {
  kind: 'v12.0'
  location: 'eastus'
  name: 'marcuat'
  properties: {
    administratorLogin: 'padmin'
    administrators: {
      administratorType: 'ActiveDirectory'
      login: 'DBA_Group'
      principalType: 'Group'
      sid: '0de938cf-4d6c-44f6-b49b-486b5a61ab47'
      tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
    minimalTlsVersion: '1.2'
    publicNetworkAccess: 'Enabled'
    restrictOutboundNetworkAccess: 'Disabled'
    retentionDays: 7
    version: '12.0'
  }
  tags: {
    Environment: 'MARC'
  }
}

resource MARC_UAT_App_Plan 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'linux'
  location: 'East US'
  name: 'MARC-UAT-App-Plan'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: false
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 1
    perSiteScaling: false
    reserved: true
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
  tags: {
    Environment: 'MARC'
  }
}

resource MARC_UAT_Website 'Microsoft.Web/staticSites@2024-11-01' = {
  location: 'Central US'
  name: 'MARC-UAT-Website'
  properties: {
    allowConfigFileUpdates: true
    branch: 'UAT-Release1'
    enterpriseGradeCdnStatus: 'Disabled'
    provider: 'GitHub'
    repositoryUrl: 'https://github.com/PikeElectric/MARC_Website'
    stagingEnvironmentPolicy: 'Enabled'
  }
  sku: {
    name: 'Standard'
    tier: 'Standard'
  }
  tags: {
    Environment: 'MARC'
  }
}

resource marc_service_uat_fd_policy_marc_service_uat 'Microsoft.Cdn/profiles/afdendpoints@2025-12-01' = {
  parent: marc_service_uat_fd_policy
  location: 'Global'
  name: 'marc-service-uat'
  properties: {
    enabledState: 'Enabled'
    enforceMtls: 'Unset'
  }
}

resource marc_website_uat_fd_policy_marc_website_uat 'Microsoft.Cdn/profiles/afdendpoints@2025-12-01' = {
  parent: marc_website_uat_fd_policy
  location: 'Global'
  name: 'marc-website-uat'
  properties: {
    enabledState: 'Enabled'
    enforceMtls: 'Unset'
  }
}

resource marc_service_uat_fd_policy_default_origin_group 'Microsoft.Cdn/profiles/origingroups@2025-12-01' = {
  parent: marc_service_uat_fd_policy
  name: 'default-origin-group'
  properties: {
    healthProbeSettings: {
      probeIntervalInSeconds: 100
      probePath: '/'
      probeProtocol: 'Http'
      probeRequestType: 'HEAD'
    }
    loadBalancingSettings: {
      additionalLatencyInMilliseconds: 50
      sampleSize: 4
      successfulSamplesRequired: 3
    }
    sessionAffinityState: 'Disabled'
  }
}

resource marc_website_uat_fd_policy_default_origin_group 'Microsoft.Cdn/profiles/origingroups@2025-12-01' = {
  parent: marc_website_uat_fd_policy
  name: 'default-origin-group'
  properties: {
    healthProbeSettings: {
      probeIntervalInSeconds: 100
      probePath: '/'
      probeProtocol: 'Http'
      probeRequestType: 'HEAD'
    }
    loadBalancingSettings: {
      additionalLatencyInMilliseconds: 50
      sampleSize: 4
      successfulSamplesRequired: 3
    }
    sessionAffinityState: 'Disabled'
  }
}

resource marc_service_uat_fd_policy_6eb6f738_5cbf_4d62_ba75_cce4c9d803f7_api_uat_marcevent_com 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_service_uat_fd_policy
  name: '6eb6f738-5cbf-4d62-ba75-cce4c9d803f7-api-uat-marcevent-com'
  properties: {
    parameters: {
      expirationDate: '2026-11-27T23:59:59'
      subject: 'CN=api.uat.marcevent.com'
      type: 'ManagedCertificate'
    }
  }
}

resource marc_website_uat_fd_policy_5cd0bf8a_4e68_4ac9_939f_f4db16fcd58b_uat_marcevent_com 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_website_uat_fd_policy
  name: '5cd0bf8a-4e68-4ac9-939f-f4db16fcd58b-uat-marcevent-com'
  properties: {
    parameters: {
      expirationDate: '2026-12-11T23:59:59'
      subject: 'CN=uat.marcevent.com'
      type: 'ManagedCertificate'
    }
  }
}

resource marc_website_uat_fd_policy_5cd0bf8a_4e68_4ac9_939f_f4db16fcd58b_www_uat_marcevent_com 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_website_uat_fd_policy
  name: '5cd0bf8a-4e68-4ac9-939f-f4db16fcd58b-www-uat-marcevent-com'
  properties: {
    parameters: {
      expirationDate: '2026-01-31T23:59:59'
      subject: 'CN=www.uat.marcevent.com'
      type: 'ManagedCertificate'
    }
  }
}

resource marcuat_ActiveDirectory 'Microsoft.Sql/servers/administrators@2025-02-01-preview' = {
  parent: marcuat
  name: 'ActiveDirectory'
  properties: {
    administratorType: 'ActiveDirectory'
    login: 'DBA_Group'
    sid: '0de938cf-4d6c-44f6-b49b-486b5a61ab47'
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
}

resource marcuat_Default 'Microsoft.Sql/servers/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: marcuat
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource marcuat_CreateIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: marcuat
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource marcuat_DbParameterization 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: marcuat
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource marcuat_DefragmentIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: marcuat
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource marcuat_DropIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: marcuat
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource marcuat_ForceLastGoodPlan 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: marcuat
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
}

resource Microsoft_Sql_servers_auditingPolicies_marcuat_Default 'Microsoft.Sql/servers/auditingPolicies@2014-04-01' = {
  parent: marcuat
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
}

resource Microsoft_Sql_servers_auditingSettings_marcuat_Default 'Microsoft.Sql/servers/auditingSettings@2025-02-01-preview' = {
  parent: marcuat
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

resource Microsoft_Sql_servers_azureADOnlyAuthentications_marcuat_Default 'Microsoft.Sql/servers/azureADOnlyAuthentications@2025-02-01-preview' = {
  parent: marcuat
  name: 'Default'
  properties: {
    azureADOnlyAuthentication: false
  }
}

resource Microsoft_Sql_servers_connectionPolicies_marcuat_default 'Microsoft.Sql/servers/connectionPolicies@2025-02-01-preview' = {
  parent: marcuat
  location: 'eastus'
  name: 'default'
  properties: {
    connectionType: 'Default'
  }
}

resource marcuat_MARC 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: marcuat
  kind: 'v12.0,user'
  location: 'eastus'
  name: 'MARC'
  properties: {
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/7e8ce1e2-5b16-4b88-b2b4-b81f7712ee5f/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_Default'
    maxSizeBytes: 268435456000
    readScale: 'Disabled'
    requestedBackupStorageRedundancy: 'Local'
    zoneRedundant: false
  }
  sku: {
    capacity: 20
    name: 'S1'
    tier: 'Standard'
  }
  tags: {
    Environment: 'MARC'
  }
}

resource marcuat_master_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  name: 'marcuat/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    marcuat
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_marcuat_master_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  location: 'East US'
  name: 'marcuat/master/Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    marcuat
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_marcuat_master_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  name: 'marcuat/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    marcuat
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_marcuat_master_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  name: 'marcuat/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    marcuat
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_marcuat_master_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  name: 'marcuat/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    marcuat
  ]
}

resource marcuat_master_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  name: 'marcuat/master/Current'
  properties: {}
  dependsOn: [
    marcuat
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_marcuat_master_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  name: 'marcuat/master/Default'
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
    marcuat
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_marcuat_master_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  name: 'marcuat/master/Current'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    marcuat
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_marcuat_master_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  name: 'marcuat/master/Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    marcuat
  ]
}

resource Microsoft_Sql_servers_devOpsAuditingSettings_marcuat_Default 'Microsoft.Sql/servers/devOpsAuditingSettings@2025-02-01-preview' = {
  parent: marcuat
  name: 'Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource marcuat_current 'Microsoft.Sql/servers/encryptionProtector@2025-02-01-preview' = {
  parent: marcuat
  kind: 'servicemanaged'
  name: 'current'
  properties: {
    autoRotationEnabled: false
    serverKeyName: 'ServiceManaged'
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_extendedAuditingSettings_marcuat_Default 'Microsoft.Sql/servers/extendedAuditingSettings@2025-02-01-preview' = {
  parent: marcuat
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

resource marcuat_AllowAllWindowsAzureIps 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: marcuat
  name: 'AllowAllWindowsAzureIps'
  properties: {
    endIpAddress: '0.0.0.0'
    startIpAddress: '0.0.0.0'
  }
}

resource marcuat_ClientIPAddress_2022_06_13_02_38_14 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: marcuat
  name: 'ClientIPAddress_2022-06-13_02:38:14'
  properties: {
    endIpAddress: '122.174.91.167'
    startIpAddress: '122.174.91.167'
  }
}

resource marcuat_ClientIPAddress_2022_5_19_12_19_57 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: marcuat
  name: 'ClientIPAddress_2022-5-19_12-19-57'
  properties: {
    endIpAddress: '104.218.24.23'
    startIpAddress: '104.218.24.23'
  }
}

resource marcuat_PikeVPN_Manikandan 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: marcuat
  name: 'PikeVPN-Manikandan'
  properties: {
    endIpAddress: '104.218.24.255'
    startIpAddress: '104.218.24.0'
  }
}

resource marcuat_ServiceManaged 'Microsoft.Sql/servers/keys@2025-02-01-preview' = {
  parent: marcuat
  kind: 'servicemanaged'
  name: 'ServiceManaged'
  properties: {
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_securityAlertPolicies_marcuat_Default 'Microsoft.Sql/servers/securityAlertPolicies@2025-02-01-preview' = {
  parent: marcuat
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

resource Microsoft_Sql_servers_sqlVulnerabilityAssessments_marcuat_Default 'Microsoft.Sql/servers/sqlVulnerabilityAssessments@2025-02-01-preview' = {
  parent: marcuat
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource Microsoft_Sql_servers_vulnerabilityAssessments_marcuat_Default 'Microsoft.Sql/servers/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: marcuat
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
    storageContainerPath: null
  }
}

resource MARC_UAT_Service 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'app,linux'
  location: 'East US'
  name: 'MARC-UAT-Service'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: '06E4704FB63E5B491CBBB8E38C0BEC8596F3A8AF559C2B4C77006E254562B362'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'marc-uat-service.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'marc-uat-service.scm.azurewebsites.net'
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
      applicationTraffic: true
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: true
    scmSiteAlsoStopped: false
    serverFarmId: MARC_UAT_App_Plan.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: true
      functionAppScaleLimit: 0
      http20Enabled: false
      linuxFxVersion: 'NODE|16-lts'
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    Environment: 'MARC'
  }
}

resource MARC_UAT_Service_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: MARC_UAT_Service
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    Environment: 'MARC'
  }
}

resource MARC_UAT_Service_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: MARC_UAT_Service
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    Environment: 'MARC'
  }
}

resource MARC_UAT_Service_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: MARC_UAT_Service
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
    ftpsState: 'AllAllowed'
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: false
    http20ProxyFlag: 0
    httpLoggingEnabled: true
    ipSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    linuxFxVersion: 'NODE|16-lts'
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 100
    managedPipelineMode: 'Integrated'
    managedServiceIdentityId: 1014
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publishingUsername: '$MARC-UAT-Service'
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
    vnetRouteAllEnabled: true
    webSocketsEnabled: false
  }
  tags: {
    Environment: 'MARC'
  }
}

resource MARC_UAT_Service_marc_uat_service_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: MARC_UAT_Service
  location: 'East US'
  name: 'marc-uat-service.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'MARC-UAT-Service'
  }
}

resource MARC_UAT_Website_default 'Microsoft.Web/staticSites/basicAuth@2024-11-01' = {
  parent: MARC_UAT_Website
  location: 'Central US'
  name: 'default'
  properties: {
    applicableEnvironmentsMode: 'SpecifiedEnvironments'
  }
}

resource marc_service_uat_fd_policy_api_uat_marcevent_com 'Microsoft.Cdn/profiles/customdomains@2025-12-01' = {
  parent: marc_service_uat_fd_policy
  name: 'api-uat-marcevent-com'
  properties: {
    hostName: 'api.uat.marcevent.com'
    tlsSettings: {
      certificateType: 'ManagedCertificate'
      cipherSuiteSetType: 'TLS12_2022'
      minimumTlsVersion: 'TLS12'
      secret: {
        id: marc_service_uat_fd_policy_6eb6f738_5cbf_4d62_ba75_cce4c9d803f7_api_uat_marcevent_com.id
      }
    }
  }
}

resource marc_website_uat_fd_policy_uat_marcevent_com 'Microsoft.Cdn/profiles/customdomains@2025-12-01' = {
  parent: marc_website_uat_fd_policy
  name: 'uat-marcevent-com'
  properties: {
    hostName: 'uat.marcevent.com'
    tlsSettings: {
      certificateType: 'ManagedCertificate'
      cipherSuiteSetType: 'TLS12_2022'
      minimumTlsVersion: 'TLS12'
      secret: {
        id: marc_website_uat_fd_policy_5cd0bf8a_4e68_4ac9_939f_f4db16fcd58b_uat_marcevent_com.id
      }
    }
  }
}

resource marc_website_uat_fd_policy_www_uat_marcevent_com 'Microsoft.Cdn/profiles/customdomains@2025-12-01' = {
  parent: marc_website_uat_fd_policy
  name: 'www-uat-marcevent-com'
  properties: {
    hostName: 'www.uat.marcevent.com'
    tlsSettings: {
      certificateType: 'ManagedCertificate'
      cipherSuiteSetType: 'TLS12_2022'
      minimumTlsVersion: 'TLS12'
      secret: {
        id: marc_website_uat_fd_policy_5cd0bf8a_4e68_4ac9_939f_f4db16fcd58b_www_uat_marcevent_com.id
      }
    }
  }
}

resource marc_service_uat_fd_policy_default_origin_group_default_origin 'Microsoft.Cdn/profiles/origingroups/origins@2025-12-01' = {
  parent: marc_service_uat_fd_policy_default_origin_group
  name: 'default-origin'
  properties: {
    enabledState: 'Enabled'
    enforceCertificateNameCheck: true
    hostName: 'marc-uat-service.azurewebsites.net'
    httpPort: 80
    httpsPort: 443
    originHostHeader: 'marc-uat-service.azurewebsites.net'
    priority: 1
    weight: 1000
  }
  dependsOn: [
    marc_service_uat_fd_policy
  ]
}

resource marc_website_uat_fd_policy_default_origin_group_default_origin 'Microsoft.Cdn/profiles/origingroups/origins@2025-12-01' = {
  parent: marc_website_uat_fd_policy_default_origin_group
  name: 'default-origin'
  properties: {
    enabledState: 'Enabled'
    enforceCertificateNameCheck: true
    hostName: 'zealous-river-0250a2510.1.azurestaticapps.net'
    httpPort: 80
    httpsPort: 443
    originHostHeader: 'zealous-river-0250a2510.1.azurestaticapps.net'
    priority: 1
    weight: 1000
  }
  dependsOn: [
    marc_website_uat_fd_policy
  ]
}

resource marc_service_uat_fd_policy_marc_uat_keyvault_MarcEvent2023_db2f4e5e7cc94ecab9502a5f5a607b65 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_service_uat_fd_policy
  name: 'marc-uat-keyvault-MarcEvent2023-db2f4e5e7cc94ecab9502a5f5a607b65'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2025-07-16T16:39:31+00:00'
      secretSource: {
        id: resourceId('Microsoft.KeyVault/vaults/secrets', 'marc-uat-keyvault', 'MarcEvent2023')
      }
      secretVersion: 'db2f4e5e7cc94ecab9502a5f5a607b65'
      subject: 'marcevent.com'
      subjectAlternativeNames: [
        'marc-event.com'
        'www.marcevent.com'
        'uat.marcevent.com'
        'www.dev.marcevent.com'
        'www.api.dev.marcevent.com'
        'marc-events.com'
        'www.api.uat.marcevent.com'
        'www.marc-event.com'
        'api.dev.marcevent.com'
        'api.marcevent.com'
        'www.uat.marcevent.com'
        'www.api.marcevent.com'
        'www.marc-events.com'
        'api.uat.marcevent.com'
        'dev.marcevent.com'
        'marcevent.com'
      ]
      thumbprint: 'D850C879CA8CDF9C64EAAF670D50CC6E27C92917'
      type: 'CustomerCertificate'
      useLatestVersion: false
    }
  }
}

resource marc_service_uat_fd_policy_marc_uat_keyvault_MarcEvent2023_latest 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_service_uat_fd_policy
  name: 'marc-uat-keyvault-MarcEvent2023-latest'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2025-07-16T16:39:31+00:00'
      secretSource: {
        id: resourceId('Microsoft.KeyVault/vaults/secrets', 'marc-uat-keyvault', 'MarcEvent2023')
      }
      secretVersion: 'db2f4e5e7cc94ecab9502a5f5a607b65'
      subject: 'marcevent.com'
      subjectAlternativeNames: [
        'marc-event.com'
        'www.marcevent.com'
        'uat.marcevent.com'
        'www.dev.marcevent.com'
        'www.api.dev.marcevent.com'
        'marc-events.com'
        'www.api.uat.marcevent.com'
        'www.marc-event.com'
        'api.dev.marcevent.com'
        'api.marcevent.com'
        'www.uat.marcevent.com'
        'www.api.marcevent.com'
        'www.marc-events.com'
        'api.uat.marcevent.com'
        'dev.marcevent.com'
        'marcevent.com'
      ]
      thumbprint: 'D850C879CA8CDF9C64EAAF670D50CC6E27C92917'
      type: 'CustomerCertificate'
      useLatestVersion: true
    }
  }
}

resource marc_service_uat_fd_policy_marc_uat_keyvault_marcevent_latest 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_service_uat_fd_policy
  name: 'marc-uat-keyvault-marcevent-latest'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2022-07-16T11:07:39+00:00'
      secretSource: {
        id: resourceId('Microsoft.KeyVault/vaults/secrets', 'marc-uat-keyvault', 'marcevent')
      }
      secretVersion: 'b9858071bbb6436aba1cda9b6ab2fbdc'
      subject: 'marcevent.com'
      subjectAlternativeNames: [
        'api.marcevent.com'
        'www.marc-events.com'
        'www.api.marcevent.com'
        'www.marcevent.com'
        'marc-event.com'
        'www.dev.marcevent.com'
        'uat.marcevent.com'
        'api.dev.marcevent.com'
        'www.uat.marcevent.com'
        'marc-events.com'
        'www.api.dev.marcevent.com'
        'www.marc-event.com'
        'www.api.uat.marcevent.com'
        'dev.marcevent.com'
        'api.uat.marcevent.com'
        'marcevent.com'
      ]
      thumbprint: 'D1472A04B322242E32DF296558B55F4257F5E477'
      type: 'CustomerCertificate'
      useLatestVersion: true
    }
  }
}

resource marc_service_uat_fd_policy_marc_uat_keyvault_MarceventSAN2013_latest 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_service_uat_fd_policy
  name: 'marc-uat-keyvault-MarceventSAN2013-latest'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2023-07-18T07:07:21+00:00'
      secretSource: {
        id: resourceId('Microsoft.KeyVault/vaults/secrets', 'marc-uat-keyvault', 'MarceventSAN2013')
      }
      secretVersion: '5f2983b751db472ba479c10bc9d63c26'
      subject: 'marcevent.com'
      subjectAlternativeNames: [
        'marcevent.com'
        'www.marcevent.com'
        'www.api.uat.marcevent.com'
        'www.marc-event.com'
        'api.uat.marcevent.com'
        'dev.marcevent.com'
        'uat.marcevent.com'
        'www.dev.marcevent.com'
        'www.api.dev.marcevent.com'
        'marc-events.com'
        'www.api.marcevent.com'
        'www.marc-events.com'
        'marc-event.com'
        'api.dev.marcevent.com'
        'api.marcevent.com'
        'www.uat.marcevent.com'
      ]
      thumbprint: '902B9EB33FAC3D4DE0B65BF2EC6539682F6A2EB7'
      type: 'CustomerCertificate'
      useLatestVersion: true
    }
  }
}

resource marc_website_uat_fd_policy_marc_uat_keyvault_MarcEvent2023_db2f4e5e7cc94ecab9502a5f5a607b65 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_website_uat_fd_policy
  name: 'marc-uat-keyvault-MarcEvent2023-db2f4e5e7cc94ecab9502a5f5a607b65'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2025-07-16T16:39:31+00:00'
      secretSource: {
        id: resourceId('Microsoft.KeyVault/vaults/secrets', 'marc-uat-keyvault', 'MarcEvent2023')
      }
      secretVersion: 'db2f4e5e7cc94ecab9502a5f5a607b65'
      subject: 'marcevent.com'
      subjectAlternativeNames: [
        'marc-event.com'
        'www.marcevent.com'
        'uat.marcevent.com'
        'www.dev.marcevent.com'
        'www.api.dev.marcevent.com'
        'marc-events.com'
        'www.api.uat.marcevent.com'
        'www.marc-event.com'
        'api.dev.marcevent.com'
        'api.marcevent.com'
        'www.uat.marcevent.com'
        'www.api.marcevent.com'
        'www.marc-events.com'
        'api.uat.marcevent.com'
        'dev.marcevent.com'
        'marcevent.com'
      ]
      thumbprint: 'D850C879CA8CDF9C64EAAF670D50CC6E27C92917'
      type: 'CustomerCertificate'
      useLatestVersion: false
    }
  }
}

resource marc_website_uat_fd_policy_marc_uat_keyvault_MarcEvent2023_latest 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_website_uat_fd_policy
  name: 'marc-uat-keyvault-MarcEvent2023-latest'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2025-07-16T16:39:31+00:00'
      secretSource: {
        id: resourceId('Microsoft.KeyVault/vaults/secrets', 'marc-uat-keyvault', 'MarcEvent2023')
      }
      secretVersion: 'db2f4e5e7cc94ecab9502a5f5a607b65'
      subject: 'marcevent.com'
      subjectAlternativeNames: [
        'marc-event.com'
        'www.marcevent.com'
        'uat.marcevent.com'
        'www.dev.marcevent.com'
        'www.api.dev.marcevent.com'
        'marc-events.com'
        'www.api.uat.marcevent.com'
        'www.marc-event.com'
        'api.dev.marcevent.com'
        'api.marcevent.com'
        'www.uat.marcevent.com'
        'www.api.marcevent.com'
        'www.marc-events.com'
        'api.uat.marcevent.com'
        'dev.marcevent.com'
        'marcevent.com'
      ]
      thumbprint: 'D850C879CA8CDF9C64EAAF670D50CC6E27C92917'
      type: 'CustomerCertificate'
      useLatestVersion: true
    }
  }
}

resource marc_website_uat_fd_policy_marc_uat_keyvault_marcevent_latest 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_website_uat_fd_policy
  name: 'marc-uat-keyvault-marcevent-latest'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2022-07-16T11:07:39+00:00'
      secretSource: {
        id: resourceId('Microsoft.KeyVault/vaults/secrets', 'marc-uat-keyvault', 'marcevent')
      }
      secretVersion: 'b9858071bbb6436aba1cda9b6ab2fbdc'
      subject: 'marcevent.com'
      subjectAlternativeNames: [
        'api.marcevent.com'
        'www.marc-events.com'
        'www.api.marcevent.com'
        'www.marcevent.com'
        'marc-event.com'
        'www.dev.marcevent.com'
        'uat.marcevent.com'
        'api.dev.marcevent.com'
        'www.uat.marcevent.com'
        'marc-events.com'
        'www.api.dev.marcevent.com'
        'www.marc-event.com'
        'www.api.uat.marcevent.com'
        'dev.marcevent.com'
        'api.uat.marcevent.com'
        'marcevent.com'
      ]
      thumbprint: 'D1472A04B322242E32DF296558B55F4257F5E477'
      type: 'CustomerCertificate'
      useLatestVersion: true
    }
  }
}

resource marc_website_uat_fd_policy_marc_uat_keyvault_MarceventSAN2013_latest 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_website_uat_fd_policy
  name: 'marc-uat-keyvault-MarceventSAN2013-latest'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2023-07-18T07:07:21+00:00'
      secretSource: {
        id: resourceId('Microsoft.KeyVault/vaults/secrets', 'marc-uat-keyvault', 'MarceventSAN2013')
      }
      secretVersion: '5f2983b751db472ba479c10bc9d63c26'
      subject: 'marcevent.com'
      subjectAlternativeNames: [
        'marcevent.com'
        'www.marcevent.com'
        'www.api.uat.marcevent.com'
        'www.marc-event.com'
        'api.uat.marcevent.com'
        'dev.marcevent.com'
        'uat.marcevent.com'
        'www.dev.marcevent.com'
        'www.api.dev.marcevent.com'
        'marc-events.com'
        'www.api.marcevent.com'
        'www.marc-events.com'
        'marc-event.com'
        'api.dev.marcevent.com'
        'api.marcevent.com'
        'www.uat.marcevent.com'
      ]
      thumbprint: '902B9EB33FAC3D4DE0B65BF2EC6539682F6A2EB7'
      type: 'CustomerCertificate'
      useLatestVersion: true
    }
  }
}

resource marcuat_MARC_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: marcuat_MARC
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    marcuat
  ]
}

resource marcuat_MARC_CreateIndex 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: marcuat_MARC
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    marcuat
  ]
}

resource marcuat_MARC_DbParameterization 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: marcuat_MARC
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    marcuat
  ]
}

resource marcuat_MARC_DefragmentIndex 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: marcuat_MARC
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    marcuat
  ]
}

resource marcuat_MARC_DropIndex 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: marcuat_MARC
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    marcuat
  ]
}

resource marcuat_MARC_ForceLastGoodPlan 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: marcuat_MARC
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
  dependsOn: [
    marcuat
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_marcuat_MARC_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: marcuat_MARC
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    marcuat
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_marcuat_MARC_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: marcuat_MARC
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    marcuat
  ]
}

resource Microsoft_Sql_servers_databases_backupLongTermRetentionPolicies_marcuat_MARC_default 'Microsoft.Sql/servers/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: marcuat_MARC
  name: 'default'
  properties: {
    monthlyRetention: 'PT0S'
    timeBasedImmutability: 'Disabled'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    marcuat
  ]
}

resource Microsoft_Sql_servers_databases_backupShortTermRetentionPolicies_marcuat_MARC_default 'Microsoft.Sql/servers/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: marcuat_MARC
  name: 'default'
  properties: {
    diffBackupIntervalInHours: 24
    retentionDays: 7
  }
  dependsOn: [
    marcuat
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_marcuat_MARC_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: marcuat_MARC
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    marcuat
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_marcuat_MARC_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: marcuat_MARC
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    marcuat
  ]
}

resource marcuat_MARC_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: marcuat_MARC
  name: 'Current'
  properties: {}
  dependsOn: [
    marcuat
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_marcuat_MARC_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: marcuat_MARC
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
    marcuat
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_marcuat_MARC_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: marcuat_MARC
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    marcuat
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_marcuat_MARC_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: marcuat_MARC
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    marcuat
  ]
}

resource marc_service_uat_fd_policy_marc_service_uat_default_route 'Microsoft.Cdn/profiles/afdendpoints/routes@2025-12-01' = {
  parent: marc_service_uat_fd_policy_marc_service_uat
  name: 'default-route'
  properties: {
    customDomains: []
    enabledState: 'Enabled'
    forwardingProtocol: 'MatchRequest'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Enabled'
    originGroup: {
      id: marc_service_uat_fd_policy_default_origin_group.id
    }
    patternsToMatch: [
      '/*'
    ]
    ruleSets: []
    supportedProtocols: [
      'Http'
      'Https'
    ]
  }
  dependsOn: [
    marc_service_uat_fd_policy
  ]
}

resource marc_website_uat_fd_policy_marc_website_uat_default_route 'Microsoft.Cdn/profiles/afdendpoints/routes@2025-12-01' = {
  parent: marc_website_uat_fd_policy_marc_website_uat
  name: 'default-route'
  properties: {
    cacheConfiguration: {
      compressionSettings: {
        contentTypesToCompress: [
          'application/eot'
          'application/font'
          'application/font-sfnt'
          'application/javascript'
          'application/json'
          'application/opentype'
          'application/otf'
          'application/pkcs7-mime'
          'application/truetype'
          'application/ttf'
          'application/vnd.ms-fontobject'
          'application/xhtml+xml'
          'application/xml'
          'application/xml+rss'
          'application/x-font-opentype'
          'application/x-font-truetype'
          'application/x-font-ttf'
          'application/x-httpd-cgi'
          'application/x-javascript'
          'application/x-mpegurl'
          'application/x-opentype'
          'application/x-otf'
          'application/x-perl'
          'application/x-ttf'
          'font/eot'
          'font/ttf'
          'font/otf'
          'font/opentype'
          'image/svg+xml'
          'text/css'
          'text/csv'
          'text/html'
          'text/javascript'
          'text/js'
          'text/plain'
          'text/richtext'
          'text/tab-separated-values'
          'text/xml'
          'text/x-script'
          'text/x-component'
          'text/x-java-source'
        ]
        isCompressionEnabled: true
      }
      queryStringCachingBehavior: 'UseQueryString'
    }
    customDomains: []
    enabledState: 'Enabled'
    forwardingProtocol: 'MatchRequest'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Enabled'
    originGroup: {
      id: marc_website_uat_fd_policy_default_origin_group.id
    }
    patternsToMatch: [
      '/*'
    ]
    ruleSets: []
    supportedProtocols: [
      'Http'
      'Https'
    ]
  }
  dependsOn: [
    marc_website_uat_fd_policy
  ]
}

resource marc_service_uat_fd_policy_marc_service_uat_api_uat_marcevent_com 'Microsoft.Cdn/profiles/afdendpoints/routes@2025-12-01' = {
  parent: marc_service_uat_fd_policy_marc_service_uat
  name: 'api-uat-marcevent-com'
  properties: {
    customDomains: [
      {
        id: marc_service_uat_fd_policy_api_uat_marcevent_com.id
      }
    ]
    enabledState: 'Enabled'
    forwardingProtocol: 'MatchRequest'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Disabled'
    originGroup: {
      id: marc_service_uat_fd_policy_default_origin_group.id
    }
    patternsToMatch: [
      '/*'
    ]
    ruleSets: []
    supportedProtocols: [
      'Http'
      'Https'
    ]
  }
  dependsOn: [
    marc_service_uat_fd_policy
  ]
}

resource marc_website_uat_fd_policy_marc_website_uat_uat_marcevent_com 'Microsoft.Cdn/profiles/afdendpoints/routes@2025-12-01' = {
  parent: marc_website_uat_fd_policy_marc_website_uat
  name: 'uat-marcevent-com'
  properties: {
    cacheConfiguration: {
      compressionSettings: {
        contentTypesToCompress: [
          'application/eot'
          'application/font'
          'application/font-sfnt'
          'application/javascript'
          'application/json'
          'application/opentype'
          'application/otf'
          'application/pkcs7-mime'
          'application/truetype'
          'application/ttf'
          'application/vnd.ms-fontobject'
          'application/xhtml+xml'
          'application/xml'
          'application/xml+rss'
          'application/x-font-opentype'
          'application/x-font-truetype'
          'application/x-font-ttf'
          'application/x-httpd-cgi'
          'application/x-javascript'
          'application/x-mpegurl'
          'application/x-opentype'
          'application/x-otf'
          'application/x-perl'
          'application/x-ttf'
          'font/eot'
          'font/ttf'
          'font/otf'
          'font/opentype'
          'image/svg+xml'
          'text/css'
          'text/csv'
          'text/html'
          'text/javascript'
          'text/js'
          'text/plain'
          'text/richtext'
          'text/tab-separated-values'
          'text/xml'
          'text/x-script'
          'text/x-component'
          'text/x-java-source'
        ]
        isCompressionEnabled: true
      }
      queryStringCachingBehavior: 'UseQueryString'
    }
    customDomains: [
      {
        id: marc_website_uat_fd_policy_uat_marcevent_com.id
      }
    ]
    enabledState: 'Enabled'
    forwardingProtocol: 'MatchRequest'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Disabled'
    originGroup: {
      id: marc_website_uat_fd_policy_default_origin_group.id
    }
    patternsToMatch: [
      '/*'
    ]
    ruleSets: []
    supportedProtocols: [
      'Http'
      'Https'
    ]
  }
  dependsOn: [
    marc_website_uat_fd_policy
  ]
}

resource marc_website_uat_fd_policy_marc_website_uat_uat_www_marcevent_com 'Microsoft.Cdn/profiles/afdendpoints/routes@2025-12-01' = {
  parent: marc_website_uat_fd_policy_marc_website_uat
  name: 'uat-www-marcevent-com'
  properties: {
    cacheConfiguration: {
      compressionSettings: {
        contentTypesToCompress: [
          'application/eot'
          'application/font'
          'application/font-sfnt'
          'application/javascript'
          'application/json'
          'application/opentype'
          'application/otf'
          'application/pkcs7-mime'
          'application/truetype'
          'application/ttf'
          'application/vnd.ms-fontobject'
          'application/xhtml+xml'
          'application/xml'
          'application/xml+rss'
          'application/x-font-opentype'
          'application/x-font-truetype'
          'application/x-font-ttf'
          'application/x-httpd-cgi'
          'application/x-javascript'
          'application/x-mpegurl'
          'application/x-opentype'
          'application/x-otf'
          'application/x-perl'
          'application/x-ttf'
          'font/eot'
          'font/ttf'
          'font/otf'
          'font/opentype'
          'image/svg+xml'
          'text/css'
          'text/csv'
          'text/html'
          'text/javascript'
          'text/js'
          'text/plain'
          'text/richtext'
          'text/tab-separated-values'
          'text/xml'
          'text/x-script'
          'text/x-component'
          'text/x-java-source'
        ]
        isCompressionEnabled: true
      }
      queryStringCachingBehavior: 'UseQueryString'
    }
    customDomains: [
      {
        id: marc_website_uat_fd_policy_www_uat_marcevent_com.id
      }
    ]
    enabledState: 'Enabled'
    forwardingProtocol: 'MatchRequest'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Disabled'
    originGroup: {
      id: marc_website_uat_fd_policy_default_origin_group.id
    }
    patternsToMatch: [
      '/*'
    ]
    ruleSets: []
    supportedProtocols: [
      'Http'
      'Https'
    ]
  }
  dependsOn: [
    marc_website_uat_fd_policy
  ]
}

resource marc_service_uat_fd_policy_MARCServiceWAFPolicyUAT_230c9ff9 'Microsoft.Cdn/profiles/securitypolicies@2025-12-01' = {
  parent: marc_service_uat_fd_policy
  name: 'MARCServiceWAFPolicyUAT-230c9ff9'
  properties: {
    parameters: {
      associations: [
        {
          domains: [
            {
              id: marc_service_uat_fd_policy_marc_service_uat.id
              isActive: true
            }
            {
              id: marc_service_uat_fd_policy_api_uat_marcevent_com.id
              isActive: true
            }
          ]
          patternsToMatch: [
            '/*'
          ]
        }
      ]
      type: 'WebApplicationFirewall'
      wafPolicy: {
        id: MARCServiceWAFPolicyUAT.id
      }
    }
  }
}

resource marc_website_uat_fd_policy_MARCWebsiteWAFPolicyUAT_025ebd69 'Microsoft.Cdn/profiles/securitypolicies@2025-12-01' = {
  parent: marc_website_uat_fd_policy
  name: 'MARCWebsiteWAFPolicyUAT-025ebd69'
  properties: {
    parameters: {
      associations: [
        {
          domains: [
            {
              id: marc_website_uat_fd_policy_marc_website_uat.id
              isActive: true
            }
            {
              id: marc_website_uat_fd_policy_uat_marcevent_com.id
              isActive: true
            }
            {
              id: marc_website_uat_fd_policy_www_uat_marcevent_com.id
              isActive: true
            }
          ]
          patternsToMatch: [
            '/*'
          ]
        }
      ]
      type: 'WebApplicationFirewall'
      wafPolicy: {
        id: MARCWebsiteWAFPolicyUAT.id
      }
    }
  }
}

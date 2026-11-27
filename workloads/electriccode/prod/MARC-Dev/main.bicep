// workloads/electriccode/prod/MARC-Dev/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'MARC-Dev' (7e8ce1e2-5b16-4b88-b2b4-b81f7712ee5f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (22 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   12  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   1  inline-duplicate: also declared inline in its parent; the inline form is kept
//   2  key-vault-key: key material is generated in the vault and can't be expressed in code (the export omits kty and keyOps, so the template wouldn't even round-trip), and declaring a key resource creates a new key version rather than describing the existing one
//   7  secret: secrets never belong in code; values are managed outside Git

resource marc_service_dev_fd_policy 'Microsoft.Cdn/profiles@2025-12-01' = {
  kind: 'frontdoor'
  location: 'Global'
  name: 'marc-service-dev-fd-policy'
  properties: {
    originResponseTimeoutSeconds: 60
  }
  sku: {
    name: 'Standard_AzureFrontDoor'
  }
}

resource marc_website_dev_fd_Policy 'Microsoft.Cdn/profiles@2025-12-01' = {
  kind: 'frontdoor'
  location: 'Global'
  name: 'marc-website-dev-fd-Policy'
  properties: {
    originResponseTimeoutSeconds: 60
  }
  sku: {
    name: 'Standard_AzureFrontDoor'
  }
}

resource Marc_Dev_KeyVault 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'Marc-Dev-KeyVault'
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
        objectId: '03772d43-f707-4e1d-b625-2118348ffd4e'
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
    vaultUri: 'https://marc-dev-keyvault.vault.azure.net/'
  }
}

resource MARCServiceWAFPolicy 'Microsoft.Network/frontdoorwebapplicationfirewallpolicies@2025-11-01' = {
  location: 'Global'
  name: 'MARCServiceWAFPolicy'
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

resource MARCWebsiteWAFPolicy 'Microsoft.Network/frontdoorwebapplicationfirewallpolicies@2025-11-01' = {
  location: 'Global'
  name: 'MARCWebsiteWAFPolicy'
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

resource MARCWebsiteWAFPolicy1 'Microsoft.Network/frontdoorwebapplicationfirewallpolicies@2025-11-01' = {
  location: 'Global'
  name: 'MARCWebsiteWAFPolicy1'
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

resource MARC_Dev_VirtualNetwork 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'MARC-Dev-VirtualNetwork'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.0.0/16'
      ]
    }
    enableDdosProtection: false
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'MARC-Dev-VirtualNetwork', 'default')
        name: 'default'
        properties: {
          addressPrefix: '10.0.0.0/24'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','MARC-Dev-VirtualNetwork','default')}/delegations/delegation'
              name: 'delegation'
              properties: {
                serviceName: 'Microsoft.Web/serverfarms'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
    ]
    virtualNetworkPeerings: []
  }
}

resource marcdev 'Microsoft.Sql/servers@2025-02-01-preview' = {
  kind: 'v12.0'
  location: 'centralus'
  name: 'marcdev'
  properties: {
    administratorLogin: 'marcdev'
    minimalTlsVersion: '1.2'
    publicNetworkAccess: 'Enabled'
    restrictOutboundNetworkAccess: 'Disabled'
    retentionDays: 7
    version: '12.0'
  }
}

resource ASP_MARCDev_b378 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'linux'
  location: 'East US'
  name: 'ASP-MARCDev-b378'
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
}

resource MARC_DEV_App_Plan 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'linux'
  location: 'Central US'
  name: 'MARC-DEV-App-Plan'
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
}

resource MARC_Dev_Website 'Microsoft.Web/staticSites@2024-11-01' = {
  location: 'Central US'
  name: 'MARC-Dev-Website'
  properties: {
    allowConfigFileUpdates: true
    branch: 'DEV-RELEASE-1'
    enterpriseGradeCdnStatus: 'Disabled'
    provider: 'GitHub'
    repositoryUrl: 'https://github.com/PikeElectric/MARC_Website'
    stagingEnvironmentPolicy: 'Enabled'
  }
  sku: {
    name: 'Standard'
    tier: 'Standard'
  }
}

resource marc_service_dev_fd_policy_marc_service_dev 'Microsoft.Cdn/profiles/afdendpoints@2025-12-01' = {
  parent: marc_service_dev_fd_policy
  location: 'Global'
  name: 'marc-service-dev'
  properties: {
    enabledState: 'Enabled'
    enforceMtls: 'Unset'
  }
}

resource marc_website_dev_fd_Policy_marc_website_dev 'Microsoft.Cdn/profiles/afdendpoints@2025-12-01' = {
  parent: marc_website_dev_fd_Policy
  location: 'Global'
  name: 'marc-website-dev'
  properties: {
    enabledState: 'Enabled'
    enforceMtls: 'Unset'
  }
}

resource marc_website_dev_fd_Policy_marc_website_dev1 'Microsoft.Cdn/profiles/afdendpoints@2025-12-01' = {
  parent: marc_website_dev_fd_Policy
  location: 'Global'
  name: 'marc-website-dev1'
  properties: {
    enabledState: 'Disabled'
    enforceMtls: 'Unset'
  }
}

resource marc_service_dev_fd_policy_default_origin_group 'Microsoft.Cdn/profiles/origingroups@2025-12-01' = {
  parent: marc_service_dev_fd_policy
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

resource marc_website_dev_fd_Policy_default_origin_group 'Microsoft.Cdn/profiles/origingroups@2025-12-01' = {
  parent: marc_website_dev_fd_Policy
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

resource marc_service_dev_fd_policy_2cda9d82_e29b_45e5_ba94_1400115c5cc0_api_dev_marcevent_com 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_service_dev_fd_policy
  name: '2cda9d82-e29b-45e5-ba94-1400115c5cc0-api-dev-marcevent-com'
  properties: {
    parameters: {
      expirationDate: '2026-12-11T23:59:59'
      subject: 'CN=api.dev.marcevent.com'
      type: 'ManagedCertificate'
    }
  }
}

resource marc_website_dev_fd_Policy_26b2a28c_283c_4f1a_9222_122c7fc44c93_dev_marcevent_com 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_website_dev_fd_Policy
  name: '26b2a28c-283c-4f1a-9222-122c7fc44c93-dev-marcevent-com'
  properties: {
    parameters: {
      expirationDate: '2026-11-28T23:59:59'
      subject: 'CN=dev.marcevent.com'
      type: 'ManagedCertificate'
    }
  }
}

resource marc_website_dev_fd_Policy_26b2a28c_283c_4f1a_9222_122c7fc44c93_www_dev_marcevent_com 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_website_dev_fd_Policy
  name: '26b2a28c-283c-4f1a-9222-122c7fc44c93-www-dev-marcevent-com'
  properties: {
    parameters: {
      expirationDate: '2026-11-27T23:59:59'
      subject: 'CN=www.dev.marcevent.com'
      type: 'ManagedCertificate'
    }
  }
}

resource marcdev_Default 'Microsoft.Sql/servers/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: marcdev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource marcdev_CreateIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: marcdev
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource marcdev_DbParameterization 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: marcdev
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource marcdev_DefragmentIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: marcdev
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource marcdev_DropIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: marcdev
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource marcdev_ForceLastGoodPlan 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: marcdev
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
}

resource Microsoft_Sql_servers_auditingPolicies_marcdev_Default 'Microsoft.Sql/servers/auditingPolicies@2014-04-01' = {
  parent: marcdev
  location: 'Central US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
}

resource Microsoft_Sql_servers_auditingSettings_marcdev_Default 'Microsoft.Sql/servers/auditingSettings@2025-02-01-preview' = {
  parent: marcdev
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

resource Microsoft_Sql_servers_connectionPolicies_marcdev_default 'Microsoft.Sql/servers/connectionPolicies@2025-02-01-preview' = {
  parent: marcdev
  location: 'centralus'
  name: 'default'
  properties: {
    connectionType: 'Default'
  }
}

resource marcdev_MARC 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: marcdev
  kind: 'v12.0,user'
  location: 'centralus'
  name: 'MARC'
  properties: {
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/7e8ce1e2-5b16-4b88-b2b4-b81f7712ee5f/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_Default'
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

resource marcdev_marcdev 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: marcdev
  kind: 'v12.0,user,vcore,serverless'
  location: 'centralus'
  name: 'marcdev'
  properties: {
    autoPauseDelay: 60
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/7e8ce1e2-5b16-4b88-b2b4-b81f7712ee5f/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_Default'
    maxSizeBytes: 34359738368
    minCapacity: json('0.5')
    readScale: 'Disabled'
    requestedBackupStorageRedundancy: 'Geo'
    zoneRedundant: false
  }
  sku: {
    capacity: 2
    family: 'Gen5'
    name: 'GP_S_Gen5_2'
    tier: 'GeneralPurpose'
  }
}

resource marcdev_master_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  name: 'marcdev/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_marcdev_master_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  location: 'Central US'
  name: 'marcdev/master/Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_marcdev_master_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  name: 'marcdev/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_marcdev_master_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  name: 'marcdev/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_marcdev_master_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  name: 'marcdev/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    marcdev
  ]
}

resource marcdev_master_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  name: 'marcdev/master/Current'
  properties: {}
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_marcdev_master_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  name: 'marcdev/master/Default'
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
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_marcdev_master_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  name: 'marcdev/master/Current'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_marcdev_master_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  name: 'marcdev/master/Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_devOpsAuditingSettings_marcdev_Default 'Microsoft.Sql/servers/devOpsAuditingSettings@2025-02-01-preview' = {
  parent: marcdev
  name: 'Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource marcdev_current 'Microsoft.Sql/servers/encryptionProtector@2025-02-01-preview' = {
  parent: marcdev
  kind: 'servicemanaged'
  name: 'current'
  properties: {
    autoRotationEnabled: false
    serverKeyName: 'ServiceManaged'
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_extendedAuditingSettings_marcdev_Default 'Microsoft.Sql/servers/extendedAuditingSettings@2025-02-01-preview' = {
  parent: marcdev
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

resource marcdev_AllowAllWindowsAzureIps 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: marcdev
  name: 'AllowAllWindowsAzureIps'
  properties: {
    endIpAddress: '0.0.0.0'
    startIpAddress: '0.0.0.0'
  }
}

resource marcdev_PikeVPN 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: marcdev
  name: 'PikeVPN'
  properties: {
    endIpAddress: '104.218.24.255'
    startIpAddress: '104.218.24.0'
  }
}

resource marcdev_ServiceManaged 'Microsoft.Sql/servers/keys@2025-02-01-preview' = {
  parent: marcdev
  kind: 'servicemanaged'
  name: 'ServiceManaged'
  properties: {
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_securityAlertPolicies_marcdev_Default 'Microsoft.Sql/servers/securityAlertPolicies@2025-02-01-preview' = {
  parent: marcdev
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

resource Microsoft_Sql_servers_sqlVulnerabilityAssessments_marcdev_Default 'Microsoft.Sql/servers/sqlVulnerabilityAssessments@2025-02-01-preview' = {
  parent: marcdev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource Microsoft_Sql_servers_vulnerabilityAssessments_marcdev_Default 'Microsoft.Sql/servers/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: marcdev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
    storageContainerPath: null
  }
}

resource MARC_Dev_Service 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'app,linux'
  location: 'East US'
  name: 'MARC-Dev-Service'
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
        name: 'marc-dev-service.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'marc-dev-service.scm.azurewebsites.net'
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
    serverFarmId: ASP_MARCDev_b378.id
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
}

resource MARC_Dev_Service_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: MARC_Dev_Service
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
}

resource MARC_Dev_Service_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: MARC_Dev_Service
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
}

resource MARC_Dev_Service_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: MARC_Dev_Service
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
    managedServiceIdentityId: 2303
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publishingUsername: '$MARC-Dev-Service'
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
}

resource MARC_Dev_Service_marc_dev_service_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: MARC_Dev_Service
  location: 'East US'
  name: 'marc-dev-service.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'MARC-Dev-Service'
  }
}

resource MARC_Dev_Website_default 'Microsoft.Web/staticSites/basicAuth@2024-11-01' = {
  parent: MARC_Dev_Website
  location: 'Central US'
  name: 'default'
  properties: {
    applicableEnvironmentsMode: 'SpecifiedEnvironments'
  }
}

resource marc_service_dev_fd_policy_api_dev_marcevent_com 'Microsoft.Cdn/profiles/customdomains@2025-12-01' = {
  parent: marc_service_dev_fd_policy
  name: 'api-dev-marcevent-com'
  properties: {
    hostName: 'api.dev.marcevent.com'
    tlsSettings: {
      certificateType: 'ManagedCertificate'
      cipherSuiteSetType: 'TLS12_2022'
      minimumTlsVersion: 'TLS12'
      secret: {
        id: marc_service_dev_fd_policy_2cda9d82_e29b_45e5_ba94_1400115c5cc0_api_dev_marcevent_com.id
      }
    }
  }
}

resource marc_website_dev_fd_Policy_dev_marcevent_com 'Microsoft.Cdn/profiles/customdomains@2025-12-01' = {
  parent: marc_website_dev_fd_Policy
  name: 'dev-marcevent-com'
  properties: {
    hostName: 'dev.marcevent.com'
    tlsSettings: {
      certificateType: 'ManagedCertificate'
      cipherSuiteSetType: 'TLS12_2022'
      minimumTlsVersion: 'TLS12'
      secret: {
        id: marc_website_dev_fd_Policy_26b2a28c_283c_4f1a_9222_122c7fc44c93_dev_marcevent_com.id
      }
    }
  }
}

resource marc_website_dev_fd_Policy_www_dev_marcevent_com 'Microsoft.Cdn/profiles/customdomains@2025-12-01' = {
  parent: marc_website_dev_fd_Policy
  name: 'www-dev-marcevent-com'
  properties: {
    hostName: 'www.dev.marcevent.com'
    tlsSettings: {
      certificateType: 'ManagedCertificate'
      cipherSuiteSetType: 'TLS12_2022'
      minimumTlsVersion: 'TLS12'
      secret: {
        id: marc_website_dev_fd_Policy_26b2a28c_283c_4f1a_9222_122c7fc44c93_www_dev_marcevent_com.id
      }
    }
  }
}

resource marc_service_dev_fd_policy_default_origin_group_default_origin 'Microsoft.Cdn/profiles/origingroups/origins@2025-12-01' = {
  parent: marc_service_dev_fd_policy_default_origin_group
  name: 'default-origin'
  properties: {
    enabledState: 'Enabled'
    enforceCertificateNameCheck: true
    hostName: 'marc-dev-service.azurewebsites.net'
    httpPort: 80
    httpsPort: 443
    originHostHeader: 'marc-dev-service.azurewebsites.net'
    priority: 1
    weight: 1000
  }
  dependsOn: [
    marc_service_dev_fd_policy
  ]
}

resource marc_website_dev_fd_Policy_default_origin_group_default_origin 'Microsoft.Cdn/profiles/origingroups/origins@2025-12-01' = {
  parent: marc_website_dev_fd_Policy_default_origin_group
  name: 'default-origin'
  properties: {
    enabledState: 'Enabled'
    enforceCertificateNameCheck: true
    hostName: 'ambitious-cliff-0a78eed10.1.azurestaticapps.net'
    httpPort: 80
    httpsPort: 443
    originHostHeader: 'ambitious-cliff-0a78eed10.1.azurestaticapps.net'
    priority: 1
    weight: 1000
  }
  dependsOn: [
    marc_website_dev_fd_Policy
  ]
}

resource marc_service_dev_fd_policy_Marc_Dev_KeyVault_marcevent_latest 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_service_dev_fd_policy
  name: 'Marc-Dev-KeyVault-marcevent-latest'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2022-07-16T11:07:39+00:00'
      secretSource: {
        id: resourceId('Microsoft.KeyVault/vaults/secrets', 'Marc-Dev-KeyVault', 'marcevent')
      }
      secretVersion: 'e5838bef73c84d24913e9a94825b3d26'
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

resource marc_service_dev_fd_policy_Marc_Dev_KeyVault_MarceventSAN2013_b035a8a025fc4133afba830f3b8e09d7 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_service_dev_fd_policy
  name: 'Marc-Dev-KeyVault-MarceventSAN2013-b035a8a025fc4133afba830f3b8e09d7'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2025-07-16T16:39:31+00:00'
      secretSource: {
        id: resourceId('Microsoft.KeyVault/vaults/secrets', 'Marc-Dev-KeyVault', 'MarceventSAN2013')
      }
      secretVersion: 'b035a8a025fc4133afba830f3b8e09d7'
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

resource marc_service_dev_fd_policy_Marc_Dev_KeyVault_MarceventSAN2013_latest 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_service_dev_fd_policy
  name: 'Marc-Dev-KeyVault-MarceventSAN2013-latest'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2025-07-16T16:39:31+00:00'
      secretSource: {
        id: resourceId('Microsoft.KeyVault/vaults/secrets', 'Marc-Dev-KeyVault', 'MarceventSAN2013')
      }
      secretVersion: 'b035a8a025fc4133afba830f3b8e09d7'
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

resource marc_website_dev_fd_Policy_Marc_Dev_KeyVault_marcevent_latest 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_website_dev_fd_Policy
  name: 'Marc-Dev-KeyVault-marcevent-latest'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2022-07-16T11:07:39+00:00'
      secretSource: {
        id: resourceId('Microsoft.KeyVault/vaults/secrets', 'Marc-Dev-KeyVault', 'marcevent')
      }
      secretVersion: 'e5838bef73c84d24913e9a94825b3d26'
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

resource marc_website_dev_fd_Policy_Marc_Dev_KeyVault_MarceventSAN2013_b035a8a025fc4133afba830f3b8e09d7 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_website_dev_fd_Policy
  name: 'Marc-Dev-KeyVault-MarceventSAN2013-b035a8a025fc4133afba830f3b8e09d7'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2025-07-16T16:39:31+00:00'
      secretSource: {
        id: resourceId('Microsoft.KeyVault/vaults/secrets', 'Marc-Dev-KeyVault', 'MarceventSAN2013')
      }
      secretVersion: 'b035a8a025fc4133afba830f3b8e09d7'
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

resource marc_website_dev_fd_Policy_Marc_Dev_KeyVault_MarceventSAN2013_latest 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_website_dev_fd_Policy
  name: 'Marc-Dev-KeyVault-MarceventSAN2013-latest'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2025-07-16T16:39:31+00:00'
      secretSource: {
        id: resourceId('Microsoft.KeyVault/vaults/secrets', 'Marc-Dev-KeyVault', 'MarceventSAN2013')
      }
      secretVersion: 'b035a8a025fc4133afba830f3b8e09d7'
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

resource marcdev_MARC_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: marcdev_MARC
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    marcdev
  ]
}

resource marcdev_marcdev_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: marcdev_marcdev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    marcdev
  ]
}

resource marcdev_MARC_CreateIndex 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: marcdev_MARC
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    marcdev
  ]
}

resource marcdev_MARC_DbParameterization 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: marcdev_MARC
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    marcdev
  ]
}

resource marcdev_MARC_DefragmentIndex 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: marcdev_MARC
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    marcdev
  ]
}

resource marcdev_MARC_DropIndex 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: marcdev_MARC
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    marcdev
  ]
}

resource marcdev_MARC_ForceLastGoodPlan 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: marcdev_MARC
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_marcdev_MARC_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: marcdev_MARC
  location: 'Central US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_marcdev_marcdev_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: marcdev_marcdev
  location: 'Central US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_marcdev_MARC_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: marcdev_MARC
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_marcdev_marcdev_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: marcdev_marcdev
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_backupLongTermRetentionPolicies_marcdev_MARC_default 'Microsoft.Sql/servers/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: marcdev_MARC
  name: 'default'
  properties: {
    monthlyRetention: 'PT0S'
    timeBasedImmutability: 'Disabled'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_backupLongTermRetentionPolicies_marcdev_marcdev_default 'Microsoft.Sql/servers/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: marcdev_marcdev
  name: 'default'
  properties: {
    monthlyRetention: 'PT0S'
    timeBasedImmutability: 'Disabled'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_backupShortTermRetentionPolicies_marcdev_MARC_default 'Microsoft.Sql/servers/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: marcdev_MARC
  name: 'default'
  properties: {
    diffBackupIntervalInHours: 24
    retentionDays: 7
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_backupShortTermRetentionPolicies_marcdev_marcdev_default 'Microsoft.Sql/servers/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: marcdev_marcdev
  name: 'default'
  properties: {
    diffBackupIntervalInHours: 12
    retentionDays: 7
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_marcdev_MARC_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: marcdev_MARC
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_marcdev_marcdev_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: marcdev_marcdev
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_marcdev_MARC_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: marcdev_MARC
  name: 'Default'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_marcdev_marcdev_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: marcdev_marcdev
  name: 'Default'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    marcdev
  ]
}

resource marcdev_MARC_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: marcdev_MARC
  name: 'Current'
  properties: {}
  dependsOn: [
    marcdev
  ]
}

resource marcdev_marcdev_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: marcdev_marcdev
  name: 'Current'
  properties: {}
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_marcdev_MARC_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: marcdev_MARC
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
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_marcdev_marcdev_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: marcdev_marcdev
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
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_marcdev_MARC_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: marcdev_MARC
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_marcdev_marcdev_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: marcdev_marcdev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_marcdev_MARC_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: marcdev_MARC
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    marcdev
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_marcdev_marcdev_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: marcdev_marcdev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    marcdev
  ]
}

resource MARC_Dev_Service_restore_a9ee 'Microsoft.Web/sites/slots@2024-11-01' = {
  parent: MARC_Dev_Service
  kind: 'app,linux'
  location: 'East US'
  name: 'restore-a9ee'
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
        name: 'marc-dev-service-restore-a9ee.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'marc-dev-service-restore-a9ee.scm.azurewebsites.net'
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
    reserved: true
    scmSiteAlsoStopped: false
    serverFarmId: ASP_MARCDev_b378.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      linuxFxVersion: 'NODE|16-lts'
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
}

resource MARC_Dev_Service_restore_a9ee_ftp 'Microsoft.Web/sites/slots/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: MARC_Dev_Service_restore_a9ee
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
  dependsOn: [
    MARC_Dev_Service
  ]
}

resource MARC_Dev_Service_restore_a9ee_scm 'Microsoft.Web/sites/slots/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: MARC_Dev_Service_restore_a9ee
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  dependsOn: [
    MARC_Dev_Service
  ]
}

resource MARC_Dev_Service_restore_a9ee_web 'Microsoft.Web/sites/slots/config@2024-11-01' = {
  parent: MARC_Dev_Service_restore_a9ee
  location: 'East US'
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
    linuxFxVersion: 'NODE|16-lts'
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publishingUsername: '$MARC-Dev-Service__restore-a9ee'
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
  dependsOn: [
    MARC_Dev_Service
  ]
}

resource MARC_Dev_Service_restore_a9ee_marc_dev_service_restore_a9ee_azurewebsites_net 'Microsoft.Web/sites/slots/hostNameBindings@2024-11-01' = {
  parent: MARC_Dev_Service_restore_a9ee
  location: 'East US'
  name: 'marc-dev-service-restore-a9ee.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'MARC-Dev-Service(restore-a9ee)'
  }
  dependsOn: [
    MARC_Dev_Service
  ]
}

resource marc_service_dev_fd_policy_marc_service_dev_default_route 'Microsoft.Cdn/profiles/afdendpoints/routes@2025-12-01' = {
  parent: marc_service_dev_fd_policy_marc_service_dev
  name: 'default-route'
  properties: {
    customDomains: []
    enabledState: 'Enabled'
    forwardingProtocol: 'MatchRequest'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Enabled'
    originGroup: {
      id: marc_service_dev_fd_policy_default_origin_group.id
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
    marc_service_dev_fd_policy
  ]
}

resource marc_service_dev_fd_policy_marc_service_dev_api_dev_marcevent_com 'Microsoft.Cdn/profiles/afdendpoints/routes@2025-12-01' = {
  parent: marc_service_dev_fd_policy_marc_service_dev
  name: 'api-dev-marcevent-com'
  properties: {
    customDomains: [
      {
        id: marc_service_dev_fd_policy_api_dev_marcevent_com.id
      }
    ]
    enabledState: 'Enabled'
    forwardingProtocol: 'MatchRequest'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Disabled'
    originGroup: {
      id: marc_service_dev_fd_policy_default_origin_group.id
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
    marc_service_dev_fd_policy
  ]
}

resource marc_website_dev_fd_Policy_marc_website_dev_default_route 'Microsoft.Cdn/profiles/afdendpoints/routes@2025-12-01' = {
  parent: marc_website_dev_fd_Policy_marc_website_dev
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
    customDomains: [
      {
        id: marc_website_dev_fd_Policy_www_dev_marcevent_com.id
      }
    ]
    enabledState: 'Enabled'
    forwardingProtocol: 'MatchRequest'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Enabled'
    originGroup: {
      id: marc_website_dev_fd_Policy_default_origin_group.id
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
    marc_website_dev_fd_Policy
  ]
}

resource marc_website_dev_fd_Policy_marc_website_dev_dev_marcevent_com 'Microsoft.Cdn/profiles/afdendpoints/routes@2025-12-01' = {
  parent: marc_website_dev_fd_Policy_marc_website_dev
  name: 'dev-marcevent-com'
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
        id: marc_website_dev_fd_Policy_dev_marcevent_com.id
      }
    ]
    enabledState: 'Enabled'
    forwardingProtocol: 'MatchRequest'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Disabled'
    originGroup: {
      id: marc_website_dev_fd_Policy_default_origin_group.id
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
    marc_website_dev_fd_Policy
  ]
}

resource marc_service_dev_fd_policy_MARCServiceWAFPolicy_413ef50c 'Microsoft.Cdn/profiles/securitypolicies@2025-12-01' = {
  parent: marc_service_dev_fd_policy
  name: 'MARCServiceWAFPolicy-413ef50c'
  properties: {
    parameters: {
      associations: [
        {
          domains: [
            {
              id: marc_service_dev_fd_policy_marc_service_dev.id
              isActive: true
            }
            {
              id: marc_service_dev_fd_policy_api_dev_marcevent_com.id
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
        id: MARCServiceWAFPolicy.id
      }
    }
  }
}

resource marc_website_dev_fd_Policy_MARCWebsiteWAFPolicy_bf572cf5 'Microsoft.Cdn/profiles/securitypolicies@2025-12-01' = {
  parent: marc_website_dev_fd_Policy
  name: 'MARCWebsiteWAFPolicy-bf572cf5'
  properties: {
    parameters: {
      associations: [
        {
          domains: [
            {
              id: marc_website_dev_fd_Policy_dev_marcevent_com.id
              isActive: true
            }
            {
              id: marc_website_dev_fd_Policy_marc_website_dev.id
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
        id: MARCWebsiteWAFPolicy.id
      }
    }
  }
}

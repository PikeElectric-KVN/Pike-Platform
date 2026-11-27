// workloads/field-services/prod/rg-pike-photo-prod/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-pike-photo-prod' (368a720d-0c06-465b-aefe-9d5645f77283), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (1337 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   14  app-artifact: functions are deployed by the app's own pipeline
//   6  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   13  app-insights-default: default smart-detection rules
//   7  azure-managed-backup: backups are created and expired by Azure
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   568  postgres-default-parameter: server parameter at its system default
//   3  secret: secrets never belong in code; values are managed outside Git

resource cae_pike_photo_prod 'Microsoft.App/managedEnvironments@2026-01-01' = {
  location: 'East US 2'
  name: 'cae-pike-photo-prod'
  properties: {
    appLogsConfiguration: {}
    customDomainConfiguration: {}
    daprConfiguration: {}
    infrastructureResourceGroup: 'ME_cae-pike-photo-prod_rg-pike-photo-prod_eastus2'
    kedaConfiguration: {}
    peerAuthentication: {
      mtls: {
        enabled: false
      }
    }
    peerTrafficConfiguration: {
      encryption: {
        enabled: false
      }
    }
    publicNetworkAccess: 'Disabled'
    vnetConfiguration: {
      infrastructureSubnetId: '/subscriptions/368a720d-0c06-465b-aefe-9d5645f77283/resourceGroups/rg-fieldservices-platform-prod/providers/Microsoft.Network/virtualNetworks/vnet-fieldservices-prod/subnets/snet-container-apps'
      internal: true
    }
    workloadProfiles: [
      {
        name: 'Consumption'
        workloadProfileType: 'Consumption'
      }
    ]
    zoneRedundant: false
  }
  tags: {
    brd: 'BRD-2026-0142'
    environment: 'prod'
    project: 'field-photo-conversion-pipeline'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi 'Microsoft.DBforPostgreSQL/flexibleServers@2026-04-01-preview' = {
  location: 'East US 2'
  name: 'psql-pike-photo-prod-aaslslyxx4cpi'
  properties: {
    administratorLogin: 'pikephoto'
    authConfig: {
      activeDirectoryAuth: 'Disabled'
      passwordAuth: 'Enabled'
    }
    availabilityZone: '2'
    backup: {
      backupRetentionDays: 7
      geoRedundantBackup: 'Disabled'
    }
    dataEncryption: {
      type: 'SystemManaged'
    }
    highAvailability: {
      mode: 'Disabled'
    }
    fipsMode: 'Disabled' // live value; omitted by the export (adoption, 2026-09-28)
    maintenanceWindow: {
      customWindow: 'Enabled'
      dayOfWeek: 0
      startHour: 3
      startMinute: 0
    }
    network: {
      publicNetworkAccess: 'Enabled'
    }
    replica: {
      role: 'Primary'
    }
    replicationRole: 'Primary'
    storage: {
      autoGrow: 'Disabled'
      iops: 120
      storageSizeGB: 32
      tier: 'P4'
      type: 'Premium_LRS'
    }
    version: '16'
  }
  sku: {
    name: 'Standard_D2ds_v4'
    tier: 'GeneralPurpose'
  }
  tags: {
    brd: 'BRD-2026-0142'
    environment: 'prod'
    project: 'field-photo-conversion-pipeline'
  }
}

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

resource kv_pike_prod_aaslslyxxv2 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-pike-prod-aaslslyxxv2'
  properties: {
    accessPolicies: []
    enablePurgeProtection: true
    enableRbacAuthorization: true
    enableSoftDelete: true
    enabledForDeployment: false
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kv-pike-prod-aaslslyxxv2.vault.azure.net/'
  }
  tags: {
    brd: 'BRD-2026-0142'
    environment: 'prod'
    project: 'field-photo-conversion-pipeline'
  }
}

resource id_pike_photo_dashboard_acrpull 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  location: 'eastus'
  name: 'id-pike-photo-dashboard-acrpull'
  properties: {
    assignmentRestrictions: {
      providers: []
    }
    isolationScope: 'None'
  }
}

resource log_pike_photo_prod 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'log-pike-photo-prod'
  properties: {
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
      legacy: 0
      searchVersion: 1
    }
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
    retentionInDays: 90
    sku: {
      name: 'PerGB2018'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
  tags: {
    brd: 'BRD-2026-0142'
    environment: 'prod'
    project: 'field-photo-conversion-pipeline'
  }
}

resource stpikephotoprodaaslslyxx 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'stpikephotoprodaaslslyxx'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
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
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      bypass: 'None'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    publicNetworkAccess: 'Enabled'
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
  tags: {
    brd: 'BRD-2026-0142'
    environment: 'prod'
    project: 'field-photo-conversion-pipeline'
  }
}

resource plan_pike_photo_prod 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'elastic'
  location: 'East US'
  name: 'plan-pike-photo-prod'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: true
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
    family: 'EP'
    name: 'EP1'
    size: 'EP1'
    tier: 'ElasticPremium'
  }
  tags: {
    brd: 'BRD-2026-0142'
    environment: 'prod'
    project: 'field-photo-conversion-pipeline'
  }
}

resource ca_pike_photo_prod_aaslslyxx4cpi_current 'Microsoft.App/containerApps/authConfigs@2026-01-01' = {
  parent: ca_pike_photo_prod_aaslslyxx4cpi
  name: 'current'
  properties: {
    encryptionSettings: {}
    globalValidation: {
      redirectToProvider: 'azureactivedirectory'
      unauthenticatedClientAction: 'RedirectToLoginPage'
    }
    identityProviders: {
      azureActiveDirectory: {
        isAutoProvisioned: false
        registration: {
          clientId: '40d5f2ac-960d-427d-8cec-02a2be44b8c2'
          clientSecretSettingName: 'msft-auth-secret'
        }
      }
    }
    platform: {
      enabled: true
    }
  }
}

resource cae_pike_photo_prod_e320277d_56bd_4b30_903f_800c851ebdd7_3c51e234_1e6c_495a_9471_ed4008ba0ba0 'Microsoft.App/managedEnvironments/privateEndpointConnections@2026-01-01' = {
  parent: cae_pike_photo_prod
  location: 'eastus2'
  name: 'e320277d-56bd-4b30-903f-800c851ebdd7-3c51e234-1e6c-495a-9471-ed4008ba0ba0'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionsRequired: 'None'
      description: 'Front Door origin for og-pike-photo-prod'
      status: 'Approved'
    }
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_Default 'Microsoft.DBforPostgreSQL/flexibleServers/advancedThreatProtectionSettings@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_archive_command 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'archive_command'
  properties: {
    source: 'user-override'
    value: 'BlobLogUpload.sh %f %p'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_archive_mode 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'archive_mode'
  properties: {
    source: 'user-override'
    value: 'always'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_authentication_timeout 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'authentication_timeout'
  properties: {
    source: 'user-override'
    value: '30'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_config_file 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'config_file'
  properties: {
    source: 'user-override'
    value: '/datadrive/pg/data/postgresql.conf'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_cron_host 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'cron.host'
  properties: {
    source: 'user-override'
    value: '/tmp'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_cron_log_min_messages 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'cron.log_min_messages'
  properties: {
    source: 'user-override'
    value: 'warning'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_data_checksums 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'data_checksums'
  properties: {
    source: 'user-override'
    value: 'on'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_data_directory 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'data_directory'
  properties: {
    source: 'user-override'
    value: '/datadrive/pg/data'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_data_directory_mode 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'data_directory_mode'
  properties: {
    source: 'user-override'
    value: '0700'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_default_toast_compression 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'default_toast_compression'
  properties: {
    source: 'user-override'
    value: 'lz4'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_duckdb_enable_external_access 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'duckdb.enable_external_access'
  properties: {
    source: 'user-override'
    value: 'off'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_duckdb_postgres_role 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'duckdb.postgres_role'
  properties: {
    source: 'user-override'
    value: 'azure_pg_duckdb_admin'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_hba_file 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'hba_file'
  properties: {
    source: 'user-override'
    value: '/datadrive/pg/data/pg_hba.conf'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_ident_file 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'ident_file'
  properties: {
    source: 'user-override'
    value: '/datadrive/pg/data/pg_ident.conf'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_lc_messages 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'lc_messages'
  properties: {
    source: 'user-override'
    value: 'en_US.utf8'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_lc_time 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'lc_time'
  properties: {
    source: 'user-override'
    value: 'en_US.utf8'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_listen_addresses 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'listen_addresses'
  properties: {
    source: 'user-override'
    value: '*'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_log_file_mode 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'log_file_mode'
  properties: {
    source: 'user-override'
    value: '0600'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_log_rotation_age 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'log_rotation_age'
  properties: {
    source: 'user-override'
    value: '60'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_log_rotation_size 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'log_rotation_size'
  properties: {
    source: 'user-override'
    value: '102400'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_log_timezone 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'log_timezone'
  properties: {
    source: 'user-override'
    value: 'UTC'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_max_stack_depth 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'max_stack_depth'
  properties: {
    source: 'user-override'
    value: '2048'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_pgbouncer_enabled 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'pgbouncer.enabled'
  properties: {
    source: 'user-override'
    value: 'true'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_server_encoding 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'server_encoding'
  properties: {
    source: 'user-override'
    value: 'UTF8'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_server_version 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'server_version'
  properties: {
    source: 'user-override'
    value: '16.15'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_server_version_num 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'server_version_num'
  properties: {
    source: 'user-override'
    value: '160015'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_shared_memory_size 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'shared_memory_size'
  properties: {
    source: 'user-override'
    value: '2192'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_shared_memory_size_in_huge_pages 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'shared_memory_size_in_huge_pages'
  properties: {
    source: 'user-override'
    value: '1096'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_ssl 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'ssl'
  properties: {
    source: 'user-override'
    value: 'on'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_ssl_ca_file 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'ssl_ca_file'
  properties: {
    source: 'user-override'
    value: '/datadrive/certs/ca.pem'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_ssl_cert_file 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'ssl_cert_file'
  properties: {
    source: 'user-override'
    value: '/datadrive/certs/cert.pem'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_ssl_ciphers 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'ssl_ciphers'
  properties: {
    source: 'user-override'
    value: 'ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305:ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_ssl_key_file 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'ssl_key_file'
  properties: {
    source: 'user-override'
    value: '/datadrive/certs/key.pem'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_temp_tablespaces 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'temp_tablespaces'
  properties: {
    source: 'user-override'
    value: 'temptblspace'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_timezone_abbreviations 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'timezone_abbreviations'
  properties: {
    source: 'user-override'
    value: 'Default'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_unix_socket_directories 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'unix_socket_directories'
  properties: {
    source: 'user-override'
    value: '/tmp,/tmp/tuning_sockets'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_unix_socket_permissions 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'unix_socket_permissions'
  properties: {
    source: 'user-override'
    value: '0777'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_wal_keep_size 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'wal_keep_size'
  properties: {
    source: 'user-override'
    value: '400'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_azure_maintenance 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'azure_maintenance'
  properties: {
    charset: 'UTF8'
    collation: 'en_US.utf8'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_azure_sys 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'azure_sys'
  properties: {
    charset: 'UTF8'
    collation: 'en_US.utf8'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_pike_photo_pipeline 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'pike_photo_pipeline'
  properties: {
    charset: 'UTF8'
    collation: 'en_US.utf8'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_postgres 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'postgres'
  properties: {
    charset: 'UTF8'
    collation: 'en_US.utf8'
  }
}

resource psql_pike_photo_prod_aaslslyxx4cpi_AllowAllAzureServicesAndResourcesWithinAzureIps 'Microsoft.DBforPostgreSQL/flexibleServers/firewallRules@2026-04-01-preview' = {
  parent: psql_pike_photo_prod_aaslslyxx4cpi
  name: 'AllowAllAzureServicesAndResourcesWithinAzureIps'
  properties: {
    endIpAddress: '0.0.0.0'
    startIpAddress: '0.0.0.0'
    sourceAddressPrefixes: [
      'AzureCloud' // live value; omitted by the export (adoption, 2026-09-28)
    ]
  }
}

resource appi_pike_photo_prod 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'appi-pike-photo-prod'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: log_pike_photo_prod.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
  tags: {
    brd: 'BRD-2026-0142'
    environment: 'prod'
    project: 'field-photo-conversion-pipeline'
  }
}

resource stpikephotoprodaaslslyxx_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: stpikephotoprodaaslslyxx
  name: 'default'
  properties: {
    containerDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      days: 7
      enabled: true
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

resource Microsoft_Storage_storageAccounts_fileServices_stpikephotoprodaaslslyxx_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: stpikephotoprodaaslslyxx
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

resource Microsoft_Storage_storageAccounts_queueServices_stpikephotoprodaaslslyxx_default 'Microsoft.Storage/storageAccounts/queueServices@2026-04-01' = {
  parent: stpikephotoprodaaslslyxx
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    // Live values (logging off); omitted by the export (adoption, 2026-09-28).
    logging: {
      delete: false
      read: false
      write: false
      version: '1.0'
      retentionPolicy: {
        enabled: false
      }
    }
  }
}

resource Microsoft_Storage_storageAccounts_tableServices_stpikephotoprodaaslslyxx_default 'Microsoft.Storage/storageAccounts/tableServices@2026-04-01' = {
  parent: stpikephotoprodaaslslyxx
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
  }
}

resource func_pike_photo_prod_aaslslyxx4cpi 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'func-pike-photo-prod-aaslslyxx4cpi'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: '44F5FDF1B3E87CF3733EEFF349C92B823C26A449560597C48345134EB6F5998D'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'func-pike-photo-prod-aaslslyxx4cpi.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'func-pike-photo-prod-aaslslyxx4cpi.scm.azurewebsites.net'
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
    serverFarmId: plan_pike_photo_prod.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: true
      linuxFxVersion: 'NODE|20'
      minimumElasticInstanceCount: 1
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    brd: 'BRD-2026-0142'
    environment: 'prod'
    project: 'field-photo-conversion-pipeline'
  }
}

resource func_pike_photo_prod_aaslslyxx4cpi_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_pike_photo_prod_aaslslyxx4cpi
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    brd: 'BRD-2026-0142'
    environment: 'prod'
    project: 'field-photo-conversion-pipeline'
  }
}

resource func_pike_photo_prod_aaslslyxx4cpi_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: func_pike_photo_prod_aaslslyxx4cpi
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    brd: 'BRD-2026-0142'
    environment: 'prod'
    project: 'field-photo-conversion-pipeline'
  }
}

resource func_pike_photo_prod_aaslslyxx4cpi_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: func_pike_photo_prod_aaslslyxx4cpi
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
    ]
    detailedErrorLoggingEnabled: false
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'Disabled'
    functionAppScaleLimit: 0
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: true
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
    linuxFxVersion: 'NODE|20'
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    managedServiceIdentityId: 17426
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 1
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 1
    publishingUsername: '$func-pike-photo-prod-aaslslyxx4cpi'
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
        preloadEnabled: false
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    brd: 'BRD-2026-0142'
    environment: 'prod'
    project: 'field-photo-conversion-pipeline'
  }
}

resource func_pike_photo_prod_aaslslyxx4cpi_func_pike_photo_prod_aaslslyxx4cpi_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: func_pike_photo_prod_aaslslyxx4cpi
  location: 'East US'
  name: 'func-pike-photo-prod-aaslslyxx4cpi.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'func-pike-photo-prod-aaslslyxx4cpi'
  }
}

resource ca_pike_photo_prod_aaslslyxx4cpi 'Microsoft.App/containerapps@2026-01-01' = {
  identity: {
    type: 'SystemAssigned, UserAssigned'
    userAssignedIdentities: {
      '/subscriptions/368a720d-0c06-465b-aefe-9d5645f77283/resourcegroups/rg-pike-photo-prod/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-pike-photo-dashboard-acrpull': {}
    }
  }
  location: 'East US 2'
  name: 'ca-pike-photo-prod-aaslslyxx4cpi'
  properties: {
    configuration: {
      activeRevisionsMode: 'Single'
      identitySettings: []
      ingress: {
        allowInsecure: false
        exposedPort: 0
        external: true
        ipSecurityRestrictions: []
        targetPort: 3001
        traffic: [
          {
            latestRevision: true
            weight: 100
          }
        ]
        transport: 'Auto'
      }
      registries: [
        {
          identity: id_pike_photo_dashboard_acrpull.id
          server: 'crpikephotosandboxq5pzwkbwkgx6y.azurecr.io'
        }
      ]
      secrets: [
        {
          identity: 'system'
          keyVaultUrl: 'https://kv-pike-prod-aaslslyxxv2.vault.azure.net/secrets/database-url'
          name: 'database-url'
        }
        {
          identity: 'system'
          keyVaultUrl: 'https://kv-pike-prod-aaslslyxxv2.vault.azure.net/secrets/graph-client-secret'
          name: 'graph-client-secret'
        }
        {
          identity: 'system'
          keyVaultUrl: 'https://kv-pike-prod-aaslslyxxv2.vault.azure.net/secrets/dashboard-auth-secret'
          name: 'msft-auth-secret'
        }
      ]
    }
    environmentId: cae_pike_photo_prod.id
    managedEnvironmentId: cae_pike_photo_prod.id
    template: {
      containers: [
        {
          env: [
            {
              name: 'APPLICATIONINSIGHTS_CONNECTION_STRING'
              value: 'InstrumentationKey=ecab782e-c8fb-49ce-ac3b-8e13a9375407;IngestionEndpoint=https://eastus-8.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus.livediagnostics.monitor.azure.com/;ApplicationId=e2ff7e31-9d70-441c-85f5-f7646779efa2'
            }
            {
              name: 'PIPELINE_MODE'
              value: 'test'
            }
            {
              name: 'DASHBOARD_API_PORT'
              value: '3001'
            }
            {
              name: 'DASHBOARD_DIST'
              value: '/app/dashboard/dist'
            }
            {
              name: 'DATABASE_URL'
              secretRef: 'database-url'
            }
            {
              name: 'AZURE_CLIENT_SECRET'
              secretRef: 'graph-client-secret'
            }
          ]
          image: 'crpikephotosandboxq5pzwkbwkgx6y.azurecr.io/pike-photo-demo:34389496477'
          name: 'dashboard'
          resources: {
            cpu: json('1')
            memory: '2Gi'
          }
        }
      ]
      scale: {
        cooldownPeriod: 300
        maxReplicas: 1
        minReplicas: 1
        pollingInterval: 30
      }
    }
    workloadProfileName: 'Consumption'
  }
  tags: {
    brd: 'BRD-2026-0142'
    environment: 'prod'
    project: 'field-photo-conversion-pipeline'
  }
}

resource stpikephotoprodaaslslyxx_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stpikephotoprodaaslslyxx_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stpikephotoprodaaslslyxx
  ]
}

resource stpikephotoprodaaslslyxx_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stpikephotoprodaaslslyxx_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stpikephotoprodaaslslyxx
  ]
}

resource stpikephotoprodaaslslyxx_default_convert_file_queue 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_queueServices_stpikephotoprodaaslslyxx_default
  name: 'convert-file-queue'
  properties: {
    metadata: {}
  }
  dependsOn: [
    stpikephotoprodaaslslyxx
  ]
}

resource stpikephotoprodaaslslyxx_default_convert_root_queue 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_queueServices_stpikephotoprodaaslslyxx_default
  name: 'convert-root-queue'
  properties: {
    metadata: {}
  }
  dependsOn: [
    stpikephotoprodaaslslyxx
  ]
}

resource stpikephotoprodaaslslyxx_default_reconciliation_root_queue 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_queueServices_stpikephotoprodaaslslyxx_default
  name: 'reconciliation-root-queue'
  properties: {
    metadata: {}
  }
  dependsOn: [
    stpikephotoprodaaslslyxx
  ]
}

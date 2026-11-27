// workloads/pavel-gaevsky-sandbox/prod/asset-hub-rg/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'asset-hub-rg' (600f0010-8116-467f-b837-7808784ac833), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (11); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   2  Microsoft.App/containerapps properties.configuration.secrets (name=appinsights-connection-string): value not returned by export; any env var referencing it via secretRef was dropped too
//   1  Microsoft.App/containerapps properties.configuration.secrets (name=auth-secret): value not returned by export; any env var referencing it via secretRef was dropped too
//   1  Microsoft.App/containerapps properties.configuration.secrets (name=azure-ad-client-id): value not returned by export; any env var referencing it via secretRef was dropped too
//   1  Microsoft.App/containerapps properties.configuration.secrets (name=azure-ad-client-secret): value not returned by export; any env var referencing it via secretRef was dropped too
//   2  Microsoft.App/containerapps properties.configuration.secrets (name=database-url): value not returned by export; any env var referencing it via secretRef was dropped too
//   1  Microsoft.App/containerapps properties.configuration.secrets (name=flask-secret-key): value not returned by export; any env var referencing it via secretRef was dropped too
//   1  Microsoft.App/containerapps properties.configuration.secrets (name=jira-cloud-id): value not returned by export; any env var referencing it via secretRef was dropped too
//   1  Microsoft.App/containerapps properties.configuration.secrets (name=jira-email): value not returned by export; any env var referencing it via secretRef was dropped too
//   1  Microsoft.App/containerapps properties.configuration.secrets (name=jira-token): value not returned by export; any env var referencing it via secretRef was dropped too
//
// Curated out of the export (1313 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   5  acr-system-scope-map: system-defined _repositories_* scope map
//   13  app-insights-default: default smart-detection rules
//   7  azure-managed-backup: backups are created and expired by Azure
//   686  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   561  postgres-default-parameter: server parameter at its system default
//   2  postgres-engine-version: server_version and server_version_num report the running PostgreSQL version, which Azure changes during managed minor-version upgrades. They are read-only outputs, not settable parameters, so no template can hold them steady
//
// Excluded by hand, not curated (GAPS.md this adoption's entry, same shape as
// #79/#83/#85): two resources are left out of this unit entirely.
//   - `asset_hub_prod_migrate_job` is Microsoft.App/jobs, and
//     ci/units/lib/export-curation.jq's strip_valueless_container_secrets only
//     matches microsoft.app/containerapps, so its valueless
//     `database-url-admin`/`app-db-password` secrets (name only, no value or
//     keyVaultUrl) and the env vars referencing them via secretRef pass
//     through uncurated. A first pass stripped just those by hand (the same
//     transform the jq rule already does for containerapps), but that leaves
//     one middle env entry (APP_DB_USER) surrounded by two removed ones, and
//     what-if's array diff doesn't recognize that as a clean deletion --
//     confirmed via a direct `az deployment group what-if`, it reports a
//     mangled positional diff on the one remaining entry instead of a clean
//     removal of the dropped two, the same confusion seen on
//     `asset_hub_prod_nextjs` below. Excluding the whole job avoids it.
//   - `asset_hub_prod_nextjs` (Microsoft.App/containerapps) has 5 valueless
//     secrets interleaved among 6 real env vars (auth-secret, database-url,
//     azure-ad-client-id/-secret, appinsights-connection-string). Once
//     export-curation.jq strips the 5 secretRef env entries, what-if's array
//     diff pairs the remaining 6 real entries against the *wrong* live
//     indices (live still has 11 elements) and reports bogus property-removal
//     + adoption-drift on every one of them, confirmed via a direct `az
//     deployment group what-if` against this exact template. This differs
//     from `asset_hub_prod_flask` right above (6 valueless secrets, but all
//     contiguous at the start of the array): there, what-if's diff correctly
//     recognizes a clean leading-run deletion and the existing noise.json
//     entries (GAPS #79) cover it with zero findings. Flask is adopted as-is;
//     nextjs is not, because its interleaved layout doesn't hit that same
//     clean-diff case.
// Neither widens the shared noise.json regex (risking masking a real env/job
// change on an unrelated app elsewhere in the tenant); both are plain
// exclusions instead. No dependent in this unit references either resource.

resource asset_hub_prod_cae 'Microsoft.App/managedEnvironments@2026-01-01' = {
  location: 'East US 2'
  name: 'asset-hub-prod-cae'
  properties: {
    appLogsConfiguration: {
      destination: 'log-analytics'
      logAnalyticsConfiguration: {
        customerId: '0a6c4d6e-ccd1-41fa-b7bf-4f0f81c0b3a9'
      }
    }
    customDomainConfiguration: {}
    daprConfiguration: {}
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
    publicNetworkAccess: 'Enabled'
    zoneRedundant: false
  }
  tags: {
    application: 'asset-hub'
    environment: 'prod'
    managedBy: 'bicep'
  }
}

resource assethubprodacr 'Microsoft.ContainerRegistry/registries@2026-03-01-preview' = {
  location: 'eastus2'
  name: 'assethubprodacr'
  properties: {
    adminUserEnabled: false
    anonymousPullEnabled: false
    autoGeneratedDomainNameLabelScope: 'Unsecure'
    dataEndpointEnabled: false
    encryption: {
      status: 'disabled'
    }
    endpointProtocol: 'IPv4'
    metadataSearch: 'Disabled'
    networkRuleBypassAllowedForTasks: false
    networkRuleBypassOptions: 'AzureServices'
    policies: {
      azureADAuthenticationAsArmPolicy: {
        status: 'enabled'
      }
      exportPolicy: {
        status: 'enabled'
      }
      quarantinePolicy: {
        status: 'disabled'
      }
      retentionPolicy: {
        days: 7
        status: 'disabled'
      }
      softDeletePolicy: {
        retentionDays: 7
        status: 'disabled'
      }
      trustPolicy: {
        status: 'disabled'
        type: 'Notary'
      }
    }
    publicNetworkAccess: 'Enabled'
    regionalEndpoints: 'Disabled'
    roleAssignmentMode: 'LegacyRegistryPermissions'
    writableCacheRepos: 'Disabled'
    zoneRedundancy: 'Disabled'
  }
  sku: {
    name: 'Basic'
    tier: 'Basic'
  }
  tags: {
    application: 'asset-hub'
    environment: 'prod'
    managedBy: 'bicep'
  }
}

resource asset_hub_prod_pgfs 'Microsoft.DBforPostgreSQL/flexibleServers@2026-04-01-preview' = {
  location: 'East US 2'
  name: 'asset-hub-prod-pgfs'
  properties: {
    administratorLogin: 'assetmgradmin'
    authConfig: {
      activeDirectoryAuth: 'Disabled'
      passwordAuth: 'Enabled'
    }
    availabilityZone: '1'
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
    maintenanceWindow: {
      customWindow: 'Disabled'
      dayOfWeek: 0
      startHour: 0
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
    name: 'Standard_B1ms'
    tier: 'Burstable'
  }
  tags: {
    application: 'asset-hub'
    environment: 'prod'
    managedBy: 'bicep'
  }
}

resource asset_hub_prod_flask_mi 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  location: 'eastus2'
  name: 'asset-hub-prod-flask-mi'
  properties: {
    assignmentRestrictions: {
      providers: []
    }
    isolationScope: 'None'
  }
  tags: {
    application: 'asset-hub'
    environment: 'prod'
    managedBy: 'bicep'
  }
}

resource asset_hub_prod_job_mi 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  location: 'eastus2'
  name: 'asset-hub-prod-job-mi'
  properties: {
    assignmentRestrictions: {
      providers: []
    }
    isolationScope: 'None'
  }
  tags: {
    application: 'asset-hub'
    environment: 'prod'
    managedBy: 'bicep'
  }
}

resource asset_hub_prod_nextjs_mi 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  location: 'eastus2'
  name: 'asset-hub-prod-nextjs-mi'
  properties: {
    assignmentRestrictions: {
      providers: []
    }
    isolationScope: 'None'
  }
  tags: {
    application: 'asset-hub'
    environment: 'prod'
    managedBy: 'bicep'
  }
}

resource asset_hub_prod_laws 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus2'
  name: 'asset-hub-prod-laws'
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
  tags: {
    application: 'asset-hub'
    environment: 'prod'
    managedBy: 'bicep'
  }
}

resource asset_hub_prod_pgfs_Default 'Microsoft.DBforPostgreSQL/flexibleServers/advancedThreatProtectionSettings@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource asset_hub_prod_pgfs_archive_command 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'archive_command'
  properties: {
    source: 'user-override'
    value: 'BlobLogUpload.sh %f %p'
  }
}

resource asset_hub_prod_pgfs_archive_mode 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'archive_mode'
  properties: {
    source: 'user-override'
    value: 'always'
  }
}

resource asset_hub_prod_pgfs_authentication_timeout 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'authentication_timeout'
  properties: {
    source: 'user-override'
    value: '30'
  }
}

resource asset_hub_prod_pgfs_azure_enable_temp_tablespaces_on_local_ssd 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'azure.enable_temp_tablespaces_on_local_ssd'
  properties: {
    source: 'user-override'
    value: 'off'
  }
}

resource asset_hub_prod_pgfs_config_file 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'config_file'
  properties: {
    source: 'user-override'
    value: '/datadrive/pg/data/postgresql.conf'
  }
}

resource asset_hub_prod_pgfs_cron_host 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'cron.host'
  properties: {
    source: 'user-override'
    value: '/tmp'
  }
}

resource asset_hub_prod_pgfs_cron_log_min_messages 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'cron.log_min_messages'
  properties: {
    source: 'user-override'
    value: 'warning'
  }
}

resource asset_hub_prod_pgfs_data_checksums 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'data_checksums'
  properties: {
    source: 'user-override'
    value: 'on'
  }
}

resource asset_hub_prod_pgfs_data_directory 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'data_directory'
  properties: {
    source: 'user-override'
    value: '/datadrive/pg/data'
  }
}

resource asset_hub_prod_pgfs_data_directory_mode 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'data_directory_mode'
  properties: {
    source: 'user-override'
    value: '0700'
  }
}

resource asset_hub_prod_pgfs_default_toast_compression 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'default_toast_compression'
  properties: {
    source: 'user-override'
    value: 'lz4'
  }
}

resource asset_hub_prod_pgfs_duckdb_postgres_role 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'duckdb.postgres_role'
  properties: {
    source: 'user-override'
    value: 'azure_pg_duckdb_admin'
  }
}

resource asset_hub_prod_pgfs_hba_file 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'hba_file'
  properties: {
    source: 'user-override'
    value: '/datadrive/pg/data/pg_hba.conf'
  }
}

resource asset_hub_prod_pgfs_ident_file 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'ident_file'
  properties: {
    source: 'user-override'
    value: '/datadrive/pg/data/pg_ident.conf'
  }
}

resource asset_hub_prod_pgfs_lc_messages 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'lc_messages'
  properties: {
    source: 'user-override'
    value: 'en_US.utf8'
  }
}

resource asset_hub_prod_pgfs_lc_time 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'lc_time'
  properties: {
    source: 'user-override'
    value: 'en_US.utf8'
  }
}

resource asset_hub_prod_pgfs_listen_addresses 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'listen_addresses'
  properties: {
    source: 'user-override'
    value: '*'
  }
}

resource asset_hub_prod_pgfs_log_file_mode 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'log_file_mode'
  properties: {
    source: 'user-override'
    value: '0600'
  }
}

resource asset_hub_prod_pgfs_log_rotation_age 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'log_rotation_age'
  properties: {
    source: 'user-override'
    value: '60'
  }
}

resource asset_hub_prod_pgfs_log_rotation_size 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'log_rotation_size'
  properties: {
    source: 'user-override'
    value: '102400'
  }
}

resource asset_hub_prod_pgfs_log_timezone 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'log_timezone'
  properties: {
    source: 'user-override'
    value: 'UTC'
  }
}

resource asset_hub_prod_pgfs_max_stack_depth 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'max_stack_depth'
  properties: {
    source: 'user-override'
    value: '2048'
  }
}

resource asset_hub_prod_pgfs_server_encoding 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'server_encoding'
  properties: {
    source: 'user-override'
    value: 'UTF8'
  }
}

resource asset_hub_prod_pgfs_shared_memory_size 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'shared_memory_size'
  properties: {
    source: 'user-override'
    value: '321'
  }
}

resource asset_hub_prod_pgfs_shared_memory_size_in_huge_pages 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'shared_memory_size_in_huge_pages'
  properties: {
    source: 'user-override'
    value: '161'
  }
}

resource asset_hub_prod_pgfs_ssl 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'ssl'
  properties: {
    source: 'user-override'
    value: 'on'
  }
}

resource asset_hub_prod_pgfs_ssl_ca_file 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'ssl_ca_file'
  properties: {
    source: 'user-override'
    value: '/datadrive/certs/ca.pem'
  }
}

resource asset_hub_prod_pgfs_ssl_cert_file 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'ssl_cert_file'
  properties: {
    source: 'user-override'
    value: '/datadrive/certs/cert.pem'
  }
}

resource asset_hub_prod_pgfs_ssl_ciphers 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'ssl_ciphers'
  properties: {
    source: 'user-override'
    value: 'ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305:ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256'
  }
}

resource asset_hub_prod_pgfs_ssl_key_file 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'ssl_key_file'
  properties: {
    source: 'user-override'
    value: '/datadrive/certs/key.pem'
  }
}

resource asset_hub_prod_pgfs_timezone_abbreviations 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'timezone_abbreviations'
  properties: {
    source: 'user-override'
    value: 'Default'
  }
}

resource asset_hub_prod_pgfs_unix_socket_directories 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'unix_socket_directories'
  properties: {
    source: 'user-override'
    value: '/tmp,/tmp/tuning_sockets'
  }
}

resource asset_hub_prod_pgfs_unix_socket_permissions 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'unix_socket_permissions'
  properties: {
    source: 'user-override'
    value: '0777'
  }
}

resource asset_hub_prod_pgfs_wal_keep_size 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'wal_keep_size'
  properties: {
    source: 'user-override'
    value: '400'
  }
}

resource asset_hub_prod_pgfs_assetmgr 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'assetmgr'
  properties: {
    charset: 'UTF8'
    collation: 'en_US.utf8'
  }
}

resource asset_hub_prod_pgfs_azure_maintenance 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'azure_maintenance'
  properties: {
    charset: 'UTF8'
    collation: 'en_US.utf8'
  }
}

resource asset_hub_prod_pgfs_azure_sys 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'azure_sys'
  properties: {
    charset: 'UTF8'
    collation: 'en_US.utf8'
  }
}

resource asset_hub_prod_pgfs_postgres 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'postgres'
  properties: {
    charset: 'UTF8'
    collation: 'en_US.utf8'
  }
}

resource asset_hub_prod_pgfs_AllowAllAzureServicesAndResourcesWithinAzureIps 'Microsoft.DBforPostgreSQL/flexibleServers/firewallRules@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'AllowAllAzureServicesAndResourcesWithinAzureIps'
  properties: {
    endIpAddress: '0.0.0.0'
    startIpAddress: '0.0.0.0'
  }
}

resource asset_hub_prod_pgfs_ClientIPAddress_2026_6_11_10_25_5 'Microsoft.DBforPostgreSQL/flexibleServers/firewallRules@2026-04-01-preview' = {
  parent: asset_hub_prod_pgfs
  name: 'ClientIPAddress_2026-6-11_10-25-5'
  properties: {
    endIpAddress: '163.116.137.198'
    startIpAddress: '163.116.137.198'
  }
}

resource asset_hub_prod_insights 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus2'
  name: 'asset-hub-prod-insights'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 30
    WorkspaceResourceId: asset_hub_prod_laws.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
  tags: {
    application: 'asset-hub'
    environment: 'prod'
    managedBy: 'bicep'
  }
}

resource asset_hub_prod_laws_ContainerAppConsoleLogs_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: asset_hub_prod_laws
  name: 'ContainerAppConsoleLogs_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 30
    schema: {
      columns: [
        {
          displayName: 'time_t'
          name: 'time_t'
          type: 'datetime'
        }
        {
          displayName: 'ContainerAppName_s'
          name: 'ContainerAppName_s'
          type: 'string'
        }
        {
          displayName: 'RevisionName_s'
          name: 'RevisionName_s'
          type: 'string'
        }
        {
          displayName: '_timestamp_d'
          name: '_timestamp_d'
          type: 'real'
        }
        {
          displayName: 'Category'
          name: 'Category'
          type: 'string'
        }
        {
          displayName: 'ContainerImage_s'
          name: 'ContainerImage_s'
          type: 'string'
        }
        {
          displayName: 'ContainerGroupName_s'
          name: 'ContainerGroupName_s'
          type: 'string'
        }
        {
          displayName: 'Log_s'
          name: 'Log_s'
          type: 'string'
        }
        {
          displayName: 'ContainerId_s'
          name: 'ContainerId_s'
          type: 'string'
        }
        {
          displayName: 'ContainerJobName_s'
          name: 'ContainerJobName_s'
          type: 'string'
        }
        {
          displayName: 'Stream_s'
          name: 'Stream_s'
          type: 'string'
        }
        {
          displayName: 'EnvironmentName_s'
          name: 'EnvironmentName_s'
          type: 'string'
        }
        {
          displayName: 'time_s'
          name: 'time_s'
          type: 'string'
        }
        {
          displayName: 'ContainerName_s'
          name: 'ContainerName_s'
          type: 'string'
        }
        {
          displayName: 'ContainerGroupId_g'
          name: 'ContainerGroupId_g'
          type: 'guid'
        }
      ]
      displayName: 'ContainerAppConsoleLogs_CL'
      name: 'ContainerAppConsoleLogs_CL'
    }
    totalRetentionInDays: 30
  }
}

resource asset_hub_prod_laws_ContainerAppSystemLogs_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: asset_hub_prod_laws
  name: 'ContainerAppSystemLogs_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 30
    schema: {
      columns: [
        {
          displayName: 'CappsEventKind_s'
          name: 'CappsEventKind_s'
          type: 'string'
        }
        {
          displayName: 'time_t'
          name: 'time_t'
          type: 'datetime'
        }
        {
          displayName: '_timestamp_d'
          name: '_timestamp_d'
          type: 'real'
        }
        {
          displayName: 'time_s'
          name: 'time_s'
          type: 'string'
        }
        {
          displayName: 'EnvironmentName_s'
          name: 'EnvironmentName_s'
          type: 'string'
        }
        {
          displayName: 'EventSource_s'
          name: 'EventSource_s'
          type: 'string'
        }
        {
          displayName: 'ReplicaName_s'
          name: 'ReplicaName_s'
          type: 'string'
        }
        {
          displayName: 'RevisionName_s'
          name: 'RevisionName_s'
          type: 'string'
        }
        {
          displayName: 'ContainerAppName_s'
          name: 'ContainerAppName_s'
          type: 'string'
        }
        {
          displayName: 'Type_s'
          name: 'Type_s'
          type: 'string'
        }
        {
          displayName: 'JobName_s'
          name: 'JobName_s'
          type: 'string'
        }
        {
          displayName: 'Count_d'
          name: 'Count_d'
          type: 'real'
        }
        {
          displayName: 'ExecutionName_s'
          name: 'ExecutionName_s'
          type: 'string'
        }
        {
          displayName: 'Level'
          name: 'Level'
          type: 'string'
        }
        {
          displayName: 'TimeStamp_s'
          name: 'TimeStamp_s'
          type: 'string'
        }
        {
          displayName: 'Log_s'
          name: 'Log_s'
          type: 'string'
        }
        {
          displayName: 'Reason_s'
          name: 'Reason_s'
          type: 'string'
        }
      ]
      displayName: 'ContainerAppSystemLogs_CL'
      name: 'ContainerAppSystemLogs_CL'
    }
    totalRetentionInDays: 30
  }
}

resource asset_hub_prod_flask 'Microsoft.App/containerapps@2026-01-01' = {
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '/subscriptions/600f0010-8116-467f-b837-7808784ac833/resourcegroups/asset-hub-rg/providers/Microsoft.ManagedIdentity/userAssignedIdentities/asset-hub-prod-flask-mi': {}
    }
  }
  location: 'East US 2'
  name: 'asset-hub-prod-flask'
  properties: {
    configuration: {
      activeRevisionsMode: 'Single'
      identitySettings: []
      ingress: {
        allowInsecure: false
        exposedPort: 0
        external: true
        targetPort: 8000
        traffic: [
          {
            latestRevision: true
            weight: 100
          }
        ]
        transport: 'Http'
      }
      registries: [
        {
          identity: asset_hub_prod_flask_mi.id
          server: 'assethubprodacr.azurecr.io'
        }
      ]
      secrets: []
    }
    environmentId: asset_hub_prod_cae.id
    managedEnvironmentId: asset_hub_prod_cae.id
    template: {
      containers: [
        {
          env: [
            {
              name: 'JIRA_WORKSPACE_ID'
              value: 'e8895091-7d92-4ddf-bde2-0310f07a7e4b'
            }
            {
              name: 'BASE_URL'
              value: 'https://asset-hub-prod-nextjs.wonderfulhill-91b2416d.eastus2.azurecontainerapps.io'
            }
            {
              name: 'PORT'
              value: '8000'
            }
          ]
          image: 'assethubprodacr.azurecr.io/asset-hub-flask:v2'
          name: 'asset-hub-prod-flask'
          probes: [
            {
              failureThreshold: 3
              httpGet: {
                path: '/health'
                port: 8000
              }
              periodSeconds: 30
              type: 'Liveness'
            }
            {
              failureThreshold: 30
              httpGet: {
                path: '/health'
                port: 8000
              }
              initialDelaySeconds: 10
              periodSeconds: 10
              type: 'Startup'
            }
          ]
          resources: {
            cpu: json('0.5')
            memory: '1Gi'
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
  }
  tags: {
    application: 'asset-hub'
    environment: 'prod'
    managedBy: 'bicep'
  }
}


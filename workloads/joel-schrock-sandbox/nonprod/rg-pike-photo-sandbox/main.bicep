// workloads/joel-schrock-sandbox/nonprod/rg-pike-photo-sandbox/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-pike-photo-sandbox' (0bd53422-507a-4055-a1a3-d9a7aeef4815), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (11); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.App/containerapps properties.configuration.secrets (name=blob-conn): value not returned by export; any env var referencing it via secretRef was dropped too
//   1  Microsoft.App/containerapps properties.configuration.secrets (name=crpikephotosandboxq5pzwkbwkgx6yazurecrio-crpikephotosandboxq5pzwkbwkgx6y): value not returned by export; any env var referencing it via secretRef was dropped too
//   1  Microsoft.App/containerapps properties.configuration.secrets (name=database-url): value not returned by export; any env var referencing it via secretRef was dropped too
//   1  Microsoft.App/containerapps properties.configuration.secrets (name=msft-auth-secret): value not returned by export; any env var referencing it via secretRef was dropped too
//   7  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (1359 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   5  acr-system-scope-map: system-defined _repositories_* scope map
//   14  app-artifact: functions are deployed by the app's own pipeline. Covers deployment slots too -- a slot has its own functions child, and the export writes read-only fields on it
//   9  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   26  app-insights-default: default smart-detection rules
//   7  azure-managed-backup: backups are created and expired by Azure
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   566  postgres-default-parameter: server parameter at its system default
//   2  postgres-engine-version: server_version and server_version_num report the running PostgreSQL version, which Azure changes during managed minor-version upgrades. They are read-only outputs, not settable parameters, so no template can hold them steady
//   2  secret: secrets never belong in code; values are managed outside Git
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource pike_photo_aca_env 'Microsoft.App/managedEnvironments@2026-01-01' = {
  location: 'East US'
  name: 'pike-photo-aca-env'
  properties: {
    appLogsConfiguration: {
      destination: 'log-analytics'
      logAnalyticsConfiguration: {
        customerId: '7793b7f3-95ee-4835-bb57-eaf681e1f813'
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
    workloadProfiles: [
      {
        name: 'Consumption'
        workloadProfileType: 'Consumption'
      }
    ]
    zoneRedundant: false
  }
}

resource check_12736697_timing 'Microsoft.ContainerInstance/containerGroups@2026-06-01-preview' = {
  location: 'eastus'
  name: 'check-12736697-timing'
  properties: {
    containers: [
      {
        name: 'check-12736697-timing'
        properties: {
          command: [
            'sh'
            '-c'
            'echo "$D64" | base64 -d > /tmp/c.mjs && cd /tmp && npm install pg --silent >/dev/null 2>&1 && node c.mjs'
          ]
          configMap: {
            keyValuePairs: {}
          }
          environmentVariables: [
            {
              name: 'D64'
            }
            {
              name: 'DATABASE_URL'
            }
          ]
          image: 'mcr.microsoft.com/mirror/docker/library/node:20'
          ports: []
          resources: {
            requests: {
              cpu: json('1')
              memoryInGB: json('1')
            }
          }
        }
      }
    ]
    initContainers: []
    osType: 'Linux'
    restartPolicy: 'Never'
    sku: 'Standard'
  }
}

resource check_db_152059292 'Microsoft.ContainerInstance/containerGroups@2026-06-01-preview' = {
  location: 'eastus'
  name: 'check-db-152059292'
  properties: {
    containers: [
      {
        name: 'check-db-152059292'
        properties: {
          command: [
            'sh'
            '-c'
            'echo "$D64" | base64 -d > /tmp/c.mjs && cd /tmp && npm install pg --silent >/dev/null 2>&1 && node c.mjs'
          ]
          configMap: {
            keyValuePairs: {}
          }
          environmentVariables: [
            {
              name: 'D64'
            }
            {
              name: 'DATABASE_URL'
            }
          ]
          image: 'mcr.microsoft.com/mirror/docker/library/node:20'
          ports: []
          resources: {
            requests: {
              cpu: json('1')
              memoryInGB: json('1')
            }
          }
        }
      }
    ]
    initContainers: []
    osType: 'Linux'
    restartPolicy: 'Never'
    sku: 'Standard'
  }
}

resource check_db_889 'Microsoft.ContainerInstance/containerGroups@2026-06-01-preview' = {
  location: 'eastus'
  name: 'check-db-889'
  properties: {
    containers: [
      {
        name: 'check-db-889'
        properties: {
          command: [
            'sh'
            '-c'
            'psql -h psql-pike-photo-sandbox-q5pzwkbwkgx6ye2.postgres.database.azure.com -U pike_admin -d pike_photo -t -c "SELECT COUNT(*) as total, COUNT(CASE WHEN state=\'DISCOVERED\' THEN 1 END) as discovered, COUNT(CASE WHEN state=\'CONVERTED\' THEN 1 END) as converted, COUNT(CASE WHEN state=\'FAILED\' THEN 1 END) as failed FROM \\"File\\" WHERE name ILIKE \'%.heic\';" && sleep 2'
          ]
          configMap: {
            keyValuePairs: {}
          }
          environmentVariables: [
            {
              name: 'PGPASSWORD'
            }
          ]
          image: 'postgres:16-alpine'
          ports: []
          resources: {
            requests: {
              cpu: json('0.5')
              memoryInGB: json('0.5')
            }
          }
        }
      }
    ]
    initContainers: []
    osType: 'Linux'
    restartPolicy: 'Never'
    sku: 'Standard'
  }
}

resource check_files_1788379326 'Microsoft.ContainerInstance/containerGroups@2026-06-01-preview' = {
  location: 'eastus'
  name: 'check-files-1788379326'
  properties: {
    containers: [
      {
        name: 'check-files-1788379326'
        properties: {
          command: [
            'sh'
            '-c'
            'psql -h psql-pike-photo-sandbox-q5pzwkbwkgx6ye2.postgres.database.azure.com -U pike_admin -d pike_photo -t -c "SELECT COUNT(*) as total, COUNT(CASE WHEN state=\\x27DISCOVERED\\x27 THEN 1 END) as discovered, COUNT(CASE WHEN state=\\x27CONVERTED\\x27 THEN 1 END) as converted FROM \\"File\\";" 2>&1 || echo FAILED'
          ]
          configMap: {
            keyValuePairs: {}
          }
          environmentVariables: [
            {
              name: 'PGPASSWORD'
            }
          ]
          image: 'postgres:16-alpine'
          ports: []
          resources: {
            requests: {
              cpu: json('0.5')
              memoryInGB: json('0.5')
            }
          }
        }
      }
    ]
    initContainers: []
    osType: 'Linux'
    restartPolicy: 'Never'
    sku: 'Standard'
  }
}

resource pike_photo_demo 'Microsoft.ContainerInstance/containerGroups@2026-06-01-preview' = {
  location: 'eastus'
  name: 'pike-photo-demo'
  properties: {
    containers: [
      {
        name: 'pike-photo-demo'
        properties: {
          configMap: {
            keyValuePairs: {}
          }
          environmentVariables: [
            {
              name: 'PHOTO_STORE'
              value: 'blob'
            }
            {
              name: 'PIPELINE_MODE'
              value: 'test'
            }
            {
              name: 'BLOB_CONTAINER'
              value: 'photos'
            }
            {
              name: 'INPUT_PREFIX'
              value: 'WR-DEMO'
            }
            {
              name: 'ALLOW_INSECURE_HTTP'
              value: 'true'
            }
            {
              name: 'DASHBOARD_API_PORT'
              value: '3001'
            }
            {
              name: 'DATABASE_URL'
            }
            {
              name: 'BLOB_CONNECTION_STRING'
            }
          ]
          image: 'crpikephotosandboxq5pzwkbwkgx6y.azurecr.io/pike-photo-demo:32850232784'
          ports: [
            {
              port: 3001
              protocol: 'TCP'
            }
          ]
          resources: {
            requests: {
              cpu: json('1')
              memoryInGB: json('1.5')
            }
          }
        }
      }
    ]
    imageRegistryCredentials: [
      {
        server: 'crpikephotosandboxq5pzwkbwkgx6y.azurecr.io'
        username: 'crpikephotosandboxq5pzwkbwkgx6y'
      }
    ]
    initContainers: []
    ipAddress: {
      autoGeneratedDomainNameLabelScope: 'Unsecure'
      dnsNameLabel: 'pike-photo-demo'
      ip: '104.45.172.245'
      ports: [
        {
          port: 3001
          protocol: 'TCP'
        }
      ]
      type: 'Public'
    }
    osType: 'Linux'
    restartPolicy: 'OnFailure'
    sku: 'Standard'
  }
}

resource crpikephotosandboxq5pzwkbwkgx6y 'Microsoft.ContainerRegistry/registries@2026-03-01-preview' = {
  location: 'eastus'
  name: 'crpikephotosandboxq5pzwkbwkgx6y'
  properties: {
    adminUserEnabled: true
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
    brd: 'BRD-2026-0142'
    environment: 'sandbox'
    project: 'field-photo-conversion-pipeline'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2 'Microsoft.DBforPostgreSQL/flexibleServers@2026-04-01-preview' = {
  location: 'East US 2'
  name: 'psql-pike-photo-sandbox-q5pzwkbwkgx6ye2'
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
    environment: 'sandbox'
    project: 'field-photo-conversion-pipeline'
  }
}

resource func_pike_photo_fc 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'func-pike-photo-fc'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/0bd53422-507a-4055-a1a3-d9a7aeef4815/resourceGroups/DefaultResourceGroup-EUS/providers/Microsoft.OperationalInsights/workspaces/DefaultWorkspace-0bd53422-507a-4055-a1a3-d9a7aeef4815-EUS'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource kv_pike_sandbox_q5pzwkbw 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-pike-sandbox-q5pzwkbw'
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
    vaultUri: 'https://kv-pike-sandbox-q5pzwkbw.vault.azure.net/'
  }
  tags: {
    brd: 'BRD-2026-0142'
    environment: 'sandbox'
    project: 'field-photo-conversion-pipeline'
  }
}

resource log_pike_photo_sandbox 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'log-pike-photo-sandbox'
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
    environment: 'sandbox'
    project: 'field-photo-conversion-pipeline'
  }
}

resource stpikephotosandboxq5pzwk 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'stpikephotosandboxq5pzwk'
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
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
  tags: {
    brd: 'BRD-2026-0142'
    environment: 'sandbox'
    project: 'field-photo-conversion-pipeline'
  }
}

resource asp_pike_photo_premium 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'elastic'
  location: 'East US'
  name: 'asp-pike-photo-premium'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: true
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 5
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

resource Microsoft_App_containerapps_pike_photo_demo 'Microsoft.App/containerapps@2026-01-01' = {
  identity: {
    type: 'None'
  }
  location: 'East US'
  name: 'pike-photo-demo'
  properties: {
    configuration: {
      activeRevisionsMode: 'Single'
      identitySettings: []
      ingress: {
        allowInsecure: false
        exposedPort: 0
        external: true
        targetPort: 3001
        traffic: [
          {
            latestRevision: true
            weight: 100
          }
        ]
        transport: 'Auto'
      }
      maxInactiveRevisions: 100
      registries: [
        {
          passwordSecretRef: 'crpikephotosandboxq5pzwkbwkgx6yazurecrio-crpikephotosandboxq5pzwkbwkgx6y'
          server: 'crpikephotosandboxq5pzwkbwkgx6y.azurecr.io'
          username: 'crpikephotosandboxq5pzwkbwkgx6y'
        }
      ]
      secrets: []
    }
    environmentId: pike_photo_aca_env.id
    managedEnvironmentId: pike_photo_aca_env.id
    template: {
      containers: [
        {
          env: [
            {
              name: 'PHOTO_STORE'
              value: 'blob'
            }
            {
              name: 'PIPELINE_MODE'
              value: 'test'
            }
            {
              name: 'BLOB_CONTAINER'
              value: 'photos'
            }
            {
              name: 'INPUT_PREFIX'
              value: 'WR-DEMO'
            }
            {
              name: 'DASHBOARD_API_PORT'
              value: '3001'
            }
            {
              name: 'CRON_SCHEDULE'
              value: '0 0 12,16,20 * * 1-5'
            }
            {
              name: 'RECONCILIATION_CRON_SCHEDULE'
              value: '0 0 12,16,20 * * 1-5'
            }
            {
              name: 'HEARTBEAT_WINDOW_MS'
              value: '259200000'
            }
          ]
          image: 'crpikephotosandboxq5pzwkbwkgx6y.azurecr.io/pike-photo-demo:34389496477'
          name: 'pike-photo-demo'
          resources: {
            cpu: json('2')
            memory: '4Gi'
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
}

resource pike_photo_demo_current 'Microsoft.App/containerApps/authConfigs@2026-01-01' = {
  parent: Microsoft_App_containerapps_pike_photo_demo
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
          clientId: '8a982ca3-7faa-48c7-be2f-693fe9f28a41'
          clientSecretSettingName: 'msft-auth-secret'
          openIdIssuer: 'https://login.microsoftonline.com/9fbce44f-d64c-4f7e-bbe0-19479c36278b/v2.0'
        }
      }
    }
    login: {
      preserveUrlFragmentsForLogins: false
    }
    platform: {
      enabled: true
    }
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_Default 'Microsoft.DBforPostgreSQL/flexibleServers/advancedThreatProtectionSettings@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_archive_command 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'archive_command'
  properties: {
    source: 'user-override'
    value: 'BlobLogUpload.sh %f %p'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_archive_mode 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'archive_mode'
  properties: {
    source: 'user-override'
    value: 'always'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_authentication_timeout 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'authentication_timeout'
  properties: {
    source: 'user-override'
    value: '30'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_config_file 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'config_file'
  properties: {
    source: 'user-override'
    value: '/datadrive/pg/data/postgresql.conf'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_cron_host 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'cron.host'
  properties: {
    source: 'user-override'
    value: '/tmp'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_cron_log_min_messages 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'cron.log_min_messages'
  properties: {
    source: 'user-override'
    value: 'warning'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_data_checksums 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'data_checksums'
  properties: {
    source: 'user-override'
    value: 'on'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_data_directory 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'data_directory'
  properties: {
    source: 'user-override'
    value: '/datadrive/pg/data'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_data_directory_mode 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'data_directory_mode'
  properties: {
    source: 'user-override'
    value: '0700'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_default_toast_compression 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'default_toast_compression'
  properties: {
    source: 'user-override'
    value: 'lz4'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_duckdb_postgres_role 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'duckdb.postgres_role'
  properties: {
    source: 'user-override'
    value: 'azure_pg_duckdb_admin'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_hba_file 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'hba_file'
  properties: {
    source: 'user-override'
    value: '/datadrive/pg/data/pg_hba.conf'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_ident_file 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'ident_file'
  properties: {
    source: 'user-override'
    value: '/datadrive/pg/data/pg_ident.conf'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_lc_messages 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'lc_messages'
  properties: {
    source: 'user-override'
    value: 'en_US.utf8'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_lc_time 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'lc_time'
  properties: {
    source: 'user-override'
    value: 'en_US.utf8'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_listen_addresses 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'listen_addresses'
  properties: {
    source: 'user-override'
    value: '*'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_log_file_mode 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'log_file_mode'
  properties: {
    source: 'user-override'
    value: '0600'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_log_rotation_age 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'log_rotation_age'
  properties: {
    source: 'user-override'
    value: '60'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_log_rotation_size 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'log_rotation_size'
  properties: {
    source: 'user-override'
    value: '102400'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_log_timezone 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'log_timezone'
  properties: {
    source: 'user-override'
    value: 'UTC'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_max_connections 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'max_connections'
  properties: {
    source: 'user-override'
    value: '1718'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_max_stack_depth 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'max_stack_depth'
  properties: {
    source: 'user-override'
    value: '2048'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_pgbouncer_enabled 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'pgbouncer.enabled'
  properties: {
    source: 'user-override'
    value: 'true'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_primary_conninfo 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'primary_conninfo'
  properties: {
    source: 'user-override'
    value: 'user=replication host=10.9.0.5 port=5432 application_name=azure_standby_f3271f9e0298_standby sslmode=verify-ca sslcompression=0 sslcert=\'/datadrive/certs/walreplica-cert.pem\' sslkey=\'/datadrive/certs/walreplica-key.pem\' sslrootcert=\'/datadrive/certs/ca.pem\' target_session_attrs=any'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_primary_slot_name 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'primary_slot_name'
  properties: {
    source: 'user-override'
    value: 'azure_standby_f3271f9e0298'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_restore_command 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'restore_command'
  properties: {
    source: 'user-override'
    value: 'BlobLogDownloadHA.sh %f %p'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_server_encoding 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'server_encoding'
  properties: {
    source: 'user-override'
    value: 'UTF8'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_shared_memory_size 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'shared_memory_size'
  properties: {
    source: 'user-override'
    value: '2232'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_shared_memory_size_in_huge_pages 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'shared_memory_size_in_huge_pages'
  properties: {
    source: 'user-override'
    value: '1116'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_ssl 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'ssl'
  properties: {
    source: 'user-override'
    value: 'on'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_ssl_ca_file 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'ssl_ca_file'
  properties: {
    source: 'user-override'
    value: '/datadrive/certs/ca.pem'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_ssl_cert_file 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'ssl_cert_file'
  properties: {
    source: 'user-override'
    value: '/datadrive/certs/cert.pem'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_ssl_ciphers 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'ssl_ciphers'
  properties: {
    source: 'user-override'
    value: 'ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305:ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_ssl_key_file 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'ssl_key_file'
  properties: {
    source: 'user-override'
    value: '/datadrive/certs/key.pem'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_temp_tablespaces 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'temp_tablespaces'
  properties: {
    source: 'user-override'
    value: 'temptblspace'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_timezone_abbreviations 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'timezone_abbreviations'
  properties: {
    source: 'user-override'
    value: 'Default'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_unix_socket_directories 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'unix_socket_directories'
  properties: {
    source: 'user-override'
    value: '/tmp,/tmp/tuning_sockets'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_unix_socket_permissions 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'unix_socket_permissions'
  properties: {
    source: 'user-override'
    value: '0777'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_wal_keep_size 'Microsoft.DBforPostgreSQL/flexibleServers/configurations@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'wal_keep_size'
  properties: {
    source: 'user-override'
    value: '400'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_azure_maintenance 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'azure_maintenance'
  properties: {
    charset: 'UTF8'
    collation: 'en_US.utf8'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_azure_sys 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'azure_sys'
  properties: {
    charset: 'UTF8'
    collation: 'en_US.utf8'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_pike_photo_pipeline 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'pike_photo_pipeline'
  properties: {
    charset: 'UTF8'
    collation: 'en_US.utf8'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_postgres 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'postgres'
  properties: {
    charset: 'UTF8'
    collation: 'en_US.utf8'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_allow_azure_services 'Microsoft.DBforPostgreSQL/flexibleServers/firewallRules@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'allow-azure-services'
  properties: {
    endIpAddress: '0.0.0.0'
    startIpAddress: '0.0.0.0'
  }
}

resource psql_pike_photo_sandbox_q5pzwkbwkgx6ye2_allow_deploy_ip 'Microsoft.DBforPostgreSQL/flexibleServers/firewallRules@2026-04-01-preview' = {
  parent: psql_pike_photo_sandbox_q5pzwkbwkgx6ye2
  name: 'allow-deploy-ip'
  properties: {
    endIpAddress: '163.116.249.49'
    startIpAddress: '163.116.249.49'
  }
}

resource appi_pike_photo_sandbox 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'appi-pike-photo-sandbox'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    RetentionInDays: 90
    WorkspaceResourceId: log_pike_photo_sandbox.id
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
  tags: {
    brd: 'BRD-2026-0142'
    environment: 'sandbox'
    project: 'field-photo-conversion-pipeline'
  }
}

resource log_pike_photo_sandbox_ContainerAppConsoleLogs_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: log_pike_photo_sandbox
  name: 'ContainerAppConsoleLogs_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 90
    schema: {
      columns: [
        {
          displayName: '_timestamp_d'
          name: '_timestamp_d'
          type: 'real'
        }
        {
          displayName: 'ContainerId_g'
          name: 'ContainerId_g'
          type: 'guid'
        }
        {
          displayName: 'time_t'
          name: 'time_t'
          type: 'datetime'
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
          displayName: 'ContainerImage_s'
          name: 'ContainerImage_s'
          type: 'string'
        }
        {
          displayName: 'EnvironmentName_s'
          name: 'EnvironmentName_s'
          type: 'string'
        }
        {
          displayName: 'Category'
          name: 'Category'
          type: 'string'
        }
        {
          displayName: 'Log_s'
          name: 'Log_s'
          type: 'string'
        }
        {
          displayName: 'ContainerName_s'
          name: 'ContainerName_s'
          type: 'string'
        }
        {
          displayName: 'Stream_s'
          name: 'Stream_s'
          type: 'string'
        }
        {
          displayName: 'ContainerGroupId_g'
          name: 'ContainerGroupId_g'
          type: 'guid'
        }
        {
          displayName: 'ContainerGroupName_s'
          name: 'ContainerGroupName_s'
          type: 'string'
        }
      ]
      displayName: 'ContainerAppConsoleLogs_CL'
      name: 'ContainerAppConsoleLogs_CL'
    }
    totalRetentionInDays: 90
  }
}

resource log_pike_photo_sandbox_ContainerAppSystemLogs_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: log_pike_photo_sandbox
  name: 'ContainerAppSystemLogs_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 90
    schema: {
      columns: [
        // Added by log ingestion when Container Apps began sending the
        // field (read live 2026-11-01); Azure lists it first.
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
          displayName: 'Type_s'
          name: 'Type_s'
          type: 'string'
        }
        {
          displayName: 'TimeStamp_s'
          name: 'TimeStamp_s'
          type: 'string'
        }
        {
          displayName: 'Level'
          name: 'Level'
          type: 'string'
        }
        {
          displayName: 'ReplicaName_s'
          name: 'ReplicaName_s'
          type: 'string'
        }
        {
          displayName: 'JobName_s'
          name: 'JobName_s'
          type: 'string'
        }
        {
          displayName: 'ExecutionName_s'
          name: 'ExecutionName_s'
          type: 'string'
        }
        {
          displayName: 'Reason_s'
          name: 'Reason_s'
          type: 'string'
        }
        {
          displayName: 'Count_d'
          name: 'Count_d'
          type: 'real'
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
          displayName: 'EventSource_s'
          name: 'EventSource_s'
          type: 'string'
        }
        {
          displayName: 'Log_s'
          name: 'Log_s'
          type: 'string'
        }
      ]
      displayName: 'ContainerAppSystemLogs_CL'
      name: 'ContainerAppSystemLogs_CL'
    }
    totalRetentionInDays: 90
  }
}

resource stpikephotosandboxq5pzwk_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: stpikephotosandboxq5pzwk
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

resource Microsoft_Storage_storageAccounts_fileServices_stpikephotosandboxq5pzwk_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: stpikephotosandboxq5pzwk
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

resource Microsoft_Web_sites_func_pike_photo_fc 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'functionapp,linux'
  location: 'East US'
  name: 'func-pike-photo-fc'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: '25F29162344999CDF2EDAA06859E8CEDD439CA121141169A48204FA2B6D15AE0'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'func-pike-photo-fc.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'func-pike-photo-fc.scm.azurewebsites.net'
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
      backupRestoreTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: true
    scmSiteAlsoStopped: false
    serverFarmId: asp_pike_photo_premium.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: true
      functionAppScaleLimit: 20
      http20Enabled: false
      linuxFxVersion: 'Node|24'
      minimumElasticInstanceCount: 1
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
}

resource func_pike_photo_fc_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_func_pike_photo_fc
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: false
  }
}

resource func_pike_photo_fc_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_func_pike_photo_fc
  location: 'East US'
  name: 'scm'
  properties: {
    allow: false
  }
}

resource func_pike_photo_fc_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_func_pike_photo_fc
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
    ]
    detailedErrorLoggingEnabled: false
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'FtpsOnly'
    functionAppScaleLimit: 20
    functionsRuntimeScaleMonitoringEnabled: true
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
    linuxFxVersion: 'Node|24'
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    managedServiceIdentityId: 14171
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 1
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 1
    publicNetworkAccess: 'Enabled'
    publishingUsername: 'REDACTED'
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
    scmType: 'None'
    use32BitWorkerProcess: false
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
}

resource func_pike_photo_fc_func_pike_photo_fc_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_func_pike_photo_fc
  location: 'East US'
  name: 'func-pike-photo-fc.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'func-pike-photo-fc'
  }
}

resource stpikephotosandboxq5pzwk_default_app_package_funcpikephotofc_2302046 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stpikephotosandboxq5pzwk_default
  name: 'app-package-funcpikephotofc-2302046'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stpikephotosandboxq5pzwk_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stpikephotosandboxq5pzwk_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_diagnostics 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stpikephotosandboxq5pzwk_default
  name: 'diagnostics'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_function_releases 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stpikephotosandboxq5pzwk_default
  name: 'function-releases'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_photos 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stpikephotosandboxq5pzwk_default
  name: 'photos'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_scm_releases 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: stpikephotosandboxq5pzwk_default
  name: 'scm-releases'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_func_pike_photo_fc8b791f37dfc5 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_stpikephotosandboxq5pzwk_default
  name: 'func-pike-photo-fc8b791f37dfc5'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_func_pike_photo_sandbox302731907c89 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_stpikephotosandboxq5pzwk_default
  name: 'func-pike-photo-sandbox302731907c89'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_func_pike_photo_sandbox60b5428d6408 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_stpikephotosandboxq5pzwk_default
  name: 'func-pike-photo-sandbox60b5428d6408'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_func_pike_photo_sbx2e1f15df1d814 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_stpikephotosandboxq5pzwk_default
  name: 'func-pike-photo-sbx2e1f15df1d814'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_func_pike_photo_sbx3bb61003ceb8b 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_stpikephotosandboxq5pzwk_default
  name: 'func-pike-photo-sbx3bb61003ceb8b'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_quotatest_centralus_7034cc80f78d8701 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_stpikephotosandboxq5pzwk_default
  name: 'quotatest-centralus-7034cc80f78d8701'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_quotatest_eastus2_32015df58ca2d997f 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_stpikephotosandboxq5pzwk_default
  name: 'quotatest-eastus2-32015df58ca2d997f'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_quotatest_eastus_30779da177fcf0954 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_stpikephotosandboxq5pzwk_default
  name: 'quotatest-eastus-30779da177fcf0954'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_quotatest_eastus_probe216ff1b952753 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_stpikephotosandboxq5pzwk_default
  name: 'quotatest-eastus-probe216ff1b952753'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_quotatest_northcentralus_188322d7415d3073e 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_stpikephotosandboxq5pzwk_default
  name: 'quotatest-northcentralus-188322d7415d3073e'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_quotatest_southcentralus_5483bb353eda6049 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_stpikephotosandboxq5pzwk_default
  name: 'quotatest-southcentralus-5483bb353eda6049'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_quotatest_westus2_273934f33af7c8c21 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_stpikephotosandboxq5pzwk_default
  name: 'quotatest-westus2-273934f33af7c8c21'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_quotatest_westus3_1700593b73a6a466b 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_stpikephotosandboxq5pzwk_default
  name: 'quotatest-westus3-1700593b73a6a466b'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_convert_file_queue 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'stpikephotosandboxq5pzwk/default/convert-file-queue'
  properties: {
    metadata: {}
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_convert_root_queue 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'stpikephotosandboxq5pzwk/default/convert-root-queue'
  properties: {
    metadata: {}
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_convert_root_queue_poison 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'stpikephotosandboxq5pzwk/default/convert-root-queue-poison'
  properties: {
    metadata: {}
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

resource stpikephotosandboxq5pzwk_default_reconciliation_root_queue 'Microsoft.Storage/storageAccounts/queueServices/queues@2026-04-01' = {
  name: 'stpikephotosandboxq5pzwk/default/reconciliation-root-queue'
  properties: {
    metadata: {}
  }
  dependsOn: [
    stpikephotosandboxq5pzwk
  ]
}

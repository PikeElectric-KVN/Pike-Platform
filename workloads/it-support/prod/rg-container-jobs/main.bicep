// workloads/it-support/prod/rg-container-jobs/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-container-jobs' (27d60492-3256-4ab4-af18-a31162bd787a), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (730 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   2  secret: secrets never belong in code; values are managed outside Git
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource cae_it_support 'Microsoft.App/managedEnvironments@2026-01-01' = {
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '/subscriptions/27d60492-3256-4ab4-af18-a31162bd787a/resourcegroups/rg-container-jobs/providers/Microsoft.ManagedIdentity/userAssignedIdentities/uami-ftp-jira-assets': {}
    }
  }
  location: 'East US'
  name: 'cae-it-support'
  properties: {
    appLogsConfiguration: {
      destination: 'log-analytics'
      logAnalyticsConfiguration: {
        customerId: '52ce3694-693d-41d5-93fb-f2d79015ad8b'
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
        enabled: true
      }
    }
    publicNetworkAccess: 'Enabled'
    zoneRedundant: false
  }
}

resource kv_cae_it_support 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-cae-it-support'
  properties: {
    accessPolicies: []
    enablePurgeProtection: true
    enableRbacAuthorization: true
    enableSoftDelete: true
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: false
    networkAcls: {
      bypass: 'None'
      defaultAction: 'Allow'
      ipRules: []
      virtualNetworkRules: []
    }
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 45
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kv-cae-it-support.vault.azure.net/'
  }
}

resource uami_ftp_jira_assets 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  location: 'eastus'
  name: 'uami-ftp-jira-assets'
  properties: {
    assignmentRestrictions: {
      providers: []
    }
    isolationScope: 'None'
  }
}

resource law_cae_it_support 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'law-cae-it-support'
  properties: {
    features: {
      enableLogAccessUsingOnlyResourcePermissions: false
      legacy: 0
      searchVersion: 1
    }
    forceCmkForQuery: true
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
    retentionInDays: 365
    sku: {
      name: 'PerGB2018'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource saitsupportcaj945e7826ef 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'saitsupportcaj945e7826ef'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    allowSharedKeyAccess: true
    defaultToOAuthAuthentication: false
    dnsEndpointType: 'Standard'
    encryption: {
      keySource: 'Microsoft.Storage'
      requireInfrastructureEncryption: false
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
    largeFileSharesState: 'Enabled'
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      bypass: 'AzureServices'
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
}

resource cae_it_support_ftp_jira_assets 'Microsoft.App/managedEnvironments/storages@2026-01-01' = {
  parent: cae_it_support
  name: 'ftp-jira-assets'
  properties: {
    azureFile: {
      accessMode: 'ReadWrite'
      accountName: 'saitsupportcaj945e7826ef'
      shareName: 'ftp-jira-assets'
    }
  }
}

resource law_cae_it_support_ContainerAppConsoleLogs_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_cae_it_support
  name: 'ContainerAppConsoleLogs_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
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
          displayName: 'ContainerImage_s'
          name: 'ContainerImage_s'
          type: 'string'
        }
        {
          displayName: 'ContainerId_s'
          name: 'ContainerId_s'
          type: 'string'
        }
        {
          displayName: 'Category'
          name: 'Category'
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
          displayName: 'EnvironmentName_s'
          name: 'EnvironmentName_s'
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
          displayName: 'Log_s'
          name: 'Log_s'
          type: 'string'
        }
      ]
      displayName: 'ContainerAppConsoleLogs_CL'
      name: 'ContainerAppConsoleLogs_CL'
    }
    totalRetentionInDays: 365
  }
}

resource law_cae_it_support_ContainerAppSystemLogs_CL 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  parent: law_cae_it_support
  name: 'ContainerAppSystemLogs_CL'
  properties: {
    plan: 'Analytics'
    retentionInDays: 365
    schema: {
      columns: [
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
          displayName: 'Count_d'
          name: 'Count_d'
          type: 'real'
        }
        {
          displayName: 'Level'
          name: 'Level'
          type: 'string'
        }
        {
          displayName: 'Log_s'
          name: 'Log_s'
          type: 'string'
        }
        {
          displayName: 'JobName_s'
          name: 'JobName_s'
          type: 'string'
        }
        {
          displayName: 'Reason_s'
          name: 'Reason_s'
          type: 'string'
        }
        {
          displayName: 'Type_s'
          name: 'Type_s'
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
          displayName: 'TimeStamp_s'
          name: 'TimeStamp_s'
          type: 'string'
        }
        {
          displayName: 'EventSource_s'
          name: 'EventSource_s'
          type: 'string'
        }
        {
          displayName: 'ExecutionName_s'
          name: 'ExecutionName_s'
          type: 'string'
        }
        {
          displayName: 'ReplicaName_s'
          name: 'ReplicaName_s'
          type: 'string'
        }
      ]
      displayName: 'ContainerAppSystemLogs_CL'
      name: 'ContainerAppSystemLogs_CL'
    }
    totalRetentionInDays: 365
  }
}

resource saitsupportcaj945e7826ef_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: saitsupportcaj945e7826ef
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

resource Microsoft_Storage_storageAccounts_fileServices_saitsupportcaj945e7826ef_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: saitsupportcaj945e7826ef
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

resource ftp_jira_assets 'Microsoft.App/jobs@2026-01-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'East US'
  name: 'ftp-jira-assets'
  properties: {
    configuration: {
      identitySettings: []
      registries: [
        {
          identity: uami_ftp_jira_assets.id
          server: 'pikecontainerjobs.azurecr.io'
        }
      ]
      replicaRetryLimit: 0
      replicaTimeout: 600
      scheduleTriggerConfig: {
        cronExpression: '*/10 12-23 * * *'
        parallelism: 1
        replicaCompletionCount: 1
      }
      secrets: [
        {
          identity: 'system'
          keyVaultUrl: 'https://kv-cae-it-support.vault.azure.net/secrets/jira-pass'
          name: 'jira-pass'
        }
        {
          identity: 'system'
          keyVaultUrl: 'https://kv-cae-it-support.vault.azure.net/secrets/ftp-pass'
          name: 'ftp-pass'
        }
      ]
      triggerType: 'Schedule'
    }
    environmentId: cae_it_support.id
    template: {
      containers: [
        {
          env: [
            {
              name: 'APPSETTING_WEBSITE_SITE_NAME'
              value: 'ftp-jira-assets'
            }
            {
              name: 'jira-pass'
              secretRef: 'jira-pass'
            }
            {
              name: 'ftp-pass'
              secretRef: 'ftp-pass'
            }
          ]
          image: 'pikecontainerjobs.azurecr.io/ftp-jira-assets:latest'
          name: 'ftp-jira-assets'
          resources: {
            cpu: json('0.5')
            memory: '1Gi'
          }
          volumeMounts: [
            {
              mountPath: '/mnt/joblogs'
              volumeName: 'joblogs'
            }
          ]
        }
      ]
      volumes: [
        {
          name: 'joblogs'
          storageName: 'ftp-jira-assets'
          storageType: 'AzureFile'
        }
      ]
    }
  }
}

resource saitsupportcaj945e7826ef_default_ftp_jira_assets 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_saitsupportcaj945e7826ef_default
  name: 'ftp-jira-assets'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    saitsupportcaj945e7826ef
  ]
}

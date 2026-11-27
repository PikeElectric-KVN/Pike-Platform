// workloads/business-apps/prod/rg-learnupon-content/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-learnupon-content' (87f4a1d8-571b-4676-b2c8-42b7c0d75cf5), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (1); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (16 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   13  app-insights-default: default smart-detection rules
//   1  secret: secrets never belong in code; values are managed outside Git
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource ai_swa_learnupon_360 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus2'
  name: 'ai-swa-learnupon-360'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'Redfield'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaAIExtension'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/87f4a1d8-571b-4676-b2c8-42b7c0d75cf5/resourceGroups/rg-monitoring-prod/providers/Microsoft.OperationalInsights/workspaces/law-businessapps-prod-eastus'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource kvlearnupon 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kvlearnupon'
  properties: {
    accessPolicies: []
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
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kvlearnupon.vault.azure.net/'
  }
}

resource salucontent3ce333f6d9624 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'salucontent3ce333f6d9624'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    allowSharedKeyAccess: false
    defaultToOAuthAuthentication: true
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
    sasPolicy: {
      expirationAction: 'Log'
      sasExpirationPeriod: '0.01:00:00'
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource swa_learnupon_360 'Microsoft.Web/staticSites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'East US 2'
  name: 'swa-learnupon-360'
  properties: {
    allowConfigFileUpdates: true
    branch: 'release'
    deploymentAuthPolicy: 'GitHub'
    enterpriseGradeCdnStatus: 'Disabled'
    provider: 'GitHub'
    repositoryUrl: 'https://github.com/PikeElectric/learnupon-360-content'
    stagingEnvironmentPolicy: 'Enabled'
    trafficSplitting: {
      environmentDistribution: {
        default: 100
      }
    }
  }
  sku: {
    name: 'Standard'
    tier: 'Standard'
  }
  tags: {
    'hidden-link: /app-insights-conn-string': 'InstrumentationKey=1ea3d88d-0774-4180-870d-925346913534;IngestionEndpoint=https://eastus2-3.in.applicationinsights.azure.com/;LiveEndpoint=https://eastus2.livediagnostics.monitor.azure.com/;ApplicationId=1164fffe-ca20-4d86-a8cf-d28dcc092dd0'
    'hidden-link: /app-insights-instrumentation-key': '1ea3d88d-0774-4180-870d-925346913534'
    'hidden-link: /app-insights-resource-id': '/subscriptions/87f4a1d8-571b-4676-b2c8-42b7c0d75cf5/resourceGroups/rg-learnupon-content/providers/microsoft.insights/components/ai-swa-learnupon-360'
  }
}

resource salucontent3ce333f6d9624_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: salucontent3ce333f6d9624
  name: 'default'
  properties: {
    containerDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
    cors: {
      corsRules: [
        {
          allowedHeaders: [
            '*'
          ]
          allowedMethods: [
            'GET'
            'OPTIONS'
          ]
          allowedOrigins: [
            'https://gray-sea-06531d70f.4.azurestaticapps.net'
          ]
          exposedHeaders: [
            '*'
          ]
          maxAgeInSeconds: 3600
        }
        {
          allowedHeaders: [
            '*'
          ]
          allowedMethods: [
            'GET'
            'OPTIONS'
          ]
          allowedOrigins: [
            'https://lu360.pike.com'
          ]
          exposedHeaders: [
            '*'
          ]
          maxAgeInSeconds: 3600
        }
      ]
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
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_salucontent3ce333f6d9624_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: salucontent3ce333f6d9624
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
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource swa_learnupon_360_default 'Microsoft.Web/staticSites/basicAuth@2024-11-01' = {
  parent: swa_learnupon_360
  location: 'East US 2'
  name: 'default'
  properties: {
    applicableEnvironmentsMode: 'SpecifiedEnvironments'
  }
}

resource swa_learnupon_360_lu360_pike_com 'Microsoft.Web/staticSites/customDomains@2024-11-01' = {
  parent: swa_learnupon_360
  location: 'East US 2'
  name: 'lu360.pike.com'
  properties: {}
}

resource salucontent3ce333f6d9624_default_content 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: salucontent3ce333f6d9624_default
  name: 'content'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Blob'
  }
  dependsOn: [
    salucontent3ce333f6d9624
  ]
}

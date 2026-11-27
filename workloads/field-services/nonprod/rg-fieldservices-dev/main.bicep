// workloads/field-services/nonprod/rg-fieldservices-dev/main.bicep
// DRAFT scaffolded 2026-09-27 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-fieldservices-dev' (03614ca2-2e7d-4eb7-b2ec-293e243f9dc3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (730 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  dns-soa: SOA record is created automatically with the zone
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   3  secret: secrets never belong in code; values are managed outside Git

resource cae_fieldservices_dev_eastus2_001 'Microsoft.App/managedEnvironments@2026-01-01' = {
  location: 'East US 2'
  name: 'cae-fieldservices-dev-eastus2-001'
  properties: {
    appLogsConfiguration: {
      destination: 'azure-monitor'
    }
    customDomainConfiguration: {}
    daprConfiguration: {}
    infrastructureResourceGroup: 'rg-cae-fieldservices-dev-eastus2-001-managed'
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
    vnetConfiguration: {
      infrastructureSubnetId: '/subscriptions/03614ca2-2e7d-4eb7-b2ec-293e243f9dc3/resourceGroups/rg-fieldservices-shared/providers/Microsoft.Network/virtualNetworks/vnet-fieldservices-nonprod-eastus2-001/subnets/snet-cae-dev'
      internal: false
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
    managedBy: 'bicep'
    platform: 'FieldServices'
    shared: 'true'
    tier: 'dev'
  }
}

resource kv_piketrack_dev_52xrlk7 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus2'
  name: 'kv-piketrack-dev-52xrlk7'
  properties: {
    accessPolicies: []
    enablePurgeProtection: true
    enableRbacAuthorization: true
    enableSoftDelete: false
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
    vaultUri: 'https://kv-piketrack-dev-52xrlk7.vault.azure.net/'
  }
  tags: {
    application: 'piketrack'
    managedBy: 'bicep'
    platform: 'FieldServices'
    tier: 'dev'
  }
}

resource id_ai_agent_factory_dev_eastus2_001 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  location: 'eastus2'
  name: 'id-ai-agent-factory-dev-eastus2-001'
  properties: {
    assignmentRestrictions: {
      providers: []
    }
    isolationScope: 'None'
  }
  tags: {
    Application: 'ai-agent-factory'
    CostCenter: 'CC-FieldServices'
    Environment: 'dev'
    ManagedBy: 'pike-platform'
    Owner: 'field-services-team'
  }
}

resource id_piketrack_dev 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  location: 'eastus2'
  name: 'id-piketrack-dev'
  properties: {
    assignmentRestrictions: {
      providers: []
    }
    isolationScope: 'None'
  }
  tags: {
    application: 'piketrack'
    managedBy: 'bicep'
    platform: 'FieldServices'
    tier: 'dev'
  }
}

resource log_fieldservices_dev_eastus2_001 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus2'
  name: 'log-fieldservices-dev-eastus2-001'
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
    managedBy: 'bicep'
    platform: 'FieldServices'
    shared: 'true'
    tier: 'dev'
  }
}

resource id_ai_agent_factory_dev_eastus2_001_github_oidc 'Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials@2025-05-31-preview' = {
  parent: id_ai_agent_factory_dev_eastus2_001
  name: 'github-oidc'
  properties: {
    audiences: [
      'api://AzureADTokenExchange'
    ]
    issuer: 'https://token.actions.githubusercontent.com'
    subject: 'repo:PikeElectric@2332488/pike-platform@1383830109:ref:refs/heads/main'
  }
}

resource ca_api_piketrack_dev 'Microsoft.App/containerapps@2026-01-01' = {
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '/subscriptions/03614ca2-2e7d-4eb7-b2ec-293e243f9dc3/resourcegroups/rg-fieldservices-dev/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-piketrack-dev': {}
    }
  }
  location: 'East US 2'
  name: 'ca-api-piketrack-dev'
  properties: {
    configuration: {
      activeRevisionsMode: 'Single'
      identitySettings: []
      ingress: {
        allowInsecure: false
        exposedPort: 0
        external: true
        targetPort: 8080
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
          identity: id_piketrack_dev.id
          server: 'crfieldservicesnonprodeastus2001.azurecr.io'
        }
      ]
    }
    environmentId: cae_fieldservices_dev_eastus2_001.id
    managedEnvironmentId: cae_fieldservices_dev_eastus2_001.id
    template: {
      containers: [
        {
          env: [
            {
              name: 'PIKETRACK_KEYVAULT_URI'
              value: 'https://kv-piketrack-dev-52xrlk7.vault.azure.net/'
            }
            {
              name: 'PIKETRACK_DB_SERVER'
              value: '10.1.2.17'
            }
            {
              name: 'PikeTrack__DbCatalog'
              value: 'Timesheets'
            }
            {
              name: 'ASPNETCORE_ENVIRONMENT'
              value: 'Development'
            }
            {
              name: 'PikeTrack__EnableSwagger'
              value: 'True'
            }
            {
              name: 'PikeTrack__BoardStalenessThresholdMinutes'
              value: '30'
            }
            {
              name: 'Jwt__Clients__0__ClientId'
              value: 'fpl-crew-board'
            }
            {
              name: 'Jwt__Clients__0__Scopes'
              value: 'board:read'
            }
            {
              name: 'Jwt__Clients__0__Enabled'
              value: 'true'
            }
            {
              name: 'Entra__Enabled'
              value: 'True'
            }
            {
              name: 'Entra__TenantId'
              value: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
            }
            {
              name: 'Entra__Audience'
              value: '75ed5b14-8263-4ad3-be20-741fae1c1eb3'
            }
            {
              name: 'AZURE_CLIENT_ID'
              value: '8d5a7618-0a05-46fd-ac1a-b5b630d2f249'
            }
            {
              name: 'Board__Source'
              value: 'SamsaraV2'
            }
          ]
          image: 'crfieldservicesnonprodeastus2001.azurecr.io/piketrack-api:3047fa087135fa18b3bfd80d35c89e3718be633e'
          name: 'api'
          probes: [
            {
              httpGet: {
                path: '/health/live'
                port: 8080
              }
              initialDelaySeconds: 10
              periodSeconds: 30
              type: 'Liveness'
            }
            {
              httpGet: {
                path: '/health/ready'
                port: 8080
              }
              initialDelaySeconds: 10
              periodSeconds: 30
              type: 'Readiness'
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
        maxReplicas: 3
        minReplicas: 1
        pollingInterval: 30
      }
    }
    workloadProfileName: 'Consumption'
  }
  tags: {
    application: 'PikeTrack'
    environment: 'dev'
    managedBy: 'bicep'
  }
}

// The environment's diagnostic setting, codified as live (read 2026-11-19):
// its logs destination is 'azure-monitor', so this setting is what sends
// its console and system logs (ContainerAppConsoleLogs,
// ContainerAppSystemLogs) and its metrics to the tier's workspace. Same
// name, categories and workspace as live: the what-if is NoChange.
module caeDiagnostics '../../../../modules/container-apps-env-diagnostics/main.bicep' = {
  name: 'diag-cae-fieldservices-dev-eastus2-001'
  params: {
    environmentName: cae_fieldservices_dev_eastus2_001.name
    workspaceId: log_fieldservices_dev_eastus2_001.id
  }
}

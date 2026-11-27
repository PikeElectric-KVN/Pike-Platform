// workloads/field-services/prod/rg-fieldservices-prod/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-fieldservices-prod' (368a720d-0c06-465b-aefe-9d5645f77283), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (735 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   7  inline-duplicate: also declared inline in its parent; the inline form is kept
//   686  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   3  secret: secrets never belong in code; values are managed outside Git

resource kv_piketrack_prod_jznkyn 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus2'
  name: 'kv-piketrack-prod-jznkyn'
  properties: {
    accessPolicies: []
    enablePurgeProtection: true
    enableRbacAuthorization: true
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
    vaultUri: 'https://kv-piketrack-prod-jznkyn.vault.azure.net/'
  }
  tags: {
    application: 'piketrack'
    managedBy: 'bicep'
    platform: 'FieldServices'
    tier: 'prod'
  }
}

resource id_piketrack_prod 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  location: 'eastus2'
  name: 'id-piketrack-prod'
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
    tier: 'prod'
  }
}

resource rt_vnet_fieldservices_prod_eastus2_001 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'eastus2'
  name: 'rt-vnet-fieldservices-prod-eastus2-001'
  properties: {
    disableBgpRoutePropagation: true
    routes: [
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rt-vnet-fieldservices-prod-eastus2-001',
          'udr-rfc1918-10-to-fw'
        )
        name: 'udr-rfc1918-10-to-fw'
        properties: {
          addressPrefix: '10.0.0.0/8'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rt-vnet-fieldservices-prod-eastus2-001',
          'udr-default-to-fw'
        )
        name: 'udr-default-to-fw'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rt-vnet-fieldservices-prod-eastus2-001',
          'udr-entra-to-internet'
        )
        name: 'udr-entra-to-internet'
        properties: {
          addressPrefix: 'AzureActiveDirectory'
          nextHopType: 'Internet'
        }
      }
    ]
  }
  tags: {
    managedBy: 'bicep'
    platform: 'FieldServices'
    shared: 'true'
    tier: 'prod'
  }
}

resource log_fieldservices_prod_eastus2_001 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus2'
  name: 'log-fieldservices-prod-eastus2-001'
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
    managedBy: 'bicep'
    platform: 'FieldServices'
    shared: 'true'
    tier: 'prod'
  }
}

resource cae_fieldservices_prod_eastus2_001 'Microsoft.App/managedEnvironments@2026-01-01' = {
  location: 'East US 2'
  name: 'cae-fieldservices-prod-eastus2-001'
  properties: {
    appLogsConfiguration: {
      destination: 'azure-monitor'
    }
    customDomainConfiguration: {}
    daprConfiguration: {}
    infrastructureResourceGroup: 'rg-cae-fieldservices-prod-eastus2-001-managed'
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
      infrastructureSubnetId: resourceId(
        'Microsoft.Network/virtualNetworks/subnets',
        'vnet-fieldservices-prod-eastus2-001',
        'snet-apps'
      )
      internal: false
    }
    workloadProfiles: [
      {
        name: 'Consumption'
        workloadProfileType: 'Consumption'
      }
    ]
    zoneRedundant: true
  }
  tags: {
    managedBy: 'bicep'
    platform: 'FieldServices'
    shared: 'true'
    tier: 'prod'
  }
  dependsOn: []
}

resource vnet_fieldservices_prod_eastus2_001 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus2'
  name: 'vnet-fieldservices-prod-eastus2-001'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.64.0/23'
      ]
    }
    dhcpOptions: {
      dnsServers: [
        '10.240.255.4'
      ]
    }
    enableDdosProtection: false
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-fieldservices-prod-eastus2-001', 'snet-apps')
        name: 'snet-apps'
        properties: {
          addressPrefix: '10.240.64.0/24'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vnet-fieldservices-prod-eastus2-001','snet-apps')}/delegations/del-containerApps'
              name: 'del-containerApps'
              properties: {
                serviceName: 'Microsoft.App/environments'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_vnet_fieldservices_prod_eastus2_001.id
          }
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-fieldservices-prod-eastus2-001', 'snet-db')
        name: 'snet-db'
        properties: {
          addressPrefix: '10.240.65.128/25'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vnet-fieldservices-prod-eastus2-001','snet-db')}/delegations/del-postgres'
              name: 'del-postgres'
              properties: {
                serviceName: 'Microsoft.DBforPostgreSQL/flexibleServers'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Enabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_vnet_fieldservices_prod_eastus2_001.id
          }
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-fieldservices-prod-eastus2-001', 'snet-pe')
        name: 'snet-pe'
        properties: {
          addressPrefix: '10.240.65.0/25'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_vnet_fieldservices_prod_eastus2_001.id
          }
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-fieldservices-prod-eastus2-001',
          'peer-to-hub'
        )
        name: 'peer-to-hub'
        properties: {
          allowForwardedTraffic: true
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.254.0/23'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
            resourceGroup: 'rg-hub-network'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.254.0/23'
            ]
          }
          useRemoteGateways: true
        }
      }
    ]
  }
  tags: {
    managedBy: 'bicep'
    platform: 'FieldServices'
    shared: 'true'
    tier: 'prod'
  }
}

resource ca_api_piketrack_prod 'Microsoft.App/containerapps@2026-01-01' = {
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '/subscriptions/368a720d-0c06-465b-aefe-9d5645f77283/resourcegroups/rg-fieldservices-prod/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-piketrack-prod': {}
    }
  }
  location: 'East US 2'
  name: 'ca-api-piketrack-prod'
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
          identity: id_piketrack_prod.id
          server: 'crfieldservicesprodeastus2001.azurecr.io'
        }
      ]
    }
    environmentId: cae_fieldservices_prod_eastus2_001.id
    managedEnvironmentId: cae_fieldservices_prod_eastus2_001.id
    template: {
      containers: [
        {
          env: [
            {
              name: 'PIKETRACK_KEYVAULT_URI'
              value: 'https://kv-piketrack-prod-jznkyn.vault.azure.net/'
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
              value: 'Production'
            }
            {
              name: 'PikeTrack__EnableSwagger'
              value: 'False'
            }
            {
              name: 'PikeTrack__BoardStalenessThresholdMinutes'
              value: '15'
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
              value: '4541cb95-1b12-4432-b51c-6c36bb1e329b'
            }
            {
              name: 'AZURE_CLIENT_ID'
              value: '5714a419-dbc0-4778-ad03-5bc65bc102cb'
            }
            {
              name: 'Board__Source'
              value: 'SamsaraV2'
            }
          ]
          image: 'crfieldservicesprodeastus2001.azurecr.io/piketrack-api:v1.0.0'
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
        maxReplicas: 10
        minReplicas: 2
        pollingInterval: 30
      }
    }
    workloadProfileName: 'Consumption'
  }
  tags: {
    application: 'PikeTrack'
    environment: 'prod'
    managedBy: 'bicep'
  }
}

// The hub Postgres zone's link to this VNet (F4, Joel 2026-11-16), so the
// prod Postgres servers request units put in snet-db
// (domains/field-services.json tiers.prod.postgres) can register and resolve
// in privatelink.postgres.database.azure.com: a VNet-integrated server needs
// its zone linked to its VNet. The same zone and module as the non-prod
// VNet's link (rg-fieldservices-shared, P3-1). New, so it gets the
// platform's tags, not this adopted group's. Network Joiner on the zone
// (each prod grant instance) lets the deploy identity register its own
// servers there; it can't write the link, so a cloud team lead applies it
// once with Private DNS Zone Contributor on rg-dns-privatelink
// (docs/runbooks/deploy-to-prod.md, "Before an app's first prod tag").
//
// Postgres zone ONLY. This is not permission to link other zones to this
// VNet: Joel's prod vault decision (2026-11-11, PV D2) stands for every
// other zone. Endpoints register in the hub-resolved zone, there's no spoke
// link, and nothing changes in the firewall. Postgres is the one exception
// because a VNet-integrated Flexible Server requires its zone linked to the
// server's own VNet.
module postgresZoneLink '../../../../modules/private-dns-zone-vnet-link/main.bicep' = {
  name: 'dns-link-privatelink.postgres.database.azure.com'
  scope: resourceGroup('dd3b0df5-64b5-4957-91d9-460799751de0', 'rg-dns-privatelink')
  params: {
    zoneName: 'privatelink.postgres.database.azure.com'
    linkName: 'link-vnet-fieldservices-prod'
    virtualNetworkId: vnet_fieldservices_prod_eastus2_001.id
    environment: 'prod'
    costCenter: 'CC-FIELDSERVICES'
    owner: 'field-services-team'
    applicationName: 'Field Services Platform'
  }
}

// The environment's diagnostic setting, codified as live (read 2026-11-19):
// its logs destination is 'azure-monitor', so this setting is what sends
// its console and system logs (ContainerAppConsoleLogs,
// ContainerAppSystemLogs) and its metrics to the tier's workspace. Same
// name, categories and workspace as live: the what-if is NoChange.
module caeDiagnostics '../../../../modules/container-apps-env-diagnostics/main.bicep' = {
  name: 'diag-cae-fieldservices-prod-eastus2-001'
  params: {
    environmentName: cae_fieldservices_prod_eastus2_001.name
    workspaceId: log_fieldservices_prod_eastus2_001.id
  }
}

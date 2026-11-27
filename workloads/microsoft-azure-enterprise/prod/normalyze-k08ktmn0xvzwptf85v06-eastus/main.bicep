// workloads/microsoft-azure-enterprise/prod/normalyze-k08ktmn0xvzwptf85v06-eastus/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'normalyze-k08ktmn0xvzwptf85v06-eastus' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (1); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (23 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   7  dns-soa: SOA record is created automatically with the zone
//   12  inline-duplicate: also declared inline in its parent; the inline form is kept
//   2  secret: secrets never belong in code; values are managed outside Git
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource Proofpoint_DSPM_KV_clc9 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'Proofpoint-DSPM-KV-clc9'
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
    vaultUri: 'https://proofpoint-dspm-kv-clc9.vault.azure.net/'
  }
  tags: {
    used_by: 'normalyze'
  }
}

resource Proofpoint_DSPM_KV_LsPT 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'Proofpoint-DSPM-KV-LsPT'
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
    vaultUri: 'https://proofpoint-dspm-kv-lspt.vault.azure.net/'
  }
  tags: {
    used_by: 'normalyze'
  }
}

resource normalyze_saas_crawler_nsg 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'normalyze-saas-crawler-nsg'
  properties: {
    securityRules: [
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'normalyze-saas-crawler-nsg',
          'NormalyzeDenyAllContainerAppInbound'
        )
        name: 'NormalyzeDenyAllContainerAppInbound'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 100
          protocol: '*'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'normalyze-saas-crawler-nsg',
          'NormalyzeDenyAllContainerAppOutbound'
        )
        name: 'NormalyzeDenyAllContainerAppOutbound'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4096
          protocol: '*'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'normalyze-saas-crawler-nsg',
          'NormalyzeAllowHttpsContainerAppOutbound'
        )
        name: 'NormalyzeAllowHttpsContainerAppOutbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 200
          protocol: 'Tcp'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'normalyze-saas-crawler-nsg',
          'NormalyzeAllowRabbitmqTlsContainerAppOutbound'
        )
        name: 'NormalyzeAllowRabbitmqTlsContainerAppOutbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '5671'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 201
          protocol: 'Tcp'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
  tags: {
    Normalyze: 'k08ktmn0xvzwptf85v06'
    currentWorkflowId: '332c5f17-9655-11f1-89ef-c2c500220716'
  }
}

resource privatelink_blob_core_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.blob.core.windows.net'
  properties: {}
  tags: {
    Normalyze: 'k08ktmn0xvzwptf85v06'
  }
}

resource privatelink_database_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.database.windows.net'
  properties: {}
  tags: {
    Normalyze: 'k08ktmn0xvzwptf85v06'
  }
}

resource privatelink_file_core_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.file.core.windows.net'
  properties: {}
  tags: {
    Normalyze: 'k08ktmn0xvzwptf85v06'
  }
}

resource privatelink_mysql_database_azure_com 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.mysql.database.azure.com'
  properties: {}
  tags: {
    Normalyze: 'k08ktmn0xvzwptf85v06'
  }
}

resource privatelink_postgres_database_azure_com 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.postgres.database.azure.com'
  properties: {}
  tags: {
    Normalyze: 'k08ktmn0xvzwptf85v06'
  }
}

resource privatelink_redis_cache_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.redis.cache.windows.net'
  properties: {}
  tags: {
    Normalyze: 'k08ktmn0xvzwptf85v06'
  }
}

resource privatelink_sql_azuresynapse_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.sql.azuresynapse.net'
  properties: {}
  tags: {
    Normalyze: 'k08ktmn0xvzwptf85v06'
  }
}

resource normalyze_vnet_k08ktmn0xvzwptf85v06_eastus 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'normalyze-vnet-k08ktmn0xvzwptf85v06-eastus'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.0.0/19'
      ]
    }
    enableDdosProtection: false
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/subnets',
          'normalyze-vnet-k08ktmn0xvzwptf85v06-eastus',
          'normalyze-subnet-crawler-k08ktmn0xvzwptf85v06-eastus'
        )
        name: 'normalyze-subnet-crawler-k08ktmn0xvzwptf85v06-eastus'
        properties: {
          addressPrefix: '10.0.0.0/21'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','normalyze-vnet-k08ktmn0xvzwptf85v06-eastus','normalyze-subnet-crawler-k08ktmn0xvzwptf85v06-eastus')}/delegations/Microsoft.Web/serverFarms'
              name: 'Microsoft.Web/serverFarms'
              properties: {
                serviceName: 'Microsoft.Web/serverFarms'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.Storage.Global'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
            {
              locations: [
                'eastus'
              ]
              service: 'Microsoft.Sql'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.AzureCosmosDB'
            }
          ]
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/subnets',
          'normalyze-vnet-k08ktmn0xvzwptf85v06-eastus',
          'normalyze-subnet-scanner-k08ktmn0xvzwptf85v06-eastus'
        )
        name: 'normalyze-subnet-scanner-k08ktmn0xvzwptf85v06-eastus'
        properties: {
          addressPrefix: '10.0.8.0/21'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','normalyze-vnet-k08ktmn0xvzwptf85v06-eastus','normalyze-subnet-scanner-k08ktmn0xvzwptf85v06-eastus')}/delegations/Microsoft.Web/serverFarms'
              name: 'Microsoft.Web/serverFarms'
              properties: {
                serviceName: 'Microsoft.Web/serverFarms'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.Storage.Global'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
            {
              locations: [
                'eastus'
              ]
              service: 'Microsoft.Sql'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.AzureCosmosDB'
            }
          ]
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/subnets',
          'normalyze-vnet-k08ktmn0xvzwptf85v06-eastus',
          'normalyze-subnet-vm-k08ktmn0xvzwptf85v06-eastus'
        )
        name: 'normalyze-subnet-vm-k08ktmn0xvzwptf85v06-eastus'
        properties: {
          addressPrefix: '10.0.24.0/21'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.Storage.Global'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
            {
              locations: [
                'eastus'
              ]
              service: 'Microsoft.Sql'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.AzureCosmosDB'
            }
          ]
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/subnets',
          'normalyze-vnet-k08ktmn0xvzwptf85v06-eastus',
          'normalyze-subnet-pe-k08ktmn0xvzwptf85v06-eastus'
        )
        name: 'normalyze-subnet-pe-k08ktmn0xvzwptf85v06-eastus'
        properties: {
          addressPrefix: '10.0.16.0/21'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.Storage.Global'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
            {
              locations: [
                'eastus'
              ]
              service: 'Microsoft.Sql'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.AzureCosmosDB'
            }
          ]
        }
      }
    ]
    virtualNetworkPeerings: []
  }
  tags: {
    Normalyze: 'k08ktmn0xvzwptf85v06'
  }
}

resource nzsnip1738b058eastus 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'nzsnip1738b058eastus'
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
}

resource normalyze_cloudscan_env 'Microsoft.App/managedEnvironments@2026-01-01' = {
  location: 'East US'
  name: 'normalyze-cloudscan-env'
  properties: {
    appLogsConfiguration: {}
    customDomainConfiguration: {}
    daprConfiguration: {}
    infrastructureResourceGroup: 'ME_normalyze-cloudscan-env_normalyze-k08ktmn0xvzwptf85v06-eastus_eastus'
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
      infrastructureSubnetId: resourceId(
        'Microsoft.Network/virtualNetworks/subnets',
        'normalyze-saas-crawler-vnet',
        'normalyze-saas-crawler-cloudscan-subnet'
      )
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
    Normalyze: 'k08ktmn0xvzwptf85v06'
    currentWorkflowId: '332c5f17-9655-11f1-89ef-c2c500220716'
  }
  dependsOn: []
}

resource normalyze_scanner_env 'Microsoft.App/managedEnvironments@2026-01-01' = {
  location: 'East US'
  name: 'normalyze-scanner-env'
  properties: {
    appLogsConfiguration: {}
    customDomainConfiguration: {}
    daprConfiguration: {}
    infrastructureResourceGroup: 'ME_normalyze-scanner-env_normalyze-k08ktmn0xvzwptf85v06-eastus_eastus'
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
      infrastructureSubnetId: resourceId(
        'Microsoft.Network/virtualNetworks/subnets',
        'normalyze-saas-crawler-vnet',
        'normalyze-saas-crawler-datascan-subnet'
      )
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
    Normalyze: 'k08ktmn0xvzwptf85v06'
    currentWorkflowId: 'c5760e51-973c-11f1-99df-e21e90e0bb7b'
  }
  dependsOn: []
}

resource normalyze_saas_crawler_vnet 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'normalyze-saas-crawler-vnet'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.0.0/19'
      ]
    }
    enableDdosProtection: false
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/subnets',
          'normalyze-saas-crawler-vnet',
          'normalyze-subnet-vm-k08ktmn0xvzwptf85v06-eastus'
        )
        name: 'normalyze-subnet-vm-k08ktmn0xvzwptf85v06-eastus'
        properties: {
          addressPrefix: '10.0.24.0/21'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.Storage.Global'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
            {
              locations: [
                'eastus'
              ]
              service: 'Microsoft.Sql'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.AzureCosmosDB'
            }
          ]
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/subnets',
          'normalyze-saas-crawler-vnet',
          'normalyze-saas-crawler-pe-subnet'
        )
        name: 'normalyze-saas-crawler-pe-subnet'
        properties: {
          addressPrefix: '10.0.3.0/24'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.Storage.Global'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
            {
              locations: [
                'eastus'
              ]
              service: 'Microsoft.Sql'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.AzureCosmosDB'
            }
          ]
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/subnets',
          'normalyze-saas-crawler-vnet',
          'normalyze-saas-crawler-datascan-subnet'
        )
        name: 'normalyze-saas-crawler-datascan-subnet'
        properties: {
          addressPrefix: '10.0.2.0/24'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','normalyze-saas-crawler-vnet','normalyze-saas-crawler-datascan-subnet')}/delegations/Microsoft.App/environments'
              name: 'Microsoft.App/environments'
              properties: {
                serviceName: 'Microsoft.App/environments'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.Storage.Global'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
            {
              locations: [
                'eastus'
              ]
              service: 'Microsoft.Sql'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.AzureCosmosDB'
            }
          ]
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/subnets',
          'normalyze-saas-crawler-vnet',
          'normalyze-saas-crawler-cloudscan-subnet'
        )
        name: 'normalyze-saas-crawler-cloudscan-subnet'
        properties: {
          addressPrefix: '10.0.1.0/24'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','normalyze-saas-crawler-vnet','normalyze-saas-crawler-cloudscan-subnet')}/delegations/0'
              name: '0'
              properties: {
                serviceName: 'Microsoft.App/environments'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          networkSecurityGroup: {
            id: normalyze_saas_crawler_nsg.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.Storage.Global'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.KeyVault'
            }
            {
              locations: [
                'eastus'
              ]
              service: 'Microsoft.Sql'
            }
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.AzureCosmosDB'
            }
          ]
        }
      }
    ]
    virtualNetworkPeerings: []
  }
  tags: {
    Normalyze: 'k08ktmn0xvzwptf85v06'
  }
}

resource nzsnip1738b058eastus_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: nzsnip1738b058eastus
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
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

resource Microsoft_Storage_storageAccounts_fileServices_nzsnip1738b058eastus_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: nzsnip1738b058eastus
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

resource privatelink_blob_core_windows_net_dns_link_normalyze_saas_crawler_vnet 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  location: 'global'
  name: 'dns-link-normalyze-saas-crawler-vnet'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: normalyze_saas_crawler_vnet.id
    }
  }
}

resource privatelink_blob_core_windows_net_dns_link_normalyze_vnet_k08ktmn0xvzwptf85v06_eastus 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  location: 'global'
  name: 'dns-link-normalyze-vnet-k08ktmn0xvzwptf85v06-eastus'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: normalyze_vnet_k08ktmn0xvzwptf85v06_eastus.id
    }
  }
}

resource privatelink_database_windows_net_dns_link_normalyze_vnet_k08ktmn0xvzwptf85v06_eastus 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_database_windows_net
  location: 'global'
  name: 'dns-link-normalyze-vnet-k08ktmn0xvzwptf85v06-eastus'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: normalyze_vnet_k08ktmn0xvzwptf85v06_eastus.id
    }
  }
}

resource privatelink_file_core_windows_net_dns_link_normalyze_vnet_k08ktmn0xvzwptf85v06_eastus 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  location: 'global'
  name: 'dns-link-normalyze-vnet-k08ktmn0xvzwptf85v06-eastus'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: normalyze_vnet_k08ktmn0xvzwptf85v06_eastus.id
    }
  }
}

resource privatelink_mysql_database_azure_com_dns_link_normalyze_vnet_k08ktmn0xvzwptf85v06_eastus 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_mysql_database_azure_com
  location: 'global'
  name: 'dns-link-normalyze-vnet-k08ktmn0xvzwptf85v06-eastus'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: normalyze_vnet_k08ktmn0xvzwptf85v06_eastus.id
    }
  }
}

resource privatelink_postgres_database_azure_com_dns_link_normalyze_vnet_k08ktmn0xvzwptf85v06_eastus 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_postgres_database_azure_com
  location: 'global'
  name: 'dns-link-normalyze-vnet-k08ktmn0xvzwptf85v06-eastus'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: normalyze_vnet_k08ktmn0xvzwptf85v06_eastus.id
    }
  }
}

resource privatelink_redis_cache_windows_net_dns_link_normalyze_vnet_k08ktmn0xvzwptf85v06_eastus 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_redis_cache_windows_net
  location: 'global'
  name: 'dns-link-normalyze-vnet-k08ktmn0xvzwptf85v06-eastus'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: normalyze_vnet_k08ktmn0xvzwptf85v06_eastus.id
    }
  }
}

resource privatelink_sql_azuresynapse_net_dns_link_normalyze_vnet_k08ktmn0xvzwptf85v06_eastus 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_sql_azuresynapse_net
  location: 'global'
  name: 'dns-link-normalyze-vnet-k08ktmn0xvzwptf85v06-eastus'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: normalyze_vnet_k08ktmn0xvzwptf85v06_eastus.id
    }
  }
}

resource nzsnip1738b058eastus_default_normalyze_storage_1738_b0581a216e46_eastus 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: nzsnip1738b058eastus_default
  name: 'normalyze-storage-1738-b0581a216e46-eastus'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    nzsnip1738b058eastus
  ]
}

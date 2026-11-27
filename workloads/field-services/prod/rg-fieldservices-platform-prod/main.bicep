// workloads/field-services/prod/rg-fieldservices-platform-prod/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-fieldservices-platform-prod' (368a720d-0c06-465b-aefe-9d5645f77283), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (753 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   4  dns-soa: SOA record is created automatically with the zone
//   23  inline-duplicate: also declared inline in its parent; the inline form is kept
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource afd_fieldservices_prod 'Microsoft.Cdn/profiles@2025-12-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'frontdoor'
  location: 'Global'
  name: 'afd-fieldservices-prod'
  properties: {
    originResponseTimeoutSeconds: 30
  }
  sku: {
    name: 'Premium_AzureFrontDoor'
  }
  tags: {
    environment: 'prod'
    project: 'field-services-platform'
  }
}

resource wafafdfieldservicesprod 'Microsoft.Network/frontdoorwebapplicationfirewallpolicies@2025-11-01' = {
  location: 'Global'
  name: 'wafafdfieldservicesprod'
  properties: {
    customRules: {
      rules: []
    }
    managedRules: {
      exceptionsList: {
        exceptions: []
      }
      managedRuleSets: [
        {
          exclusions: [
            {
              matchVariable: 'RequestBodyPostArgNames'
              selector: 'error_uri'
              selectorMatchOperator: 'Equals'
            }
          ]
          ruleGroupOverrides: []
          ruleSetAction: 'Block'
          ruleSetType: 'Microsoft_DefaultRuleSet'
          ruleSetVersion: '2.1'
        }
        {
          exclusions: []
          ruleGroupOverrides: []
          ruleSetAction: 'Block'
          ruleSetType: 'Microsoft_BotManagerRuleSet'
          ruleSetVersion: '1.0'
        }
      ]
    }
    policySettings: {
      captchaExpirationInMinutes: 30
      enabledState: 'Enabled'
      javascriptChallengeExpirationInMinutes: 30
      mode: 'Prevention'
      requestBodyCheck: 'Enabled'
    }
  }
  sku: {
    name: 'Premium_AzureFrontDoor'
  }
  tags: {
    environment: 'prod'
    project: 'field-services-platform'
  }
}

resource nsg_vnet_fieldservices_prod_apim 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus2'
  name: 'nsg-vnet-fieldservices-prod-apim'
  properties: {
    securityRules: [
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-fieldservices-prod-apim',
          'Deny-Rdp-Outbound'
        )
        name: 'Deny-Rdp-Outbound'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4000
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-fieldservices-prod-apim',
          'Deny-Ssh-Outbound'
        )
        name: 'Deny-Ssh-Outbound'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationAddressPrefixes: []
          destinationPortRange: '22'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4010
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-fieldservices-prod-apim',
          'Allow-ApiManagement-Management-Inbound'
        )
        name: 'Allow-ApiManagement-Management-Inbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationAddressPrefixes: []
          destinationPortRange: '3443'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 100
          protocol: 'Tcp'
          sourceAddressPrefix: 'ApiManagement'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-fieldservices-prod-apim',
          'Allow-AzureLoadBalancer-Inbound'
        )
        name: 'Allow-AzureLoadBalancer-Inbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationAddressPrefixes: []
          destinationPortRange: '6390'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 110
          protocol: 'Tcp'
          sourceAddressPrefix: 'AzureLoadBalancer'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-fieldservices-prod-apim',
          'Allow-Client-Https-Inbound'
        )
        name: 'Allow-Client-Https-Inbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 120
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-fieldservices-prod-apim',
          'Allow-Storage-Outbound'
        )
        name: 'Allow-Storage-Outbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: 'Storage'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 100
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-fieldservices-prod-apim',
          'Allow-Sql-Outbound'
        )
        name: 'Allow-Sql-Outbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: 'Sql'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 110
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-fieldservices-prod-apim',
          'Allow-AzureActiveDirectory-Outbound'
        )
        name: 'Allow-AzureActiveDirectory-Outbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: 'AzureActiveDirectory'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 120
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-fieldservices-prod-apim',
          'Allow-AzureKeyVault-Outbound'
        )
        name: 'Allow-AzureKeyVault-Outbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: 'AzureKeyVault'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 130
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-fieldservices-prod-apim',
          'Allow-AzureMonitor-Outbound'
        )
        name: 'Allow-AzureMonitor-Outbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: 'AzureMonitor'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 140
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
  tags: {
    environment: 'prod'
    project: 'field-services-platform'
  }
}

resource nsg_vnet_fieldservices_prod_app_integration 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus2'
  name: 'nsg-vnet-fieldservices-prod-app-integration'
  properties: {
    securityRules: [
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-fieldservices-prod-app-integration',
          'Deny-Rdp-Outbound'
        )
        name: 'Deny-Rdp-Outbound'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4000
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-fieldservices-prod-app-integration',
          'Deny-Ssh-Outbound'
        )
        name: 'Deny-Ssh-Outbound'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationAddressPrefixes: []
          destinationPortRange: '22'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4010
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
  tags: {
    environment: 'prod'
    project: 'field-services-platform'
  }
}

resource nsg_vnet_fieldservices_prod_container_apps 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus2'
  name: 'nsg-vnet-fieldservices-prod-container-apps'
  properties: {
    securityRules: [
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-fieldservices-prod-container-apps',
          'Deny-Rdp-Outbound'
        )
        name: 'Deny-Rdp-Outbound'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4000
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-fieldservices-prod-container-apps',
          'Deny-Ssh-Outbound'
        )
        name: 'Deny-Ssh-Outbound'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationAddressPrefixes: []
          destinationPortRange: '22'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4010
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
  tags: {
    environment: 'prod'
    project: 'field-services-platform'
  }
}

resource nsg_vnet_fieldservices_prod_postgres 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus2'
  name: 'nsg-vnet-fieldservices-prod-postgres'
  properties: {
    securityRules: [
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-fieldservices-prod-postgres',
          'Deny-Rdp-Outbound'
        )
        name: 'Deny-Rdp-Outbound'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4000
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-fieldservices-prod-postgres',
          'Deny-Ssh-Outbound'
        )
        name: 'Deny-Ssh-Outbound'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationAddressPrefixes: []
          destinationPortRange: '22'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4010
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
  tags: {
    environment: 'prod'
    project: 'field-services-platform'
  }
}

resource nsg_vnet_fieldservices_prod_private_endpoints 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus2'
  name: 'nsg-vnet-fieldservices-prod-private-endpoints'
  properties: {
    securityRules: [
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-fieldservices-prod-private-endpoints',
          'Deny-Rdp-Outbound'
        )
        name: 'Deny-Rdp-Outbound'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4000
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-vnet-fieldservices-prod-private-endpoints',
          'Deny-Ssh-Outbound'
        )
        name: 'Deny-Ssh-Outbound'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationAddressPrefixes: []
          destinationPortRange: '22'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4010
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
  tags: {
    environment: 'prod'
    project: 'field-services-platform'
  }
}

resource privatelink_blob_core_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.blob.core.windows.net'
  properties: {}
  tags: {
    environment: 'prod'
    project: 'field-services-platform'
  }
}

resource privatelink_postgres_database_azure_com 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.postgres.database.azure.com'
  properties: {}
  tags: {
    environment: 'prod'
    project: 'field-services-platform'
  }
}

resource privatelink_queue_core_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.queue.core.windows.net'
  properties: {}
  tags: {
    environment: 'prod'
    project: 'field-services-platform'
  }
}

resource privatelink_vaultcore_azure_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.vaultcore.azure.net'
  properties: {}
  tags: {
    environment: 'prod'
    project: 'field-services-platform'
  }
}

resource log_fieldservices_prod 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus2'
  name: 'log-fieldservices-prod'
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
    environment: 'prod'
    project: 'field-services-platform'
  }
}

resource afd_fieldservices_prod_fieldservices_prod 'Microsoft.Cdn/profiles/afdendpoints@2025-12-01' = {
  parent: afd_fieldservices_prod
  location: 'Global'
  name: 'fieldservices-prod'
  properties: {
    enforceMtls: 'Disabled' // live value; omitted by the export (adoption, 2026-09-28)
    enabledState: 'Enabled'
  }
  tags: {
    environment: 'prod'
    project: 'field-services-platform'
  }
}

resource afd_fieldservices_prod_og_pike_photo_prod 'Microsoft.Cdn/profiles/origingroups@2025-12-01' = {
  parent: afd_fieldservices_prod
  name: 'og-pike-photo-prod'
  properties: {
    healthProbeSettings: {
      probeIntervalInSeconds: 30
      probePath: '/api/status'
      probeProtocol: 'Https'
      probeRequestType: 'GET'
    }
    loadBalancingSettings: {
      additionalLatencyInMilliseconds: 0
      sampleSize: 4
      successfulSamplesRequired: 3
    }
    sessionAffinityState: 'Disabled'
  }
}

resource afd_fieldservices_prod_og_pike_photo_prod_og_pike_photo_prod_origin 'Microsoft.Cdn/profiles/origingroups/origins@2025-12-01' = {
  parent: afd_fieldservices_prod_og_pike_photo_prod
  name: 'og-pike-photo-prod-origin'
  properties: {
    enabledState: 'Enabled'
    enforceCertificateNameCheck: true
    hostName: 'ca-pike-photo-prod-aaslslyxx4cpi.orangepebble-dda45c45.eastus2.azurecontainerapps.io'
    httpPort: 80
    httpsPort: 443
    originHostHeader: 'ca-pike-photo-prod-aaslslyxx4cpi.orangepebble-dda45c45.eastus2.azurecontainerapps.io'
    priority: 1
    sharedPrivateLinkResource: {
      groupId: 'managedEnvironments'
      privateLink: {
        id: '/subscriptions/368a720d-0c06-465b-aefe-9d5645f77283/resourceGroups/rg-pike-photo-prod/providers/Microsoft.App/managedEnvironments/cae-pike-photo-prod'
        resourceGroup: 'rg-pike-photo-prod'
      }
      privateLinkLocation: 'eastus2'
      requestMessage: 'Front Door origin for og-pike-photo-prod'
    }
    weight: 1000
  }
  dependsOn: [
    afd_fieldservices_prod
  ]
}

resource privatelink_blob_core_windows_net_link_hhexbmqq7gh7k 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  location: 'global'
  name: 'link-hhexbmqq7gh7k'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: vnet_fieldservices_prod.id
    }
  }
}

resource privatelink_postgres_database_azure_com_link_hhexbmqq7gh7k 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_postgres_database_azure_com
  location: 'global'
  name: 'link-hhexbmqq7gh7k'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: vnet_fieldservices_prod.id
    }
  }
}

resource privatelink_queue_core_windows_net_link_hhexbmqq7gh7k 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_queue_core_windows_net
  location: 'global'
  name: 'link-hhexbmqq7gh7k'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: vnet_fieldservices_prod.id
    }
  }
}

resource privatelink_vaultcore_azure_net_link_hhexbmqq7gh7k 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_vaultcore_azure_net
  location: 'global'
  name: 'link-hhexbmqq7gh7k'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: vnet_fieldservices_prod.id
    }
  }
}

resource afd_fieldservices_prod_fieldservices_prod_route_pike_photo_prod 'Microsoft.Cdn/profiles/afdendpoints/routes@2025-12-01' = {
  parent: afd_fieldservices_prod_fieldservices_prod
  name: 'route-pike-photo-prod'
  properties: {
    customDomains: []
    enabledState: 'Enabled'
    forwardingProtocol: 'HttpsOnly'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Enabled'
    originGroup: {
      id: afd_fieldservices_prod_og_pike_photo_prod.id
    }
    patternsToMatch: [
      '/*'
    ]
    ruleSets: []
    supportedProtocols: [
      'Https'
    ]
  }
  dependsOn: [
    afd_fieldservices_prod
  ]
}

resource afd_fieldservices_prod_og_pike_photo_prod_waf 'Microsoft.Cdn/profiles/securitypolicies@2025-12-01' = {
  parent: afd_fieldservices_prod
  name: 'og-pike-photo-prod-waf'
  properties: {
    parameters: {
      associations: [
        {
          domains: [
            {
              id: afd_fieldservices_prod_fieldservices_prod.id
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
        id: wafafdfieldservicesprod.id
      }
    }
  }
}

resource vnet_fieldservices_prod 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus2'
  name: 'vnet-fieldservices-prod'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.20.0.0/16'
      ]
    }
    enableDdosProtection: false
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-fieldservices-prod', 'snet-app-integration')
        name: 'snet-app-integration'
        properties: {
          addressPrefix: '10.20.0.0/24'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vnet-fieldservices-prod','snet-app-integration')}/delegations/delegation-serverfarms'
              name: 'delegation-serverfarms'
              properties: {
                serviceName: 'Microsoft.Web/serverFarms'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          networkSecurityGroup: {
            id: nsg_vnet_fieldservices_prod_app_integration.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-fieldservices-prod', 'snet-private-endpoints')
        name: 'snet-private-endpoints'
        properties: {
          addressPrefix: '10.20.1.0/24'
          delegations: []
          networkSecurityGroup: {
            id: nsg_vnet_fieldservices_prod_private_endpoints.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-fieldservices-prod', 'snet-apim')
        name: 'snet-apim'
        properties: {
          addressPrefix: '10.20.2.0/24'
          delegations: []
          networkSecurityGroup: {
            id: nsg_vnet_fieldservices_prod_apim.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-fieldservices-prod', 'snet-postgres')
        name: 'snet-postgres'
        properties: {
          addressPrefix: '10.20.3.0/24'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vnet-fieldservices-prod','snet-postgres')}/delegations/delegation-postgres'
              name: 'delegation-postgres'
              properties: {
                serviceName: 'Microsoft.DBforPostgreSQL/flexibleServers'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          networkSecurityGroup: {
            id: nsg_vnet_fieldservices_prod_postgres.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-fieldservices-prod', 'snet-container-apps')
        name: 'snet-container-apps'
        properties: {
          addressPrefix: '10.20.4.0/24'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vnet-fieldservices-prod','snet-container-apps')}/delegations/delegation-containerapps'
              name: 'delegation-containerapps'
              properties: {
                serviceName: 'Microsoft.App/environments'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          networkSecurityGroup: {
            id: nsg_vnet_fieldservices_prod_container_apps.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
    ]
    virtualNetworkPeerings: []
  }
  tags: {
    environment: 'prod'
    project: 'field-services-platform'
  }
}

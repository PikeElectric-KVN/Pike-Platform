// workloads/offshore-avd/prod/rg-offshore-avd-infrastructure/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-offshore-avd-infrastructure' (f504c438-d687-4ff1-9477-20f902726e3a), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (2); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Network/privateEndpoints properties.privateLinkServiceConnections[].id
//   1  Microsoft.Network/publicIPAddresses properties.natGateway
//
// Curated out of the export (10 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   8  inline-duplicate: also declared inline in its parent; the inline form is kept
//   2  secret: secrets never belong in code; values are managed outside Git

resource StorageAlert 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'StorageAlert'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: [
      {
        emailAddress: 'rwitteman@pike.com'
        name: 'EmailRob_-EmailAction-'
        useCommonAlertSchema: true
      }
    ]
    enabled: true
    eventHubReceivers: []
    groupShortName: 'StorageAlert'
    itsmReceivers: []
    logicAppReceivers: []
    smsReceivers: []
    voiceReceivers: []
    webhookReceivers: []
  }
}

resource kv_offshore_avd 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-offshore-avd'
  properties: {
    accessPolicies: []
    enableRbacAuthorization: true
    enableSoftDelete: true
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: true
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kv-offshore-avd.vault.azure.net/'
  }
}

resource offshoreavdwh4rkvwmbb42c 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'FileStorage'
  location: 'eastus'
  name: 'offshoreavdwh4rkvwmbb42c'
  properties: {
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    allowSharedKeyAccess: true
    azureFilesIdentityBasedAuthentication: {
      activeDirectoryProperties: {
        azureStorageSid: ' '
        domainGuid: 'a2f98510-f6ca-4f90-8a82-845fe1fb0ac6'
        domainName: 'pike.com'
        domainSid: ' '
        forestName: ' '
        netBiosDomainName: ' '
      }
      defaultSharePermission: 'StorageFileDataSmbShareContributor'
      directoryServiceOptions: 'AADKERB'
    }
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
      defaultAction: 'Deny'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    publicNetworkAccess: 'Disabled'
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Premium_ZRS'
    tier: 'Premium'
  }
}

resource ngw_offshore_avd 'Microsoft.Network/natGateways@2025-07-01' = {
  location: 'eastus'
  name: 'ngw-offshore-avd'
  properties: {
    idleTimeoutInMinutes: 4
    publicIpAddresses: [
      {
        id: pip_offshore_avd_ngw.id
      }
    ]
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource offshoreavdwh4rkvwmbb42c_privateendpoint_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: offshoreavdwh4rkvwmbb42c_privateendpoint
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-file-core-windows-net'
        properties: {
          privateDnsZoneId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/core-shared/providers/Microsoft.Network/privateDnsZones/privatelink.file.core.windows.net'
        }
      }
    ]
  }
}

resource pip_offshore_avd_ngw 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'pip-offshore-avd-ngw'
  properties: {
    ddosSettings: {
      protectionMode: 'VirtualNetworkInherited'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '40.71.43.92'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  dependsOn: []
}

resource vnet_offshore_avd 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-offshore-avd'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.100.0/24'
      ]
    }
    dhcpOptions: {
      dnsServers: [
        '10.40.8.10'
        '10.50.10.10'
        '10.50.10.11'
      ]
    }
    enableDdosProtection: false
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-offshore-avd', 'storage')
        name: 'storage'
        properties: {
          addressPrefix: '10.240.100.248/29'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-offshore-avd', 'hosts')
        name: 'hosts'
        properties: {
          addressPrefix: '10.240.100.0/26'
          delegations: []
          natGateway: {
            id: ngw_offshore_avd.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-offshore-avd',
          'offshore-it-infrastructure'
        )
        name: 'offshore-it-infrastructure'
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
              '10.240.0.0/27'
              '10.240.0.32/27'
              '10.240.0.64/27'
              '10.240.0.96/27'
              '10.240.2.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure'
            resourceGroup: 'rg-infrastructure-shared'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.0.0/27'
              '10.240.0.32/27'
              '10.240.0.64/27'
              '10.240.0.96/27'
              '10.240.2.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-offshore-avd',
          'offshore-pike-network'
        )
        name: 'offshore-pike-network'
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
              '10.40.0.0/16'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network'
            resourceGroup: 'Pike-Network-Group'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.40.0.0/16'
            ]
          }
          useRemoteGateways: true
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-offshore-avd',
          'offshore-mi-uat'
        )
        name: 'offshore-mi-uat'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Disconnected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.0.66.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edwsqlmiuat/providers/Microsoft.Network/virtualNetworks/vnet-edwsqlmiuat'
            resourceGroup: 'rg-edwsqlmiuat'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.0.66.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-offshore-avd',
          'offshore-mi-dev'
        )
        name: 'offshore-mi-dev'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Disconnected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.0.64.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/edw-sql-mi/providers/Microsoft.Network/virtualNetworks/vnet-edwdevsqlmi'
            resourceGroup: 'edw-sql-mi'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.0.64.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-offshore-avd',
          'offshore-mi-qa'
        )
        name: 'offshore-mi-qa'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Disconnected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.0.65.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edwsqlmiqa/providers/Microsoft.Network/virtualNetworks/vnet-edwsqlmiqa'
            resourceGroup: 'rg-edwsqlmiqa'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.0.65.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-offshore-avd',
          'offshore-mi-prod'
        )
        name: 'offshore-mi-prod'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Disconnected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.0.67.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/47e828b0-eef6-4f8d-a8df-1078c92062ec/resourceGroups/edwsqlmiprod/providers/Microsoft.Network/virtualNetworks/vnet-edwsqlmiprod'
            resourceGroup: 'edwsqlmiprod'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.0.67.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
    ]
  }
}

resource offshoreavdwh4rkvwmbb42c_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: offshoreavdwh4rkvwmbb42c
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {
        multichannel: {
          enabled: true
        }
      }
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Premium_ZRS'
    tier: 'Premium'
  }
}

resource offshoreavdwh4rkvwmbb42c_offshoreavdwh4rkvwmbb42c_1de75fd3_1132_4ab4_a7ee_c3d44263c039 'Microsoft.Storage/storageAccounts/privateEndpointConnections@2026-04-01' = {
  parent: offshoreavdwh4rkvwmbb42c
  name: 'offshoreavdwh4rkvwmbb42c.1de75fd3-1132-4ab4-a7ee-c3d44263c039'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionRequired: 'None'
      description: 'Auto-Approved'
      status: 'Approved'
    }
  }
}

resource offshore_fsl_storage_nearing_capacity 'microsoft.insights/metricalerts@2026-01-01' = {
  location: 'global'
  name: 'offshore fsl storage nearing capacity'
  properties: {
    actions: [
      {
        actionGroupId: StorageAlert.id
        webHookProperties: {}
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: []
          metricName: 'UsedCapacity'
          metricNamespace: 'Microsoft.Storage/storageAccounts'
          name: 'Metric1'
          operator: 'GreaterThan'
          skipMetricValidation: false
          threshold: json('1236950581248')
          timeAggregation: 'Average'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
    }
    enabled: true
    evaluationFrequency: 'PT1M'
    scopes: [
      offshoreavdwh4rkvwmbb42c.id
    ]
    severity: 2
    targetResourceRegion: 'eastus'
    targetResourceType: 'Microsoft.Storage/storageAccounts'
    windowSize: 'PT1H'
  }
}

resource offshoreavdwh4rkvwmbb42c_privateendpoint 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'offshoreavdwh4rkvwmbb42c-privateendpoint'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'offshoreavdwh4rkvwmbb42c-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        name: 'offshoreavdwh4rkvwmbb42c-privateendpoint'
        properties: {
          groupIds: [
            'file'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-Approved'
            status: 'Approved'
          }
          privateLinkServiceId: offshoreavdwh4rkvwmbb42c.id
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-offshore-avd', 'storage')
    }
  }
}

resource offshoreavdwh4rkvwmbb42c_default_fsl_profile 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: offshoreavdwh4rkvwmbb42c_default
  name: 'fsl-profile'
  properties: {
    accessTier: 'Premium'
    enabledProtocols: 'SMB'
    fileSharePaidBursting: {
      paidBurstingEnabled: false
    }
    shareQuota: 1280
  }
  dependsOn: [
    offshoreavdwh4rkvwmbb42c
  ]
}

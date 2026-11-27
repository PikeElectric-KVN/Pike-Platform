// workloads/ltim-avd/prod/rg-lti-avd-infrastructure-centralindia/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-lti-avd-infrastructure-centralindia' (1a56be6d-2f4e-4f61-b861-357a63643590), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (2); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Network/privateEndpoints properties.privateLinkServiceConnections[].id
//   1  Microsoft.Network/publicIPAddresses properties.natGateway
//
// Curated out of the export (7 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   7  inline-duplicate: also declared inline in its parent; the inline form is kept

resource VM_Allocation_Failure 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  kind: 'LogAlert'
  location: 'centralindia'
  name: 'VM Allocation Failure'
  properties: {
    actions: {
      actionGroups: [
        '/subscriptions/DD3B0DF5-64B5-4957-91D9-460799751DE0/resourceGroups/rg-monitoring/providers/microsoft.insights/actionGroups/ag-vm-start-failure-webhook'
      ]
      actionProperties: {}
      customProperties: {}
    }
    autoMitigate: false
    criteria: {
      allOf: [
        {
          dimensions: [
            {
              name: 'VMName'
              operator: 'Include'
              values: [
                '*'
              ]
            }
          ]
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThanOrEqual'
          query: 'AzureActivity\n| where OperationNameValue =~ "MICROSOFT.COMPUTE/VIRTUALMACHINES/START/ACTION" and ActivityStatusValue == "Failure"\n| where Properties_d has "sufficient capacity"\n| project\n    TimeGenerated,\n    SubscriptionId,\n    ResourceGroup,\n    VMName = tostring(Properties_d.resource),\n    _ResourceId\n\n'
          resourceIdColumn: '_ResourceId'
          threshold: json('1')
          timeAggregation: 'Count'
        }
      ]
    }
    displayName: 'VM Allocation Failure'
    enabled: true
    evaluationFrequency: 'PT5M'
    scopes: [
      '/subscriptions/1a56be6d-2f4e-4f61-b861-357a63643590'
    ]
    severity: 1
    targetResourceTypes: []
    windowSize: 'PT5M'
  }
}

resource rt_lti_avd_centralindia 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'centralindia'
  name: 'rt-lti-avd-centralindia'
  properties: {
    disableBgpRoutePropagation: true
    routes: [
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-lti-avd-centralindia', 'azfirewall')
        name: 'azfirewall'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-lti-avd-centralindia', 'localsubnet')
        name: 'localsubnet'
        properties: {
          addressPrefix: '10.240.107.0/24'
          nextHopType: 'VnetLocal'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-lti-avd-centralindia', 'avdservices')
        name: 'avdservices'
        properties: {
          addressPrefix: 'WindowsVirtualDesktop'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-lti-avd-centralindia', 'avd-stun-turn-old')
        name: 'avd-stun-turn-old'
        properties: {
          addressPrefix: '20.202.0.0/16'
          nextHopType: 'Internet'
        }
      }
    ]
  }
}

resource saltiavdcentralindiau5ug 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'FileStorage'
  location: 'centralindia'
  name: 'saltiavdcentralindiau5ug'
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

resource ngw_lti_avd_centralindia 'Microsoft.Network/natGateways@2025-07-01' = {
  location: 'centralindia'
  name: 'ngw-lti-avd-centralindia'
  properties: {
    idleTimeoutInMinutes: 4
    publicIpAddresses: [
      {
        id: pip_ngw_lti_avd_centralindia.id
      }
    ]
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource saltiavdcentralindiau5ug_privateendpoint_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: saltiavdcentralindiau5ug_privateendpoint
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

resource pip_ngw_lti_avd_centralindia 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'centralindia'
  name: 'pip-ngw-lti-avd-centralindia'
  properties: {
    ddosSettings: {
      protectionMode: 'VirtualNetworkInherited'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '74.225.173.70'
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

resource saltiavdcentralindiau5ug_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: saltiavdcentralindiau5ug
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

resource saltiavdcentralindiau5ug_saltiavdcentralindiau5ug_88f63260_982b_4375_955f_ebbc555f11a1 'Microsoft.Storage/storageAccounts/privateEndpointConnections@2026-04-01' = {
  parent: saltiavdcentralindiau5ug
  name: 'saltiavdcentralindiau5ug.88f63260-982b-4375-955f-ebbc555f11a1'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionRequired: 'None'
      description: 'Auto-Approved'
      status: 'Approved'
    }
  }
}

resource saltiavdcentralindiau5ug_privateendpoint 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'centralindia'
  name: 'saltiavdcentralindiau5ug-privateendpoint'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'saltiavdcentralindiau5ug-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        name: 'saltiavdcentralindiau5ug-privateendpoint'
        properties: {
          groupIds: [
            'file'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-Approved'
            status: 'Approved'
          }
          privateLinkServiceId: saltiavdcentralindiau5ug.id
        }
      }
    ]
    subnet: {
      id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-lti-avd-centralindia', 'storage')
    }
  }
}

resource vnet_lti_avd_centralindia 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'centralindia'
  name: 'vnet-lti-avd-centralindia'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.107.0/24'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-lti-avd-centralindia', 'storage')
        name: 'storage'
        properties: {
          addressPrefix: '10.240.107.248/29'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-lti-avd-centralindia', 'hosts')
        name: 'hosts'
        properties: {
          addressPrefix: '10.240.107.0/25'
          delegations: []
          natGateway: {
            id: ngw_lti_avd_centralindia.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_lti_avd_centralindia.id
          }
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-lti-avd-centralindia',
          'vnet-lti-avd-centralindia-to-hub'
        )
        name: 'vnet-lti-avd-centralindia-to-hub'
        properties: {
          allowForwardedTraffic: false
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
}

resource saltiavdcentralindiau5ug_default_fsl_profile 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: saltiavdcentralindiau5ug_default
  name: 'fsl-profile'
  properties: {
    accessTier: 'Premium'
    enabledProtocols: 'SMB'
    fileSharePaidBursting: {
      paidBurstingEnabled: false
    }
    shareQuota: 3000
  }
  dependsOn: [
    saltiavdcentralindiau5ug
  ]
}

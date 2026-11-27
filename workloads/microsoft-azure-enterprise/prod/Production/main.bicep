// workloads/microsoft-azure-enterprise/prod/Production/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Production' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (7); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   3  Microsoft.Compute/availabilitySets properties.virtualMachines
//   2  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//   1  microsoft.insights/actionGroups properties.logicAppReceivers
//   1  microsoft.insights/actionGroups properties.webhookReceivers
//
// Curated out of the export (7 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   5  inline-duplicate: also declared inline in its parent; the inline form is kept
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource AS_ADDMZ 'Microsoft.Compute/availabilitySets@2026-03-01' = {
  location: 'eastus'
  name: 'AS-ADDMZ'
  properties: {
    platformFaultDomainCount: 2
    platformUpdateDomainCount: 5
  }
  sku: {
    name: 'Aligned'
  }
}

resource AS_SQLDMZ 'Microsoft.Compute/availabilitySets@2026-03-01' = {
  location: 'eastus'
  name: 'AS-SQLDMZ'
  properties: {
    platformFaultDomainCount: 2
    platformUpdateDomainCount: 5
  }
  sku: {
    name: 'Aligned'
  }
}

resource AS_WEBDMZ 'Microsoft.Compute/availabilitySets@2026-03-01' = {
  location: 'eastus'
  name: 'AS-WEBDMZ'
  properties: {
    platformFaultDomainCount: 2
    platformUpdateDomainCount: 5
  }
  sku: {
    name: 'Aligned'
  }
}

resource emailnewrecommendations 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'emailnewrecommendations'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: [
      {
        emailAddress: 'alerts@pike.com'
        name: 'EmailNewRecommendations_-EmailAction-'
        useCommonAlertSchema: false
      }
    ]
    enabled: true
    eventHubReceivers: []
    groupShortName: 'EmailNewRec'
    itsmReceivers: []
    smsReceivers: []
    voiceReceivers: []
  }
}

resource ASG_ADDMZ 'Microsoft.Network/applicationSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ASG-ADDMZ'
  properties: {}
}

resource ASG_FILEDMZ 'Microsoft.Network/applicationSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ASG-FILEDMZ'
  properties: {}
}

resource ASG_SQLDMZ 'Microsoft.Network/applicationSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ASG-SQLDMZ'
  properties: {}
}

resource ASG_WEBDMZ 'Microsoft.Network/applicationSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ASG-WEBDMZ'
  properties: {}
}

resource NSG_DMZ_PROD 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'NSG-DMZ-PROD'
  properties: {
    securityRules: [
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-PROD', 'DenyAllInboundTCP')
        name: 'DenyAllInboundTCP'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4096
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-PROD', 'DenyAllInboundUDP')
        name: 'DenyAllInboundUDP'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4095
          protocol: 'UDP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-PROD', 'AllowAzureLBInbound')
        name: 'AllowAzureLBInbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4094
          protocol: '*'
          sourceAddressPrefix: 'AzureLoadBalancer'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-PROD',
          'AllowRDPInbound_FromOWF'
        )
        name: 'AllowRDPInbound_FromOWF'
        properties: {
          access: 'Allow'
          description: 'Allows RDP access from any IP from the OWF subnet (10.46.0.0)'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4093
          protocol: '*'
          sourceAddressPrefix: '10.46.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
}

resource NSG_LAN 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'NSG-LAN'
  properties: {
    securityRules: [
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-LAN', 'Lighthouse')
        name: 'Lighthouse'
        properties: {
          access: 'Allow'
          description: ' allow UDP connections from any source to port 1194 and 1195 on the instance\'s internal network address (10.0.0.x).\n'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRanges: [
            '1194'
            '1195'
          ]
          direction: 'Inbound'
          priority: 100
          protocol: 'UDP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
}

resource saprodprem 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'saprodprem'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: true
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
    minimumTlsVersion: 'TLS1_0'
    networkAcls: {
      bypass: 'Logging, Metrics, AzureServices'
      defaultAction: 'Deny'
      ipRules: [
        {
          action: 'Allow'
          value: '40.69.230.4'
        }
      ]
      ipv6Rules: []
      virtualNetworkRules: [
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-App'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-Data'
          resourceGroup: 'Pike-Network-Group'
        }
      ]
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource saprodstd 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'saprodstd'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: true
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
    minimumTlsVersion: 'TLS1_0'
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: [
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Prod'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-App'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-Data'
          resourceGroup: 'Pike-Network-Group'
        }
      ]
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Alert_If_Server_Deallocated 'microsoft.insights/activitylogalerts@2026-01-01' = {
  location: 'global'
  name: 'Alert If Server Deallocated'
  properties: {
    actions: {
      actionGroups: [
        {
          actionGroupId: emailnewrecommendations.id
          webhookProperties: {}
        }
      ]
    }
    condition: {
      allOf: [
        {
          equals: 'Administrative'
          field: 'category'
        }
        {
          equals: 'microsoft.compute/virtualmachines'
          field: 'resourceType'
        }
        {
          equals: 'Microsoft.Compute/virtualMachines/deallocate/action'
          field: 'operationName'
        }
        {
          containsAny: [
            'started'
          ]
          field: 'status'
        }
      ]
    }
    enabled: true
    scopes: [
      '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3'
    ]
  }
}

resource Queue_Depth_for_all_Servers_in_East_US 'microsoft.insights/metricAlerts@2026-01-01' = {
  location: 'global'
  name: 'Queue Depth for all Servers in East US'
  properties: {
    actions: [
      {
        actionGroupId: emailnewrecommendations.id
        webHookProperties: {}
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: []
          metricName: 'Data Disk Queue Depth'
          metricNamespace: 'microsoft.compute/virtualmachines'
          name: 'Metric1'
          operator: 'GreaterThan'
          threshold: json('3')
          timeAggregation: 'Average'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.MultipleResourceMultipleMetricCriteria'
    }
    enabled: false
    evaluationFrequency: 'PT1M'
    scopes: [
      '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3'
    ]
    severity: 3
    targetResourceRegion: 'eastus'
    targetResourceType: 'microsoft.compute/virtualmachines'
    windowSize: 'PT1M'
  }
}

resource saprodprem_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: saprodprem
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource saprodstd_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: saprodstd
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

resource Microsoft_Storage_storageAccounts_fileServices_saprodstd_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: saprodstd
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource saprodprem_default_dcvsageterm1_2c7fbeaa037b43a884ad407388f40de6 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: saprodprem_default
  name: 'dcvsageterm1-2c7fbeaa037b43a884ad407388f40de6'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    saprodprem
  ]
}

resource saprodstd_default_vhds 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: saprodstd_default
  name: 'vhds'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    saprodstd
  ]
}

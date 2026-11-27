// workloads/microsoft-azure-enterprise/prod/UAT/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'UAT' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (2); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   2  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (41 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   37  inline-duplicate: also declared inline in its parent; the inline form is kept
//   4  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource AS_ADDMZUAT 'Microsoft.Compute/availabilitySets@2026-03-01' = {
  location: 'eastus'
  name: 'AS-ADDMZUAT'
  properties: {
    platformFaultDomainCount: 2
    platformUpdateDomainCount: 5
    virtualMachines: []
  }
  sku: {
    name: 'Aligned'
  }
}

resource AS_SQLDMZUAT 'Microsoft.Compute/availabilitySets@2026-03-01' = {
  location: 'eastus'
  name: 'AS-SQLDMZUAT'
  properties: {
    platformFaultDomainCount: 2
    platformUpdateDomainCount: 5
    virtualMachines: []
  }
  sku: {
    name: 'Aligned'
  }
}

resource AS_WEBDMZUAT 'Microsoft.Compute/availabilitySets@2026-03-01' = {
  location: 'eastus'
  name: 'AS-WEBDMZUAT'
  properties: {
    platformFaultDomainCount: 2
    platformUpdateDomainCount: 5
    virtualMachines: []
  }
  sku: {
    name: 'Aligned'
  }
}

resource ASG_ADDMZUAT 'Microsoft.Network/applicationSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ASG-ADDMZUAT'
  properties: {}
}

resource ASG_FILEDMZUAT 'Microsoft.Network/applicationSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ASG-FILEDMZUAT'
  properties: {}
}

resource ASG_SQLDMZUAT 'Microsoft.Network/applicationSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ASG-SQLDMZUAT'
  properties: {}
}

resource ASG_WEBDMZUAT 'Microsoft.Network/applicationSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ASG-WEBDMZUAT'
  properties: {}
}

resource sauatprem 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'sauatprem'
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
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-App-UAT'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-Data-UAT'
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

resource sauatstd 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'sauatstd'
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
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-App-UAT'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-Data-UAT'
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

resource sauatstddiag 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'sauatstddiag'
  properties: {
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
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-App-UAT'
          resourceGroup: 'Pike-Network-Group'
        }
        {
          action: 'Allow'
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-Data-UAT'
          resourceGroup: 'Pike-Network-Group'
        }
      ]
    }
    supportsHttpsTrafficOnly: false
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource sauatprem_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sauatprem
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

resource sauatstd_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sauatstd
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

resource sauatstddiag_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sauatstddiag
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
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_sauatstd_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sauatstd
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

resource Microsoft_Storage_storageAccounts_fileServices_sauatstddiag_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sauatstddiag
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

resource sauatstddiag_default_bootdiagnostics_dcvdc01dm_955c7f8b_a2cb_4913_9e36_cd70979c69bb 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sauatstddiag_default
  name: 'bootdiagnostics-dcvdc01dm-955c7f8b-a2cb-4913-9e36-cd70979c69bb'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_bootdiagnostics_dcvdc02dm_36d75233_a74e_4808_9301_0b2b800c3016 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: sauatstddiag_default
  name: 'bootdiagnostics-dcvdc02dm-36d75233-a74e-4808-9301-0b2b800c3016'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_SchemasTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/SchemasTable'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADDiagnosticInfrastructureLogsTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADDiagnosticInfrastructureLogsTable'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190120 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190120'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190130 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190130'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190209 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190209'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190219 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190219'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190301 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190301'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190311 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190311'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190321 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190321'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190331 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190331'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190410 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190410'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190420 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190420'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190430 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190430'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190510 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190510'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190520 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190520'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190530 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190530'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190609 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190609'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190619 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190619'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190629 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190629'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190709 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190709'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190719 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190719'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1HP10DV2S20190729 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1HP10DV2S20190729'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190120 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190120'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190130 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190130'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190209 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190209'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190219 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190219'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190301 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190301'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190311 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190311'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190321 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190321'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190331 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190331'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190410 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190410'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190420 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190420'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190430 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190430'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190510 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190510'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190520 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190520'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190530 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190530'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190609 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190609'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190619 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190619'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190629 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190629'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190709 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190709'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190719 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190719'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADMetricsPT1MP10DV2S20190729 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADMetricsPT1MP10DV2S20190729'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADPerformanceCountersTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADPerformanceCountersTable'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource sauatstddiag_default_WADWindowsEventLogsTable 'Microsoft.Storage/storageAccounts/tableServices/tables@2026-04-01' = {
  name: 'sauatstddiag/default/WADWindowsEventLogsTable'
  properties: {}
  dependsOn: [
    sauatstddiag
  ]
}

resource NSG_DMZ_UAT 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'NSG-DMZ-UAT'
  properties: {
    securityRules: [
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-UAT', 'DenyAllInboundTCP')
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
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-UAT', 'DenyAllInboundUDP')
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
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-UAT', 'AllowAzureLBInbound')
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
          'NSG-DMZ-UAT',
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
          priority: 4091
          protocol: 'TCP'
          sourceAddressPrefix: '10.46.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-UAT', 'DenyAllOutboundTCP')
        name: 'DenyAllOutboundTCP'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4096
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-UAT', 'DenyAllOutboundUDP')
        name: 'DenyAllOutboundUDP'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4095
          protocol: 'UDP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-UAT', 'AllowInternetOutBound')
        name: 'AllowInternetOutBound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: 'Internet'
          destinationAddressPrefixes: []
          destinationPortRanges: [
            '80'
            '443'
          ]
          direction: 'Outbound'
          priority: 4094
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-UAT', 'AllowAzureLBOutbound')
        name: 'AllowAzureLBOutbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: 'AzureLoadBalancer'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4093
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
          'NSG-DMZ-UAT',
          'AllowAllOutnound_DMZ-DataUAT'
        )
        name: 'AllowAllOutnound_DMZ-DataUAT'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.160.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4092
          protocol: '*'
          sourceAddressPrefix: '10.40.160.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'AllowSMBOutbound_FromDMZDataUAT_ToAzureStorage'
        )
        name: 'AllowSMBOutbound_FromDMZDataUAT_ToAzureStorage'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: 'Storage.EastUS'
          destinationAddressPrefixes: []
          destinationPortRange: '445'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4091
          protocol: '*'
          sourceAddressPrefixes: []
          sourceApplicationSecurityGroups: [
            {
              id: ASG_FILEDMZUAT.id
            }
          ]
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'AllowADDSOutbound_FromDMZAppUAT_ToDMZDataUAT'
        )
        name: 'AllowADDSOutbound_FromDMZAppUAT_ToDMZDataUAT'
        properties: {
          access: 'Allow'
          destinationAddressPrefixes: []
          destinationApplicationSecurityGroups: [
            {
              id: ASG_ADDMZUAT.id
            }
          ]
          destinationPortRanges: [
            '53'
            '88'
            '123'
            '135'
            '389'
            '445'
            '464'
            '3268'
            '60000'
            '65000'
          ]
          direction: 'Outbound'
          priority: 4090
          protocol: '*'
          sourceAddressPrefix: '10.40.136.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'AllowSQLOutbound_FromASG-WEBDMZUAT_ToSQLDMZUAT'
        )
        name: 'AllowSQLOutbound_FromASG-WEBDMZUAT_ToSQLDMZUAT'
        properties: {
          access: 'Allow'
          destinationAddressPrefixes: [
            '10.40.160.6'
            '10.40.160.7'
            '10.40.160.8'
          ]
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4089
          protocol: 'TCP'
          sourceAddressPrefixes: []
          sourceApplicationSecurityGroups: [
            {
              id: ASG_WEBDMZUAT.id
            }
          ]
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'AllowRDSOutbound_FromASG-WEBDMZUAT_ToDCV-RDSDMZUAT'
        )
        name: 'AllowRDSOutbound_FromASG-WEBDMZUAT_ToDCV-RDSDMZUAT'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.160.15'
          destinationAddressPrefixes: []
          destinationPortRanges: [
            '135'
            '137-139'
            '445'
            '49152-65535'
          ]
          direction: 'Outbound'
          priority: 4088
          protocol: '*'
          sourceAddressPrefixes: []
          sourceApplicationSecurityGroups: [
            {
              id: ASG_WEBDMZUAT.id
            }
          ]
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'AllowAllInbound_DMZ-DataUAT'
        )
        name: 'AllowAllInbound_DMZ-DataUAT'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.160.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4093
          protocol: '*'
          sourceAddressPrefix: '10.40.160.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-UAT', 'AllowRDPInbound_FromDC')
        name: 'AllowRDPInbound_FromDC'
        properties: {
          access: 'Allow'
          description: 'Allows RDP access from any IP from the Data Center subnet (10.50.0.0)'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4092
          protocol: '*'
          sourceAddressPrefix: '10.50.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'AllowADDSInbound_FromDMZAppUAT_ToASG-ADDMZUAT'
        )
        name: 'AllowADDSInbound_FromDMZAppUAT_ToASG-ADDMZUAT'
        properties: {
          access: 'Allow'
          destinationAddressPrefixes: []
          destinationApplicationSecurityGroups: [
            {
              id: ASG_ADDMZUAT.id
            }
          ]
          destinationPortRanges: [
            '53'
            '88'
            '123'
            '135'
            '389'
            '445'
            '464'
            '3268'
            '60000'
            '65000'
          ]
          direction: 'Inbound'
          priority: 4090
          protocol: '*'
          sourceAddressPrefix: '10.40.136.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'AllowSQLInbound_FromASG-WEBDMZUAT_ToSQLDMZUAT'
        )
        name: 'AllowSQLInbound_FromASG-WEBDMZUAT_ToSQLDMZUAT'
        properties: {
          access: 'Allow'
          destinationAddressPrefixes: [
            '10.40.160.6'
            '10.40.160.7'
            '10.40.160.8'
          ]
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4089
          protocol: 'TCP'
          sourceAddressPrefixes: []
          sourceApplicationSecurityGroups: [
            {
              id: ASG_WEBDMZUAT.id
            }
          ]
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'AllowRDSInbound_FromASG-WEBDMZUAT_ToDCV-RDSDMZDEV'
        )
        name: 'AllowRDSInbound_FromASG-WEBDMZUAT_ToDCV-RDSDMZDEV'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.160.15'
          destinationAddressPrefixes: []
          destinationPortRanges: [
            '135'
            '137-139'
            '445'
            '49152-65535'
          ]
          direction: 'Inbound'
          priority: 4088
          protocol: '*'
          sourceAddressPrefixes: []
          sourceApplicationSecurityGroups: [
            {
              id: ASG_WEBDMZUAT.id
            }
          ]
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'AllowHTTPandHTTPSInbound_FromVirtualNetworks_ToASG-WEBDMZUAT'
        )
        name: 'AllowHTTPandHTTPSInbound_FromVirtualNetworks_ToASG-WEBDMZUAT'
        properties: {
          access: 'Allow'
          destinationAddressPrefixes: []
          destinationApplicationSecurityGroups: [
            {
              id: ASG_WEBDMZUAT.id
            }
          ]
          destinationPortRanges: [
            '80'
            '443'
          ]
          direction: 'Inbound'
          priority: 4087
          protocol: 'TCP'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-UAT', 'AllowSQLInbound_FromDC')
        name: 'AllowSQLInbound_FromDC'
        properties: {
          access: 'Allow'
          destinationAddressPrefixes: [
            '10.40.160.6'
            '10.40.160.7'
            '10.40.160.8'
          ]
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4003
          protocol: 'TCP'
          sourceAddressPrefix: '10.50.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'AllowSQLInbound_FromOWF'
        )
        name: 'AllowSQLInbound_FromOWF'
        properties: {
          access: 'Allow'
          destinationAddressPrefixes: [
            '10.40.160.6'
            '10.40.160.7'
            '10.40.160.8'
          ]
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4002
          protocol: 'TCP'
          sourceAddressPrefix: '10.46.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-UAT', 'AllowSMBInbound_FromDC')
        name: 'AllowSMBInbound_FromDC'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '445'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4001
          protocol: 'TCP'
          sourceAddressPrefix: '10.50.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'AllowSMBInbound_FromOWF'
        )
        name: 'AllowSMBInbound_FromOWF'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '445'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4000
          protocol: 'TCP'
          sourceAddressPrefix: '10.46.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-UAT', 'AllowTrafficFromFTM')
        name: 'AllowTrafficFromFTM'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1200
          protocol: 'TCP'
          sourceAddressPrefix: '10.51.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'AllowTrafficFromPikeVPN'
        )
        name: 'AllowTrafficFromPikeVPN'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1250
          protocol: 'TCP'
          sourceAddressPrefix: '10.50.160.0/20'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-UAT', 'AllowDMZToSQL')
        name: 'AllowDMZToSQL'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.160.0/21'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1100
          protocol: 'TCP'
          sourceAddressPrefix: '10.1.2.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-UAT', 'AllowSQLTrafficFromCPP')
        name: 'AllowSQLTrafficFromCPP'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1225
          protocol: 'TCP'
          sourceAddressPrefix: '10.100.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-UAT', 'AllowDevSubnetToSQL')
        name: 'AllowDevSubnetToSQL'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1150
          protocol: 'TCP'
          sourceAddressPrefix: '10.40.184.0/21'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-UAT', 'AllowTagMS_SQLInbound')
        name: 'AllowTagMS_SQLInbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.160.0/21'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1050
          protocol: 'TCP'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'Microsoft.Sql-managedInstances_UseOnly_mi-healthprobe-in-10-40-160-0-21-v11'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-healthprobe-in-10-40-160-0-21-v11'
        properties: {
          access: 'Allow'
          description: 'Allow Azure Load Balancer inbound traffic'
          destinationAddressPrefix: '10.40.160.0/21'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 100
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
          'NSG-DMZ-UAT',
          'Microsoft.Sql-managedInstances_UseOnly_mi-internal-in-10-40-160-0-21-v11'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-internal-in-10-40-160-0-21-v11'
        properties: {
          access: 'Allow'
          description: 'Allow MI internal inbound traffic'
          destinationAddressPrefix: '10.40.160.0/21'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 101
          protocol: '*'
          sourceAddressPrefix: '10.40.160.0/21'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'Microsoft.Sql-managedInstances_UseOnly_mi-aad-out-10-40-160-0-21-v11'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-aad-out-10-40-160-0-21-v11'
        properties: {
          access: 'Allow'
          description: 'Allow communication with Azure Active Directory over https'
          destinationAddressPrefix: 'AzureActiveDirectory'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 101
          protocol: 'Tcp'
          sourceAddressPrefix: '10.40.160.0/21'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'Microsoft.Sql-managedInstances_UseOnly_mi-onedsc-out-10-40-160-0-21-v11'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-onedsc-out-10-40-160-0-21-v11'
        properties: {
          access: 'Allow'
          description: 'Allow communication with the One DS Collector over https'
          destinationAddressPrefix: 'OneDsCollector'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 102
          protocol: 'Tcp'
          sourceAddressPrefix: '10.40.160.0/21'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'Microsoft.Sql-managedInstances_UseOnly_mi-internal-out-10-40-160-0-21-v11'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-internal-out-10-40-160-0-21-v11'
        properties: {
          access: 'Allow'
          description: 'Allow MI internal outbound traffic'
          destinationAddressPrefix: '10.40.160.0/21'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 103
          protocol: '*'
          sourceAddressPrefix: '10.40.160.0/21'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'Microsoft.Sql-managedInstances_UseOnly_mi-strg-p-out-10-40-160-0-21-v11'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-strg-p-out-10-40-160-0-21-v11'
        properties: {
          access: 'Allow'
          description: 'Allow outbound communication with storage over HTTPS'
          destinationAddressPrefix: 'Storage.eastus'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 104
          protocol: '*'
          sourceAddressPrefix: '10.40.160.0/21'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'Microsoft.Sql-managedInstances_UseOnly_mi-strg-s-out-10-40-160-0-21-v11'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-strg-s-out-10-40-160-0-21-v11'
        properties: {
          access: 'Allow'
          description: 'Allow outbound communication with storage over HTTPS'
          destinationAddressPrefix: 'Storage.westus'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 105
          protocol: '*'
          sourceAddressPrefix: '10.40.160.0/21'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-UAT',
          'Microsoft.Sql-managedInstances_UseOnly_mi-optional-azure-out-10-40-160-0-21'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-optional-azure-out-10-40-160-0-21'
        properties: {
          access: 'Allow'
          description: 'Allow AzureCloud outbound https traffic'
          destinationAddressPrefix: 'AzureCloud'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 100
          protocol: 'Tcp'
          sourceAddressPrefix: '10.40.160.0/21'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
}

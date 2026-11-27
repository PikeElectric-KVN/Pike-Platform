// workloads/microsoft-azure-enterprise/prod/cloud-shell-storage-eastus/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'cloud-shell-storage-eastus' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (6 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   6  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource cs21003200158f8bd71 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'cs21003200158f8bd71'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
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
  tags: {
    'ms-resource-usage': 'azure-cloud-shell'
  }
}

resource cs21003200160e44125 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'cs21003200160e44125'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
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
  tags: {
    'ms-resource-usage': 'azure-cloud-shell'
  }
}

resource cs2b0581a216e46x4017xb0f 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'cs2b0581a216e46x4017xb0f'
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
  tags: {
    'ms-resource-usage': 'azure-cloud-shell'
  }
}

resource cs21003200158f8bd71_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: cs21003200158f8bd71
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

resource cs21003200160e44125_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: cs21003200160e44125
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

resource cs2b0581a216e46x4017xb0f_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: cs2b0581a216e46x4017xb0f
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

resource Microsoft_Storage_storageAccounts_fileServices_cs21003200158f8bd71_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: cs21003200158f8bd71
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

resource Microsoft_Storage_storageAccounts_fileServices_cs21003200160e44125_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: cs21003200160e44125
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

resource Microsoft_Storage_storageAccounts_fileServices_cs2b0581a216e46x4017xb0f_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: cs2b0581a216e46x4017xb0f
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

resource cs21003200158f8bd71_default_cs_tstrader_pike_com_1003200158f8bd71 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_cs21003200158f8bd71_default
  name: 'cs-tstrader-pike-com-1003200158f8bd71'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 6
  }
  dependsOn: [
    cs21003200158f8bd71
  ]
}

resource cs21003200160e44125_default_cs_tstrader_adm_pike_com_1003200160e44125 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_cs21003200160e44125_default
  name: 'cs-tstrader-adm-pike-com-1003200160e44125'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 6
  }
  dependsOn: [
    cs21003200160e44125
  ]
}

resource cs2b0581a216e46x4017xb0f_default_cs_eclausen_pike_com_1003200095e15804 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_cs2b0581a216e46x4017xb0f_default
  name: 'cs-eclausen-pike-com-1003200095e15804'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 6
  }
  dependsOn: [
    cs2b0581a216e46x4017xb0f
  ]
}

resource cs2b0581a216e46x4017xb0f_default_cs_jschmidt_pike_com_1003bffd9c59367e 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_cs2b0581a216e46x4017xb0f_default
  name: 'cs-jschmidt-pike-com-1003bffd9c59367e'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 6
  }
  dependsOn: [
    cs2b0581a216e46x4017xb0f
  ]
}

resource cs2b0581a216e46x4017xb0f_default_cs_sjennings_pike_com_1003200089b004fa 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_cs2b0581a216e46x4017xb0f_default
  name: 'cs-sjennings-pike-com-1003200089b004fa'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 6
  }
  dependsOn: [
    cs2b0581a216e46x4017xb0f
  ]
}

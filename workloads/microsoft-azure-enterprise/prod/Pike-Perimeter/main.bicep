// workloads/microsoft-azure-enterprise/prod/Pike-Perimeter/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Pike-Perimeter' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (9); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   9  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (1136 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   4  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits
//   1132  wad-diagnostics-table: a table the classic Azure Diagnostics (WAD/IaaSDiagnostics VM extension) creates automatically in its configured storage account, not created by ARM. The four fixed infrastructure tables (SchemasTable, WADDiagnosticInfrastructureLogsTable, WADPerformanceCountersTable, WADWindowsEventLogsTable) and the rolling WADMetricsPT1HP10DV2S<date>/WADMetricsPT1MP10DV2S<date> metrics tables (one per 10-day window, accumulating for as long as the extension has been enabled) are the extension's well-known, fixed table-naming convention -- same shape as log-analytics-builtin-table and azure-functions-diagnostic-table, one layer down at the classic-diagnostics storage account. Found 2026-10-06 in the Microsoft Azure Enterprise adoption: 746 on Pike-DMZ, 794 on Pike-DevelopementServers and 1132 on Pike-Perimeter -- without this rule the export's own resource count alone tripped Bicep's decompiler max-resources (800) limit, the same failure mode as GAPS #82's rg-migration

resource pikeperimeter 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikeperimeter'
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
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: false
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource pikeperimeterdiag 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikeperimeterdiag'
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
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: false
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource pikeperimeter_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikeperimeter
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

resource pikeperimeterdiag_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikeperimeterdiag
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

resource Microsoft_Storage_storageAccounts_fileServices_pikeperimeter_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikeperimeter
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

resource Microsoft_Storage_storageAccounts_fileServices_pikeperimeterdiag_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikeperimeterdiag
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

resource pikeperimeter_default_bootdiagnostics_dcvpikest_395304c6_7da5_4af1_b4c4_6c77c749b8f4 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeperimeter_default
  name: 'bootdiagnostics-dcvpikest-395304c6-7da5-4af1-b4c4-6c77c749b8f4'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeperimeter
  ]
}

resource pikeperimeter_default_bootdiagnostics_dcvpikest_5b18662e_cf2f_4e00_8fd2_f4b98c0442d5 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeperimeter_default
  name: 'bootdiagnostics-dcvpikest-5b18662e-cf2f-4e00-8fd2-f4b98c0442d5'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeperimeter
  ]
}

resource pikeperimeter_default_bootdiagnostics_dcvpikest_8ff9d1b3_dc0b_477d_9e3f_d2826a23a60e 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeperimeter_default
  name: 'bootdiagnostics-dcvpikest-8ff9d1b3-dc0b-477d-9e3f-d2826a23a60e'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeperimeter
  ]
}

resource pikeperimeter_default_bootdiagnostics_dcvpikewe_29fdee62_7cd7_4a46_aec7_e473f0be07fe 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeperimeter_default
  name: 'bootdiagnostics-dcvpikewe-29fdee62-7cd7-4a46-aec7-e473f0be07fe'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeperimeter
  ]
}

resource pikeperimeter_default_vhds 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeperimeter_default
  name: 'vhds'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeperimeter
  ]
}

resource pikeperimeterdiag_default_bootdiagnostics_dcvpikest_561cd0e9_81f8_4ee3_b0cd_98faf74f2e96 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeperimeterdiag_default
  name: 'bootdiagnostics-dcvpikest-561cd0e9-81f8-4ee3-b0cd-98faf74f2e96'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeperimeterdiag
  ]
}

resource pikeperimeterdiag_default_bootdiagnostics_dcvpikest_c307e494_33b1_4edd_9594_75eb7be20018 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeperimeterdiag_default
  name: 'bootdiagnostics-dcvpikest-c307e494-33b1-4edd-9594-75eb7be20018'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeperimeterdiag
  ]
}

resource pikeperimeterdiag_default_bootdiagnostics_dcvpikewe_4742bc09_685d_433b_94f4_2500bca74c88 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeperimeterdiag_default
  name: 'bootdiagnostics-dcvpikewe-4742bc09-685d-433b-94f4-2500bca74c88'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeperimeterdiag
  ]
}

resource pikeperimeterdiag_default_bootdiagnostics_dcvpikewe_8ea40b15_dbd5_41a8_8a4f_0c519313e30c 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeperimeterdiag_default
  name: 'bootdiagnostics-dcvpikewe-8ea40b15-dbd5-41a8-8a4f-0c519313e30c'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeperimeterdiag
  ]
}

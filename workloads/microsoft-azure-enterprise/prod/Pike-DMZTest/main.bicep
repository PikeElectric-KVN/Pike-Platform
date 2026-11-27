// workloads/microsoft-azure-enterprise/prod/Pike-DMZTest/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Pike-DMZTest' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (1); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (166 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   4  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits
//   162  wad-diagnostics-table: a table the classic Azure Diagnostics (WAD/IaaSDiagnostics VM extension) creates automatically in its configured storage account, not created by ARM. The four fixed infrastructure tables (SchemasTable, WADDiagnosticInfrastructureLogsTable, WADPerformanceCountersTable, WADWindowsEventLogsTable) and the rolling WADMetricsPT1HP10DV2S<date>/WADMetricsPT1MP10DV2S<date> metrics tables (one per 10-day window, accumulating for as long as the extension has been enabled) are the extension's well-known, fixed table-naming convention -- same shape as log-analytics-builtin-table and azure-functions-diagnostic-table, one layer down at the classic-diagnostics storage account. Found 2026-10-06 in the Microsoft Azure Enterprise adoption: 746 on Pike-DMZ, 794 on Pike-DevelopementServers and 1132 on Pike-Perimeter -- without this rule the export's own resource count alone tripped Bicep's decompiler max-resources (800) limit, the same failure mode as GAPS #82's rg-migration

resource pikedmztest 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'Storage'
  location: 'eastus'
  name: 'pikedmztest'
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
    supportsHttpsTrafficOnly: false
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource pikedmztestdiag 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'Storage'
  location: 'eastus'
  name: 'pikedmztestdiag'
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
    supportsHttpsTrafficOnly: false
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource pikedmztest_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikedmztest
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

resource pikedmztestdiag_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikedmztestdiag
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

resource Microsoft_Storage_storageAccounts_fileServices_pikedmztest_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikedmztest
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

resource Microsoft_Storage_storageAccounts_fileServices_pikedmztestdiag_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikedmztestdiag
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

resource pikedmztestdiag_default_bootdiagnostics_dcvpikete_f9af0b45_3fbe_415c_b781_bc03e8eaee6b 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmztestdiag_default
  name: 'bootdiagnostics-dcvpikete-f9af0b45-3fbe-415c-b781-bc03e8eaee6b'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmztestdiag
  ]
}

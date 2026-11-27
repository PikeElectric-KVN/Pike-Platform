// workloads/microsoft-azure-enterprise/prod/Pike-PerimeterStage/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Pike-PerimeterStage' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (1); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (296 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits
//   294  wad-diagnostics-table: a table the classic Azure Diagnostics (WAD/IaaSDiagnostics VM extension) creates automatically in its configured storage account, not created by ARM. The four fixed infrastructure tables (SchemasTable, WADDiagnosticInfrastructureLogsTable, WADPerformanceCountersTable, WADWindowsEventLogsTable) and the rolling WADMetricsPT1HP10DV2S<date>/WADMetricsPT1MP10DV2S<date> metrics tables (one per 10-day window, accumulating for as long as the extension has been enabled) are the extension's well-known, fixed table-naming convention -- same shape as log-analytics-builtin-table and azure-functions-diagnostic-table, one layer down at the classic-diagnostics storage account. Found 2026-10-06 in the Microsoft Azure Enterprise adoption: 746 on Pike-DMZ, 794 on Pike-DevelopementServers and 1132 on Pike-Perimeter -- without this rule the export's own resource count alone tripped Bicep's decompiler max-resources (800) limit, the same failure mode as GAPS #82's rg-migration

resource pikeperimeterstage 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'Storage'
  location: 'eastus'
  name: 'pikeperimeterstage'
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
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource pikeperimeterstagediag 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'Storage'
  location: 'eastus'
  name: 'pikeperimeterstagediag'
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

resource pikeperimeterstage_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikeperimeterstage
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

resource pikeperimeterstagediag_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikeperimeterstagediag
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

resource Microsoft_Storage_storageAccounts_fileServices_pikeperimeterstagediag_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikeperimeterstagediag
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

resource pikeperimeterstagediag_default_bootdiagnostics_dcvuipts0_3f133865_a5aa_4959_828e_27c4001ab674 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeperimeterstagediag_default
  name: 'bootdiagnostics-dcvuipts0-3f133865-a5aa-4959-828e-27c4001ab674'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeperimeterstagediag
  ]
}

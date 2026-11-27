// workloads/microsoft-azure-enterprise/prod/Pike-DMZ/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Pike-DMZ' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (23); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   23  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (750 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   4  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits
//   746  wad-diagnostics-table: a table the classic Azure Diagnostics (WAD/IaaSDiagnostics VM extension) creates automatically in its configured storage account, not created by ARM. The four fixed infrastructure tables (SchemasTable, WADDiagnosticInfrastructureLogsTable, WADPerformanceCountersTable, WADWindowsEventLogsTable) and the rolling WADMetricsPT1HP10DV2S<date>/WADMetricsPT1MP10DV2S<date> metrics tables (one per 10-day window, accumulating for as long as the extension has been enabled) are the extension's well-known, fixed table-naming convention -- same shape as log-analytics-builtin-table and azure-functions-diagnostic-table, one layer down at the classic-diagnostics storage account. Found 2026-10-06 in the Microsoft Azure Enterprise adoption: 746 on Pike-DMZ, 794 on Pike-DevelopementServers and 1132 on Pike-Perimeter -- without this rule the export's own resource count alone tripped Bicep's decompiler max-resources (800) limit, the same failure mode as GAPS #82's rg-migration

resource WebappFile 'Microsoft.Compute/availabilitySets@2026-03-01' = {
  location: 'eastus'
  name: 'WebappFile'
  properties: {
    platformFaultDomainCount: 2
    platformUpdateDomainCount: 5
    virtualMachines: []
  }
  sku: {
    name: 'Aligned'
  }
}

resource azuremigrationdatabasebackup 'Microsoft.DataMigration/sqlMigrationServices@2025-09-01-preview' = {
  location: 'eastus'
  name: 'azuremigrationdatabasebackup'
  properties: {}
}

resource sql_dmzsqlinstdev 'Microsoft.Sql/managedInstances@2025-02-01-preview' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'sql-dmzsqlinstdev'
  properties: {
    administratorLogin: 'ManagedSQL-Admin'
    administrators: {
      administratorType: 'ActiveDirectory'
      azureADOnlyAuthentication: false
      login: 'DBA_Group'
      principalType: 'Group'
      sid: '0de938cf-4d6c-44f6-b49b-486b5a61ab47'
      tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    databaseFormat: 'SQLServer2022'
    hybridSecondaryUsage: 'Active'
    isGeneralPurposeV2: false
    licenseType: 'LicenseIncluded'
    maintenanceConfigurationId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_Default'
    minimalTlsVersion: '1.2'
    pricingModel: 'Regular'
    proxyOverride: 'Proxy'
    publicDataEndpointEnabled: false
    requestedBackupStorageRedundancy: 'Local'
    requestedLogicalAvailabilityZone: 'NoPreference'
    storageSizeInGB: 1536
    subnetId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DMZ-Data-UAT'
    timezoneId: 'UTC'
    vCores: 4
    zoneRedundant: false
  }
  sku: {
    capacity: 4
    family: 'Gen5'
    name: 'GP_Gen5'
    tier: 'GeneralPurpose'
  }
}

resource sql_dmzsqlinstdev_12912460892_DeployCrewAuditdatabasetoPROD_CrewAudit_prod_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_12912460892_DeployCrewAuditdatabasetoPROD_CrewAudit_prod
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_13138910462_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13138910462_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_13139385286_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13139385286_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_13182160794_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13182160794_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_13184742947_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13184742947_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_13184935101_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13184935101_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_13186416690_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13186416690_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_14227914541_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_14227914541_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_14228294077_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_14228294077_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_23849201516_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23849201516_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_23851308266_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23851308266_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_23852347487_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852347487_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_23852911551_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852911551_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_23852925617_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852925617_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_23854062938_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23854062938_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_24191391470_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24191391470_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_24237676947_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24237676947_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_24237839550_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24237839550_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_24339405660_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24339405660_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_24343575392_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24343575392_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_CICDDeployments_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CICDDeployments
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_CrewAudit_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAudit
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_CrewAuditOriginal_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditOriginal
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_CrewAuditQA_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditQA
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_CrewAuditTest_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditTest
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_FieldApplication_V3_DEV_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_FieldApplication_V3_DEV
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_FieldGartrelbackup_V2_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_FieldGartrelbackup_V2
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_IAMC_PikeElectric_PRD_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_IAMC_PikeElectric_PRD
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_PikeStorm_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_PikeStorm
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource sql_dmzsqlinstdev_StageCrewAuditDMZ_Default 'Microsoft.Sql/managedInstances/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_StageCrewAuditDMZ
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
}

resource pikedmz 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikedmz'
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

resource pikedmzdiag 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikedmzdiag'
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

resource sql_dmzsqlinstdev_ActiveDirectory 'Microsoft.Sql/managedInstances/administrators@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  name: 'ActiveDirectory'
  properties: {
    administratorType: 'ActiveDirectory'
    login: 'DBA_Group'
    sid: '0de938cf-4d6c-44f6-b49b-486b5a61ab47'
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
}

resource sql_dmzsqlinstdev_Default 'Microsoft.Sql/managedInstances/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource Microsoft_Sql_managedInstances_azureADOnlyAuthentications_sql_dmzsqlinstdev_Default 'Microsoft.Sql/managedInstances/azureADOnlyAuthentications@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  name: 'Default'
  properties: {
    azureADOnlyAuthentication: false
  }
}

resource sql_dmzsqlinstdev_12912460892_DeployCrewAuditdatabasetoPROD_CrewAudit_prod 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '12912460892.DeployCrewAuditdatabasetoPROD.CrewAudit.prod'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_13138910462_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '13138910462.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_13139385286_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '13139385286.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_13182160794_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '13182160794.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_13184742947_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '13184742947.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_13184935101_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '13184935101.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_13186416690_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '13186416690.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_14227914541_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '14227914541.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_14228294077_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '14228294077.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_23849201516_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '23849201516.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_23851308266_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '23851308266.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_23852347487_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '23852347487.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_23852911551_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '23852911551.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_23852925617_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '23852925617.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_23854062938_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '23854062938.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_24191391470_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '24191391470.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_24237676947_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '24237676947.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_24237839550_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '24237839550.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_24339405660_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '24339405660.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_24343575392_DeployDevdatabase_CrewAudit_dev 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: '24343575392.DeployDevdatabase.CrewAudit.dev'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_CICDDeployments 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: 'CICDDeployments'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_CrewAudit 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: 'CrewAudit'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_CrewAuditOriginal 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: 'CrewAuditOriginal'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_CrewAuditQA 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: 'CrewAuditQA'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_CrewAuditTest 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: 'CrewAuditTest'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_FieldApplication_V3_DEV 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: 'FieldApplication_V3_DEV'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_FieldGartrelbackup_V2 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: 'FieldGartrelbackup_V2'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_IAMC_PikeElectric_PRD 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: 'IAMC_PikeElectric_PRD'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_PikeStorm 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: 'PikeStorm'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_StageCrewAuditDMZ 'Microsoft.Sql/managedInstances/databases@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  location: 'eastus'
  name: 'StageCrewAuditDMZ'
  properties: {
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
  }
}

resource sql_dmzsqlinstdev_current 'Microsoft.Sql/managedInstances/dtc@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  name: 'current'
  properties: {
    dtcEnabled: false
    externalDnsSuffixSearchList: [
      'irpysezuf0cw.database.windows.net'
    ]
    fqdnEnabled: false
    securitySettings: {
      snaLu6point2TransactionsEnabled: true
      transactionManagerCommunicationSettings: {
        allowInboundEnabled: true
        allowOutboundEnabled: true
        authentication: 'NoAuth'
      }
      xaTransactionsDefaultTimeout: 0
      xaTransactionsEnabled: true
      xaTransactionsMaximumTimeout: 0
    }
  }
}

resource Microsoft_Sql_managedInstances_encryptionProtector_sql_dmzsqlinstdev_current 'Microsoft.Sql/managedInstances/encryptionProtector@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  kind: 'servicemanaged'
  name: 'current'
  properties: {
    autoRotationEnabled: false
    serverKeyName: 'ServiceManaged'
    serverKeyType: 'ServiceManaged'
  }
}

resource sql_dmzsqlinstdev_ServiceManaged 'Microsoft.Sql/managedInstances/keys@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  kind: 'servicemanaged'
  name: 'ServiceManaged'
  properties: {
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_managedInstances_securityAlertPolicies_sql_dmzsqlinstdev_Default 'Microsoft.Sql/managedInstances/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
}

resource sql_dmzsqlinstdev_allowPolybaseExport 'Microsoft.Sql/managedInstances/serverConfigurationOptions@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  name: 'allowPolybaseExport'
  properties: {
    serverConfigurationOptionValue: 0
  }
}

resource Microsoft_Sql_managedInstances_vulnerabilityAssessments_sql_dmzsqlinstdev_Default 'Microsoft.Sql/managedInstances/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
    storageContainerPath: null
  }
}

resource pikedmz_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikedmz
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

resource pikedmzdiag_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikedmzdiag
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

resource Microsoft_Storage_storageAccounts_fileServices_pikedmz_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikedmz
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

resource Microsoft_Storage_storageAccounts_fileServices_pikedmzdiag_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikedmzdiag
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

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_12912460892_DeployCrewAuditdatabasetoPROD_CrewAudit_prod_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_12912460892_DeployCrewAuditdatabasetoPROD_CrewAudit_prod
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_13138910462_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13138910462_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_13139385286_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13139385286_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_13182160794_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13182160794_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_13184742947_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13184742947_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_13184935101_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13184935101_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_13186416690_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13186416690_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_14227914541_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_14227914541_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_14228294077_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_14228294077_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_23849201516_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23849201516_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_23851308266_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23851308266_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_23852347487_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852347487_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_23852911551_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852911551_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_23852925617_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852925617_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_23854062938_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23854062938_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_24191391470_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24191391470_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_24237676947_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24237676947_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_24237839550_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24237839550_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_24339405660_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24339405660_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_24343575392_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24343575392_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_CICDDeployments_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CICDDeployments
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_CrewAudit_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAudit
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_CrewAuditOriginal_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditOriginal
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_CrewAuditQA_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditQA
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_CrewAuditTest_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditTest
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_FieldApplication_V3_DEV_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_FieldApplication_V3_DEV
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_FieldGartrelbackup_V2_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_FieldGartrelbackup_V2
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_IAMC_PikeElectric_PRD_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_IAMC_PikeElectric_PRD
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_PikeStorm_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_PikeStorm
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_advancedThreatProtectionSettings_sql_dmzsqlinstdev_StageCrewAuditDMZ_Default 'Microsoft.Sql/managedInstances/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_StageCrewAuditDMZ
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_12912460892_DeployCrewAuditdatabasetoPROD_CrewAudit_prod_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_12912460892_DeployCrewAuditdatabasetoPROD_CrewAudit_prod
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_13138910462_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13138910462_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_13139385286_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13139385286_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_13182160794_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13182160794_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_13184742947_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13184742947_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_13184935101_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13184935101_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_13186416690_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13186416690_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_14227914541_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_14227914541_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_14228294077_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_14228294077_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_23849201516_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23849201516_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_23851308266_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23851308266_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_23852347487_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852347487_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_23852911551_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852911551_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_23852925617_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852925617_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_23854062938_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23854062938_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_24191391470_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24191391470_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_24237676947_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24237676947_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_24237839550_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24237839550_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_24339405660_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24339405660_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_24343575392_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24343575392_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_CICDDeployments_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CICDDeployments
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_CrewAudit_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAudit
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_CrewAuditOriginal_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditOriginal
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_CrewAuditQA_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditQA
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_CrewAuditTest_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditTest
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_FieldApplication_V3_DEV_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_FieldApplication_V3_DEV
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_FieldGartrelbackup_V2_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_FieldGartrelbackup_V2
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_IAMC_PikeElectric_PRD_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_IAMC_PikeElectric_PRD
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_PikeStorm_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_PikeStorm
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupLongTermRetentionPolicies_sql_dmzsqlinstdev_StageCrewAuditDMZ_default 'Microsoft.Sql/managedInstances/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_StageCrewAuditDMZ
  name: 'default'
  properties: {
    backupStorageAccessTier: 'Hot'
    monthlyRetention: 'PT0S'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_12912460892_DeployCrewAuditdatabasetoPROD_CrewAudit_prod_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_12912460892_DeployCrewAuditdatabasetoPROD_CrewAudit_prod
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_13138910462_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13138910462_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_13139385286_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13139385286_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_13182160794_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13182160794_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_13184742947_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13184742947_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_13184935101_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13184935101_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_13186416690_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13186416690_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_14227914541_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_14227914541_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_14228294077_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_14228294077_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_23849201516_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23849201516_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_23851308266_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23851308266_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_23852347487_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852347487_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_23852911551_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852911551_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_23852925617_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852925617_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_23854062938_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23854062938_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_24191391470_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24191391470_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_24237676947_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24237676947_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_24237839550_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24237839550_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_24339405660_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24339405660_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_24343575392_DeployDevdatabase_CrewAudit_dev_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24343575392_DeployDevdatabase_CrewAudit_dev
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_CICDDeployments_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CICDDeployments
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_CrewAudit_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAudit
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_CrewAuditOriginal_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditOriginal
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_CrewAuditQA_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditQA
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_CrewAuditTest_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditTest
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_FieldApplication_V3_DEV_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_FieldApplication_V3_DEV
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_FieldGartrelbackup_V2_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_FieldGartrelbackup_V2
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_IAMC_PikeElectric_PRD_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_IAMC_PikeElectric_PRD
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_PikeStorm_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_PikeStorm
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_backupShortTermRetentionPolicies_sql_dmzsqlinstdev_StageCrewAuditDMZ_default 'Microsoft.Sql/managedInstances/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_StageCrewAuditDMZ
  name: 'default'
  properties: {
    retentionDays: 7
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_12912460892_DeployCrewAuditdatabasetoPROD_CrewAudit_prod_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_12912460892_DeployCrewAuditdatabasetoPROD_CrewAudit_prod
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_13138910462_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13138910462_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_13139385286_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13139385286_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_13182160794_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13182160794_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_13184742947_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13184742947_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_13184935101_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13184935101_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_13186416690_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13186416690_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_14227914541_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_14227914541_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_14228294077_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_14228294077_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_23849201516_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23849201516_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_23851308266_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23851308266_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_23852347487_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852347487_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_23852911551_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852911551_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_23852925617_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852925617_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_23854062938_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23854062938_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_24191391470_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24191391470_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_24237676947_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24237676947_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_24237839550_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24237839550_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_24339405660_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24339405660_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_24343575392_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24343575392_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_CICDDeployments_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CICDDeployments
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_CrewAudit_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAudit
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_CrewAuditOriginal_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditOriginal
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_CrewAuditQA_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditQA
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_CrewAuditTest_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditTest
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_FieldApplication_V3_DEV_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_FieldApplication_V3_DEV
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_FieldGartrelbackup_V2_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_FieldGartrelbackup_V2
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_IAMC_PikeElectric_PRD_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_IAMC_PikeElectric_PRD
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_PikeStorm_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_PikeStorm
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource sql_dmzsqlinstdev_StageCrewAuditDMZ_Current 'Microsoft.Sql/managedInstances/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_StageCrewAuditDMZ
  name: 'Current'
  properties: {}
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_12912460892_DeployCrewAuditdatabasetoPROD_CrewAudit_prod_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_12912460892_DeployCrewAuditdatabasetoPROD_CrewAudit_prod
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_13138910462_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13138910462_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_13139385286_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13139385286_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_13182160794_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13182160794_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_13184742947_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13184742947_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_13184935101_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13184935101_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_13186416690_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13186416690_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_14227914541_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_14227914541_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_14228294077_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_14228294077_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_23849201516_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23849201516_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_23851308266_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23851308266_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_23852347487_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852347487_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_23852911551_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852911551_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_23852925617_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852925617_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_23854062938_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23854062938_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_24191391470_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24191391470_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_24237676947_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24237676947_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_24237839550_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24237839550_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_24339405660_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24339405660_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_24343575392_DeployDevdatabase_CrewAudit_dev_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24343575392_DeployDevdatabase_CrewAudit_dev
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_CICDDeployments_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CICDDeployments
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_CrewAudit_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAudit
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_CrewAuditOriginal_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditOriginal
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_CrewAuditQA_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditQA
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_CrewAuditTest_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditTest
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_FieldApplication_V3_DEV_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_FieldApplication_V3_DEV
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_FieldGartrelbackup_V2_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_FieldGartrelbackup_V2
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_IAMC_PikeElectric_PRD_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_IAMC_PikeElectric_PRD
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_PikeStorm_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_PikeStorm
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_securityAlertPolicies_sql_dmzsqlinstdev_StageCrewAuditDMZ_Default 'Microsoft.Sql/managedInstances/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_StageCrewAuditDMZ
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_12912460892_DeployCrewAuditdatabasetoPROD_CrewAudit_prod_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_12912460892_DeployCrewAuditdatabasetoPROD_CrewAudit_prod
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_13138910462_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13138910462_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_13139385286_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13139385286_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_13182160794_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13182160794_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_13184742947_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13184742947_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_13184935101_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13184935101_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_13186416690_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_13186416690_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_14227914541_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_14227914541_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_14228294077_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_14228294077_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_23849201516_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23849201516_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_23851308266_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23851308266_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_23852347487_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852347487_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_23852911551_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852911551_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_23852925617_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23852925617_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_23854062938_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_23854062938_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_24191391470_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24191391470_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_24237676947_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24237676947_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_24237839550_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24237839550_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_24339405660_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24339405660_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_24343575392_DeployDevdatabase_CrewAudit_dev_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_24343575392_DeployDevdatabase_CrewAudit_dev
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_CICDDeployments_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CICDDeployments
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_CrewAudit_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAudit
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_CrewAuditOriginal_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditOriginal
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_CrewAuditQA_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditQA
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_CrewAuditTest_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_CrewAuditTest
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_FieldApplication_V3_DEV_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_FieldApplication_V3_DEV
  name: 'Current'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_FieldGartrelbackup_V2_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_FieldGartrelbackup_V2
  name: 'Current'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_IAMC_PikeElectric_PRD_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_IAMC_PikeElectric_PRD
  name: 'Current'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_PikeStorm_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_PikeStorm
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource Microsoft_Sql_managedInstances_databases_transparentDataEncryption_sql_dmzsqlinstdev_StageCrewAuditDMZ_Current 'Microsoft.Sql/managedInstances/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: sql_dmzsqlinstdev_StageCrewAuditDMZ
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    sql_dmzsqlinstdev
  ]
}

resource pikedmz_default_bootdiagnostics_dcvpikewe_27be8a5d_624a_4c65_8477_7ec0f2bdf060 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmz_default
  name: 'bootdiagnostics-dcvpikewe-27be8a5d-624a-4c65-8477-7ec0f2bdf060'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmz
  ]
}

resource pikedmz_default_bootdiagnostics_dcvteamap_2445dda7_38b4_49e7_9554_c1231620b398 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmz_default
  name: 'bootdiagnostics-dcvteamap-2445dda7-38b4-49e7-9554-c1231620b398'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmz
  ]
}

resource pikedmz_default_bootdiagnostics_dcvunifi_6b31d79d_a7b9_47ba_b9e6_ebfb266f442f 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmz_default
  name: 'bootdiagnostics-dcvunifi-6b31d79d-a7b9-47ba-b9e6-ebfb266f442f'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmz
  ]
}

resource pikedmz_default_bootdiagnostics_dcvunifi_be967599_0710_4bd7_83b2_eb632768af09 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmz_default
  name: 'bootdiagnostics-dcvunifi-be967599-0710-4bd7-83b2-eb632768af09'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmz
  ]
}

resource pikedmz_default_lighthouse 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmz_default
  name: 'lighthouse'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmz
  ]
}

resource pikedmz_default_vhds 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmz_default
  name: 'vhds'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmz
  ]
}

resource pikedmzdiag_default_bootdiagnostics_dcvazdmzp_a5850ff9_d922_4a9d_8b98_df20d103266b 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmzdiag_default
  name: 'bootdiagnostics-dcvazdmzp-a5850ff9-d922-4a9d-8b98-df20d103266b'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmzdiag
  ]
}

resource pikedmzdiag_default_bootdiagnostics_dcvdmzsql_3cf5bdf0_854a_4af9_9ce2_00fe2b9c069d 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmzdiag_default
  name: 'bootdiagnostics-dcvdmzsql-3cf5bdf0-854a-4af9-9ce2-00fe2b9c069d'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmzdiag
  ]
}

resource pikedmzdiag_default_bootdiagnostics_dcvdmzsql_cd2cfea9_4072_4667_a60b_0e413aecc90b 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmzdiag_default
  name: 'bootdiagnostics-dcvdmzsql-cd2cfea9-4072-4667-a60b-0e413aecc90b'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmzdiag
  ]
}

resource pikedmzdiag_default_bootdiagnostics_dcvdmzweb_09709476_f2c3_4ece_bfa5_e05c72926569 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmzdiag_default
  name: 'bootdiagnostics-dcvdmzweb-09709476-f2c3-4ece-bfa5-e05c72926569'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmzdiag
  ]
}

resource pikedmzdiag_default_bootdiagnostics_dcvdmzweb_17368958_1ddd_4dee_9d13_1cc95fd60464 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmzdiag_default
  name: 'bootdiagnostics-dcvdmzweb-17368958-1ddd-4dee-9d13-1cc95fd60464'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmzdiag
  ]
}

resource pikedmzdiag_default_bootdiagnostics_dcvdmzweb_22c5e961_9f5f_44fb_bd46_20f372a16ef4 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmzdiag_default
  name: 'bootdiagnostics-dcvdmzweb-22c5e961-9f5f-44fb-bd46-20f372a16ef4'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmzdiag
  ]
}

resource pikedmzdiag_default_bootdiagnostics_dcvdmzweb_5da246b5_e404_4305_b94c_5d08adfb2507 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmzdiag_default
  name: 'bootdiagnostics-dcvdmzweb-5da246b5-e404-4305-b94c-5d08adfb2507'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmzdiag
  ]
}

resource pikedmzdiag_default_bootdiagnostics_dcvdmzweb_85120c70_b62f_4492_abc8_b96042ac90df 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmzdiag_default
  name: 'bootdiagnostics-dcvdmzweb-85120c70-b62f-4492-abc8-b96042ac90df'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmzdiag
  ]
}

resource pikedmzdiag_default_bootdiagnostics_dcvdmzweb_c994c45b_3b6a_4bce_8df1_b6aeb1461687 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmzdiag_default
  name: 'bootdiagnostics-dcvdmzweb-c994c45b-3b6a-4bce-8df1-b6aeb1461687'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmzdiag
  ]
}

resource pikedmzdiag_default_bootdiagnostics_dcvdmzweb_dca842a3_54b8_4515_846b_111af73d5fb4 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmzdiag_default
  name: 'bootdiagnostics-dcvdmzweb-dca842a3-54b8-4515-846b-111af73d5fb4'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmzdiag
  ]
}

resource pikedmzdiag_default_bootdiagnostics_dcvdmzweb_dfaf4e22_9d58_4656_83d8_ff12e8f280a9 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmzdiag_default
  name: 'bootdiagnostics-dcvdmzweb-dfaf4e22-9d58-4656-83d8-ff12e8f280a9'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmzdiag
  ]
}

resource pikedmzdiag_default_bootdiagnostics_dcvdmzweb_f8eb33c2_2fcf_4101_a014_adc2921aee93 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmzdiag_default
  name: 'bootdiagnostics-dcvdmzweb-f8eb33c2-2fcf-4101-a014-adc2921aee93'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmzdiag
  ]
}

resource pikedmzdiag_default_bootdiagnostics_dcvfleetd_bb84de48_61b2_495c_8b9c_4573639ca99d 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmzdiag_default
  name: 'bootdiagnostics-dcvfleetd-bb84de48-61b2-495c-8b9c-4573639ca99d'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmzdiag
  ]
}

resource pikedmzdiag_default_bootdiagnostics_dcvpikete_c59b5035_0741_4d3f_b372_84364e113283 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmzdiag_default
  name: 'bootdiagnostics-dcvpikete-c59b5035-0741-4d3f-b372-84364e113283'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmzdiag
  ]
}

resource pikedmzdiag_default_bootdiagnostics_dcvpikete_f4e86d8d_f7b9_4cc9_9d73_1df90715006d 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmzdiag_default
  name: 'bootdiagnostics-dcvpikete-f4e86d8d-f7b9-4cc9-9d73-1df90715006d'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmzdiag
  ]
}

resource pikedmzdiag_default_bootdiagnostics_dcvsccmdm_7648f0f8_7861_4c0c_8087_8c8fb0abe6f3 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmzdiag_default
  name: 'bootdiagnostics-dcvsccmdm-7648f0f8-7861-4c0c-8087-8c8fb0abe6f3'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmzdiag
  ]
}

resource pikedmzdiag_default_bootdiagnostics_dcvwebfil_6bb636cb_952c_4303_be33_bb94d655323c 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikedmzdiag_default
  name: 'bootdiagnostics-dcvwebfil-6bb636cb-952c-4303-be33-bb94d655323c'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikedmzdiag
  ]
}

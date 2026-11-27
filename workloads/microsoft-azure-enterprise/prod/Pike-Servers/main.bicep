// workloads/microsoft-azure-enterprise/prod/Pike-Servers/main.bicep
// DRAFT scaffolded 2026-10-06 (hand-assembled; see note below) from an export of
// resource group 'Pike-Servers' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// NOT produced by ci/units/scaffold-adoption.sh directly: this RG has 210
// top-level resources (over az group export's 200-resource export cap), so
// it was exported with --resource-ids (naming every resource explicitly,
// which is not subject to the cap -- see GAPS.md #78) rather than a plain
// az group export. The same curation (ci/units/lib/export-curation.jq) and
// az bicep decompile this script runs were run by hand on that export, then
// this file was assembled in the same shape the script produces. See
// GAPS.md #86 for the full story and the bicepconfig.json this unit needs.
//
// Update 2026-10-06: the what-if gate found this unit still over ARM's
// actual (non-configurable) 800-resource deployment limit -- the
// bicepconfig.json max-resources override only silences the linter, not
// ARM itself. Added the wad-diagnostics-table curation rule and re-applied
// it by hand (1,296 WAD/classic-diagnostics tables dropped, see below),
// bringing this unit from 1,976 to 680 resources. See GAPS.md #86.
//
// Update 2026-10-06 (second pass): this unit had never previously reached
// a property-level what-if (it always failed outright on the 800-resource
// limit above), so the first real run surfaced a large batch of genuine
// drift, all confirmed via `az resource show` before fixing:
//   - All 70 PatchingSVC jobSchedules were missing properties.parameters
//     (ComputerIdList, Duration, WorkspaceID, scheduleName and similar) --
//     az group export silently drops it, the same limitation GAPS.md #86
//     already names for Automation jobs' parameters, just one resource
//     type over. Added the real parameters to all 70.
//   - All 21 PatchingSVC softwareUpdateConfigurations were missing
//     properties.scheduleInfo (frozen OneTime/Day schedules from
//     2019-2020, all already expired) for the same export reason. Added
//     the real scheduleInfo to all 21 (one has a live null scheduleInfo --
//     provisioningState Failed, target machine never registered for
//     Update Management -- so it got scheduleInfo: null instead). 11 of
//     the 21 are in that same Failed state and were also missing their
//     properties.error; added that too since it's permanent historical
//     state, not something that will change going forward.
//   - 9 VMs' IaaSDiagnostics extensions were missing settings.WadCfg, same
//     xmlCfg: null decompile artifact as Pike-SQL-Staging and
//     Pike-StagingServers (DCV-Airwatch, DCV-Deloitte16, DCV-LIC-GEOEXP,
//     DCV-LIC-MCAD, DCV-RPML01, DCV-SageApp, DCV-SSRS01, DCV-STMLW,
//     DCV-VIPAPP16). Added the real WadCfg to all 9.
//   - Both Recovery Services vaults (AzureMigrate2100vault, Pike-Backup)
//     were missing properties.securitySettings (soft-delete and
//     multi-user-authorization config) -- real, stable settings someone
//     configured, not export noise. Added to both.
//   - Two Log Analytics workspace linkedServices (EnterpriseTelemetry,
//     OfficeActivity) were missing properties.resourceMetadata, a
//     stable XML blob describing which Office/Enterprise telemetry
//     content types are subscribed. Added both.
//   - Three Microsoft.OperationsManagement/solutions
//     (AzureActivity(pike-servers), AzureDataFactoryAnalytics(pike-
//     servers), WaaSUpdateInsights(pike-servers)) and one Recovery
//     Services replication fabric (Pike-Backup/Hyper-V) are genuinely
//     not expressible in Bicep -- gallery-managed workbookTemplates and
//     Site Recovery Provider agent telemetry respectively, same shape as
//     existing noise.json entries. Added two new noise.json entries
//     rather than declaring fake values.
// Also fixed a Bicep syntax error this produced: scheduleInfo's numeric
// offset-minutes fields come back from `az resource show` as whole-number
// floats (e.g. -300.0); Bicep has no float literal, only int, so those were
// rendered as plain integers. See GAPS.md #86.
//
// Update 2026-10-29 (codify live drift): resources declared here that no
// longer exist live were removed from code (13): VM DCV-PCSES (deleted in
// the portal; its OS disk and NIC dcv-pcses907 are still live), the
// PatchingSVC hybrid runbook worker groups AZUV-DMZSQL_604c6ea9...,
// DCV-Airwatch..._2ca95c45..., DCV-LIC-GEOEXP..._bb3a5036...,
// DCV-RPMLDev..._9cbd21c5... and DCV-TRACKER-APP..._f9c2a9f7... with their
// workers, and the workers (not the groups, which are still live) under
// DCV-PCSES..._353cde1e... and DCV-PCSSTGES..._c930f093.... Live has
// newer groups for several of the same machines under different IDs;
// those are not added here (new live resources are a separate pass).
//
// Read-only back-references stripped (141); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   3  Microsoft.Compute/availabilitySets properties.virtualMachines
//   134  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//   2  microsoft.insights/actionGroups properties.logicAppReceivers
//   2  microsoft.insights/actionGroups properties.webhookReceivers
//
// Curated out of the export (1,514 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   25  automation-builtin-package: a module Azure ships with a runtime environment (PowerShell-5.1 and friends arrive with Azure, Azure.Storage, AuditPolicyDsc and ~50 more). The export writes them with an empty contentLink, which carries no configuration and can never match live -- and deploying an empty contentLink is worse than useless, because it describes a module with no content. A module somebody uploaded has a real contentLink uri and is kept, which is what this condition turns on
//   2  key-vault-key: key material is generated in the vault and can't be expressed in code (the export omits kty and keyOps, so the template wouldn't even round-trip), and declaring a key resource creates a new key version rather than describing the existing one
//   1296  wad-diagnostics-table: a table the classic Azure Diagnostics (WAD/IaaSDiagnostics on Windows, LinuxDiagnostic on Linux) VM extension creates automatically in its configured storage account, not created by ARM -- found once this unit's resource count alone tripped ARM's 800-resource deployment limit; see the Update note above and GAPS.md #86
//   175  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   2  secret: secrets never belong in code; values are managed outside Git
//   14  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource PatchingSVC 'Microsoft.Automation/automationAccounts@2024-10-23' = {
  location: 'eastus2'
  name: 'PatchingSVC'
  properties: {
    encryption: {
      identity: {}
      keySource: 'Microsoft.Automation'
    }
    sku: {
      name: 'Basic'
    }
  }
}

resource DCs 'Microsoft.Compute/availabilitySets@2026-03-01' = {
  location: 'eastus'
  name: 'DCs'
  properties: {
    platformFaultDomainCount: 2
    platformUpdateDomainCount: 2
  }
  sku: {
    name: 'Classic'
  }
}

resource PowerBI_GW 'Microsoft.Compute/availabilitySets@2026-03-01' = {
  location: 'eastus2'
  name: 'PowerBI_GW'
  properties: {
    platformFaultDomainCount: 2
    platformUpdateDomainCount: 5
  }
  sku: {
    name: 'Aligned'
  }
}

resource dcv_ivanti_Data_402ffa2f238846789e16156514c55f3b 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'dcv-ivanti-Data_402ffa2f238846789e16156514c55f3b'
  properties: {
    creationData: {
      createOption: 'Import'
      sourceUri: 'https://pikesiaasssddisks.blob.core.windows.net/vhds/dcv-ivanti-Data.vhd'
    }
    diskIOPSReadWrite: 2300
    diskMBpsReadWrite: 150
    diskSizeGB: 500
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P20'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    application: 'ivanti'
  }
}

resource DCV_UIPORCH01_OsDisk_1_927d8f11b3e2479fb98739b0dff820b6 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-UIPORCH01_OsDisk_1_927d8f11b3e2479fb98739b0dff820b6'
  properties: {
    creationData: {
      createOption: 'FromImage'
      imageReference: {
        id: '/Subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/Providers/Microsoft.Compute/Locations/eastus/Publishers/MicrosoftWindowsServer/ArtifactTypes/VMImage/Offers/WindowsServer/Skus/2016-Datacenter/Versions/2016.127.20180613'
      }
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 127
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    osType: 'Windows'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource DCV_UIPORCH02_OsDisk_1_7a3986ccd22540159fcc1afd361690dd 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-UIPORCH02_OsDisk_1_7a3986ccd22540159fcc1afd361690dd'
  properties: {
    creationData: {
      createOption: 'FromImage'
      imageReference: {
        id: '/Subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/Providers/Microsoft.Compute/Locations/eastus/Publishers/MicrosoftWindowsServer/ArtifactTypes/VMImage/Offers/WindowsServer/Skus/2016-Datacenter/Versions/2016.127.20180613'
      }
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 127
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    osType: 'Windows'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'Delete Ready': 'Yes'
    VMName: 'dcv-uiporch02'
  }
}

resource DCV_UIPTS01_OsDisk_1_1cb59ec1ea5c458a8c879cff30339f67 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-UIPTS01_OsDisk_1_1cb59ec1ea5c458a8c879cff30339f67'
  properties: {
    creationData: {
      createOption: 'FromImage'
      imageReference: {
        id: '/Subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/Providers/Microsoft.Compute/Locations/eastus/Publishers/MicrosoftWindowsServer/ArtifactTypes/VMImage/Offers/WindowsServer/Skus/2016-Datacenter/Versions/2016.127.20180613'
      }
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 127
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    osType: 'Windows'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource DCV_UIPTS01_DATA 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-UIPTS01-DATA'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 1100
    diskMBpsReadWrite: 125
    diskSizeGB: 200
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource AzureBackup_DCV_LANSWPR 'Microsoft.Compute/restorePointCollections@2026-03-01' = {
  location: 'eastus'
  name: 'AzureBackup_DCV-LANSWPR'
  properties: {
    source: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-LANSWPR'
      resourceGroup: 'Pike-Servers'
    }
  }
}

resource AzureBackup_DCV_SECREPORT 'Microsoft.Compute/restorePointCollections@2026-03-01' = {
  location: 'eastus'
  name: 'AzureBackup_DCV-SECREPORT'
  properties: {
    source: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-SECREPORT'
      resourceGroup: 'Pike-Servers'
    }
  }
}

resource dcv_sageapp_data1_20250404 'Microsoft.Compute/snapshots@2026-03-02' = {
  location: 'eastus'
  name: 'dcv-sageapp-data1-20250404'
  properties: {
    creationData: {
      createOption: 'Copy'
      sourceResourceId: resourceId(
        'Microsoft.Compute/disks',
        'DCV-SageApp-20171213-135232_9864d83c227d410fbd14c49d4596e257'
      )
    }
    dataAccessAuthMode: 'None'
    diskSizeGB: 500
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    incremental: false
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource dcv_sageapp_data2_20250404 'Microsoft.Compute/snapshots@2026-03-02' = {
  location: 'eastus'
  name: 'dcv-sageapp-data2-20250404'
  properties: {
    creationData: {
      createOption: 'Copy'
      sourceResourceId: resourceId(
        'Microsoft.Compute/disks',
        'DCV-SageApp_DCV-TRACKER-SQL-20180810-215231_41675fb6c19b4d7296eb62b8767a7f7c'
      )
    }
    dataAccessAuthMode: 'None'
    diskSizeGB: 512
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    incremental: false
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource dcv_sageapp_os_20250404 'Microsoft.Compute/snapshots@2026-03-02' = {
  location: 'eastus'
  name: 'dcv-sageapp-os-20250404'
  properties: {
    creationData: {
      createOption: 'Copy'
      sourceResourceId: resourceId('Microsoft.Compute/disks', 'DCV-SageApp_833ef6fddbd14263b73268661572842f')
    }
    dataAccessAuthMode: 'None'
    diskSizeGB: 127
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    incremental: false
    networkAccessPolicy: 'AllowAll'
    osType: 'Windows'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource dcv_sageterm_os_20250404 'Microsoft.Compute/snapshots@2026-03-02' = {
  location: 'eastus'
  name: 'dcv-sageterm-os-20250404'
  properties: {
    creationData: {
      createOption: 'Copy'
      sourceResourceId: resourceId(
        'Microsoft.Compute/disks',
        'DCV-SageTerm1_dcvsageterm1-osdisk-20201106-0436_02039f8ec7954926b6351900046eb898'
      )
    }
    dataAccessAuthMode: 'None'
    diskSizeGB: 127
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    incremental: false
    networkAccessPolicy: 'AllowAll'
    osType: 'Windows'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource pike_servers_ag_1 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'pike-servers_ag_1'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: [
      {
        emailAddress: 'alerts@pike.com'
        name: 'email address 1_-EmailAction-'
        useCommonAlertSchema: false
      }
      {
        emailAddress: 'Security_Alerts@pike.com'
        name: 'Email address 2_-EmailAction-'
        useCommonAlertSchema: false
      }
    ]
    enabled: true
    eventHubReceivers: []
    groupShortName: 'AG_1'
    itsmReceivers: []
    smsReceivers: [
      {
        countryCode: '1'
        name: 'email address 1_-SMSAction-'
        phoneNumber: '7043071164'
      }
    ]
    voiceReceivers: []
  }
}

resource pike_servers_AG_2 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'pike-servers_AG_2'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: [
      {
        emailAddress: 'sean.tompkins@catapultsystems.com'
        name: 'email address 1_-EmailAction-'
        useCommonAlertSchema: false
      }
    ]
    enabled: true
    eventHubReceivers: []
    groupShortName: 'AG_2'
    itsmReceivers: []
    smsReceivers: [
      {
        countryCode: '1'
        name: 'email address 1_-SMSAction-'
        phoneNumber: '7043071164'
      }
    ]
    voiceReceivers: []
  }
}

resource Test3488kv 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'westus2'
  name: 'Test3488kv'
  properties: {
    accessPolicies: [
      {
        objectId: '41568dc1-1082-47f3-a006-d2f59f828283'
        permissions: {
          certificates: [
            'all'
          ]
          keys: [
            'all'
          ]
          secrets: [
            'all'
          ]
          storage: [
            'all'
          ]
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
    ]
    enableRbacAuthorization: false
    enabledForDeployment: true
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: true
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://test3488kv.vault.azure.net/'
  }
  tags: {
    'Migrate Project': 'Test'
  }
}

resource AzureMigrate2100project 'Microsoft.Migrate/assessmentprojects@2024-03-03-preview' = {
  kind: 'Migrate'
  location: 'westus2'
  name: 'AzureMigrate2100project'
  properties: {
    assessmentSolutionId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Migrate/MigrateProjects/Test/Solutions/Servers-Assessment-ServerAssessment'
    projectStatus: 'Active'
    publicNetworkAccess: 'Enabled'
  }
  tags: {
    'Migrate Project': 'Test'
  }
}

resource ASR_PROCESS1_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'ASR-PROCESS1-nic'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'ASR-PROCESS1-nic', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.7'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource ASR_PROCESS2_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'ASR-PROCESS2-nic'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'ASR-PROCESS2-nic', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.8'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource azu_thycotic118 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'azu-thycotic118'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'azu-thycotic118', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.29'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  tags: {
    'Thycotic ': ' Distributed Engine'
  }
}

resource azuv_dc01312 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'azuv-dc01312'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: [
        '10.50.10.10'
        '127.0.0.1'
      ]
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'azuv-dc01312', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.14'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource azuv_dc01new125 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'azuv-dc01new125'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: [
        '10.50.10.10'
        '127.0.0.1'
      ]
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'azuv-dc01new125', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.10'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource dcv_airwatch899 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-airwatch899'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: true
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-airwatch899', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.60'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource DCV_APP7b1fb7a0_119f_42c9_854c_a4008f3f7d54 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'DCV-APP7b1fb7a0-119f-42c9-854c-a4008f3f7d54'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId(
          'Microsoft.Network/networkInterfaces/ipConfigurations',
          'DCV-APP7b1fb7a0-119f-42c9-854c-a4008f3f7d54',
          'ipConfigDCV-APP7b1fb7a0-119f-42c9-854c-a4008f3f7d54'
        )
        name: 'ipConfigDCV-APP7b1fb7a0-119f-42c9-854c-a4008f3f7d54'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.22'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkInterfaces/ipConfigurations',
          'DCV-APP7b1fb7a0-119f-42c9-854c-a4008f3f7d54',
          'safetycodes'
        )
        name: 'safetycodes'
        properties: {
          primary: false
          privateIPAddress: '10.40.8.23'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource DCV_Deloitte08c557a8e7_14cf_41e5_8a93_a956b90b1f0c 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'DCV-Deloitte08c557a8e7-14cf-41e5-8a93-a956b90b1f0c'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId(
          'Microsoft.Network/networkInterfaces/ipConfigurations',
          'DCV-Deloitte08c557a8e7-14cf-41e5-8a93-a956b90b1f0c',
          'ipConfigDCV-Deloitte08c557a8e7-14cf-41e5-8a93-a956b90b1f0c'
        )
        name: 'ipConfigDCV-Deloitte08c557a8e7-14cf-41e5-8a93-a956b90b1f0c'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.24'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource dcv_deloitte16167 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-deloitte16167'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-deloitte16167', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.17'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource DCV_DeloitteDEV9af22778_06c5_421e_b94f_bbe70fae7838 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'DCV-DeloitteDEV9af22778-06c5-421e-b94f-bbe70fae7838'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId(
          'Microsoft.Network/networkInterfaces/ipConfigurations',
          'DCV-DeloitteDEV9af22778-06c5-421e-b94f-bbe70fae7838',
          'ipConfigDCV-DeloitteDEV9af22778-06c5-421e-b94f-bbe70fae7838'
        )
        name: 'ipConfigDCV-DeloitteDEV9af22778-06c5-421e-b94f-bbe70fae7838'
        properties: {
          primary: true
          privateIPAddress: '10.40.16.24'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Development'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource dcv_gridasterm417 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-gridasterm417'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-gridasterm417', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.35'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource dcv_intrnlwww1618 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-intrnlwww1618'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-intrnlwww1618', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.15'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource dcv_ivanti338 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-ivanti338'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-ivanti338', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.69'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource dcv_lic_3dlaserscanner657_z1 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-lic-3dlaserscanner657_z1'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: true
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId(
          'Microsoft.Network/networkInterfaces/ipConfigurations',
          'dcv-lic-3dlaserscanner657_z1',
          'ipconfig1'
        )
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource dcv_lic_geoexp845 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-lic-geoexp845'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-lic-geoexp845', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.27'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource dcv_lic_ipsc335 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-lic-ipsc335'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-lic-ipsc335', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.33'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource dcv_lic_mcad611 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-lic-mcad611'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-lic-mcad611', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.26'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource dcv_lic_milsoft3 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-lic-milsoft3'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-lic-milsoft3', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.32'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource dcv_lic_rds_16493 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-lic-rds-16493'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-lic-rds-16493', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.68'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource dcv_pcses907 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-pcses907'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: true
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-pcses907', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.57'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource dcv_rpml01177 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-rpml01177'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: true
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-rpml01177', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.53'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource dcv_sageapp846 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-sageapp846'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-sageapp846', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.36'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource DCV_SageTerm1_nic_b5cba5119b6c4439a63590b46018457b 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'DCV-SageTerm1-nic-b5cba5119b6c4439a63590b46018457b'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId(
          'Microsoft.Network/networkInterfaces/ipConfigurations',
          'DCV-SageTerm1-nic-b5cba5119b6c4439a63590b46018457b',
          '2f61b8fb738f4de6a2a9ae4f50860066'
        )
        name: '2f61b8fb738f4de6a2a9ae4f50860066'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.16'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource dcv_ssrs01300 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-ssrs01300'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-ssrs01300', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.20'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource dcv_t4e830 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-t4e830'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-t4e830', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.37'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource dcv_tracker_app477 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-tracker-app477'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-tracker-app477', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.61'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource dcv_uiporch01488 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-uiporch01488'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: true
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-uiporch01488', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.62'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource dcv_uiporch02159 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-uiporch02159'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: true
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-uiporch02159', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.64'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource dcv_uipts017 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-uipts017'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: true
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-uipts017', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.65'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource dcv_vipapp16333 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-vipapp16333'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-vipapp16333', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.47'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource MTAV_ADMINb6596af1_2cdb_4142_9728_83d2ca60e845 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'MTAV-ADMINb6596af1-2cdb-4142-9728-83d2ca60e845'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId(
          'Microsoft.Network/networkInterfaces/ipConfigurations',
          'MTAV-ADMINb6596af1-2cdb-4142-9728-83d2ca60e845',
          'ipConfigMTAV-ADMINb6596af1-2cdb-4142-9728-83d2ca60e845'
        )
        name: 'ipConfigMTAV-ADMINb6596af1-2cdb-4142-9728-83d2ca60e845'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.11'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource www_pikeperceptive_com 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'www.pikeperceptive.com'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'www.pikeperceptive.com', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.70'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/NSG-Production/providers/Microsoft.Network/networkSecurityGroups/NSG-Production'
      resourceGroup: 'NSG-Production'
    }
    nicType: 'Standard'
  }
}

resource DCV_FPATERM01_nsg 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'DCV-FPATERM01-nsg'
  properties: {
    securityRules: []
  }
}

resource DCV_STMLW_nsg 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'DCV-STMLW-nsg'
  properties: {
    securityRules: []
  }
}

resource DCV_FPATERM01_ip 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'DCV-FPATERM01-ip'
  properties: {
    ddosSettings: {
      protectionMode: 'VirtualNetworkInherited'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '104.211.51.205'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource pike_servers 'microsoft.operationalinsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'pike-servers'
  properties: {
    features: {
      legacy: 2
      searchVersion: 1
    }
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
    retentionInDays: 31
    sku: {
      name: 'pergb2018'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource AzureMigrate2100vault 'Microsoft.RecoveryServices/vaults@2026-05-31-preview' = {
  location: 'westus2'
  name: 'AzureMigrate2100vault'
  properties: {
    publicNetworkAccess: 'Enabled'
    restoreSettings: {
      crossSubscriptionRestoreSettings: {
        crossSubscriptionRestoreState: 'Enabled'
      }
    }
    securitySettings: {
      multiUserAuthorization: 'Disabled'
      softDeleteSettings: {
        enhancedSecurityState: 'Enabled'
        softDeleteRetentionPeriodInDays: 14
        softDeleteState: 'Enabled'
      }
      sourceScanConfiguration: {
        state: 'Disabled'
      }
    }
  }
  sku: {
    name: 'RS0'
    tier: 'Standard'
  }
  tags: {
    'Migrate Project': 'Test'
  }
}

resource Pike_Backup 'Microsoft.RecoveryServices/vaults@2026-05-31-preview' = {
  location: 'eastus'
  name: 'Pike-Backup'
  properties: {
    publicNetworkAccess: 'Enabled'
    restoreSettings: {
      crossSubscriptionRestoreSettings: {
        crossSubscriptionRestoreState: 'Enabled'
      }
    }
    securitySettings: {
      multiUserAuthorization: 'Disabled'
      softDeleteSettings: {
        enhancedSecurityState: 'Enabled'
        softDeleteRetentionPeriodInDays: 14
        softDeleteState: 'Enabled'
      }
      sourceScanConfiguration: {
        state: 'Disabled'
      }
    }
  }
  sku: {
    name: 'RS0'
    tier: 'Standard'
  }
}

resource asrhv 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'asrhv'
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
    name: 'Standard_GRS'
    tier: 'Standard'
  }
}

resource pikeasr 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikeasr'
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
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource pikeasr2 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikeasr2'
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
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource pikediagtest 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikediagtest'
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

resource pikeiaasdiag 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikeiaasdiag'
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

resource pikeiaasdisks 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikeiaasdisks'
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
    name: 'Standard_GRS'
    tier: 'Standard'
  }
  tags: {
    Zerto: 'pid-84d2edc4-86bd-439c-8373-e9f04e0f5ad2'
  }
}

resource pikeiaastest 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikeiaastest'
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
    name: 'Standard_GRS'
    tier: 'Standard'
  }
}

resource pikeproddisks 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'pikeproddisks'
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
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource azurevm 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'azurevm'
  properties: {
    api: {
      description: 'Azure VM connector allows you to manage virtual machines.'
      displayName: 'Azure VM'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1827/1.0.1827.4902/azurevm/icon.png'
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Web/locations/eastus/managedApis/azurevm'
      name: 'azurevm'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2021-04-12T16:50:27.0999548Z'
    createdTime: '2020-09-28T20:16:45.7509694Z'
    customParameterValues: {}
    displayName: 'estanley@pike.com'
    nonSecretParameterValues: {}
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: []
  }
}

resource office365 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'office365'
  properties: {
    api: {
      brandColor: '#0078D4'
      description: 'Microsoft Office 365 is a cloud-based service that is designed to help meet your organization\'s needs for robust security, reliability, and user productivity.'
      displayName: 'Office 365 Outlook'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/office365/icon.png'
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Web/locations/eastus/managedApis/office365'
      name: 'office365'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2022-11-29T15:38:53.7413294Z'
    createdTime: '2020-09-28T20:17:27.740937Z'
    customParameterValues: {}
    displayName: 'estanley@pike.com'
    nonSecretParameterValues: {}
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Web/connections/office365/extensions/proxy/testconnection?api-version=2016-06-01'
      }
    ]
  }
}

resource PatchingSVC_AzureClassicRunAsCertificate 'Microsoft.Automation/automationAccounts/certificates@2024-10-23' = {
  parent: PatchingSVC
  name: 'AzureClassicRunAsCertificate'
  properties: {
    base64Value: null
    description: 'This certificate is used to authenticate with Azure so that you can manage Azure classic resources from runbooks. For details on this certificate, or to manage it, go to this account’s Settings.  For example usage, see the tutorial runbook in this account.'
    isExportable: false
    thumbprint: 'CF56CE6EB8A85E6AA7BC4856ED976790BC2E42A5'
  }
}

resource PatchingSVC_Azure 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: PatchingSVC
  name: 'Azure'
  properties: {
    fieldDefinitions: {
      AutomationCertificateName: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
      SubscriptionID: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
    }
    isGlobal: true
  }
}

resource PatchingSVC_AzureClassicCertificate 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: PatchingSVC
  name: 'AzureClassicCertificate'
  properties: {
    fieldDefinitions: {
      CertificateAssetName: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
      SubscriptionId: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
      SubscriptionName: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
    }
    isGlobal: true
  }
}

resource PatchingSVC_AzureServicePrincipal 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: PatchingSVC
  name: 'AzureServicePrincipal'
  properties: {
    fieldDefinitions: {
      ApplicationId: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
      CertificateThumbprint: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
      SubscriptionId: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
      TenantId: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
    }
    isGlobal: true
  }
}

resource PatchingSVC_ATLV_FILE22A_pike_com_fc9bfd19_eb29_4312_9657_08fcf43bec01 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'ATLV-FILE22A.pike.com_fc9bfd19-eb29-4312-9657-08fcf43bec01'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_ATLV_TERM01_pike_com_71b5d313_17b7_4f0a_aa0f_7b0eca57d326 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'ATLV-TERM01.pike.com_71b5d313-17b7-4f0a-aa0f-7b0eca57d326'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_AZU_Thycotic_pike_com_dd75001c_53a2_4d6f_9572_d5ec8dea9d81 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'AZU-Thycotic.pike.com_dd75001c-53a2-4d6f-9572-d5ec8dea9d81'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_AZUV_DC01_pike_com_b4791a58_565e_436d_80a3_e20ffa89a397 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'AZUV-DC01.pike.com_b4791a58-565e-436d-80a3-e20ffa89a397'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_AZUV_DC01OLD_pike_com_b4791a58_565e_436d_80a3_e20ffa89a397 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'AZUV-DC01OLD.pike.com_b4791a58-565e-436d-80a3-e20ffa89a397'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_AZUV_DMZSQL_78bfe4bd_09a5_4c04_8733_443fef484ea8 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'AZUV-DMZSQL_78bfe4bd-09a5-4c04-8733-443fef484ea8'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_AZUV_DMZWEBSTG_b99a4d53_4189_4212_a1cb_661787913ade 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'AZUV-DMZWEBSTG_b99a4d53-4189-4212-a1cb-661787913ade'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_CHARV_HyperZerto_pike_com_0ccd2387_6c6b_492b_aa82_4449be40b9fa 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'CHARV-HyperZerto.pike.com_0ccd2387-6c6b-492b-aa82-4449be40b9fa'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_CHARV_ZertoHyper_0ccd2387_6c6b_492b_aa82_4449be40b9fa 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'CHARV-ZertoHyper_0ccd2387-6c6b-492b-aa82-4449be40b9fa'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DC_FLEETWAVE_pike_com_561c19c4_3950_42ed_992f_3ca17f2bf3f9 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DC-FLEETWAVE.pike.com_561c19c4-3950-42ed-992f-3ca17f2bf3f9'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DC_FLEETWVSTG01_561c19c4_3950_42ed_992f_3ca17f2bf3f9 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DC-FLEETWVSTG01_561c19c4-3950-42ed-992f-3ca17f2bf3f9'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_1IM_DEV_pike_com_39707f25_eb9e_45ed_9a2d_af8a50cfb81f 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-1IM-DEV.pike.com_39707f25-eb9e-45ed-9a2d-af8a50cfb81f'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_1IM_DEV_39707f25_eb9e_45ed_9a2d_af8a50cfb81f 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-1IM-DEV_39707f25-eb9e-45ed-9a2d-af8a50cfb81f'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_Airwatch_pike_com_69070d97_8e80_47c4_87ba_a491d2035b95 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-Airwatch.pike.com_69070d97-8e80-47c4-87ba-a491d2035b95'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_AnalyticsD_pike_com_e9722688_2771_4e27_afdc_db31f8be3c2c 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-AnalyticsD.pike.com_e9722688-2771-4e27-afdc-db31f8be3c2c'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_CA_ENT_pike_com_12eb54c7_19d7_4b23_ae31_430c2479d0db 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-CA-ENT.pike.com_12eb54c7-19d7-4b23-ae31-430c2479d0db'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_CMPSS_pike_com_3c45cef3_dee6_475b_91dc_5f04a6bf7129 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-CMPSS.pike.com_3c45cef3-dee6-475b-91dc-5f04a6bf7129'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_DC01_pike_com_11334381_8d28_49b2_ac17_f716ec62c61b 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-DC01.pike.com_11334381-8d28-49b2-ac17-f716ec62c61b'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_DC01OLD_pike_com_11334381_8d28_49b2_ac17_f716ec62c61b 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-DC01OLD.pike.com_11334381-8d28-49b2-ac17-f716ec62c61b'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_Deloitte16_pike_com_0eba2351_f06e_4041_b23f_6895d51b9263 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-Deloitte16.pike.com_0eba2351-f06e-4041-b23f-6895d51b9263'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_DMZDC01_pikedmz_local_a431c8ab_22ad_4e34_a0ca_c0630708f0b4 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-DMZDC01.pikedmz.local_a431c8ab-22ad-4e34-a0ca-c0630708f0b4'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_dcv_dmzdc02_pikedmz_local_04b116a4_1b02_4fa0_b5f8_da39a4a818c5 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'dcv-dmzdc02.pikedmz.local_04b116a4-1b02-4fa0-b5f8-da39a4a818c5'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_DMZSQL01_992d10a4_b22b_4b63_8f5b_77dd45129057 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-DMZSQL01_992d10a4-b22b-4b63-8f5b-77dd45129057'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_DMZSQLCL01_pikedmz_local_45bbff1b_37ee_402f_95de_dd8cbf6289ee 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-DMZSQLCL01.pikedmz.local_45bbff1b-37ee-402f-95de-dd8cbf6289ee'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_DMZSQLCL02_pikedmz_local_6fccda5f_930f_4d58_a629_75a89c821e5e 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-DMZSQLCL02.pikedmz.local_6fccda5f-930f-4d58-a629-75a89c821e5e'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_DMZSQLNode2_pike_com_5466b74e_b83a_4bfd_81c9_044271bb5a36 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-DMZSQLNode2.pike.com_5466b74e-b83a-4bfd-81c9-044271bb5a36'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_DMZWEBAPPDEV_971affa7_8089_4a51_8f3b_1e2cc78926b5 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-DMZWEBAPPDEV_971affa7-8089-4a51-8f3b-1e2cc78926b5'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_DYNCLSTG2_pike_com_48d5c255_4594_4a66_9bbc_d03817bd9165 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-DYNCLSTG2.pike.com_48d5c255-4594-4a66-9bbc-d03817bd9165'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_FAPPSQL_pike_com_3d2af6d6_7701_4cc9_88e8_63001e8e28b2 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-FAPPSQL.pike.com_3d2af6d6-7701-4cc9-88e8-63001e8e28b2'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_FINCLSTAGE_pike_com_0135f97d_3060_4249_ab5a_159bf1ba7c89 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-FINCLSTAGE.pike.com_0135f97d-3060-4249-ab5a-159bf1ba7c89'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_FleetwaveD_pike_com_f3d83b9f_2675_42da_bfcc_6f0a8d681c3c 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-FleetwaveD.pike.com_f3d83b9f-2675-42da-bfcc-6f0a8d681c3c'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_FORTICOLLEC_pike_com_93b7626a_21be_4d67_bcfa_5bf96fa618fa 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-FORTICOLLEC.pike.com_93b7626a-21be-4d67-bcfa-5bf96fa618fa'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_IT_FILE01_pike_com_11a24f04_d3ec_47d8_a00f_a3e8872c76aa 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-IT-FILE01.pike.com_11a24f04-d3ec-47d8-a00f-a3e8872c76aa'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_IVANTIVOICE_pike_com_7f7d405a_733f_4b81_8204_f97483c64f95 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-IVANTIVOICE.pike.com_7f7d405a-733f-4b81-8204-f97483c64f95'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_LIC_GEOEXP_pike_com_23bddf07_c178_4c26_8667_3ae0275a04a2 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-LIC-GEOEXP.pike.com_23bddf07-c178-4c26-8667-3ae0275a04a2'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_LIC_IPSC_pike_com_164c775a_c2a0_4d44_8d9c_62ddae41ad92 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-LIC-IPSC.pike.com_164c775a-c2a0-4d44-8d9c-62ddae41ad92'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_LIC_MCAD_pike_com_ed6efbd7_e974_40c4_85a7_b1998dd23e6a 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-LIC-MCAD.pike.com_ed6efbd7-e974-40c4-85a7-b1998dd23e6a'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_LIC_MILSOFT_pike_com_b23b50be_a80f_42f8_9f11_fe65053fa110 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-LIC-MILSOFT.pike.com_b23b50be-a80f-42f8-9f11-fe65053fa110'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_LIC_RDS_16_pike_com_60a82a94_2ace_4298_91ee_6e9c8ae56e03 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-LIC-RDS-16.pike.com_60a82a94-2ace-4298-91ee-6e9c8ae56e03'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_PAPERCUT_pike_com_ce6ce690_3720_41fd_9b9e_65061e5c456e 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-PAPERCUT.pike.com_ce6ce690-3720-41fd-9b9e-65061e5c456e'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_PAPERCUT19_pike_com_4e67128f_03d1_4314_89e6_be3e581d6538 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-PAPERCUT19.pike.com_4e67128f-03d1-4314-89e6-be3e581d6538'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_PCSES_pike_com_353cde1e_1b87_405e_adc6_7b2dd7a25663 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-PCSES.pike.com_353cde1e-1b87-405e-adc6-7b2dd7a25663'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_PCSSTGES_pike_com_c930f093_0c6d_434a_af0a_fdb34182a76a 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-PCSSTGES.pike.com_c930f093-0c6d-434a-af0a-fdb34182a76a'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_RDSADMIN_pike_com_50cf2c99_cab6_4a6a_b112_76cab3d430d0 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-RDSADMIN.pike.com_50cf2c99-cab6-4a6a-b112-76cab3d430d0'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_RDSCLPROXY01_pike_com_b1988a62_01bb_40cc_9be9_b6188add262c 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-RDSCLPROXY01.pike.com_b1988a62-01bb-40cc-9be9-b6188add262c'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_RDSHOST01_pike_com_6f2caa2e_f660_4076_98c9_a0ef1a98d5f1 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-RDSHOST01.pike.com_6f2caa2e-f660-4076-98c9-a0ef1a98d5f1'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_RDSHOST02_pike_com_800479fb_8828_44d6_866c_1707c4d79d2f 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-RDSHOST02.pike.com_800479fb-8828-44d6-866c-1707c4d79d2f'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_RDSPROXY01_pike_com_b1988a62_01bb_40cc_9be9_b6188add262c 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-RDSPROXY01.pike.com_b1988a62-01bb-40cc-9be9-b6188add262c'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_RPML01_pike_com_fb5c0cdc_c254_42c3_a3a1_245fe4685e86 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-RPML01.pike.com_fb5c0cdc-c254-42c3-a3a1-245fe4685e86'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_RPMLDev_pike_com_170c5238_f383_423c_849e_b95752294c6a 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-RPMLDev.pike.com_170c5238-f383-423c-849e-b95752294c6a'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_SageApp_pike_com_7b1f90e7_e2fe_4225_843a_0ed359fdd401 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-SageApp.pike.com_7b1f90e7-e2fe-4225-843a-0ed359fdd401'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_SHRPTDBDEV_pike_com_1b75df68_745f_4258_87b3_664585667c32 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-SHRPTDBDEV.pike.com_1b75df68-745f-4258-87b3-664585667c32'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_SQL32DEV_pike_com_1753e138_7451_4853_9c6b_5e890e032562 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-SQL32DEV.pike.com_1753e138-7451-4853-9c6b-5e890e032562'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_SQLCLSTAGE_pike_com_0a34cba3_5f9c_49b8_a62b_16ed44aae65f 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-SQLCLSTAGE.pike.com_0a34cba3-5f9c-49b8-a62b-16ed44aae65f'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_SQL_NODE_01_pike_com_45bbff1b_37ee_402f_95de_dd8cbf6289ee 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-SQL-NODE-01.pike.com_45bbff1b-37ee-402f-95de-dd8cbf6289ee'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_SQL_NODE_02_pike_com_6fccda5f_930f_4d58_a629_75a89c821e5e 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-SQL-NODE-02.pike.com_6fccda5f-930f-4d58-a629-75a89c821e5e'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_SQLStorage_pike_com_329d05c9_d1ee_4056_ab33_98862e383d36 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-SQLStorage.pike.com_329d05c9-d1ee-4056-ab33-98862e383d36'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_SQLStorage_329d05c9_d1ee_4056_ab33_98862e383d36 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-SQLStorage_329d05c9-d1ee-4056-ab33-98862e383d36'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_SQLStorDMZ_abb2e6b2_f985_4761_8be8_a60a44bb3e85 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-SQLStorDMZ_abb2e6b2-f985-4761-8be8-a60a44bb3e85'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_SQLSTRMDEV_pike_com_1725f40b_3695_4083_9323_bc2bdf46bbef 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-SQLSTRMDEV.pike.com_1725f40b-3695-4083-9323-bc2bdf46bbef'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_SW_ORIONAPP_pike_com_d0efde49_d8c6_4ccf_9a04_aeae66dd6738 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-SW-ORIONAPP.pike.com_d0efde49-d8c6-4ccf-9a04-aeae66dd6738'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_TFSDEV_pike_com_18457d41_119c_4ff9_bbfa_d105174cbf44 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-TFSDEV.pike.com_18457d41-119c-4ff9-bbfa-d105174cbf44'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_TRACKER_APP_pike_com_af8d10a6_14ad_4f19_8357_680546280e61 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-TRACKER-APP.pike.com_af8d10a6-14ad-4f19-8357-680546280e61'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_UIPSQL01_pike_com_51d8f040_2ffc_44c8_b0dc_ad4883cb46f8 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-UIPSQL01.pike.com_51d8f040-2ffc-44c8-b0dc-ad4883cb46f8'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_UIPSQL02_pike_com_6bf244a4_24fd_4740_9d52_95077f5bfa50 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-UIPSQL02.pike.com_6bf244a4-24fd-4740-9d52-95077f5bfa50'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_UIPSQLCL02_6bf244a4_24fd_4740_9d52_95077f5bfa50 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-UIPSQLCL02_6bf244a4-24fd-4740-9d52-95077f5bfa50'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_VIPAPP16_pike_com_99934584_d893_48c2_a473_033781cba397 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-VIPAPP16.pike.com_99934584-d893-48c2-a473-033781cba397'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_WEBDEV_pike_com_e60f9b64_9c70_4d23_83e3_22f496926eee 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-WEBDEV.pike.com_e60f9b64-9c70-4d23-83e3-22f496926eee'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_WEBDEVSQL_pike_com_c3b99df0_d39b_4cb5_8705_2a6bbf2aad82 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-WEBDEVSQL.pike.com_c3b99df0-d39b-4cb5-8705-2a6bbf2aad82'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_WEBSTG_pike_com_aa556bdc_bf97_46ad_8b10_c86fb81eb045 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-WEBSTG.pike.com_aa556bdc-bf97-46ad-8b10-c86fb81eb045'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DCV_WEBSTGSQL_pike_com_afbf3ebf_d1e5_42e3_92b1_1667edea70e0 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DCV-WEBSTGSQL.pike.com_afbf3ebf-d1e5-42e3-92b1-1667edea70e0'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_DEV_UIPRDS01_TST_pike_com_c8123c05_31e7_493e_ae78_ccc66040a71d 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'DEV-UIPRDS01-TST.pike.com_c8123c05-31e7-493e-ae78-ccc66040a71d'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_itv_lab_clone_pike_com_63335468_d853_405a_9428_aa306987e784 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'itv-lab-clone.pike.com_63335468-d853-405a-9428-aa306987e784'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_itv_lab_term01_63335468_d853_405a_9428_aa306987e784 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'itv-lab-term01_63335468-d853-405a-9428-aa306987e784'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_PBGV_PRTGPRB_fd701c97_642a_4bc9_8d08_1a4f1751aa07 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'PBGV-PRTGPRB_fd701c97-642a-4bc9-8d08-1a4f1751aa07'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_pinv_prtgprb_pike_com_2c4f8850_88af_4868_a583_aaf39e966a4e 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups@2024-10-23' = {
  parent: PatchingSVC
  name: 'pinv-prtgprb.pike.com_2c4f8850-88af-4868-a583-aaf39e966a4e'
  properties: {
    credential: {}
  }
}

resource PatchingSVC_0704ad27_c7ff_4885_92d2_fad89de9b905 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '0704ad27-c7ff-4885-92d2-fad89de9b905'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"9eead3bf-87d7-454a-aa42-6779c5ba9aa8\\":\\"DCV-DMZSQLCL02\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-DMZSQLCL02_9eead3bf-87d7-454a-aa42-6779c5ba9aa8=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'DecSQL2'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'DecSQL2'
    }
  }
}

resource PatchingSVC_0ee7b42b_6ab1_41c9_8326_3c1ab235667a 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '0ee7b42b-6ab1-41c9-8326-3c1ab235667a'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"a3a41660-5202-4884-a34d-d60f0188490d\\":\\"MTAV-WEBSTAGE.pike.com\\",\\"fab1fc6d-46f0-42ef-8c9d-48d821d06603\\":\\"MTAV-CDEWebstg.pike.com\\",\\"1b899e0f-1bc3-415d-a525-96b841b1a3c9\\":\\"DCV-AZSQLPRTG.pike.com\\",\\"975c195e-e983-4972-a452-2a1e77e2c239\\":\\"DCV-PCSRASTG.pike.com\\",\\"845dc39b-f069-483b-99b2-d6972fa290d8\\":\\"DCV-PCSWEB.pike.com\\",\\"e56ddd61-669d-483b-8486-f49dc7f31005\\":\\"MTAV-SHRPTWDEV.pike.com\\",\\"7e85bc76-bbcd-479e-b4a7-1cb562f5f37c\\":\\"DCV-RPSQLDev.pike.com\\",\\"79f25bb6-c340-4878-9bf6-bca69b0cb2f9\\":\\"MTAV-SQLCLSTAGE.pike.com\\",\\"5e665f88-c9ac-4eb2-8e5f-abb17fa8662f\\":\\"MTAV-SSRS05STG.pike.com\\",\\"39dbef43-c058-419f-b53f-7073b39a4b46\\":\\"DCV-SSRSDEV.pike.com\\",\\"87d3f6b7-7f0c-40ca-bdcb-7ef6149b00ab\\":\\"MTAV-CDEWebDev.pike.com\\",\\"d3a8004b-165a-48fc-84a2-8f538632cfe8\\":\\"DC-FLEETWAVEDV.pike.com\\",\\"2c818900-f898-4b28-9695-d40d46a72d3f\\":\\"DCV-TIMBERDEV.pike.com\\",\\"ff4f0bc6-335c-4c04-a5be-55bcd33e79a2\\":\\"MTAV-SHRPTDBDEV.pike.com\\",\\"5734b291-a619-49c8-a1c4-4da93b0d09ac\\":\\"DCV-TFSDEV.pike.com\\",\\"514d441e-5f14-4ded-bc73-e489c0064f71\\":\\"DCV-REMOTEDEV.pike.com\\",\\"10fbce6e-a59c-427a-9e38-3e0f7f29d96a\\":\\"DCV-AZSTGPRTG.pike.com\\",\\"764447c4-99dd-488b-8e53-f233249509b7\\":\\"DCV-ANLYSISDEV.pike.com\\",\\"657c7c75-29e8-4bf7-af5e-cbe7c3c72e1a\\":\\"DCV-REMOTESTAGE.pike.com\\",\\"a69a98e3-a409-4773-a1d7-5f622f39364b\\":\\"DCV-SSRSSTAGE.pike.com\\",\\"da761f82-3821-42c9-b975-550935e69442\\":\\"DCV-SQL32DEV.pike.com\\",\\"171f38a3-be0b-4fdf-8b02-94c1c2c5139e\\":\\"DCV-SQLSTRMDEV.pike.com\\",\\"f16ddc5e-0f5f-42db-a8db-f319457e7344\\":\\"DCV-AZDEVPRTG.pike.com\\",\\"d4518564-0664-4c30-9651-a553a69d3728\\":\\"DCV-BiDev.pike.com\\",\\"3faa5335-d4d5-4f91-b937-ba90c3413f70\\":\\"MTAV-SHRPTDEV.pike.com\\",\\"1f77db02-4c12-4295-a2eb-7a0f53c3a768\\":\\"DCV-STISQLDEV.pike.com\\",\\"870a12ae-e674-498f-a184-07386e3fd017\\":\\"DCV-STIRDEV.pike.com\\",\\"eb740e75-a13d-4d27-9cc7-a5e9cb65764c\\":\\"MTAV-WEBDEV.pike.com\\",\\"cf886460-7c77-420b-b9c9-b6b5a5479413\\":\\"DCV-PCSWEBSTG.pike.com\\",\\"a8e3a8e5-cb88-43b7-83c3-9d7f8b6d0939\\":\\"DCV-PCSSTG.pike.com\\",\\"bdfba7b6-532c-4e03-a630-c16aed4002b4\\":\\"DCV-SSRS05STG.pike.com\\",\\"a9eb176d-306f-493c-9414-8ff0331d6053\\":\\"MTAV-TIMBERDEV.pike.com\\",\\"bd22ae12-a7e3-43ec-9a4b-a513bc897a9d\\":\\"MTAV-SQLSTRMDEV.pike.com\\",\\"b811a299-39cd-4ba2-b4f3-264f6d6c8f10\\":\\"DCV-WEBSTG.pike.com\\",\\"c6424ac2-9cc9-45f8-87eb-0fd79704863c\\":\\"DCV-SQLCLDEV.pike.com\\",\\"21be5d73-32a8-42b2-95cd-d4650781667f\\":\\"DCV-RPMLDev.pike.com\\",\\"cc79081e-6aa9-40ff-b92d-5f1cfa333557\\":\\"MTAV-TFSDEV.pike.com\\",\\"e1a02ef4-d263-4d77-aed0-40a84f9610b9\\":\\"DCV-WEBDEV.pike.com\\",\\"0fec9814-17e6-4bd8-a264-d57d3c8df6c8\\":\\"DCV-DeloitteDEV.pike.com\\",\\"cf887ea9-3c5c-4106-9ce8-a0f76d7f447e\\":\\"DCV-PCSBISTG.pike.com\\",\\"2bdd7ac0-01ac-425c-bf09-3471b0bbc7fb\\":\\"DCV-SQLCLSTAGE.pike.com\\",\\"a6eb5e15-b93a-4870-b6e6-e8d98b5ae32c\\":\\"DCV-SHRPTDBDEV.pike.com\\",\\"6d148dbf-4516-41d6-bb6c-c29662b8256a\\":\\"DCV-DYNCLDEV.pike.com\\",\\"94b4fe0e-2862-45cf-8f11-d5949a4384a0\\":\\"DCV-IBMI-GPDEV.pike.com\\",\\"6c265f44-4cf8-4fd5-b567-7a3502bbbbe4\\":\\"MTAV-XEN32STG.pike.com\\",\\"8fae8f8c-37da-49a5-9fdd-d796badf19fc\\":\\"DCV-PKWEBSERDEV.pike.com\\",\\"14996e38-01a5-4146-91fc-249de42e8183\\":\\"DCV-IBMI-SQLDEV.pike.com\\",\\"fc2f1107-a4ce-4e1c-80cf-c3a7e7ce7d99\\":\\"MTAV-CDESTG.pike.com\\",\\"a0dbac61-8810-4ebc-9e6e-d63b80d2ee44\\":\\"DCV-FINCLSTAGE.pike.com\\",\\"eee1ecd8-1cee-4cd1-b66b-e832e414a3da\\":\\"DCV-FINCLDEV.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'MTAV-WEBSTAGE.pike.com_a3a41660-5202-4884-a34d-d60f0188490d=Windows;MTAV-CDEWebstg.pike.com_fab1fc6d-46f0-42ef-8c9d-48d821d06603=Windows;DCV-AZSQLPRTG.pike.com_1b899e0f-1bc3-415d-a525-96b841b1a3c9=Windows;DCV-PCSRASTG.pike.com_975c195e-e983-4972-a452-2a1e77e2c239=Windows;DCV-PCSWEB.pike.com_845dc39b-f069-483b-99b2-d6972fa290d8=Windows;MTAV-SHRPTWDEV.pike.com_e56ddd61-669d-483b-8486-f49dc7f31005=Windows;DCV-RPSQLDev.pike.com_7e85bc76-bbcd-479e-b4a7-1cb562f5f37c=Windows;MTAV-SQLCLSTAGE.pike.com_79f25bb6-c340-4878-9bf6-bca69b0cb2f9=Windows;MTAV-SSRS05STG.pike.com_5e665f88-c9ac-4eb2-8e5f-abb17fa8662f=Windows;DCV-SSRSDEV.pike.com_39dbef43-c058-419f-b53f-7073b39a4b46=Windows;MTAV-CDEWebDev.pike.com_87d3f6b7-7f0c-40ca-bdcb-7ef6149b00ab=Windows;DC-FLEETWAVEDV.pike.com_d3a8004b-165a-48fc-84a2-8f538632cfe8=Windows;DCV-TIMBERDEV.pike.com_2c818900-f898-4b28-9695-d40d46a72d3f=Windows;MTAV-SHRPTDBDEV.pike.com_ff4f0bc6-335c-4c04-a5be-55bcd33e79a2=Windows;DCV-TFSDEV.pike.com_5734b291-a619-49c8-a1c4-4da93b0d09ac=Windows;DCV-REMOTEDEV.pike.com_514d441e-5f14-4ded-bc73-e489c0064f71=Windows;DCV-AZSTGPRTG.pike.com_10fbce6e-a59c-427a-9e38-3e0f7f29d96a=Windows;DCV-ANLYSISDEV.pike.com_764447c4-99dd-488b-8e53-f233249509b7=Windows;DCV-REMOTESTAGE.pike.com_657c7c75-29e8-4bf7-af5e-cbe7c3c72e1a=Windows;DCV-SSRSSTAGE.pike.com_a69a98e3-a409-4773-a1d7-5f622f39364b=Windows;DCV-SQL32DEV.pike.com_da761f82-3821-42c9-b975-550935e69442=Windows;DCV-SQLSTRMDEV.pike.com_171f38a3-be0b-4fdf-8b02-94c1c2c5139e=Windows;DCV-AZDEVPRTG.pike.com_f16ddc5e-0f5f-42db-a8db-f319457e7344=Windows;DCV-BiDev.pike.com_d4518564-0664-4c30-9651-a553a69d3728=Windows;MTAV-SHRPTDEV.pike.com_3faa5335-d4d5-4f91-b937-ba90c3413f70=Windows;DCV-STISQLDEV.pike.com_1f77db02-4c12-4295-a2eb-7a0f53c3a768=Windows;DCV-STIRDEV.pike.com_870a12ae-e674-498f-a184-07386e3fd017=Windows;MTAV-WEBDEV.pike.com_eb740e75-a13d-4d27-9cc7-a5e9cb65764c=Windows;DCV-PCSWEBSTG.pike.com_cf886460-7c77-420b-b9c9-b6b5a5479413=Windows;DCV-PCSSTG.pike.com_a8e3a8e5-cb88-43b7-83c3-9d7f8b6d0939=Windows;DCV-SSRS05STG.pike.com_bdfba7b6-532c-4e03-a630-c16aed4002b4=Windows;MTAV-TIMBERDEV.pike.com_a9eb176d-306f-493c-9414-8ff0331d6053=Windows;MTAV-SQLSTRMDEV.pike.com_bd22ae12-a7e3-43ec-9a4b-a513bc897a9d=Windows;DCV-WEBSTG.pike.com_b811a299-39cd-4ba2-b4f3-264f6d6c8f10=Windows;DCV-SQLCLDEV.pike.com_c6424ac2-9cc9-45f8-87eb-0fd79704863c=Windows;DCV-RPMLDev.pike.com_21be5d73-32a8-42b2-95cd-d4650781667f=Windows;MTAV-TFSDEV.pike.com_cc79081e-6aa9-40ff-b92d-5f1cfa333557=Windows;DCV-WEBDEV.pike.com_e1a02ef4-d263-4d77-aed0-40a84f9610b9=Windows;DCV-DeloitteDEV.pike.com_0fec9814-17e6-4bd8-a264-d57d3c8df6c8=Windows;DCV-PCSBISTG.pike.com_cf887ea9-3c5c-4106-9ce8-a0f76d7f447e=Windows;DCV-SQLCLSTAGE.pike.com_2bdd7ac0-01ac-425c-bf09-3471b0bbc7fb=Windows;DCV-SHRPTDBDEV.pike.com_a6eb5e15-b93a-4870-b6e6-e8d98b5ae32c=Windows;DCV-DYNCLDEV.pike.com_6d148dbf-4516-41d6-bb6c-c29662b8256a=Windows;DCV-IBMI-GPDEV.pike.com_94b4fe0e-2862-45cf-8f11-d5949a4384a0=Windows;MTAV-XEN32STG.pike.com_6c265f44-4cf8-4fd5-b567-7a3502bbbbe4=Windows;DCV-PKWEBSERDEV.pike.com_8fae8f8c-37da-49a5-9fdd-d796badf19fc=Windows;DCV-IBMI-SQLDEV.pike.com_14996e38-01a5-4146-91fc-249de42e8183=Windows;MTAV-CDESTG.pike.com_fc2f1107-a4ce-4e1c-80cf-c3a7e7ce7d99=Windows;DCV-FINCLSTAGE.pike.com_a0dbac61-8810-4ebc-9e6e-d63b80d2ee44=Windows;DCV-FINCLDEV.pike.com_eee1ecd8-1cee-4cd1-b66b-e832e414a3da=Windows'
      Duration: '03:40:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'July dev 2018'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'July dev 2018'
    }
  }
}

resource PatchingSVC_130dbfac_e01c_4446_9ba3_93dfd9bd3b90 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '130dbfac-e01c-4446-9ba3-93dfd9bd3b90'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"993be743-44dd-47c0-b989-69b25ea80144\\":\\"DCV-DNSDMZ1\\",\\"45bbff1b-37ee-402f-95de-dd8cbf6289ee\\":\\"DCV-DMZSQLCL01.pikedmz.local\\",\\"db36b5e4-c24d-4763-9493-42f5e911920e\\":\\"DCV-DMZWEB1601\\",\\"f9e5521d-be96-4413-a9b5-f9012a7ec770\\":\\"DCV-DMZMYSQL\\",\\"1b604113-cb81-4a36-9ea7-3ae253f821ac\\":\\"DCV-DMZSQL\\",\\"8207fcfa-f10a-4969-a170-09ea18c572ef\\":\\"DCV-VALIDATION\\",\\"b4902c47-2df6-4c83-921d-5095f2e9d451\\":\\"DCV-DMZWEBAPP01\\",\\"d8b66986-0e98-47a0-b395-a0376428a72d\\":\\"DCV-DMZWEBAPP03\\",\\"6ed27472-b4e1-4784-8237-65e75b7e072e\\":\\"DCV-KIWI\\",\\"2b6ea6c2-55c3-471f-b7a8-d87d488a4782\\":\\"DCV-DMZWEBAPP02\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-DNSDMZ1_993be743-44dd-47c0-b989-69b25ea80144=Windows;DCV-DMZSQLCL01.pikedmz.local_45bbff1b-37ee-402f-95de-dd8cbf6289ee=Windows;DCV-DMZWEB1601_db36b5e4-c24d-4763-9493-42f5e911920e=Windows;DCV-DMZMYSQL_f9e5521d-be96-4413-a9b5-f9012a7ec770=Windows;DCV-DMZSQL_1b604113-cb81-4a36-9ea7-3ae253f821ac=Windows;DCV-VALIDATION_8207fcfa-f10a-4969-a170-09ea18c572ef=Windows;DCV-DMZWEBAPP01_b4902c47-2df6-4c83-921d-5095f2e9d451=Windows;DCV-DMZWEBAPP03_d8b66986-0e98-47a0-b395-a0376428a72d=Windows;DCV-KIWI_6ed27472-b4e1-4784-8237-65e75b7e072e=Windows;DCV-DMZWEBAPP02_2b6ea6c2-55c3-471f-b7a8-d87d488a4782=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'OctDMZ2'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'OctDMZ2'
    }
  }
}

resource PatchingSVC_134ddd5b_f1ee_4607_8e93_a635fc7f64d3 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '134ddd5b-f1ee-4607-8e93-a635fc7f64d3'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"b25d36dc-69ab-4edf-a0ef-62403b43bcb2\\":\\"DCV-VIEWSEC02\\",\\"e2330337-ec6d-4de2-b75b-2ac83e1ad560\\":\\"DCV-VIEWSEC01\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-VIEWSEC02_b25d36dc-69ab-4edf-a0ef-62403b43bcb2=Windows;DCV-VIEWSEC01_e2330337-ec6d-4de2-b75b-2ac83e1ad560=Windows'
      Duration: '05:20:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'ViewSec'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'ViewSec'
    }
  }
}

resource PatchingSVC_1f8e60ee_2736_440a_8545_17cff3ee3976 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '1f8e60ee-2736-440a-8545-17cff3ee3976'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"f9e5521d-be96-4413-a9b5-f9012a7ec770\\":\\"DCV-DMZMYSQL\\",\\"1b604113-cb81-4a36-9ea7-3ae253f821ac\\":\\"DCV-DMZSQL\\",\\"d8b66986-0e98-47a0-b395-a0376428a72d\\":\\"DCV-DMZWEBAPP03\\",\\"9f915210-24c3-415b-b4e8-9cbccb82550c\\":\\"DCV-ADFSPROXY02\\",\\"993be743-44dd-47c0-b989-69b25ea80144\\":\\"DCV-DNSDMZ1\\",\\"db36b5e4-c24d-4763-9493-42f5e911920e\\":\\"DCV-DMZWEB1601\\",\\"6ed27472-b4e1-4784-8237-65e75b7e072e\\":\\"DCV-KIWI\\",\\"2b6ea6c2-55c3-471f-b7a8-d87d488a4782\\":\\"DCV-DMZWEBAPP02\\",\\"8207fcfa-f10a-4969-a170-09ea18c572ef\\":\\"DCV-VALIDATION\\",\\"3476b79c-4f0d-4964-ba62-0f2095910cd9\\":\\"DCV-ADFSPROXY01\\",\\"b4902c47-2df6-4c83-921d-5095f2e9d451\\":\\"DCV-DMZWEBAPP01\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-DMZMYSQL_f9e5521d-be96-4413-a9b5-f9012a7ec770=Windows;DCV-DMZSQL_1b604113-cb81-4a36-9ea7-3ae253f821ac=Windows;DCV-DMZWEBAPP03_d8b66986-0e98-47a0-b395-a0376428a72d=Windows;DCV-ADFSPROXY02_9f915210-24c3-415b-b4e8-9cbccb82550c=Windows;DCV-DNSDMZ1_993be743-44dd-47c0-b989-69b25ea80144=Windows;DCV-DMZWEB1601_db36b5e4-c24d-4763-9493-42f5e911920e=Windows;DCV-KIWI_6ed27472-b4e1-4784-8237-65e75b7e072e=Windows;DCV-DMZWEBAPP02_2b6ea6c2-55c3-471f-b7a8-d87d488a4782=Windows;DCV-VALIDATION_8207fcfa-f10a-4969-a170-09ea18c572ef=Windows;DCV-ADFSPROXY01_3476b79c-4f0d-4964-ba62-0f2095910cd9=Windows;DCV-DMZWEBAPP01_b4902c47-2df6-4c83-921d-5095f2e9d451=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'OctDMZ'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'OctDMZ'
    }
  }
}

resource PatchingSVC_2473b589_3330_4e27_8e00_3521ba15d3c8 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '2473b589-3330-4e27-8e00-3521ba15d3c8'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"10fbce6e-a59c-427a-9e38-3e0f7f29d96a\\":\\"DCV-AZSTGPRTG.pike.com\\",\\"1b604113-cb81-4a36-9ea7-3ae253f821ac\\":\\"DCV-DMZSQL\\",\\"1b899e0f-1bc3-415d-a525-96b841b1a3c9\\":\\"DCV-AZSQLPRTG.pike.com\\",\\"f9e5521d-be96-4413-a9b5-f9012a7ec770\\":\\"DCV-DMZMYSQL\\",\\"f16ddc5e-0f5f-42db-a8db-f319457e7344\\":\\"DCV-AZDEVPRTG.pike.com\\",\\"561c19c4-3950-42ed-992f-3ca17f2bf3f9\\":\\"DC-FLEETWAVE.pike.com\\",\\"9c7f6a74-fe49-4e9a-b57f-136aa2346a37\\":\\"DC-DMZWEB\\",\\"791675eb-a27e-4324-97c7-4b81f0b149f7\\":\\"DCV-Webfile01\\",\\"5dc96078-253a-4187-a592-a9a715d129fe\\":\\"DCV-AZURECONF01.pike.com\\",\\"6add3b5e-951c-45a9-b9a8-2807a49a0c45\\":\\"DCV-DMZWEB01\\",\\"070d8dc8-0583-49e4-815f-7ab33e62df1d\\":\\"DCV-AZPRTGPRB.pike.com\\",\\"d759d2c0-0a47-429e-b869-4ebd1b3e1516\\":\\"DCV-DMZSQLCL01\\",\\"db36b5e4-c24d-4763-9493-42f5e911920e\\":\\"DCV-DMZWEB1601\\",\\"9ae90d5c-cd40-45df-bd85-6aa663395013\\":\\"DCV-DMZDC01.pikedmz.local\\",\\"3476b79c-4f0d-4964-ba62-0f2095910cd9\\":\\"DCV-ADFSPROXY01\\",\\"d7f51953-93c1-464c-9199-26d0737de468\\":\\"DCV-AZDMZPRTG\\",\\"e9b82451-9984-421b-8e1b-0622ccc5d19c\\":\\"MTAV-REMOTE\\",\\"b4902c47-2df6-4c83-921d-5095f2e9d451\\":\\"DCV-DMZWEBAPP01\\",\\"ce0c6ee9-b63e-42b5-9032-c788b21e567a\\":\\"DCV-SQLCL01.pike.com\\",\\"6ed27472-b4e1-4784-8237-65e75b7e072e\\":\\"DCV-KIWI\\",\\"e6af019f-9234-4032-bcd7-2fe25dc2b937\\":\\"DCV-AZUREPROC02.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-AZSTGPRTG.pike.com_10fbce6e-a59c-427a-9e38-3e0f7f29d96a=Windows;DCV-DMZSQL_1b604113-cb81-4a36-9ea7-3ae253f821ac=Windows;DCV-AZSQLPRTG.pike.com_1b899e0f-1bc3-415d-a525-96b841b1a3c9=Windows;DCV-DMZMYSQL_f9e5521d-be96-4413-a9b5-f9012a7ec770=Windows;DCV-AZDEVPRTG.pike.com_f16ddc5e-0f5f-42db-a8db-f319457e7344=Windows;DC-FLEETWAVE.pike.com_561c19c4-3950-42ed-992f-3ca17f2bf3f9=Windows;DC-DMZWEB_9c7f6a74-fe49-4e9a-b57f-136aa2346a37=Windows;DCV-Webfile01_791675eb-a27e-4324-97c7-4b81f0b149f7=Windows;DCV-AZURECONF01.pike.com_5dc96078-253a-4187-a592-a9a715d129fe=Windows;DCV-DMZWEB01_6add3b5e-951c-45a9-b9a8-2807a49a0c45=Windows;DCV-AZPRTGPRB.pike.com_070d8dc8-0583-49e4-815f-7ab33e62df1d=Windows;DCV-DMZSQLCL01_d759d2c0-0a47-429e-b869-4ebd1b3e1516=Windows;DCV-DMZWEB1601_db36b5e4-c24d-4763-9493-42f5e911920e=Windows;DCV-DMZDC01.pikedmz.local_9ae90d5c-cd40-45df-bd85-6aa663395013=Windows;DCV-ADFSPROXY01_3476b79c-4f0d-4964-ba62-0f2095910cd9=Windows;DCV-AZDMZPRTG_d7f51953-93c1-464c-9199-26d0737de468=Windows;MTAV-REMOTE_e9b82451-9984-421b-8e1b-0622ccc5d19c=Windows;DCV-DMZWEBAPP01_b4902c47-2df6-4c83-921d-5095f2e9d451=Windows;DCV-SQLCL01.pike.com_ce0c6ee9-b63e-42b5-9032-c788b21e567a=Windows;DCV-KIWI_6ed27472-b4e1-4784-8237-65e75b7e072e=Windows;DCV-AZUREPROC02.pike.com_e6af019f-9234-4032-bcd7-2fe25dc2b937=Windows'
      Duration: '03:20:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'MarchProd01'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'MarchProd01'
    }
  }
}

resource PatchingSVC_3671f482_c4b9_40a6_bac0_90585f5dd83d 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '3671f482-c4b9-40a6-bac0-90585f5dd83d'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"14ebfb4f-ecbd-46e5-b933-970b7d77c438\\":\\"DCV-DMZAPPDEV\\",\\"5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713\\":\\"DCV-DMZWEBAPPDEV\\",\\"ce0480cb-e3ae-49e5-9583-a12b2f73e530\\":\\"MTAV-REMOTESTG\\",\\"5df50052-8ee4-425b-b44d-fdb2ede7f09a\\":\\"DCV-VALIDATESTG\\",\\"4e2e0b0c-0d8d-4cae-a153-ccab6d6dd350\\":\\"MTAV-REMOTEDEV\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-DMZAPPDEV_14ebfb4f-ecbd-46e5-b933-970b7d77c438=Windows;DCV-DMZWEBAPPDEV_5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713=Windows;MTAV-REMOTESTG_ce0480cb-e3ae-49e5-9583-a12b2f73e530=Windows;DCV-VALIDATESTG_5df50052-8ee4-425b-b44d-fdb2ede7f09a=Windows;MTAV-REMOTEDEV_4e2e0b0c-0d8d-4cae-a153-ccab6d6dd350=Windows'
      Duration: '05:20:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'DMZ DEV STG'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'DMZ DEV STG'
    }
  }
}

resource PatchingSVC_3731a30e_b872_4245_b58c_006a1ec66e71 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '3731a30e-b872-4245-b58c-006a1ec66e71'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"14ebfb4f-ecbd-46e5-b933-970b7d77c438\\":\\"DCV-DMZAPPDEV\\",\\"d7f51953-93c1-464c-9199-26d0737de468\\":\\"DCV-AZDMZPRTG\\",\\"399e44e2-54f7-4ae3-8f3c-94858da7414d\\":\\"DCV-DMZSQLDEV\\",\\"5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713\\":\\"DCV-DMZWEBAPPDEV\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-DMZAPPDEV_14ebfb4f-ecbd-46e5-b933-970b7d77c438=Windows;DCV-AZDMZPRTG_d7f51953-93c1-464c-9199-26d0737de468=Windows;DCV-DMZSQLDEV_399e44e2-54f7-4ae3-8f3c-94858da7414d=Windows;DCV-DMZWEBAPPDEV_5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713=Windows'
      Duration: '02:20:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'DevStage 2018'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'DevStage 2018'
    }
  }
}

resource PatchingSVC_42827689_3c83_4ed4_b75c_04c9c2ef1357 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '42827689-3c83-4ed4-b75c-04c9c2ef1357'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"aeba9495-4b19-48e9-94fd-5759fbf1885d\\":\\"DCV-Carousel.pike.com\\",\\"40cea4eb-5378-4d8f-b202-c0b8583f36f0\\":\\"DCV-WSUS.pike.com\\",\\"7e43dae4-4fc2-4bc8-be3f-17d1950f26fe\\":\\"DCV-PRINT01.pike.com\\",\\"6b3860d2-405b-44b7-aa48-99c123289a9d\\":\\"DCV-VMRECOVERY.pike.com\\",\\"ce6ce690-3720-41fd-9b9e-65061e5c456e\\":\\"DCV-PAPERCUT.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-Carousel.pike.com_aeba9495-4b19-48e9-94fd-5759fbf1885d=Windows;DCV-WSUS.pike.com_40cea4eb-5378-4d8f-b202-c0b8583f36f0=Windows;DCV-PRINT01.pike.com_7e43dae4-4fc2-4bc8-be3f-17d1950f26fe=Windows;DCV-VMRECOVERY.pike.com_6b3860d2-405b-44b7-aa48-99c123289a9d=Windows;DCV-PAPERCUT.pike.com_ce6ce690-3720-41fd-9b9e-65061e5c456e=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'MarchRound2'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'MarchRound2'
    }
  }
}

resource PatchingSVC_436f53a3_f7a5_4c6f_9e82_7717c0299310 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '436f53a3-f7a5-4c6f-9e82-7717c0299310'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"e6d75d17-2b4d-4173-be2f-8093a0446208\\":\\"DCV-FLEETWEBDEV.pike.com\\",\\"3476b79c-4f0d-4964-ba62-0f2095910cd9\\":\\"DCV-ADFSPROXY01\\",\\"6ed27472-b4e1-4784-8237-65e75b7e072e\\":\\"DCV-KIWI\\",\\"e9b82451-9984-421b-8e1b-0622ccc5d19c\\":\\"MTAV-REMOTE\\",\\"d759d2c0-0a47-429e-b869-4ebd1b3e1516\\":\\"DCV-DMZSQLCL01\\",\\"993be743-44dd-47c0-b989-69b25ea80144\\":\\"DCV-DNSDMZ1\\",\\"6add3b5e-951c-45a9-b9a8-2807a49a0c45\\":\\"DCV-DMZWEB01\\",\\"db36b5e4-c24d-4763-9493-42f5e911920e\\":\\"DCV-DMZWEB1601\\",\\"52c4d737-02d8-4c6c-b211-b304335967a6\\":\\"MTAV-DUKEPORTAL\\",\\"b4902c47-2df6-4c83-921d-5095f2e9d451\\":\\"DCV-DMZWEBAPP01\\",\\"1b604113-cb81-4a36-9ea7-3ae253f821ac\\":\\"DCV-DMZSQL\\",\\"8207fcfa-f10a-4969-a170-09ea18c572ef\\":\\"DCV-VALIDATION\\",\\"9ae90d5c-cd40-45df-bd85-6aa663395013\\":\\"DCV-DMZDC01.pikedmz.local\\",\\"18768c5a-69a0-43bf-97d9-04137bda4139\\":\\"DCV-FleetwaveD.pike.com\\",\\"6f12d8c2-e677-450a-8c59-654b9efd3c3b\\":\\"DCV-DMZWEB02\\",\\"7ddbed01-f04d-4b27-bc3d-f501a5730a9e\\":\\"MTAV-REMOTE2\\",\\"d7f51953-93c1-464c-9199-26d0737de468\\":\\"DCV-AZDMZPRTG\\",\\"2b6ea6c2-55c3-471f-b7a8-d87d488a4782\\":\\"DCV-DMZWEBAPP02\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-FLEETWEBDEV.pike.com_e6d75d17-2b4d-4173-be2f-8093a0446208=Windows;DCV-ADFSPROXY01_3476b79c-4f0d-4964-ba62-0f2095910cd9=Windows;DCV-KIWI_6ed27472-b4e1-4784-8237-65e75b7e072e=Windows;MTAV-REMOTE_e9b82451-9984-421b-8e1b-0622ccc5d19c=Windows;DCV-DMZSQLCL01_d759d2c0-0a47-429e-b869-4ebd1b3e1516=Windows;DCV-DNSDMZ1_993be743-44dd-47c0-b989-69b25ea80144=Windows;DCV-DMZWEB01_6add3b5e-951c-45a9-b9a8-2807a49a0c45=Windows;DCV-DMZWEB1601_db36b5e4-c24d-4763-9493-42f5e911920e=Windows;MTAV-DUKEPORTAL_52c4d737-02d8-4c6c-b211-b304335967a6=Windows;DCV-DMZWEBAPP01_b4902c47-2df6-4c83-921d-5095f2e9d451=Windows;DCV-DMZSQL_1b604113-cb81-4a36-9ea7-3ae253f821ac=Windows;DCV-VALIDATION_8207fcfa-f10a-4969-a170-09ea18c572ef=Windows;DCV-DMZDC01.pikedmz.local_9ae90d5c-cd40-45df-bd85-6aa663395013=Windows;DCV-FleetwaveD.pike.com_18768c5a-69a0-43bf-97d9-04137bda4139=Windows;DCV-DMZWEB02_6f12d8c2-e677-450a-8c59-654b9efd3c3b=Windows;MTAV-REMOTE2_7ddbed01-f04d-4b27-bc3d-f501a5730a9e=Windows;DCV-AZDMZPRTG_d7f51953-93c1-464c-9199-26d0737de468=Windows;DCV-DMZWEBAPP02_2b6ea6c2-55c3-471f-b7a8-d87d488a4782=Windows'
      Duration: '05:20:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'Feb2018rd1'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Feb2018rd1'
    }
  }
}

resource PatchingSVC_4c8dfa6e_8669_491a_9d8f_bc6a2456144c 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '4c8dfa6e-8669-491a-9d8f-bc6a2456144c'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"bd22ae12-a7e3-43ec-9a4b-a513bc897a9d\\":\\"MTAV-SQLSTRMDEV.pike.com\\",\\"d3a8004b-165a-48fc-84a2-8f538632cfe8\\":\\"DC-FLEETWAVEDV.pike.com\\",\\"14996e38-01a5-4146-91fc-249de42e8183\\":\\"DCV-IBMI-SQLDEV.pike.com\\",\\"e56ddd61-669d-483b-8486-f49dc7f31005\\":\\"MTAV-SHRPTWDEV.pike.com\\",\\"ff4f0bc6-335c-4c04-a5be-55bcd33e79a2\\":\\"MTAV-SHRPTDBDEV.pike.com\\",\\"e9069214-9b1d-4838-b4fd-55dd58261a80\\":\\"MTAV-GP10TEST.pike.com\\",\\"3faa5335-d4d5-4f91-b937-ba90c3413f70\\":\\"MTAV-SHRPTDEV.pike.com\\",\\"94b4fe0e-2862-45cf-8f11-d5949a4384a0\\":\\"DCV-IBMI-GPDEV.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'MTAV-SQLSTRMDEV.pike.com_bd22ae12-a7e3-43ec-9a4b-a513bc897a9d=Windows;DC-FLEETWAVEDV.pike.com_d3a8004b-165a-48fc-84a2-8f538632cfe8=Windows;DCV-IBMI-SQLDEV.pike.com_14996e38-01a5-4146-91fc-249de42e8183=Windows;MTAV-SHRPTWDEV.pike.com_e56ddd61-669d-483b-8486-f49dc7f31005=Windows;MTAV-SHRPTDBDEV.pike.com_ff4f0bc6-335c-4c04-a5be-55bcd33e79a2=Windows;MTAV-GP10TEST.pike.com_e9069214-9b1d-4838-b4fd-55dd58261a80=Windows;MTAV-SHRPTDEV.pike.com_3faa5335-d4d5-4f91-b937-ba90c3413f70=Windows;DCV-IBMI-GPDEV.pike.com_94b4fe0e-2862-45cf-8f11-d5949a4384a0=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'May dev 2'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'May dev 2'
    }
  }
}

resource PatchingSVC_52464b2f_5ff7_4d4e_9254_1d9c1ac15503 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '52464b2f-5ff7-4d4e-9254-1d9c1ac15503'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"54b0c64e-c3a7-4608-a1b2-18f81783caca\\":\\"ASR-PROCESS1\\",\\"04e58f17-2de1-4a12-bccd-640ca6ca376c\\":\\"ASR-PROCESS2\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'ASR-PROCESS1_54b0c64e-c3a7-4608-a1b2-18f81783caca=Windows;ASR-PROCESS2_04e58f17-2de1-4a12-bccd-640ca6ca376c=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'azuv'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'azuv'
    }
  }
}

resource PatchingSVC_57e38472_1d7f_489f_a21d_032543419e50 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '57e38472-1d7f-489f-a21d-032543419e50'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"9eead3bf-87d7-454a-aa42-6779c5ba9aa8\\":\\"DCV-DMZSQLCL02\\",\\"72617fc7-f5af-4845-a037-d0319cfa42a9\\":\\"dcv-dmzdc02.pikedmz.local\\",\\"9f915210-24c3-415b-b4e8-9cbccb82550c\\":\\"DCV-ADFSPROXY02\\",\\"2b6ea6c2-55c3-471f-b7a8-d87d488a4782\\":\\"DCV-DMZWEBAPP02\\",\\"6f12d8c2-e677-450a-8c59-654b9efd3c3b\\":\\"DCV-DMZWEB02\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-DMZSQLCL02_9eead3bf-87d7-454a-aa42-6779c5ba9aa8=Windows;dcv-dmzdc02.pikedmz.local_72617fc7-f5af-4845-a037-d0319cfa42a9=Windows;DCV-ADFSPROXY02_9f915210-24c3-415b-b4e8-9cbccb82550c=Windows;DCV-DMZWEBAPP02_2b6ea6c2-55c3-471f-b7a8-d87d488a4782=Windows;DCV-DMZWEB02_6f12d8c2-e677-450a-8c59-654b9efd3c3b=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'April Prod 2'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'April Prod 2'
    }
  }
}

resource PatchingSVC_5c9dc43b_80ca_4ee9_8234_fa5b594159f3 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '5c9dc43b-80ca-4ee9-8234-fa5b594159f3'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"4c9000e6-d2d1-41a6-8ed5-9de891afad1f\\":\\"DCV-PikeStorm01\\",\\"661be8e8-d20b-413d-b143-c5d11855ec45\\":\\"DCV-PikeStorm02\\",\\"65a07613-e0a3-4a44-b0f5-0a9a82201183\\":\\"DCV-PikeStorm03\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-PikeStorm01_4c9000e6-d2d1-41a6-8ed5-9de891afad1f=Windows;DCV-PikeStorm02_661be8e8-d20b-413d-b143-c5d11855ec45=Windows;DCV-PikeStorm03_65a07613-e0a3-4a44-b0f5-0a9a82201183=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'Perimeter '
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Perimeter'
    }
  }
}

resource PatchingSVC_5db4a2ef_cc34_47f8_a524_6458a57cf4c2 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '5db4a2ef-cc34-47f8-a524-6458a57cf4c2'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"56d1279c-2e49-4529-820f-981b1466fdef\\":\\"DCV-RPBOT01.pike.com\\",\\"ace12f68-d5a2-42a5-b81f-07866397cdc2\\":\\"DCV-RPSQL02.pike.com\\",\\"7d5288fb-3a54-43d7-96bb-cff4f2fec4a7\\":\\"DCV-RPML01.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-RPBOT01.pike.com_56d1279c-2e49-4529-820f-981b1466fdef=Windows;DCV-RPSQL02.pike.com_ace12f68-d5a2-42a5-b81f-07866397cdc2=Windows;DCV-RPML01.pike.com_7d5288fb-3a54-43d7-96bb-cff4f2fec4a7=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'RPL'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'RPL'
    }
  }
}

resource PatchingSVC_5e152adf_739d_4ca5_a3ce_13d66d9543df 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '5e152adf-739d-4ca5-a3ce-13d66d9543df'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"9ae90d5c-cd40-45df-bd85-6aa663395013\\":\\"DCV-DMZDC01.pikedmz.local\\",\\"d8b66986-0e98-47a0-b395-a0376428a72d\\":\\"DCV-DMZWEBAPP03\\",\\"3476b79c-4f0d-4964-ba62-0f2095910cd9\\":\\"DCV-ADFSPROXY01\\",\\"d759d2c0-0a47-429e-b869-4ebd1b3e1516\\":\\"DCV-DMZSQLCL01\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-DMZDC01.pikedmz.local_9ae90d5c-cd40-45df-bd85-6aa663395013=Windows;DCV-DMZWEBAPP03_d8b66986-0e98-47a0-b395-a0376428a72d=Windows;DCV-ADFSPROXY01_3476b79c-4f0d-4964-ba62-0f2095910cd9=Windows;DCV-DMZSQLCL01_d759d2c0-0a47-429e-b869-4ebd1b3e1516=Windows'
      Duration: '05:20:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'Jan Prod DMZ 01'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Jan Prod DMZ 01'
    }
  }
}

resource PatchingSVC_6110f5bf_289d_46e0_a81e_25d0a9c1cfc2 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '6110f5bf-289d-46e0-a81e-25d0a9c1cfc2'
  properties: {
    parameters: {
      ComputerIdList: 'AZUV-DC01.pike.com_c282ad39-f97c-4482-acdd-22e493675ced=Windows;DCV-STMLW.pike.com_ffb40f53-f7a7-4e77-a983-4b53966bc19b=Windows;ADDV-DC01.pike.com_90813989-d8ff-4cef-99b2-a9ea72185762=Windows;ATLV-DC01.pike.com_3c61a22b-dbd8-4078-82c1-76a1e8018616=Windows;AUSTV-DC01.pike.com_271cfd98-aed5-466b-a1f8-6a65ff2b3718=Windows;CINV-DC01.pike.com_827dec24-e626-4fb5-8f34-3a0245aa6fda=Windows;CLEV-DC01.pike.com_0cd8c9ae-ed63-42d5-b18b-6bbccf71d2f7=Windows;CLVV-DC01.pike.com_80f290cb-793a-41d8-b907-ee3679e93a4e=Windows;COLV-DC01.pike.com_f30a7c81-0abb-40d3-ba7a-70ec23e10cbb=Windows;DCV-DC01.pike.com_3d611ad8-2d45-42ca-b76e-f6928c3e9e35=Windows;DENV-DC01.pike.com_7c08f27d-f83d-4286-8d39-9a2c06a62ba8=Windows;EXTV-DC01.pike.com_68fbf63d-ee74-452d-a148-a4f6eddef2ab=Windows;FTLV-DC01.pike.com_01b8573f-c240-424a-a26c-663f4ee6b389=Windows;GLEV-DC01.pike.com_e21a9054-3c37-47d4-9f5f-35251f1b92c9=Windows;LITV-DC01.pike.com_39f6d062-7307-421a-a428-5dc91f41c6fc=Windows;LOLV-DC01.pike.com_e9876eb2-07f5-4f94-a3bc-76390b684366=Windows;LONV-DC01.pike.com_ec36605a-de3e-43c2-9047-7bd956367332=Windows;LOUV-DC01.pike.com_8949b0ad-6222-408b-b0d7-1c4e0fda33db=Windows;MANV-DC01.pike.com_7eec7ddc-0fae-47c4-a10c-5b1aff53e7f3=Windows;MGAV-DC01.pike.com_3a4fad9f-0c9c-4c39-a08c-343cc974e75e=Windows;MTA-HYPER01.pike.com_ca344314-37a6-4538-ba2f-0eb0742e32d9=Windows;MTAV-DC01.pike.com_55929005-3932-484a-8fb0-dd44abc83d98=Windows;NASV-DC01.pike.com_fb6ff62b-6399-4d5e-b340-cb305c6cc0c6=Windows;PBGV-DC01.pike.com_8ab6b221-09af-4ade-bb0b-f881b87553bb=Windows;PHXV-DC01.pike.com_16b3d9a5-c514-41b0-b0c3-e7d29f48695b=Windows;PINV-DC01.pike.com_f5dd1d6d-4eef-4502-8bfa-402cb367c9b9=Windows;ROAV-DC01.pike.com_50cf61e8-9ac5-4bcf-96b5-1fec8ebc9786=Windows;SHRV-DC01.pike.com_c535f735-b4bc-4882-89a2-2f8bfbd90c85=Windows;UPLV-DC01.pike.com_e088db49-387b-4ab1-b23e-0ec08b136768=Windows'
      Duration: '06:00:00'
      GroupNameToIdMap: '"{\\"AZUV-DC01.pike.com_c282ad39-f97c-4482-acdd-22e493675ced\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/AZUV-DC01\\",\\"DCV-STMLW.pike.com_ffb40f53-f7a7-4e77-a983-4b53966bc19b\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-STMLW\\",\\"ADDV-DC01.pike.com_90813989-d8ff-4cef-99b2-a9ea72185762\\":\\"ADDV-DC01.pike.com\\",\\"ATLV-DC01.pike.com_3c61a22b-dbd8-4078-82c1-76a1e8018616\\":\\"ATLV-DC01.pike.com\\",\\"AUSTV-DC01.pike.com_271cfd98-aed5-466b-a1f8-6a65ff2b3718\\":\\"AUSTV-DC01.pike.com\\",\\"CINV-DC01.pike.com_827dec24-e626-4fb5-8f34-3a0245aa6fda\\":\\"CINV-DC01.pike.com\\",\\"CLEV-DC01.pike.com_0cd8c9ae-ed63-42d5-b18b-6bbccf71d2f7\\":\\"CLEV-DC01.pike.com\\",\\"CLVV-DC01.pike.com_80f290cb-793a-41d8-b907-ee3679e93a4e\\":\\"CLVV-DC01.pike.com\\",\\"COLV-DC01.pike.com_f30a7c81-0abb-40d3-ba7a-70ec23e10cbb\\":\\"COLV-DC01.pike.com\\",\\"DCV-DC01.pike.com_3d611ad8-2d45-42ca-b76e-f6928c3e9e35\\":\\"DCV-DC01.pike.com\\",\\"DENV-DC01.pike.com_7c08f27d-f83d-4286-8d39-9a2c06a62ba8\\":\\"DENV-DC01.pike.com\\",\\"EXTV-DC01.pike.com_68fbf63d-ee74-452d-a148-a4f6eddef2ab\\":\\"EXTV-DC01.pike.com\\",\\"FTLV-DC01.pike.com_01b8573f-c240-424a-a26c-663f4ee6b389\\":\\"FTLV-DC01.pike.com\\",\\"GLEV-DC01.pike.com_e21a9054-3c37-47d4-9f5f-35251f1b92c9\\":\\"GLEV-DC01.pike.com\\",\\"LITV-DC01.pike.com_39f6d062-7307-421a-a428-5dc91f41c6fc\\":\\"LITV-DC01.pike.com\\",\\"LOLV-DC01.pike.com_e9876eb2-07f5-4f94-a3bc-76390b684366\\":\\"LOLV-DC01.pike.com\\",\\"LONV-DC01.pike.com_ec36605a-de3e-43c2-9047-7bd956367332\\":\\"LONV-DC01.pike.com\\",\\"LOUV-DC01.pike.com_8949b0ad-6222-408b-b0d7-1c4e0fda33db\\":\\"LOUV-DC01.pike.com\\",\\"MANV-DC01.pike.com_7eec7ddc-0fae-47c4-a10c-5b1aff53e7f3\\":\\"MANV-DC01.pike.com\\",\\"MGAV-DC01.pike.com_3a4fad9f-0c9c-4c39-a08c-343cc974e75e\\":\\"MGAV-DC01.pike.com\\",\\"MTA-HYPER01.pike.com_ca344314-37a6-4538-ba2f-0eb0742e32d9\\":\\"MTA-HYPER01.pike.com\\",\\"MTAV-DC01.pike.com_55929005-3932-484a-8fb0-dd44abc83d98\\":\\"MTAV-DC01.pike.com\\",\\"NASV-DC01.pike.com_fb6ff62b-6399-4d5e-b340-cb305c6cc0c6\\":\\"NASV-DC01.pike.com\\",\\"PBGV-DC01.pike.com_8ab6b221-09af-4ade-bb0b-f881b87553bb\\":\\"PBGV-DC01.pike.com\\",\\"PHXV-DC01.pike.com_16b3d9a5-c514-41b0-b0c3-e7d29f48695b\\":\\"PHXV-DC01.pike.com\\",\\"PINV-DC01.pike.com_f5dd1d6d-4eef-4502-8bfa-402cb367c9b9\\":\\"PINV-DC01.pike.com\\",\\"ROAV-DC01.pike.com_50cf61e8-9ac5-4bcf-96b5-1fec8ebc9786\\":\\"ROAV-DC01.pike.com\\",\\"SHRV-DC01.pike.com_c535f735-b4bc-4882-89a2-2f8bfbd90c85\\":\\"SHRV-DC01.pike.com\\",\\"UPLV-DC01.pike.com_e088db49-387b-4ab1-b23e-0ec08b136768\\":\\"UPLV-DC01.pike.com\\"}"'
      SoftwareUpdateConfigurationName: '"patch 6"'
      SoftwareUpdateConfigurationSettings: '"{\\"OperatingSystem\\":1,\\"WindowsConfiguration\\":{\\"UpdateCategories\\":1,\\"ExcludedKBNumbers\\":[],\\"IncludedKBNumbers\\":[],\\"RebootSetting\\":\\"Never\\"},\\"LinuxConfiguration\\":null,\\"Targets\\":{\\"azureQueries\\":null,\\"nonAzureQueries\\":null},\\"NonAzureComputerNames\\":[\\"ADDV-DC01.pike.com\\",\\"ATLV-DC01.pike.com\\",\\"AUSTV-DC01.pike.com\\",\\"CINV-DC01.pike.com\\",\\"CLEV-DC01.pike.com\\",\\"CLVV-DC01.pike.com\\",\\"COLV-DC01.pike.com\\",\\"DCV-DC01.pike.com\\",\\"DENV-DC01.pike.com\\",\\"EXTV-DC01.pike.com\\",\\"FTLV-DC01.pike.com\\",\\"GLEV-DC01.pike.com\\",\\"LITV-DC01.pike.com\\",\\"LOLV-DC01.pike.com\\",\\"LONV-DC01.pike.com\\",\\"LOUV-DC01.pike.com\\",\\"MANV-DC01.pike.com\\",\\"MGAV-DC01.pike.com\\",\\"MTA-HYPER01.pike.com\\",\\"MTAV-DC01.pike.com\\",\\"NASV-DC01.pike.com\\",\\"PBGV-DC01.pike.com\\",\\"PHXV-DC01.pike.com\\",\\"PINV-DC01.pike.com\\",\\"ROAV-DC01.pike.com\\",\\"SHRV-DC01.pike.com\\",\\"UPLV-DC01.pike.com\\"],\\"AzureVirtualMachines\\":[\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/AZUV-DC01\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-STMLW\\"],\\"Duration\\":\\"06:00:00\\"}"'
      Tasks: '"{\\"preTask\\":null,\\"postTask\\":null}"'
      WorkspaceID: '00000000-0000-0000-0000-000000000000'
      scheduleName: 'patch 6_57981592-4c4d-44a1-bfc5-42fb5add8cdc'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'patch 6_57981592-4c4d-44a1-bfc5-42fb5add8cdc'
    }
  }
}

resource PatchingSVC_61afafc1_a1f6_44a5_8d75_9cf47acde350 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '61afafc1-a1f6-44a5-8d75-9cf47acde350'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"217a5d6e-d298-4249-b785-751595ccf9c2\\":\\"DCV-DMZWEB03\\",\\"11fb385a-2426-4303-ae1f-e45b6b6147bf\\":\\"LONV-PRINT01.pike.com\\",\\"4c9000e6-d2d1-41a6-8ed5-9de891afad1f\\":\\"DCV-PikeStorm01\\",\\"45bbff1b-37ee-402f-95de-dd8cbf6289ee\\":\\"DCV-DMZSQLCL01.pikedmz.local\\",\\"661be8e8-d20b-413d-b143-c5d11855ec45\\":\\"DCV-PikeStorm02\\",\\"9eead3bf-87d7-454a-aa42-6779c5ba9aa8\\":\\"DCV-DMZSQLCL02\\",\\"3fc44ec8-7842-4280-bdf7-9403a2a365bf\\":\\"PBGV-PRINT01.pike.com\\",\\"0fcc004f-12f8-4e4a-ab49-ca229c65d88c\\":\\"DCV-DMZSQLCL02.pikedmz.local\\",\\"b4902c47-2df6-4c83-921d-5095f2e9d451\\":\\"DCV-DMZWEBAPP01\\",\\"1fef16ba-bfea-4dfb-9799-1e00add69999\\":\\"DCV-SHRTEL-LAB.pike.com\\",\\"c5d35fbc-a003-458f-9cc8-88170cc5a87d\\":\\"MTAV-XEN3201.pike.com\\",\\"2cabaa53-8360-4d5f-b4c5-e3d22606d3d8\\":\\"DCV-SQLRPT01.pike.com\\",\\"a0d48526-ef83-4995-b936-89c840e11485\\":\\"MTAV-XENWEB02.pike.com\\",\\"8da33c96-3cc0-4aaa-b981-4c20dfb3f517\\":\\"DCV-SQLSYSCL02.pike.com\\",\\"1e6b0910-e35d-4106-bdf7-8c5b935b32a9\\":\\"MTAV-XEN3205.pike.com\\",\\"bf852feb-cc4d-41eb-b4d6-59c0e551cb6e\\":\\"DCV-CA-WEB.pike.com\\",\\"12ca788a-d210-42d1-9fc4-042360575b77\\":\\"DCV-DMZSQL01\\",\\"ce6ce690-3720-41fd-9b9e-65061e5c456e\\":\\"DCV-PAPERCUT.pike.com\\",\\"6e4308b2-b2c7-4d89-89e7-129172df930f\\":\\"MTAV-XEN3203.pike.com\\",\\"e86ed466-f105-40f7-b108-d9067d471d0b\\":\\"SEE-HYPER01.pike.com\\",\\"eb9f1be7-1f41-40a2-a6f4-f2fbe97e3f8b\\":\\"MTAV-XENFS.pike.com\\",\\"e0998bf8-01c5-460a-b2bf-a18b28964f09\\":\\"MTAV-XENLIC.pike.com\\",\\"8c069b1e-0770-496a-9c6e-e7681c30dd73\\":\\"DCV-SW-NTM.pike.com\\",\\"5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713\\":\\"DCV-DMZWEBAPPDEV\\",\\"6ed27472-b4e1-4784-8237-65e75b7e072e\\":\\"DCV-KIWI\\",\\"ce0c6ee9-b63e-42b5-9032-c788b21e567a\\":\\"DCV-SQLCL01.pike.com\\",\\"f9e5521d-be96-4413-a9b5-f9012a7ec770\\":\\"DCV-DMZMYSQL\\",\\"e1ff16c8-6f51-4aa5-abd7-63b13ee01dce\\":\\"MTAV-SCHDJOBS.pike.com\\",\\"9c7f6a74-fe49-4e9a-b57f-136aa2346a37\\":\\"DC-DMZWEB\\",\\"efbc0c82-268b-4c50-8e32-883d5f2dfd27\\":\\"DCV-LIC-ASPEN.pike.com\\",\\"8c772c23-f36e-41da-8e51-b32fa84e137e\\":\\"DCV-PIKESTORM\\",\\"d8b66986-0e98-47a0-b395-a0376428a72d\\":\\"DCV-DMZWEBAPP03\\",\\"6f12d8c2-e677-450a-8c59-654b9efd3c3b\\":\\"DCV-DMZWEB02\\",\\"f9df7776-c07f-4a84-a3a2-5efba274cff2\\":\\"MTAV-XEN32LDC.pike.com\\",\\"e4dcddaa-a81b-4616-b93d-2b9fb8600803\\":\\"PHX-GATE.pike.com\\",\\"f98d79cc-ab50-439d-8eee-2c0784a8032c\\":\\"PHXV-XEN3201.pike.com\\",\\"084bf2d8-06da-417c-bee2-41060cbb14c4\\":\\"MTAV-XEN6401.pike.com\\",\\"0cac8010-d061-49cd-9127-9d8d2628ecb7\\":\\"MTAV-XEN3206.pike.com\\",\\"d759d2c0-0a47-429e-b869-4ebd1b3e1516\\":\\"DCV-DMZSQLCL01\\",\\"594502f7-0e1e-4317-bdca-9a052b8381a1\\":\\"DCV-SQLSYS01.pike.com\\",\\"51ceb195-1d62-4edf-96ee-15a9fb291895\\":\\"DCV-SQLFLEET.pike.com\\",\\"7e43dae4-4fc2-4bc8-be3f-17d1950f26fe\\":\\"DCV-PRINT01.pike.com\\",\\"65a07613-e0a3-4a44-b0f5-0a9a82201183\\":\\"DCV-PikeStorm03\\",\\"791675eb-a27e-4324-97c7-4b81f0b149f7\\":\\"DCV-Webfile01\\",\\"0d84c7cd-7a50-40a7-8f00-01225e99628c\\":\\"MTAV-XENWEB01.pike.com\\",\\"1984edd7-dcb6-4f6e-867d-93c05bea0b92\\":\\"LOUV-PRINT01.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-DMZWEB03_217a5d6e-d298-4249-b785-751595ccf9c2=Windows;LONV-PRINT01.pike.com_11fb385a-2426-4303-ae1f-e45b6b6147bf=Windows;DCV-PikeStorm01_4c9000e6-d2d1-41a6-8ed5-9de891afad1f=Windows;DCV-DMZSQLCL01.pikedmz.local_45bbff1b-37ee-402f-95de-dd8cbf6289ee=Windows;DCV-PikeStorm02_661be8e8-d20b-413d-b143-c5d11855ec45=Windows;DCV-DMZSQLCL02_9eead3bf-87d7-454a-aa42-6779c5ba9aa8=Windows;PBGV-PRINT01.pike.com_3fc44ec8-7842-4280-bdf7-9403a2a365bf=Windows;DCV-DMZSQLCL02.pikedmz.local_0fcc004f-12f8-4e4a-ab49-ca229c65d88c=Windows;DCV-DMZWEBAPP01_b4902c47-2df6-4c83-921d-5095f2e9d451=Windows;DCV-SHRTEL-LAB.pike.com_1fef16ba-bfea-4dfb-9799-1e00add69999=Windows;MTAV-XEN3201.pike.com_c5d35fbc-a003-458f-9cc8-88170cc5a87d=Windows;DCV-SQLRPT01.pike.com_2cabaa53-8360-4d5f-b4c5-e3d22606d3d8=Windows;MTAV-XENWEB02.pike.com_a0d48526-ef83-4995-b936-89c840e11485=Windows;DCV-SQLSYSCL02.pike.com_8da33c96-3cc0-4aaa-b981-4c20dfb3f517=Windows;MTAV-XEN3205.pike.com_1e6b0910-e35d-4106-bdf7-8c5b935b32a9=Windows;DCV-CA-WEB.pike.com_bf852feb-cc4d-41eb-b4d6-59c0e551cb6e=Windows;DCV-DMZSQL01_12ca788a-d210-42d1-9fc4-042360575b77=Windows;DCV-PAPERCUT.pike.com_ce6ce690-3720-41fd-9b9e-65061e5c456e=Windows;MTAV-XEN3203.pike.com_6e4308b2-b2c7-4d89-89e7-129172df930f=Windows;SEE-HYPER01.pike.com_e86ed466-f105-40f7-b108-d9067d471d0b=Windows;MTAV-XENFS.pike.com_eb9f1be7-1f41-40a2-a6f4-f2fbe97e3f8b=Windows;MTAV-XENLIC.pike.com_e0998bf8-01c5-460a-b2bf-a18b28964f09=Windows;DCV-SW-NTM.pike.com_8c069b1e-0770-496a-9c6e-e7681c30dd73=Windows;DCV-DMZWEBAPPDEV_5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713=Windows;DCV-KIWI_6ed27472-b4e1-4784-8237-65e75b7e072e=Windows;DCV-SQLCL01.pike.com_ce0c6ee9-b63e-42b5-9032-c788b21e567a=Windows;DCV-DMZMYSQL_f9e5521d-be96-4413-a9b5-f9012a7ec770=Windows;MTAV-SCHDJOBS.pike.com_e1ff16c8-6f51-4aa5-abd7-63b13ee01dce=Windows;DC-DMZWEB_9c7f6a74-fe49-4e9a-b57f-136aa2346a37=Windows;DCV-LIC-ASPEN.pike.com_efbc0c82-268b-4c50-8e32-883d5f2dfd27=Windows;DCV-PIKESTORM_8c772c23-f36e-41da-8e51-b32fa84e137e=Windows;DCV-DMZWEBAPP03_d8b66986-0e98-47a0-b395-a0376428a72d=Windows;DCV-DMZWEB02_6f12d8c2-e677-450a-8c59-654b9efd3c3b=Windows;MTAV-XEN32LDC.pike.com_f9df7776-c07f-4a84-a3a2-5efba274cff2=Windows;PHX-GATE.pike.com_e4dcddaa-a81b-4616-b93d-2b9fb8600803=Windows;PHXV-XEN3201.pike.com_f98d79cc-ab50-439d-8eee-2c0784a8032c=Windows;MTAV-XEN6401.pike.com_084bf2d8-06da-417c-bee2-41060cbb14c4=Windows;MTAV-XEN3206.pike.com_0cac8010-d061-49cd-9127-9d8d2628ecb7=Windows;DCV-DMZSQLCL01_d759d2c0-0a47-429e-b869-4ebd1b3e1516=Windows;DCV-SQLSYS01.pike.com_594502f7-0e1e-4317-bdca-9a052b8381a1=Windows;DCV-SQLFLEET.pike.com_51ceb195-1d62-4edf-96ee-15a9fb291895=Windows;DCV-PRINT01.pike.com_7e43dae4-4fc2-4bc8-be3f-17d1950f26fe=Windows;DCV-PikeStorm03_65a07613-e0a3-4a44-b0f5-0a9a82201183=Windows;DCV-Webfile01_791675eb-a27e-4324-97c7-4b81f0b149f7=Windows;MTAV-XENWEB01.pike.com_0d84c7cd-7a50-40a7-8f00-01225e99628c=Windows;LOUV-PRINT01.pike.com_1984edd7-dcb6-4f6e-867d-93c05bea0b92=Windows'
      Duration: '04:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'Last of June'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Last of June'
    }
  }
}

resource PatchingSVC_64d0e580_2503_4eae_b5b9_1d0c128dd889 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '64d0e580-2503-4eae-b5b9-1d0c128dd889'
  properties: {
    parameters: {
      ComputerIdList: 'AZUV-DC01.pike.com_c282ad39-f97c-4482-acdd-22e493675ced=Windows;DCV-STMLW.pike.com_ffb40f53-f7a7-4e77-a983-4b53966bc19b=Windows;ADDV-DC01.pike.com_90813989-d8ff-4cef-99b2-a9ea72185762=Windows;ATLV-DC01.pike.com_3c61a22b-dbd8-4078-82c1-76a1e8018616=Windows;AUSTV-DC01.pike.com_271cfd98-aed5-466b-a1f8-6a65ff2b3718=Windows;CINV-DC01.pike.com_827dec24-e626-4fb5-8f34-3a0245aa6fda=Windows;CLEV-DC01.pike.com_0cd8c9ae-ed63-42d5-b18b-6bbccf71d2f7=Windows;CLVV-DC01.pike.com_80f290cb-793a-41d8-b907-ee3679e93a4e=Windows;COLV-DC01.pike.com_f30a7c81-0abb-40d3-ba7a-70ec23e10cbb=Windows;DCV-DC01.pike.com_3d611ad8-2d45-42ca-b76e-f6928c3e9e35=Windows;DENV-DC01.pike.com_7c08f27d-f83d-4286-8d39-9a2c06a62ba8=Windows;EXTV-DC01.pike.com_68fbf63d-ee74-452d-a148-a4f6eddef2ab=Windows;FTLV-DC01.pike.com_01b8573f-c240-424a-a26c-663f4ee6b389=Windows;GLEV-DC01.pike.com_e21a9054-3c37-47d4-9f5f-35251f1b92c9=Windows;LITV-DC01.pike.com_39f6d062-7307-421a-a428-5dc91f41c6fc=Windows;LOLV-DC01.pike.com_e9876eb2-07f5-4f94-a3bc-76390b684366=Windows;LONV-DC01.pike.com_ec36605a-de3e-43c2-9047-7bd956367332=Windows;LOUV-DC01.pike.com_8949b0ad-6222-408b-b0d7-1c4e0fda33db=Windows;MANV-DC01.pike.com_7eec7ddc-0fae-47c4-a10c-5b1aff53e7f3=Windows;MGAV-DC01.pike.com_3a4fad9f-0c9c-4c39-a08c-343cc974e75e=Windows;MTA-HYPER01.pike.com_ca344314-37a6-4538-ba2f-0eb0742e32d9=Windows;MTAV-DC01.pike.com_55929005-3932-484a-8fb0-dd44abc83d98=Windows;NASV-DC01.pike.com_fb6ff62b-6399-4d5e-b340-cb305c6cc0c6=Windows;PBGV-DC01.pike.com_8ab6b221-09af-4ade-bb0b-f881b87553bb=Windows;PHXV-DC01.pike.com_16b3d9a5-c514-41b0-b0c3-e7d29f48695b=Windows;PINV-DC01.pike.com_f5dd1d6d-4eef-4502-8bfa-402cb367c9b9=Windows;ROAV-DC01.pike.com_50cf61e8-9ac5-4bcf-96b5-1fec8ebc9786=Windows;SHRV-DC01.pike.com_c535f735-b4bc-4882-89a2-2f8bfbd90c85=Windows;UPLV-DC01.pike.com_e088db49-387b-4ab1-b23e-0ec08b136768=Windows'
      Duration: '04:40:00'
      GroupNameToIdMap: '"{\\"AZUV-DC01.pike.com_c282ad39-f97c-4482-acdd-22e493675ced\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/AZUV-DC01\\",\\"DCV-STMLW.pike.com_ffb40f53-f7a7-4e77-a983-4b53966bc19b\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-STMLW\\",\\"ADDV-DC01.pike.com_90813989-d8ff-4cef-99b2-a9ea72185762\\":\\"ADDV-DC01.pike.com\\",\\"ATLV-DC01.pike.com_3c61a22b-dbd8-4078-82c1-76a1e8018616\\":\\"ATLV-DC01.pike.com\\",\\"AUSTV-DC01.pike.com_271cfd98-aed5-466b-a1f8-6a65ff2b3718\\":\\"AUSTV-DC01.pike.com\\",\\"CINV-DC01.pike.com_827dec24-e626-4fb5-8f34-3a0245aa6fda\\":\\"CINV-DC01.pike.com\\",\\"CLEV-DC01.pike.com_0cd8c9ae-ed63-42d5-b18b-6bbccf71d2f7\\":\\"CLEV-DC01.pike.com\\",\\"CLVV-DC01.pike.com_80f290cb-793a-41d8-b907-ee3679e93a4e\\":\\"CLVV-DC01.pike.com\\",\\"COLV-DC01.pike.com_f30a7c81-0abb-40d3-ba7a-70ec23e10cbb\\":\\"COLV-DC01.pike.com\\",\\"DCV-DC01.pike.com_3d611ad8-2d45-42ca-b76e-f6928c3e9e35\\":\\"DCV-DC01.pike.com\\",\\"DENV-DC01.pike.com_7c08f27d-f83d-4286-8d39-9a2c06a62ba8\\":\\"DENV-DC01.pike.com\\",\\"EXTV-DC01.pike.com_68fbf63d-ee74-452d-a148-a4f6eddef2ab\\":\\"EXTV-DC01.pike.com\\",\\"FTLV-DC01.pike.com_01b8573f-c240-424a-a26c-663f4ee6b389\\":\\"FTLV-DC01.pike.com\\",\\"GLEV-DC01.pike.com_e21a9054-3c37-47d4-9f5f-35251f1b92c9\\":\\"GLEV-DC01.pike.com\\",\\"LITV-DC01.pike.com_39f6d062-7307-421a-a428-5dc91f41c6fc\\":\\"LITV-DC01.pike.com\\",\\"LOLV-DC01.pike.com_e9876eb2-07f5-4f94-a3bc-76390b684366\\":\\"LOLV-DC01.pike.com\\",\\"LONV-DC01.pike.com_ec36605a-de3e-43c2-9047-7bd956367332\\":\\"LONV-DC01.pike.com\\",\\"LOUV-DC01.pike.com_8949b0ad-6222-408b-b0d7-1c4e0fda33db\\":\\"LOUV-DC01.pike.com\\",\\"MANV-DC01.pike.com_7eec7ddc-0fae-47c4-a10c-5b1aff53e7f3\\":\\"MANV-DC01.pike.com\\",\\"MGAV-DC01.pike.com_3a4fad9f-0c9c-4c39-a08c-343cc974e75e\\":\\"MGAV-DC01.pike.com\\",\\"MTA-HYPER01.pike.com_ca344314-37a6-4538-ba2f-0eb0742e32d9\\":\\"MTA-HYPER01.pike.com\\",\\"MTAV-DC01.pike.com_55929005-3932-484a-8fb0-dd44abc83d98\\":\\"MTAV-DC01.pike.com\\",\\"NASV-DC01.pike.com_fb6ff62b-6399-4d5e-b340-cb305c6cc0c6\\":\\"NASV-DC01.pike.com\\",\\"PBGV-DC01.pike.com_8ab6b221-09af-4ade-bb0b-f881b87553bb\\":\\"PBGV-DC01.pike.com\\",\\"PHXV-DC01.pike.com_16b3d9a5-c514-41b0-b0c3-e7d29f48695b\\":\\"PHXV-DC01.pike.com\\",\\"PINV-DC01.pike.com_f5dd1d6d-4eef-4502-8bfa-402cb367c9b9\\":\\"PINV-DC01.pike.com\\",\\"ROAV-DC01.pike.com_50cf61e8-9ac5-4bcf-96b5-1fec8ebc9786\\":\\"ROAV-DC01.pike.com\\",\\"SHRV-DC01.pike.com_c535f735-b4bc-4882-89a2-2f8bfbd90c85\\":\\"SHRV-DC01.pike.com\\",\\"UPLV-DC01.pike.com_e088db49-387b-4ab1-b23e-0ec08b136768\\":\\"UPLV-DC01.pike.com\\"}"'
      SoftwareUpdateConfigurationName: '"Patch 6 2"'
      SoftwareUpdateConfigurationSettings: '"{\\"OperatingSystem\\":1,\\"WindowsConfiguration\\":{\\"UpdateCategories\\":3,\\"ExcludedKBNumbers\\":null,\\"IncludedKBNumbers\\":null,\\"RebootSetting\\":\\"IfRequired\\"},\\"LinuxConfiguration\\":null,\\"Targets\\":null,\\"NonAzureComputerNames\\":[\\"CLEV-DC01.pike.com\\",\\"ROAV-DC01.pike.com\\",\\"ATLV-DC01.pike.com\\",\\"COLV-DC01.pike.com\\",\\"MANV-DC01.pike.com\\",\\"CLVV-DC01.pike.com\\",\\"PINV-DC01.pike.com\\",\\"SHRV-DC01.pike.com\\",\\"DENV-DC01.pike.com\\",\\"DCV-DC01.pike.com\\",\\"MTAV-DC01.pike.com\\",\\"EXTV-DC01.pike.com\\",\\"MTA-HYPER01.pike.com\\",\\"LITV-DC01.pike.com\\",\\"PBGV-DC01.pike.com\\",\\"ADDV-DC01.pike.com\\",\\"CINV-DC01.pike.com\\",\\"GLEV-DC01.pike.com\\",\\"PHXV-DC01.pike.com\\",\\"AUSTV-DC01.pike.com\\",\\"LOUV-DC01.pike.com\\",\\"LONV-DC01.pike.com\\",\\"UPLV-DC01.pike.com\\",\\"FTLV-DC01.pike.com\\",\\"LOLV-DC01.pike.com\\",\\"MGAV-DC01.pike.com\\",\\"NASV-DC01.pike.com\\"],\\"AzureVirtualMachines\\":[\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-STMLW\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/AZUV-DC01\\"],\\"Duration\\":\\"04:40:00\\"}"'
      Tasks: '"{\\"preTask\\":null,\\"postTask\\":null}"'
      WorkspaceID: '00000000-0000-0000-0000-000000000000'
      scheduleName: 'Patch 6 2_143c1f8c-ec5a-4e5a-80a6-3dced7134395'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Patch 6 2_143c1f8c-ec5a-4e5a-80a6-3dced7134395'
    }
  }
}

resource PatchingSVC_695914f2_1be1_431b_8913_23f2c0e6f427 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '695914f2-1be1-431b-8913-23f2c0e6f427'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"9eead3bf-87d7-454a-aa42-6779c5ba9aa8\\":\\"DCV-DMZSQLCL02\\",\\"6f12d8c2-e677-450a-8c59-654b9efd3c3b\\":\\"DCV-DMZWEB02\\",\\"217a5d6e-d298-4249-b785-751595ccf9c2\\":\\"DCV-DMZWEB03\\",\\"9f915210-24c3-415b-b4e8-9cbccb82550c\\":\\"DCV-ADFSPROXY02\\",\\"2b6ea6c2-55c3-471f-b7a8-d87d488a4782\\":\\"DCV-DMZWEBAPP02\\",\\"d8b66986-0e98-47a0-b395-a0376428a72d\\":\\"DCV-DMZWEBAPP03\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-DMZSQLCL02_9eead3bf-87d7-454a-aa42-6779c5ba9aa8=Windows;DCV-DMZWEB02_6f12d8c2-e677-450a-8c59-654b9efd3c3b=Windows;DCV-DMZWEB03_217a5d6e-d298-4249-b785-751595ccf9c2=Windows;DCV-ADFSPROXY02_9f915210-24c3-415b-b4e8-9cbccb82550c=Windows;DCV-DMZWEBAPP02_2b6ea6c2-55c3-471f-b7a8-d87d488a4782=Windows;DCV-DMZWEBAPP03_d8b66986-0e98-47a0-b395-a0376428a72d=Windows'
      Duration: '03:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'MarchProd02'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'MarchProd02'
    }
  }
}

resource PatchingSVC_6f38ab72_1e4a_49b1_8f61_0af811071d81 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '6f38ab72-1e4a-49b1-8f61-0af811071d81'
  properties: {
    parameters: {
      ComputerIdList: 'DCV-SCCMCFS.pike.com_381c2d57-fd22-420f-a063-9a46d74ff4fd=Windows;DCV-SCCMSUP.pike.com_d09bbc89-a214-45e8-8248-6a0b83c0b60b=Windows;DCV-SCCMVMM.pike.com_8544f5eb-a7ef-4397-8670-2b14f0ebbe25=Windows'
      Duration: '06:00:00'
      GroupNameToIdMap: '"{\\"DCV-SCCMCFS.pike.com_381c2d57-fd22-420f-a063-9a46d74ff4fd\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMCFS\\",\\"DCV-SCCMSUP.pike.com_d09bbc89-a214-45e8-8248-6a0b83c0b60b\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-SCCM/providers/Microsoft.Compute/virtualMachines/DCV-SCCMSUP\\",\\"DCV-SCCMVMM.pike.com_8544f5eb-a7ef-4397-8670-2b14f0ebbe25\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMVMM\\"}"'
      SoftwareUpdateConfigurationName: '"SCCM"'
      SoftwareUpdateConfigurationSettings: '"{\\"OperatingSystem\\":1,\\"WindowsConfiguration\\":{\\"UpdateCategories\\":1,\\"ExcludedKBNumbers\\":[],\\"IncludedKBNumbers\\":[],\\"RebootSetting\\":\\"Always\\"},\\"LinuxConfiguration\\":null,\\"Targets\\":{\\"azureQueries\\":null,\\"nonAzureQueries\\":null},\\"NonAzureComputerNames\\":[],\\"AzureVirtualMachines\\":[\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMCFS\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-SCCM/providers/Microsoft.Compute/virtualMachines/DCV-SCCMSUP\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMVMM\\"],\\"Duration\\":\\"06:00:00\\"}"'
      Tasks: '"{\\"preTask\\":null,\\"postTask\\":null}"'
      WorkspaceID: '00000000-0000-0000-0000-000000000000'
      scheduleName: 'SCCM_53b72b8e-8142-4a7b-87b2-a959e3b8674f'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'SCCM_53b72b8e-8142-4a7b-87b2-a959e3b8674f'
    }
  }
}

resource PatchingSVC_721f3741_fc4c_49dd_94f8_663d52edc114 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '721f3741-fc4c-49dd-94f8-663d52edc114'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"d759d2c0-0a47-429e-b869-4ebd1b3e1516\\":\\"DCV-DMZSQLCL01\\",\\"26a82ece-f461-4c74-a5e9-b100bda9543b\\":\\"DCV-SCCMDMZ\\",\\"9ae90d5c-cd40-45df-bd85-6aa663395013\\":\\"DCV-DMZDC01.pikedmz.local\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-DMZSQLCL01_d759d2c0-0a47-429e-b869-4ebd1b3e1516=Windows;DCV-SCCMDMZ_26a82ece-f461-4c74-a5e9-b100bda9543b=Windows;DCV-DMZDC01.pikedmz.local_9ae90d5c-cd40-45df-bd85-6aa663395013=Windows'
      Duration: '03:42:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'DecSQL'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'DecSQL'
    }
  }
}

resource PatchingSVC_749eba3c_848f_4eea_a446_dd5c8c40a88e 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '749eba3c-848f-4eea-a446-dd5c8c40a88e'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"c535f735-b4bc-4882-89a2-2f8bfbd90c85\\":\\"SHRV-DC01.pike.com\\",\\"907cac56-ffc0-473d-a39e-ceabafb3b07f\\":\\"SHR-HYPER01.pike.com\\",\\"35354c71-8d03-411a-a31e-d7b20d8b9b63\\":\\"SHRV-PRTGPRB.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'SHRV-DC01.pike.com_c535f735-b4bc-4882-89a2-2f8bfbd90c85=Windows;SHR-HYPER01.pike.com_907cac56-ffc0-473d-a39e-ceabafb3b07f=Windows;SHRV-PRTGPRB.pike.com_35354c71-8d03-411a-a31e-d7b20d8b9b63=Windows'
      Duration: '03:40:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'SHR'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'SHR'
    }
  }
}

resource PatchingSVC_75daa014_0555_4d19_8159_1e5c1927e828 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '75daa014-0555-4d19-8159-1e5c1927e828'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"bf581345-4e88-42bb-85de-de74984b3971\\":\\"DCV-CA-ENT.pike.com\\",\\"91e80864-fb06-47b3-b453-848e5d97136c\\":\\"PITTV-PRINT01.pike.com\\",\\"561c19c4-3950-42ed-992f-3ca17f2bf3f9\\":\\"DC-FLEETWAVE.pike.com\\",\\"c62002be-b8ab-405f-a6c2-d71ccd55918c\\":\\"MTAV-EVDIDNS02\\",\\"dbc61609-3441-4722-905f-0c1a74994ebb\\":\\"BLAV-PRINT01.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-CA-ENT.pike.com_bf581345-4e88-42bb-85de-de74984b3971=Windows;PITTV-PRINT01.pike.com_91e80864-fb06-47b3-b453-848e5d97136c=Windows;DC-FLEETWAVE.pike.com_561c19c4-3950-42ed-992f-3ca17f2bf3f9=Windows;MTAV-EVDIDNS02_c62002be-b8ab-405f-a6c2-d71ccd55918c=Windows;BLAV-PRINT01.pike.com_dbc61609-3441-4722-905f-0c1a74994ebb=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'Feb2018Misc'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Feb2018Misc'
    }
  }
}

resource PatchingSVC_779c57eb_6f77_4aca_9c3c_a360af3aac9f 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '779c57eb-6f77-4aca-9c3c-a360af3aac9f'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"bf852feb-cc4d-41eb-b4d6-59c0e551cb6e\\":\\"DCV-CA-WEB.pike.com\\",\\"d759d2c0-0a47-429e-b869-4ebd1b3e1516\\":\\"DCV-DMZSQLCL01\\",\\"0c61c44b-4b0b-4948-96eb-9acabbf5886a\\":\\"CLEV-PRINT01.pike.com\\",\\"69c6f8fa-ff3c-4b17-8028-9a1452ac3a2e\\":\\"LOLV-FILE01.pike.com\\",\\"633cc6c2-4259-4728-b956-2a281528f5e3\\":\\"MTAV-XEN32PROF.pike.com\\",\\"b3783567-a181-4147-80f5-2d4b09c5e1f6\\":\\"MTAV-XEN3204.pike.com\\",\\"3b008371-2676-4604-a2d6-fdb995dab207\\":\\"CLVV-PRINT01.pike.com\\",\\"d8b66986-0e98-47a0-b395-a0376428a72d\\":\\"DCV-DMZWEBAPP03\\",\\"561c19c4-3950-42ed-992f-3ca17f2bf3f9\\":\\"DC-FLEETWAVE.pike.com\\",\\"aec592e4-272f-445c-bb81-4245236cd1dc\\":\\"BIRV-PRTGPRB.pike.com\\",\\"33fad261-c405-4d0f-8ea1-47ba3e3b8fa1\\":\\"MTAV-XEN32LDC.pike.com\\",\\"55e90a11-9c81-4f3f-9d11-77e75a6e31c1\\":\\"MTAV-XEN3203.pike.com\\",\\"a0d48526-ef83-4995-b936-89c840e11485\\":\\"MTAV-XENWEB02.pike.com\\",\\"852a7344-195a-4784-a82d-99e9f8798f70\\":\\"PHX-GATE.pike.com\\",\\"837f671b-036d-4b2f-a99a-7e3e7acfd554\\":\\"MTAV-XEN3202.pike.com\\",\\"eb9f1be7-1f41-40a2-a6f4-f2fbe97e3f8b\\":\\"MTAV-XENFS.pike.com\\",\\"d6154b27-c72f-45ae-b72c-0774fdf2faf1\\":\\"ROAV-PRINT01.pike.com\\",\\"0d84c7cd-7a50-40a7-8f00-01225e99628c\\":\\"MTAV-XENWEB01.pike.com\\",\\"436e9297-69f8-422f-a5c7-04651302e4d1\\":\\"DCV-PRTGPRBATT.pike.com\\",\\"dbc61609-3441-4722-905f-0c1a74994ebb\\":\\"BLAV-PRINT01.pike.com\\",\\"0a4ad2a0-ce3b-4d1c-8ba4-cc9ebc63f68c\\":\\"MTAV-XEN3201.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-CA-WEB.pike.com_bf852feb-cc4d-41eb-b4d6-59c0e551cb6e=Windows;DCV-DMZSQLCL01_d759d2c0-0a47-429e-b869-4ebd1b3e1516=Windows;CLEV-PRINT01.pike.com_0c61c44b-4b0b-4948-96eb-9acabbf5886a=Windows;LOLV-FILE01.pike.com_69c6f8fa-ff3c-4b17-8028-9a1452ac3a2e=Windows;MTAV-XEN32PROF.pike.com_633cc6c2-4259-4728-b956-2a281528f5e3=Windows;MTAV-XEN3204.pike.com_b3783567-a181-4147-80f5-2d4b09c5e1f6=Windows;CLVV-PRINT01.pike.com_3b008371-2676-4604-a2d6-fdb995dab207=Windows;DCV-DMZWEBAPP03_d8b66986-0e98-47a0-b395-a0376428a72d=Windows;DC-FLEETWAVE.pike.com_561c19c4-3950-42ed-992f-3ca17f2bf3f9=Windows;BIRV-PRTGPRB.pike.com_aec592e4-272f-445c-bb81-4245236cd1dc=Windows;MTAV-XEN32LDC.pike.com_33fad261-c405-4d0f-8ea1-47ba3e3b8fa1=Windows;MTAV-XEN3203.pike.com_55e90a11-9c81-4f3f-9d11-77e75a6e31c1=Windows;MTAV-XENWEB02.pike.com_a0d48526-ef83-4995-b936-89c840e11485=Windows;PHX-GATE.pike.com_852a7344-195a-4784-a82d-99e9f8798f70=Windows;MTAV-XEN3202.pike.com_837f671b-036d-4b2f-a99a-7e3e7acfd554=Windows;MTAV-XENFS.pike.com_eb9f1be7-1f41-40a2-a6f4-f2fbe97e3f8b=Windows;ROAV-PRINT01.pike.com_d6154b27-c72f-45ae-b72c-0774fdf2faf1=Windows;MTAV-XENWEB01.pike.com_0d84c7cd-7a50-40a7-8f00-01225e99628c=Windows;DCV-PRTGPRBATT.pike.com_436e9297-69f8-422f-a5c7-04651302e4d1=Windows;BLAV-PRINT01.pike.com_dbc61609-3441-4722-905f-0c1a74994ebb=Windows;MTAV-XEN3201.pike.com_0a4ad2a0-ce3b-4d1c-8ba4-cc9ebc63f68c=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'March2018cleanup'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'March2018cleanup'
    }
  }
}

resource PatchingSVC_79caa9a1_cbd0_4369_a325_e44086940993 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '79caa9a1-cbd0-4369-a325-e44086940993'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"12ca788a-d210-42d1-9fc4-042360575b77\\":\\"DCV-DMZSQL01\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-DMZSQL01_12ca788a-d210-42d1-9fc4-042360575b77=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'DMZSQL01'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'DMZSQL01'
    }
  }
}

resource PatchingSVC_7c07867d_dacb_4b19_aa91_bd0127d4761c 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '7c07867d-dacb-4b19-aa91-bd0127d4761c'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"28476ac3-be0d-4b2e-860e-d5e8fc1d6793\\":\\"DCV-TERM01.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-TERM01.pike.com_28476ac3-be0d-4b2e-860e-d5e8fc1d6793=Windows'
      Duration: '03:40:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'term01'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'term01'
    }
  }
}

resource PatchingSVC_7e8a441f_a961_47eb_a6c6_a7cc38fff496 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '7e8a441f-a961-47eb-a6c6-a7cc38fff496'
  properties: {
    parameters: {
      ComputerIdList: 'DCV-PLLC-CAsb.powerllc.local_a805f2a0-48f0-4b9e-a334-6680036fd2f4=Windows;DCV-PLLC-DC01.powerllc.local_9ad9261d-7daa-46f5-82d4-d0d81adcb1c1=Windows;DCV-PLLC-DC02.powerllc.local_b42a1e57-54af-445d-958b-7e4e01d69142=Windows;DCV-PLLC-MBX1.powerllc.local_b44a5f56-00d4-4a0d-88e5-bd789e286467=Windows;DCV-PLLC-MBX2.powerllc.local_4d758fce-4c1c-444e-b470-73bfd2f6cd14=Windows;DCV-PLLC-SFB1.powerllc.local_36ca95ca-3e8d-4584-a89b-a6c6b23e1385=Windows;DCV-PLLC-SFB2.powerllc.local_e4847f62-3717-401e-9b61-2a18fc43ff7f=Windows;DCV-PMI-DC01.pmies.local_7a35d823-7948-41ee-8b00-92b39ca564da=Windows;DCV-PMI-DC02.pmies.local_b24ea099-9b2f-4a1e-ae28-de9cfee9148f=Windows'
      Duration: '06:00:00'
      GroupNameToIdMap: '"{\\"DCV-PLLC-CAsb.powerllc.local_a805f2a0-48f0-4b9e-a334-6680036fd2f4\\":\\"DCV-PLLC-CAsb.powerllc.local\\",\\"DCV-PLLC-DC01.powerllc.local_9ad9261d-7daa-46f5-82d4-d0d81adcb1c1\\":\\"DCV-PLLC-DC01.powerllc.local\\",\\"DCV-PLLC-DC02.powerllc.local_b42a1e57-54af-445d-958b-7e4e01d69142\\":\\"DCV-PLLC-DC02.powerllc.local\\",\\"DCV-PLLC-MBX1.powerllc.local_b44a5f56-00d4-4a0d-88e5-bd789e286467\\":\\"DCV-PLLC-MBX1.powerllc.local\\",\\"DCV-PLLC-MBX2.powerllc.local_4d758fce-4c1c-444e-b470-73bfd2f6cd14\\":\\"DCV-PLLC-MBX2.powerllc.local\\",\\"DCV-PLLC-SFB1.powerllc.local_36ca95ca-3e8d-4584-a89b-a6c6b23e1385\\":\\"DCV-PLLC-SFB1.powerllc.local\\",\\"DCV-PLLC-SFB2.powerllc.local_e4847f62-3717-401e-9b61-2a18fc43ff7f\\":\\"DCV-PLLC-SFB2.powerllc.local\\",\\"DCV-PMI-DC01.pmies.local_7a35d823-7948-41ee-8b00-92b39ca564da\\":\\"DCV-PMI-DC01.pmies.local\\",\\"DCV-PMI-DC02.pmies.local_b24ea099-9b2f-4a1e-ae28-de9cfee9148f\\":\\"DCV-PMI-DC02.pmies.local\\"}"'
      SoftwareUpdateConfigurationName: '"Other Domains Fri-Sat"'
      SoftwareUpdateConfigurationSettings: '"{\\"OperatingSystem\\":1,\\"WindowsConfiguration\\":{\\"UpdateCategories\\":1,\\"ExcludedKBNumbers\\":[],\\"IncludedKBNumbers\\":[],\\"RebootSetting\\":\\"Never\\"},\\"LinuxConfiguration\\":null,\\"Targets\\":{\\"azureQueries\\":null,\\"nonAzureQueries\\":null},\\"NonAzureComputerNames\\":[\\"DCV-PLLC-CAsb.powerllc.local\\",\\"DCV-PLLC-DC01.powerllc.local\\",\\"DCV-PLLC-DC02.powerllc.local\\",\\"DCV-PLLC-MBX1.powerllc.local\\",\\"DCV-PLLC-MBX2.powerllc.local\\",\\"DCV-PLLC-SFB1.powerllc.local\\",\\"DCV-PLLC-SFB2.powerllc.local\\",\\"DCV-PMI-DC01.pmies.local\\",\\"DCV-PMI-DC02.pmies.local\\"],\\"AzureVirtualMachines\\":[],\\"Duration\\":\\"06:00:00\\"}"'
      Tasks: '"{\\"preTask\\":null,\\"postTask\\":null}"'
      WorkspaceID: '00000000-0000-0000-0000-000000000000'
      scheduleName: 'Other Domains Fri-Sat_0eec7f09-d4fe-4828-b63e-8871944ae786'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Other Domains Fri-Sat_0eec7f09-d4fe-4828-b63e-8871944ae786'
    }
  }
}

resource PatchingSVC_7f6641b5_e136_4087_bc8e_f38ab3ec9fce 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '7f6641b5-e136-4087-bc8e-f38ab3ec9fce'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"5df50052-8ee4-425b-b44d-fdb2ede7f09a\\":\\"DCV-VALIDATESTG\\",\\"a95496a6-ceaa-4edb-87d4-427c89d38b3a\\":\\"DCV-VALIDATEDEV\\",\\"5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713\\":\\"DCV-DMZWEBAPPDEV\\",\\"14ebfb4f-ecbd-46e5-b933-970b7d77c438\\":\\"DCV-DMZAPPDEV\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-VALIDATESTG_5df50052-8ee4-425b-b44d-fdb2ede7f09a=Windows;DCV-VALIDATEDEV_a95496a6-ceaa-4edb-87d4-427c89d38b3a=Windows;DCV-DMZWEBAPPDEV_5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713=Windows;DCV-DMZAPPDEV_14ebfb4f-ecbd-46e5-b933-970b7d77c438=Windows'
      Duration: '03:40:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'Nov DMZ 2'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Nov DMZ 2'
    }
  }
}

resource PatchingSVC_85acaace_9295_461e_abb7_2299bab539c6 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '85acaace-9295-461e-abb7-2299bab539c6'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"561c19c4-3950-42ed-992f-3ca17f2bf3f9\\":\\"DC-FLEETWAVE.pike.com\\",\\"28476ac3-be0d-4b2e-860e-d5e8fc1d6793\\":\\"DCV-TERM01.pike.com\\",\\"f9df7776-c07f-4a84-a3a2-5efba274cff2\\":\\"MTAV-XEN32LDC.pike.com\\",\\"0cac8010-d061-49cd-9127-9d8d2628ecb7\\":\\"MTAV-XEN3206.pike.com\\",\\"56206317-03ce-4be5-b2f5-1d41948756a8\\":\\"MTAV-XEN3204.pike.com\\",\\"f98d79cc-ab50-439d-8eee-2c0784a8032c\\":\\"PHXV-XEN3201.pike.com\\",\\"856795ce-807d-461a-8ebc-78746bdb638b\\":\\"AZUV-DMZSQL\\",\\"b4902c47-2df6-4c83-921d-5095f2e9d451\\":\\"DCV-DMZWEBAPP01\\",\\"ebfd1060-5650-4d27-a996-c866434727b9\\":\\"PHXV-PRINT01.pike.com\\",\\"25040880-5bb6-4580-b7e1-75a487ab417e\\":\\"DCV-PRTGPRBXEN.pike.com\\",\\"9eead3bf-87d7-454a-aa42-6779c5ba9aa8\\":\\"DCV-DMZSQLCL02\\",\\"eb9f1be7-1f41-40a2-a6f4-f2fbe97e3f8b\\":\\"MTAV-XENFS.pike.com\\",\\"619634a8-ef37-4f00-a0a1-e5eff29ac688\\":\\"MTAV-XEN64PROF.pike.com\\",\\"b25d36dc-69ab-4edf-a0ef-62403b43bcb2\\":\\"DCV-VIEWSEC02\\",\\"d8b66986-0e98-47a0-b395-a0376428a72d\\":\\"DCV-DMZWEBAPP03\\",\\"a1b36c15-1aac-424f-a38d-4184f732f36b\\":\\"MTAV-XEN64LDC.pike.com\\",\\"25e36f05-cf36-490e-913b-2b968d4e8328\\":\\"DULV-PRINT01.pike.com\\",\\"e2330337-ec6d-4de2-b75b-2ac83e1ad560\\":\\"DCV-VIEWSEC01\\",\\"e0998bf8-01c5-460a-b2bf-a18b28964f09\\":\\"MTAV-XENLIC.pike.com\\",\\"6e4308b2-b2c7-4d89-89e7-129172df930f\\":\\"MTAV-XEN3203.pike.com\\",\\"084bf2d8-06da-417c-bee2-41060cbb14c4\\":\\"MTAV-XEN6401.pike.com\\",\\"12ca788a-d210-42d1-9fc4-042360575b77\\":\\"DCV-DMZSQL01\\",\\"c282ad39-f97c-4482-acdd-22e493675ced\\":\\"AZUV-DC01.pike.com\\",\\"1b604113-cb81-4a36-9ea7-3ae253f821ac\\":\\"DCV-DMZSQL\\",\\"2b6ea6c2-55c3-471f-b7a8-d87d488a4782\\":\\"DCV-DMZWEBAPP02\\",\\"efbc0c82-268b-4c50-8e32-883d5f2dfd27\\":\\"DCV-LIC-ASPEN.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DC-FLEETWAVE.pike.com_561c19c4-3950-42ed-992f-3ca17f2bf3f9=Windows;DCV-TERM01.pike.com_28476ac3-be0d-4b2e-860e-d5e8fc1d6793=Windows;MTAV-XEN32LDC.pike.com_f9df7776-c07f-4a84-a3a2-5efba274cff2=Windows;MTAV-XEN3206.pike.com_0cac8010-d061-49cd-9127-9d8d2628ecb7=Windows;MTAV-XEN3204.pike.com_56206317-03ce-4be5-b2f5-1d41948756a8=Windows;PHXV-XEN3201.pike.com_f98d79cc-ab50-439d-8eee-2c0784a8032c=Windows;AZUV-DMZSQL_856795ce-807d-461a-8ebc-78746bdb638b=Windows;DCV-DMZWEBAPP01_b4902c47-2df6-4c83-921d-5095f2e9d451=Windows;PHXV-PRINT01.pike.com_ebfd1060-5650-4d27-a996-c866434727b9=Windows;DCV-PRTGPRBXEN.pike.com_25040880-5bb6-4580-b7e1-75a487ab417e=Windows;DCV-DMZSQLCL02_9eead3bf-87d7-454a-aa42-6779c5ba9aa8=Windows;MTAV-XENFS.pike.com_eb9f1be7-1f41-40a2-a6f4-f2fbe97e3f8b=Windows;MTAV-XEN64PROF.pike.com_619634a8-ef37-4f00-a0a1-e5eff29ac688=Windows;DCV-VIEWSEC02_b25d36dc-69ab-4edf-a0ef-62403b43bcb2=Windows;DCV-DMZWEBAPP03_d8b66986-0e98-47a0-b395-a0376428a72d=Windows;MTAV-XEN64LDC.pike.com_a1b36c15-1aac-424f-a38d-4184f732f36b=Windows;DULV-PRINT01.pike.com_25e36f05-cf36-490e-913b-2b968d4e8328=Windows;DCV-VIEWSEC01_e2330337-ec6d-4de2-b75b-2ac83e1ad560=Windows;MTAV-XENLIC.pike.com_e0998bf8-01c5-460a-b2bf-a18b28964f09=Windows;MTAV-XEN3203.pike.com_6e4308b2-b2c7-4d89-89e7-129172df930f=Windows;MTAV-XEN6401.pike.com_084bf2d8-06da-417c-bee2-41060cbb14c4=Windows;DCV-DMZSQL01_12ca788a-d210-42d1-9fc4-042360575b77=Windows;AZUV-DC01.pike.com_c282ad39-f97c-4482-acdd-22e493675ced=Windows;DCV-DMZSQL_1b604113-cb81-4a36-9ea7-3ae253f821ac=Windows;DCV-DMZWEBAPP02_2b6ea6c2-55c3-471f-b7a8-d87d488a4782=Windows;DCV-LIC-ASPEN.pike.com_efbc0c82-268b-4c50-8e32-883d5f2dfd27=Windows'
      Duration: '02:40:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'citrix'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'citrix'
    }
  }
}

resource PatchingSVC_892e4fde_b9cf_4388_9f1e_4a6f1955be0b 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '892e4fde-b9cf-4388-9f1e-4a6f1955be0b'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"bc24b2a2-9a6c-440a-9a78-fd73dbadc502\\":\\"DCV-PSTADMIN.pike.com\\",\\"543b91c2-c165-465c-90e1-62c31721a1b8\\":\\"DCV-APPSENSE.pike.com\\",\\"20c7fde9-ab3c-4010-85b8-776cf4bbc78c\\":\\"MTAV-MEPO.pike.com\\",\\"13a5c590-e068-47aa-ad76-e24d593d5fe6\\":\\"DCV-SCHDFTP.pike.com\\",\\"4945399d-6097-4d64-ae1a-70598f0d42fe\\":\\"MTAV-BRIDGIT.pike.com\\",\\"9f80c650-41d2-4353-bdc3-b70a21ae1ee1\\":\\"MTAV-RRAS.pike.com\\",\\"d33ee62e-acbc-4124-b3f1-cfd410cffa9a\\":\\"MTAV-RRAS.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-PSTADMIN.pike.com_bc24b2a2-9a6c-440a-9a78-fd73dbadc502=Windows;DCV-APPSENSE.pike.com_543b91c2-c165-465c-90e1-62c31721a1b8=Windows;MTAV-MEPO.pike.com_20c7fde9-ab3c-4010-85b8-776cf4bbc78c=Windows;DCV-SCHDFTP.pike.com_13a5c590-e068-47aa-ad76-e24d593d5fe6=Windows;MTAV-BRIDGIT.pike.com_4945399d-6097-4d64-ae1a-70598f0d42fe=Windows;MTAV-RRAS.pike.com_9f80c650-41d2-4353-bdc3-b70a21ae1ee1=Windows;MTAV-RRAS.pike.com_d33ee62e-acbc-4124-b3f1-cfd410cffa9a=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'Test'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Test'
    }
  }
}

resource PatchingSVC_89bf393a_d010_41c8_a08d_51693885feb2 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '89bf393a-d010-41c8-a08d-51693885feb2'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"856795ce-807d-461a-8ebc-78746bdb638b\\":\\"AZUV-DMZSQL\\",\\"9eead3bf-87d7-454a-aa42-6779c5ba9aa8\\":\\"DCV-DMZSQLCL02\\",\\"2b6ea6c2-55c3-471f-b7a8-d87d488a4782\\":\\"DCV-DMZWEBAPP02\\",\\"8c772c23-f36e-41da-8e51-b32fa84e137e\\":\\"DCV-PIKESTORM\\",\\"51ceb195-1d62-4edf-96ee-15a9fb291895\\":\\"DCV-SQLFLEET.pike.com\\",\\"28476ac3-be0d-4b2e-860e-d5e8fc1d6793\\":\\"DCV-TERM01.pike.com\\",\\"993be743-44dd-47c0-b989-69b25ea80144\\":\\"DCV-DNSDMZ1\\",\\"1b604113-cb81-4a36-9ea7-3ae253f821ac\\":\\"DCV-DMZSQL\\",\\"b4902c47-2df6-4c83-921d-5095f2e9d451\\":\\"DCV-DMZWEBAPP01\\",\\"217a5d6e-d298-4249-b785-751595ccf9c2\\":\\"DCV-DMZWEB03\\",\\"791675eb-a27e-4324-97c7-4b81f0b149f7\\":\\"DCV-Webfile01\\",\\"561c19c4-3950-42ed-992f-3ca17f2bf3f9\\":\\"DC-FLEETWAVE.pike.com\\",\\"6aa1f430-6696-44a1-b4b9-b50c75fd99e8\\":\\"DCV-FleetSQL.pike.com\\",\\"e9b82451-9984-421b-8e1b-0622ccc5d19c\\":\\"MTAV-REMOTE\\",\\"6ed27472-b4e1-4784-8237-65e75b7e072e\\":\\"DCV-KIWI\\",\\"d8b66986-0e98-47a0-b395-a0376428a72d\\":\\"DCV-DMZWEBAPP03\\",\\"72617fc7-f5af-4845-a037-d0319cfa42a9\\":\\"dcv-dmzdc02.pikedmz.local\\",\\"9c7f6a74-fe49-4e9a-b57f-136aa2346a37\\":\\"DC-DMZWEB\\",\\"54b0c64e-c3a7-4608-a1b2-18f81783caca\\":\\"ASR-PROCESS1\\",\\"04e58f17-2de1-4a12-bccd-640ca6ca376c\\":\\"ASR-PROCESS2\\",\\"4c9000e6-d2d1-41a6-8ed5-9de891afad1f\\":\\"DCV-PikeStorm01\\",\\"86898ead-c2d5-4697-bdfb-07c131388524\\":\\"DCV-FLEETDATA\\",\\"d759d2c0-0a47-429e-b869-4ebd1b3e1516\\":\\"DCV-DMZSQLCL01\\",\\"0fcc004f-12f8-4e4a-ab49-ca229c65d88c\\":\\"DCV-DMZSQLCL02.pikedmz.local\\",\\"5dc96078-253a-4187-a592-a9a715d129fe\\":\\"DCV-AZURECONF01.pike.com\\",\\"661be8e8-d20b-413d-b143-c5d11855ec45\\":\\"DCV-PikeStorm02\\",\\"65a07613-e0a3-4a44-b0f5-0a9a82201183\\":\\"DCV-PikeStorm03\\",\\"f9e5521d-be96-4413-a9b5-f9012a7ec770\\":\\"DCV-DMZMYSQL\\",\\"6add3b5e-951c-45a9-b9a8-2807a49a0c45\\":\\"DCV-DMZWEB01\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'AZUV-DMZSQL_856795ce-807d-461a-8ebc-78746bdb638b=Windows;DCV-DMZSQLCL02_9eead3bf-87d7-454a-aa42-6779c5ba9aa8=Windows;DCV-DMZWEBAPP02_2b6ea6c2-55c3-471f-b7a8-d87d488a4782=Windows;DCV-PIKESTORM_8c772c23-f36e-41da-8e51-b32fa84e137e=Windows;DCV-SQLFLEET.pike.com_51ceb195-1d62-4edf-96ee-15a9fb291895=Windows;DCV-TERM01.pike.com_28476ac3-be0d-4b2e-860e-d5e8fc1d6793=Windows;DCV-DNSDMZ1_993be743-44dd-47c0-b989-69b25ea80144=Windows;DCV-DMZSQL_1b604113-cb81-4a36-9ea7-3ae253f821ac=Windows;DCV-DMZWEBAPP01_b4902c47-2df6-4c83-921d-5095f2e9d451=Windows;DCV-DMZWEB03_217a5d6e-d298-4249-b785-751595ccf9c2=Windows;DCV-Webfile01_791675eb-a27e-4324-97c7-4b81f0b149f7=Windows;DC-FLEETWAVE.pike.com_561c19c4-3950-42ed-992f-3ca17f2bf3f9=Windows;DCV-FleetSQL.pike.com_6aa1f430-6696-44a1-b4b9-b50c75fd99e8=Windows;MTAV-REMOTE_e9b82451-9984-421b-8e1b-0622ccc5d19c=Windows;DCV-KIWI_6ed27472-b4e1-4784-8237-65e75b7e072e=Windows;DCV-DMZWEBAPP03_d8b66986-0e98-47a0-b395-a0376428a72d=Windows;dcv-dmzdc02.pikedmz.local_72617fc7-f5af-4845-a037-d0319cfa42a9=Windows;DC-DMZWEB_9c7f6a74-fe49-4e9a-b57f-136aa2346a37=Windows;ASR-PROCESS1_54b0c64e-c3a7-4608-a1b2-18f81783caca=Windows;ASR-PROCESS2_04e58f17-2de1-4a12-bccd-640ca6ca376c=Windows;DCV-PikeStorm01_4c9000e6-d2d1-41a6-8ed5-9de891afad1f=Windows;DCV-FLEETDATA_86898ead-c2d5-4697-bdfb-07c131388524=Windows;DCV-DMZSQLCL01_d759d2c0-0a47-429e-b869-4ebd1b3e1516=Windows;DCV-DMZSQLCL02.pikedmz.local_0fcc004f-12f8-4e4a-ab49-ca229c65d88c=Windows;DCV-AZURECONF01.pike.com_5dc96078-253a-4187-a592-a9a715d129fe=Windows;DCV-PikeStorm02_661be8e8-d20b-413d-b143-c5d11855ec45=Windows;DCV-PikeStorm03_65a07613-e0a3-4a44-b0f5-0a9a82201183=Windows;DCV-DMZMYSQL_f9e5521d-be96-4413-a9b5-f9012a7ec770=Windows;DCV-DMZWEB01_6add3b5e-951c-45a9-b9a8-2807a49a0c45=Windows'
      Duration: '03:40:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'dmzandSCCM'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'dmzandSCCM'
    }
  }
}

resource PatchingSVC_8cb9fa75_7a4f_4da7_b57b_1f54314c4d00 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '8cb9fa75-7a4f-4da7-b57b-1f54314c4d00'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"5df50052-8ee4-425b-b44d-fdb2ede7f09a\\":\\"DCV-VALIDATESTG\\",\\"14ebfb4f-ecbd-46e5-b933-970b7d77c438\\":\\"DCV-DMZAPPDEV\\",\\"5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713\\":\\"DCV-DMZWEBAPPDEV\\",\\"a95496a6-ceaa-4edb-87d4-427c89d38b3a\\":\\"DCV-VALIDATEDEV\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-VALIDATESTG_5df50052-8ee4-425b-b44d-fdb2ede7f09a=Windows;DCV-DMZAPPDEV_14ebfb4f-ecbd-46e5-b933-970b7d77c438=Windows;DCV-DMZWEBAPPDEV_5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713=Windows;DCV-VALIDATEDEV_a95496a6-ceaa-4edb-87d4-427c89d38b3a=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'MarchDevStage'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'MarchDevStage'
    }
  }
}

resource PatchingSVC_8fa65401_693c_4f4c_804c_f32b11898a6b 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '8fa65401-693c-4f4c-804c-f32b11898a6b'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"8c3cab50-bfe1-47fa-83e0-d0b5d4e9c25c\\":\\"DCV-GridasSQL.pike.com\\",\\"eaf2cdb6-0991-407a-82cc-05861ec69117\\":\\"DCV-Gridasterm.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-GridasSQL.pike.com_8c3cab50-bfe1-47fa-83e0-d0b5d4e9c25c=Windows;DCV-Gridasterm.pike.com_eaf2cdb6-0991-407a-82cc-05861ec69117=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'Grid'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Grid'
    }
  }
}

resource PatchingSVC_905c718b_5a77_4f75_9d6d_3cf88b42edb3 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '905c718b-5a77-4f75-9d6d-3cf88b42edb3'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"db36b5e4-c24d-4763-9493-42f5e911920e\\":\\"DCV-DMZWEB1601\\",\\"399e44e2-54f7-4ae3-8f3c-94858da7414d\\":\\"DCV-DMZSQLDEV\\",\\"6ed27472-b4e1-4784-8237-65e75b7e072e\\":\\"DCV-KIWI\\",\\"3476b79c-4f0d-4964-ba62-0f2095910cd9\\":\\"DCV-ADFSPROXY01\\",\\"993be743-44dd-47c0-b989-69b25ea80144\\":\\"DCV-DNSDMZ1\\",\\"f9e5521d-be96-4413-a9b5-f9012a7ec770\\":\\"DCV-DMZMYSQL\\",\\"1b604113-cb81-4a36-9ea7-3ae253f821ac\\":\\"DCV-DMZSQL\\",\\"b4902c47-2df6-4c83-921d-5095f2e9d451\\":\\"DCV-DMZWEBAPP01\\",\\"9f915210-24c3-415b-b4e8-9cbccb82550c\\":\\"DCV-ADFSPROXY02\\",\\"45bbff1b-37ee-402f-95de-dd8cbf6289ee\\":\\"DCV-DMZSQLCL01.pikedmz.local\\",\\"2b6ea6c2-55c3-471f-b7a8-d87d488a4782\\":\\"DCV-DMZWEBAPP02\\",\\"8207fcfa-f10a-4969-a170-09ea18c572ef\\":\\"DCV-VALIDATION\\",\\"d8b66986-0e98-47a0-b395-a0376428a72d\\":\\"DCV-DMZWEBAPP03\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-DMZWEB1601_db36b5e4-c24d-4763-9493-42f5e911920e=Windows;DCV-DMZSQLDEV_399e44e2-54f7-4ae3-8f3c-94858da7414d=Windows;DCV-KIWI_6ed27472-b4e1-4784-8237-65e75b7e072e=Windows;DCV-ADFSPROXY01_3476b79c-4f0d-4964-ba62-0f2095910cd9=Windows;DCV-DNSDMZ1_993be743-44dd-47c0-b989-69b25ea80144=Windows;DCV-DMZMYSQL_f9e5521d-be96-4413-a9b5-f9012a7ec770=Windows;DCV-DMZSQL_1b604113-cb81-4a36-9ea7-3ae253f821ac=Windows;DCV-DMZWEBAPP01_b4902c47-2df6-4c83-921d-5095f2e9d451=Windows;DCV-ADFSPROXY02_9f915210-24c3-415b-b4e8-9cbccb82550c=Windows;DCV-DMZSQLCL01.pikedmz.local_45bbff1b-37ee-402f-95de-dd8cbf6289ee=Windows;DCV-DMZWEBAPP02_2b6ea6c2-55c3-471f-b7a8-d87d488a4782=Windows;DCV-VALIDATION_8207fcfa-f10a-4969-a170-09ea18c572ef=Windows;DCV-DMZWEBAPP03_d8b66986-0e98-47a0-b395-a0376428a72d=Windows'
      Duration: '03:40:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'DMZ Nov'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'DMZ Nov'
    }
  }
}

resource PatchingSVC_9215c19c_5543_4f31_8ca3_5af7ea16c0c5 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '9215c19c-5543-4f31-8ca3-5af7ea16c0c5'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"8b2c5c28-d3b9-4f56-8377-a53a355ca0ad\\":\\"DCV-LIC-IPSC.pike.com\\",\\"0e66acfe-148e-40fa-a05a-3786a51b359c\\":\\"MTA-VCNTR.pike.com\\",\\"20c7fde9-ab3c-4010-85b8-776cf4bbc78c\\":\\"MTAV-MEPO.pike.com\\",\\"d0efde49-d8c6-4ccf-9a04-aeae66dd6738\\":\\"DCV-SW-ORIONAPP.pike.com\\",\\"53d1ffb6-f557-4b27-bc99-cc7e9f93e7a9\\":\\"DCV-CERT01.pike.com\\",\\"2e8ccacd-fc2d-41c4-9686-7d0b9382260e\\":\\"DCV-SageApp.pike.com\\",\\"6649475f-a8bf-4cb1-975a-b4851d99a7b5\\":\\"DCV-LIC-MCAD.pike.com\\",\\"d44b924b-0850-4c13-b610-b16d5eed222c\\":\\"DCV-LIC-CYME.pike.com\\",\\"f3d626d0-ab74-4587-b006-e350ba495474\\":\\"PHX-LIC-BROKER.pike.com\\",\\"5e33ad28-0f6f-466e-9087-d6503be8bfa5\\":\\"MTAV-NIAGARA.pike.com\\",\\"40cea4eb-5378-4d8f-b202-c0b8583f36f0\\":\\"DCV-WSUS.pike.com\\",\\"395dd057-873e-42c2-8dcd-59b92592d26b\\":\\"DCV-LIC-GEOEXP.pike.com\\",\\"d636cc59-13ed-48db-8839-983364fd1c8c\\":\\"DCV-LIC-ERDAS.pike.com\\",\\"bf852feb-cc4d-41eb-b4d6-59c0e551cb6e\\":\\"DCV-CA-WEB.pike.com\\",\\"7c518b1b-0662-45fe-8de3-9ca3a035e12e\\":\\"DCV-SW-ORIONSQL.pike.com\\",\\"f9b144a5-0954-4ece-bb3b-15c5a0008276\\":\\"DCV-LANSWPR.pike.com\\",\\"1c9ced57-b6e0-4861-8bac-a26d6016d2a9\\":\\"DCV-LIC-PTW.pike.com\\",\\"330b9fdf-d0b1-405a-a488-14ec27baa08f\\":\\"DCV-APP.pike.com\\",\\"f514d73d-d61a-402f-b992-5957a8a2c2b5\\":\\"DCV-LIC-RISA.pike.com\\",\\"e6af019f-9234-4032-bcd7-2fe25dc2b937\\":\\"DCV-AZUREPROC02.pike.com\\",\\"7e43dae4-4fc2-4bc8-be3f-17d1950f26fe\\":\\"DCV-PRINT01.pike.com\\",\\"fcdbcc59-f7af-435a-9036-8fadfd638192\\":\\"DCV-SW-NTADATA.pike.com\\",\\"aeba9495-4b19-48e9-94fd-5759fbf1885d\\":\\"DCV-Carousel.pike.com\\",\\"a4c93c15-8c76-434e-b215-d0cc9e1c6a6e\\":\\"MTAV-ADMIN.pike.com\\",\\"d5b04f64-202e-48b0-b968-cdcd2825a781\\":\\"PHXV-LIC-ONCEN.pike.com\\",\\"eaf2cdb6-0991-407a-82cc-05861ec69117\\":\\"DCV-Gridasterm.pike.com\\",\\"e1ff16c8-6f51-4aa5-abd7-63b13ee01dce\\":\\"MTAV-SCHDJOBS.pike.com\\",\\"98f70c7c-b1b4-4d50-8fe5-730c15df5678\\":\\"DCV-FTP01.pike.com\\",\\"02181762-984e-4539-a3d5-21e5eef56968\\":\\"DCV-KMS01.pike.com\\",\\"271ad007-5574-4fff-a3f8-1b0b235d6f48\\":\\"DC-STORAGE.pike.com\\",\\"87f57f4b-639a-4219-91fb-68a3be5ad293\\":\\"DCV-AZUREPROC01.pike.com\\",\\"a446e45e-ef98-43bf-849c-dee03ffc3067\\":\\"DCV-LIC-FAD.pike.com\\",\\"6549cbbb-1cb6-4570-b0d5-5f4e1aeb2878\\":\\"MTAV-AXESS.pike.com\\",\\"a4dc0991-c66d-49ac-a567-999c8ff11c95\\":\\"DCV-LIC-RDS.pike.com\\",\\"5c20a372-8d3e-41f6-81a7-f4c75378ae60\\":\\"DCV-LIC-CDEGS2.pike.com\\",\\"8c069b1e-0770-496a-9c6e-e7681c30dd73\\":\\"DCV-SW-NTM.pike.com\\",\\"8c3cab50-bfe1-47fa-83e0-d0b5d4e9c25c\\":\\"DCV-GridasSQL.pike.com\\",\\"f2bec2d4-1859-4366-9f9e-face9063713e\\":\\"DC-LSADMIN.pike.com\\",\\"bf581345-4e88-42bb-85de-de74984b3971\\":\\"DCV-CA-ENT.pike.com\\",\\"d2d3c3a2-2a0c-4289-825a-c8db41568169\\":\\"DCV-LIC-EMTP.pike.com\\",\\"b12818de-abf7-4939-a3a4-d71266152764\\":\\"MTAV-LANSWPR.pike.com\\",\\"0b9c5de3-c4b4-4b3d-b1a2-a1ea5419d769\\":\\"DCV-LIC-LPILE.pike.com\\",\\"efbc0c82-268b-4c50-8e32-883d5f2dfd27\\":\\"DCV-LIC-ASPEN.pike.com\\",\\"53d470cd-38fb-4728-b110-df352cfe380c\\":\\"MTAV-TERM01.pike.com\\",\\"9b264710-176a-43bb-b88d-7071cc505938\\":\\"MTAV-PRIMAV.pike.com\\",\\"6b840d3e-7683-4ab7-a358-a9fe633a773a\\":\\"DCV-LIC-ARCGIS.pike.com\\",\\"543b91c2-c165-465c-90e1-62c31721a1b8\\":\\"DCV-APPSENSE.pike.com\\",\\"ad6c82f7-1aa9-4469-bbe1-32dc451e3cbd\\":\\"DCV-LIC-ADSK.pike.com\\",\\"b45cc850-620c-442d-afb1-bbaef9e436a8\\":\\"DCV-LIC-CDEGS1.pike.com\\",\\"613cf96a-6805-470e-b4d3-ea3ab5e6a252\\":\\"DCV-LIC-ETAP.pike.com\\",\\"f04f2783-9859-4c23-a125-273660b9695d\\":\\"DCV-ADMGR.pike.com\\",\\"ce6ce690-3720-41fd-9b9e-65061e5c456e\\":\\"DCV-PAPERCUT.pike.com\\",\\"7aa1ec89-c1be-4c32-82bc-b7ffce924dd0\\":\\"MTAV-HP-IMC.pike.com\\",\\"9ed74607-4864-458d-854d-c8dc7b182f1b\\":\\"DCV-LIC-EASYP.pike.com\\",\\"93b7626a-21be-4d67-bcfa-5bf96fa618fa\\":\\"DCV-FORTICOLLEC.pike.com\\",\\"13a5c590-e068-47aa-ad76-e24d593d5fe6\\":\\"DCV-SCHDFTP.pike.com\\",\\"71f64770-717e-4eb2-b509-511ad56d59bc\\":\\"DCV-LIC-SYNERG.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-LIC-IPSC.pike.com_8b2c5c28-d3b9-4f56-8377-a53a355ca0ad=Windows;MTA-VCNTR.pike.com_0e66acfe-148e-40fa-a05a-3786a51b359c=Windows;MTAV-MEPO.pike.com_20c7fde9-ab3c-4010-85b8-776cf4bbc78c=Windows;DCV-SW-ORIONAPP.pike.com_d0efde49-d8c6-4ccf-9a04-aeae66dd6738=Windows;DCV-CERT01.pike.com_53d1ffb6-f557-4b27-bc99-cc7e9f93e7a9=Windows;DCV-SageApp.pike.com_2e8ccacd-fc2d-41c4-9686-7d0b9382260e=Windows;DCV-LIC-MCAD.pike.com_6649475f-a8bf-4cb1-975a-b4851d99a7b5=Windows;DCV-LIC-CYME.pike.com_d44b924b-0850-4c13-b610-b16d5eed222c=Windows;PHX-LIC-BROKER.pike.com_f3d626d0-ab74-4587-b006-e350ba495474=Windows;MTAV-NIAGARA.pike.com_5e33ad28-0f6f-466e-9087-d6503be8bfa5=Windows;DCV-WSUS.pike.com_40cea4eb-5378-4d8f-b202-c0b8583f36f0=Windows;DCV-LIC-GEOEXP.pike.com_395dd057-873e-42c2-8dcd-59b92592d26b=Windows;DCV-LIC-ERDAS.pike.com_d636cc59-13ed-48db-8839-983364fd1c8c=Windows;DCV-CA-WEB.pike.com_bf852feb-cc4d-41eb-b4d6-59c0e551cb6e=Windows;DCV-SW-ORIONSQL.pike.com_7c518b1b-0662-45fe-8de3-9ca3a035e12e=Windows;DCV-LANSWPR.pike.com_f9b144a5-0954-4ece-bb3b-15c5a0008276=Windows;DCV-LIC-PTW.pike.com_1c9ced57-b6e0-4861-8bac-a26d6016d2a9=Windows;DCV-APP.pike.com_330b9fdf-d0b1-405a-a488-14ec27baa08f=Windows;DCV-LIC-RISA.pike.com_f514d73d-d61a-402f-b992-5957a8a2c2b5=Windows;DCV-AZUREPROC02.pike.com_e6af019f-9234-4032-bcd7-2fe25dc2b937=Windows;DCV-PRINT01.pike.com_7e43dae4-4fc2-4bc8-be3f-17d1950f26fe=Windows;DCV-SW-NTADATA.pike.com_fcdbcc59-f7af-435a-9036-8fadfd638192=Windows;DCV-Carousel.pike.com_aeba9495-4b19-48e9-94fd-5759fbf1885d=Windows;MTAV-ADMIN.pike.com_a4c93c15-8c76-434e-b215-d0cc9e1c6a6e=Windows;PHXV-LIC-ONCEN.pike.com_d5b04f64-202e-48b0-b968-cdcd2825a781=Windows;DCV-Gridasterm.pike.com_eaf2cdb6-0991-407a-82cc-05861ec69117=Windows;MTAV-SCHDJOBS.pike.com_e1ff16c8-6f51-4aa5-abd7-63b13ee01dce=Windows;DCV-FTP01.pike.com_98f70c7c-b1b4-4d50-8fe5-730c15df5678=Windows;DCV-KMS01.pike.com_02181762-984e-4539-a3d5-21e5eef56968=Windows;DC-STORAGE.pike.com_271ad007-5574-4fff-a3f8-1b0b235d6f48=Windows;DCV-AZUREPROC01.pike.com_87f57f4b-639a-4219-91fb-68a3be5ad293=Windows;DCV-LIC-FAD.pike.com_a446e45e-ef98-43bf-849c-dee03ffc3067=Windows;MTAV-AXESS.pike.com_6549cbbb-1cb6-4570-b0d5-5f4e1aeb2878=Windows;DCV-LIC-RDS.pike.com_a4dc0991-c66d-49ac-a567-999c8ff11c95=Windows;DCV-LIC-CDEGS2.pike.com_5c20a372-8d3e-41f6-81a7-f4c75378ae60=Windows;DCV-SW-NTM.pike.com_8c069b1e-0770-496a-9c6e-e7681c30dd73=Windows;DCV-GridasSQL.pike.com_8c3cab50-bfe1-47fa-83e0-d0b5d4e9c25c=Windows;DC-LSADMIN.pike.com_f2bec2d4-1859-4366-9f9e-face9063713e=Windows;DCV-CA-ENT.pike.com_bf581345-4e88-42bb-85de-de74984b3971=Windows;DCV-LIC-EMTP.pike.com_d2d3c3a2-2a0c-4289-825a-c8db41568169=Windows;MTAV-LANSWPR.pike.com_b12818de-abf7-4939-a3a4-d71266152764=Windows;DCV-LIC-LPILE.pike.com_0b9c5de3-c4b4-4b3d-b1a2-a1ea5419d769=Windows;DCV-LIC-ASPEN.pike.com_efbc0c82-268b-4c50-8e32-883d5f2dfd27=Windows;MTAV-TERM01.pike.com_53d470cd-38fb-4728-b110-df352cfe380c=Windows;MTAV-PRIMAV.pike.com_9b264710-176a-43bb-b88d-7071cc505938=Windows;DCV-LIC-ARCGIS.pike.com_6b840d3e-7683-4ab7-a358-a9fe633a773a=Windows;DCV-APPSENSE.pike.com_543b91c2-c165-465c-90e1-62c31721a1b8=Windows;DCV-LIC-ADSK.pike.com_ad6c82f7-1aa9-4469-bbe1-32dc451e3cbd=Windows;DCV-LIC-CDEGS1.pike.com_b45cc850-620c-442d-afb1-bbaef9e436a8=Windows;DCV-LIC-ETAP.pike.com_613cf96a-6805-470e-b4d3-ea3ab5e6a252=Windows;DCV-ADMGR.pike.com_f04f2783-9859-4c23-a125-273660b9695d=Windows;DCV-PAPERCUT.pike.com_ce6ce690-3720-41fd-9b9e-65061e5c456e=Windows;MTAV-HP-IMC.pike.com_7aa1ec89-c1be-4c32-82bc-b7ffce924dd0=Windows;DCV-LIC-EASYP.pike.com_9ed74607-4864-458d-854d-c8dc7b182f1b=Windows;DCV-FORTICOLLEC.pike.com_93b7626a-21be-4d67-bcfa-5bf96fa618fa=Windows;DCV-SCHDFTP.pike.com_13a5c590-e068-47aa-ad76-e24d593d5fe6=Windows;DCV-LIC-SYNERG.pike.com_71f64770-717e-4eb2-b509-511ad56d59bc=Windows'
      Duration: '03:40:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'Jyly Admin 2'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Jyly Admin 2'
    }
  }
}

resource PatchingSVC_928151fd_7bc6_452a_ae7b_2bb761dbfea8 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '928151fd-7bc6-452a-ae7b-2bb761dbfea8'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"72617fc7-f5af-4845-a037-d0319cfa42a9\\":\\"dcv-dmzdc02.pikedmz.local\\",\\"217a5d6e-d298-4249-b785-751595ccf9c2\\":\\"DCV-DMZWEB03\\",\\"0fcc004f-12f8-4e4a-ab49-ca229c65d88c\\":\\"DCV-DMZSQLCL02.pikedmz.local\\",\\"d8b66986-0e98-47a0-b395-a0376428a72d\\":\\"DCV-DMZWEBAPP03\\",\\"9eead3bf-87d7-454a-aa42-6779c5ba9aa8\\":\\"DCV-DMZSQLCL02\\",\\"9f915210-24c3-415b-b4e8-9cbccb82550c\\":\\"DCV-ADFSPROXY02\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'dcv-dmzdc02.pikedmz.local_72617fc7-f5af-4845-a037-d0319cfa42a9=Windows;DCV-DMZWEB03_217a5d6e-d298-4249-b785-751595ccf9c2=Windows;DCV-DMZSQLCL02.pikedmz.local_0fcc004f-12f8-4e4a-ab49-ca229c65d88c=Windows;DCV-DMZWEBAPP03_d8b66986-0e98-47a0-b395-a0376428a72d=Windows;DCV-DMZSQLCL02_9eead3bf-87d7-454a-aa42-6779c5ba9aa8=Windows;DCV-ADFSPROXY02_9f915210-24c3-415b-b4e8-9cbccb82550c=Windows'
      Duration: '03:40:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'Feb2018rd2'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Feb2018rd2'
    }
  }
}

resource PatchingSVC_92d52903_dfd8_4d18_9311_ad5057567bde 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '92d52903-dfd8-4d18-9311-ad5057567bde'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"35fd6e38-65a2-4c5e-a0fa-9408692be112\\":\\"DCV-TALEOCONN.pike.com\\",\\"ce0c6ee9-b63e-42b5-9032-c788b21e567a\\":\\"DCV-SQLCL01.pike.com\\",\\"c62002be-b8ab-405f-a6c2-d71ccd55918c\\":\\"MTAV-EVDIDNS02\\",\\"8c772c23-f36e-41da-8e51-b32fa84e137e\\":\\"DCV-PIKESTORM\\",\\"6e4308b2-b2c7-4d89-89e7-129172df930f\\":\\"MTAV-XEN3203.pike.com\\",\\"6add3b5e-951c-45a9-b9a8-2807a49a0c45\\":\\"DCV-DMZWEB01\\",\\"efbc0c82-268b-4c50-8e32-883d5f2dfd27\\":\\"DCV-LIC-ASPEN.pike.com\\",\\"c5d35fbc-a003-458f-9cc8-88170cc5a87d\\":\\"MTAV-XEN3201.pike.com\\",\\"a0d48526-ef83-4995-b936-89c840e11485\\":\\"MTAV-XENWEB02.pike.com\\",\\"f9c77051-3757-4004-b325-aa97cfa3a6fb\\":\\"MTAV-XEN6402.pike.com\\",\\"0ae9f4ce-b5f2-41cd-b452-0b17516a2d55\\":\\"MTAV-XEN32PROF.pike.com\\",\\"e0998bf8-01c5-460a-b2bf-a18b28964f09\\":\\"MTAV-XENLIC.pike.com\\",\\"65a07613-e0a3-4a44-b0f5-0a9a82201183\\":\\"DCV-PikeStorm03\\",\\"ebfd1060-5650-4d27-a996-c866434727b9\\":\\"PHXV-PRINT01.pike.com\\",\\"3fc44ec8-7842-4280-bdf7-9403a2a365bf\\":\\"PBGV-PRINT01.pike.com\\",\\"561c19c4-3950-42ed-992f-3ca17f2bf3f9\\":\\"DC-FLEETWAVE.pike.com\\",\\"25e36f05-cf36-490e-913b-2b968d4e8328\\":\\"DULV-PRINT01.pike.com\\",\\"11fb385a-2426-4303-ae1f-e45b6b6147bf\\":\\"LONV-PRINT01.pike.com\\",\\"619634a8-ef37-4f00-a0a1-e5eff29ac688\\":\\"MTAV-XEN64PROF.pike.com\\",\\"1fef16ba-bfea-4dfb-9799-1e00add69999\\":\\"DCV-SHRTEL-LAB.pike.com\\",\\"fcdbcc59-f7af-435a-9036-8fadfd638192\\":\\"DCV-SW-NTADATA.pike.com\\",\\"661be8e8-d20b-413d-b143-c5d11855ec45\\":\\"DCV-PikeStorm02\\",\\"ce6ce690-3720-41fd-9b9e-65061e5c456e\\":\\"DCV-PAPERCUT.pike.com\\",\\"7c518b1b-0662-45fe-8de3-9ca3a035e12e\\":\\"DCV-SW-ORIONSQL.pike.com\\",\\"d759d2c0-0a47-429e-b869-4ebd1b3e1516\\":\\"DCV-DMZSQLCL01\\",\\"3aa3f0ca-8133-41f4-bbdc-aa1e3a78b988\\":\\"DCV-365HYBRID.pike.com\\",\\"db177438-989e-44d7-81bd-df4b435771b9\\":\\"DCV-SFTP01.pike.com\\",\\"56206317-03ce-4be5-b2f5-1d41948756a8\\":\\"MTAV-XEN3204.pike.com\\",\\"7e43dae4-4fc2-4bc8-be3f-17d1950f26fe\\":\\"DCV-PRINT01.pike.com\\",\\"8200de14-5795-4deb-8a3e-b2c7548370bc\\":\\"MTAV-REPORTS3.pike.com\\",\\"e4dcddaa-a81b-4616-b93d-2b9fb8600803\\":\\"PHX-GATE.pike.com\\",\\"63ba0748-f4ab-4d2b-992a-01e2e2e6271c\\":\\"DCV-VIEWCON02.pike.com\\",\\"0cac8010-d061-49cd-9127-9d8d2628ecb7\\":\\"MTAV-XEN3206.pike.com\\",\\"9ae90d5c-cd40-45df-bd85-6aa663395013\\":\\"DCV-DMZDC01.pikedmz.local\\",\\"d0efde49-d8c6-4ccf-9a04-aeae66dd6738\\":\\"DCV-SW-ORIONAPP.pike.com\\",\\"6ed27472-b4e1-4784-8237-65e75b7e072e\\":\\"DCV-KIWI\\",\\"4c9000e6-d2d1-41a6-8ed5-9de891afad1f\\":\\"DCV-PikeStorm01\\",\\"be96795e-2586-46e1-b469-b0b4027dca56\\":\\"DCV-VIEWCON01.pike.com\\",\\"9eead3bf-87d7-454a-aa42-6779c5ba9aa8\\":\\"DCV-DMZSQLCL02\\",\\"72617fc7-f5af-4845-a037-d0319cfa42a9\\":\\"dcv-dmzdc02.pikedmz.local\\",\\"8c069b1e-0770-496a-9c6e-e7681c30dd73\\":\\"DCV-SW-NTM.pike.com\\",\\"436e9297-69f8-422f-a5c7-04651302e4d1\\":\\"DCV-PRTGPRBATT.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-TALEOCONN.pike.com_35fd6e38-65a2-4c5e-a0fa-9408692be112=Windows;DCV-SQLCL01.pike.com_ce0c6ee9-b63e-42b5-9032-c788b21e567a=Windows;MTAV-EVDIDNS02_c62002be-b8ab-405f-a6c2-d71ccd55918c=Windows;DCV-PIKESTORM_8c772c23-f36e-41da-8e51-b32fa84e137e=Windows;MTAV-XEN3203.pike.com_6e4308b2-b2c7-4d89-89e7-129172df930f=Windows;DCV-DMZWEB01_6add3b5e-951c-45a9-b9a8-2807a49a0c45=Windows;DCV-LIC-ASPEN.pike.com_efbc0c82-268b-4c50-8e32-883d5f2dfd27=Windows;MTAV-XEN3201.pike.com_c5d35fbc-a003-458f-9cc8-88170cc5a87d=Windows;MTAV-XENWEB02.pike.com_a0d48526-ef83-4995-b936-89c840e11485=Windows;MTAV-XEN6402.pike.com_f9c77051-3757-4004-b325-aa97cfa3a6fb=Windows;MTAV-XEN32PROF.pike.com_0ae9f4ce-b5f2-41cd-b452-0b17516a2d55=Windows;MTAV-XENLIC.pike.com_e0998bf8-01c5-460a-b2bf-a18b28964f09=Windows;DCV-PikeStorm03_65a07613-e0a3-4a44-b0f5-0a9a82201183=Windows;PHXV-PRINT01.pike.com_ebfd1060-5650-4d27-a996-c866434727b9=Windows;PBGV-PRINT01.pike.com_3fc44ec8-7842-4280-bdf7-9403a2a365bf=Windows;DC-FLEETWAVE.pike.com_561c19c4-3950-42ed-992f-3ca17f2bf3f9=Windows;DULV-PRINT01.pike.com_25e36f05-cf36-490e-913b-2b968d4e8328=Windows;LONV-PRINT01.pike.com_11fb385a-2426-4303-ae1f-e45b6b6147bf=Windows;MTAV-XEN64PROF.pike.com_619634a8-ef37-4f00-a0a1-e5eff29ac688=Windows;DCV-SHRTEL-LAB.pike.com_1fef16ba-bfea-4dfb-9799-1e00add69999=Windows;DCV-SW-NTADATA.pike.com_fcdbcc59-f7af-435a-9036-8fadfd638192=Windows;DCV-PikeStorm02_661be8e8-d20b-413d-b143-c5d11855ec45=Windows;DCV-PAPERCUT.pike.com_ce6ce690-3720-41fd-9b9e-65061e5c456e=Windows;DCV-SW-ORIONSQL.pike.com_7c518b1b-0662-45fe-8de3-9ca3a035e12e=Windows;DCV-DMZSQLCL01_d759d2c0-0a47-429e-b869-4ebd1b3e1516=Windows;DCV-365HYBRID.pike.com_3aa3f0ca-8133-41f4-bbdc-aa1e3a78b988=Windows;DCV-SFTP01.pike.com_db177438-989e-44d7-81bd-df4b435771b9=Windows;MTAV-XEN3204.pike.com_56206317-03ce-4be5-b2f5-1d41948756a8=Windows;DCV-PRINT01.pike.com_7e43dae4-4fc2-4bc8-be3f-17d1950f26fe=Windows;MTAV-REPORTS3.pike.com_8200de14-5795-4deb-8a3e-b2c7548370bc=Windows;PHX-GATE.pike.com_e4dcddaa-a81b-4616-b93d-2b9fb8600803=Windows;DCV-VIEWCON02.pike.com_63ba0748-f4ab-4d2b-992a-01e2e2e6271c=Windows;MTAV-XEN3206.pike.com_0cac8010-d061-49cd-9127-9d8d2628ecb7=Windows;DCV-DMZDC01.pikedmz.local_9ae90d5c-cd40-45df-bd85-6aa663395013=Windows;DCV-SW-ORIONAPP.pike.com_d0efde49-d8c6-4ccf-9a04-aeae66dd6738=Windows;DCV-KIWI_6ed27472-b4e1-4784-8237-65e75b7e072e=Windows;DCV-PikeStorm01_4c9000e6-d2d1-41a6-8ed5-9de891afad1f=Windows;DCV-VIEWCON01.pike.com_be96795e-2586-46e1-b469-b0b4027dca56=Windows;DCV-DMZSQLCL02_9eead3bf-87d7-454a-aa42-6779c5ba9aa8=Windows;dcv-dmzdc02.pikedmz.local_72617fc7-f5af-4845-a037-d0319cfa42a9=Windows;DCV-SW-NTM.pike.com_8c069b1e-0770-496a-9c6e-e7681c30dd73=Windows;DCV-PRTGPRBATT.pike.com_436e9297-69f8-422f-a5c7-04651302e4d1=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'catchup'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'catchup'
    }
  }
}

resource PatchingSVC_96057617_0ff7_4106_aba5_cc9a825e53b5 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '96057617-0ff7-4106-aba5-cc9a825e53b5'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"65e3f98e-60df-4095-bde7-a7f642892ac3\\":\\"DCV-SCCMVMM.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-SCCMVMM.pike.com_65e3f98e-60df-4095-bde7-a7f642892ac3=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'SCCM VMM'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'SCCM VMM'
    }
  }
}

resource PatchingSVC_961cd8c8_8d71_403b_a3d2_637c5952fe25 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '961cd8c8-8d71-403b-a3d2-637c5952fe25'
  properties: {
    parameters: {
      ComputerIdList: 'DCV-SCCMCFS.pike.com_381c2d57-fd22-420f-a063-9a46d74ff4fd=Windows;DCV-SCCMSUP.pike.com_d09bbc89-a214-45e8-8248-6a0b83c0b60b=Windows;DCV-SCCMVMM.pike.com_8544f5eb-a7ef-4397-8670-2b14f0ebbe25=Windows;DCV-SageApp.pike.com_a2a3dc2d-92de-4094-887c-b4dbc1ab64cd=Windows;DCV-SageTerm.pike.com_82268adb-cbaa-4bb1-ad9c-9050873c4b1b=Windows;DCV-SECREPORT.pike.com_0aac0f9d-d623-465e-8b6f-51186664c638=Windows;DCV-SSRS01.pike.com_f04a9f39-58dd-4b8a-b3cf-43c47cfa4332=Windows;DCV-SSRS02.pike.com_061fcd24-4fdb-4c9e-a2c0-0a58fbf628f4=Windows;DCV-VIPAPP16.pike.com_9908cfe7-94a1-4266-a5e3-982ad65ccfcc=Windows;ADDV-DC01.pike.com_90813989-d8ff-4cef-99b2-a9ea72185762=Windows;ADDV-PRINT01.pike.com_24b9cd9d-d621-4a64-96ef-b9196a092274=Windows;ATLV-DC01.pike.com_3c61a22b-dbd8-4078-82c1-76a1e8018616=Windows;ATLV-PRINT01.pike.com_5e46df40-bd8a-44a7-a4d8-8b3e4c7fd7cc=Windows;AUSTV-DC01.pike.com_271cfd98-aed5-466b-a1f8-6a65ff2b3718=Windows;AUSTV-PRINT01.pike.com_66851574-c850-4317-8eab-d3ac86c6ef4e=Windows;BIRV-PRINT01.pike.com_de7de9ba-8aab-4b04-950c-9a876a28dc74=Windows;BURV-PRINT01.pike.com_771b9540-b848-44ed-8441-7f377dec0ea4=Windows;BURV-PRTGPRB.pike.com_f1bb6d04-ca06-4695-ada8-4314cdf210bf=Windows;DCV-PAPERCUT.pike.com_ce6ce690-3720-41fd-9b9e-65061e5c456e=Windows;DCV-PCS.pike.com_0d46ae3f-0b0e-4d14-9ea2-8370312446dd=Windows;DCV-PCSBI.pike.com_aac1f02b-e6dc-4b0f-bb2c-6cab5c0e6897=Windows;DCV-PCSDP.pike.com_1a53daad-a445-4943-b3be-2a87e9df47f3=Windows;DCV-PCSRA.pike.com_2d0f1d6e-440f-4a8a-bc3a-3044ff542080=Windows;DCV-PCSWEB.pike.com_845dc39b-f069-483b-99b2-d6972fa290d8=Windows;DCV-PKWEBSER.pike.com_ff498745-68ca-4750-9cc1-c301085943b4=Windows;DCV-PRINT01.pike.com_7e43dae4-4fc2-4bc8-be3f-17d1950f26fe=Windows;DCV-PROFILES01.pike.com_6dfba5f2-4455-4a53-b9aa-bf3b3ca88865=Windows;DCV-SCHDFTP.pike.com_13a5c590-e068-47aa-ad76-e24d593d5fe6=Windows;DCV-SFTP01.pike.com_db177438-989e-44d7-81bd-df4b435771b9=Windows;DCV-SHRTEL-LAB.pike.com_1fef16ba-bfea-4dfb-9799-1e00add69999=Windows;DCV-STISIDEV01.pike.com_ca6f66cd-4df1-4077-af6a-2c23cc0f0e51=Windows;DCV-STISIDEV02.pike.com_b12bced5-8d9a-4634-a39c-4644484544ba=Windows;DCV-SW-NTADATA.pike.com_fcdbcc59-f7af-435a-9036-8fadfd638192=Windows;DCV-SW-NTM.pike.com_8c069b1e-0770-496a-9c6e-e7681c30dd73=Windows;DCV-SW-ORIONAPP.pike.com_d0efde49-d8c6-4ccf-9a04-aeae66dd6738=Windows;DCV-VDI-File01.pike.com_678f40a6-8878-4780-b837-dc1276a9fe03=Windows;DCV-VIEWCON01.pike.com_be96795e-2586-46e1-b469-b0b4027dca56=Windows;DCV-VIEWCON02.pike.com_63ba0748-f4ab-4d2b-992a-01e2e2e6271c=Windows;DCV-VIEWCON03.pike.com_95a1cca8-d4a6-4ed6-942b-21e0c551c0f7=Windows;DCV-VIEWCON04.pike.com_445990bf-47a6-4406-8107-bc481ee3cd32=Windows;FLOV-PRINT01.pike.com_d198cc76-a237-46a1-9a00-9785d00475ed=Windows;PEBV-PRINT01.pike.com_c1500a19-0dcc-47b5-82f5-0e7720f4caec=Windows;ROAV-DC01.pike.com_50cf61e8-9ac5-4bcf-96b5-1fec8ebc9786=Windows;ROAV-PRINT01.pike.com_d6154b27-c72f-45ae-b72c-0774fdf2faf1=Windows;SHRV-DC01.pike.com_c535f735-b4bc-4882-89a2-2f8bfbd90c85=Windows;UPLV-DC01.pike.com_e088db49-387b-4ab1-b23e-0ec08b136768=Windows;UPLV-PRINT01.pike.com_0375cc69-d5cd-4fc9-9eb5-d0c0fa7d1154=Windows;WILV-FILE01.pike.com_89db21c3-d8c5-495d-be4f-c246478bc651=Windows;WILV-PRINT01.pike.com_dce26ae0-34cc-42e6-b178-00551ce2cf3a=Windows'
      Duration: '06:00:00'
      GroupNameToIdMap: '"{\\"DCV-SCCMCFS.pike.com_381c2d57-fd22-420f-a063-9a46d74ff4fd\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMCFS\\",\\"DCV-SCCMSUP.pike.com_d09bbc89-a214-45e8-8248-6a0b83c0b60b\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-SCCM/providers/Microsoft.Compute/virtualMachines/DCV-SCCMSUP\\",\\"DCV-SCCMVMM.pike.com_8544f5eb-a7ef-4397-8670-2b14f0ebbe25\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMVMM\\",\\"DCV-SageApp.pike.com_a2a3dc2d-92de-4094-887c-b4dbc1ab64cd\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-SageApp\\",\\"DCV-SageTerm.pike.com_82268adb-cbaa-4bb1-ad9c-9050873c4b1b\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-SageTerm\\",\\"DCV-SECREPORT.pike.com_0aac0f9d-d623-465e-8b6f-51186664c638\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-SECREPORT\\",\\"DCV-SSRS01.pike.com_f04a9f39-58dd-4b8a-b3cf-43c47cfa4332\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-SSRS01\\",\\"DCV-SSRS02.pike.com_061fcd24-4fdb-4c9e-a2c0-0a58fbf628f4\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-SSRS02\\",\\"DCV-VIPAPP16.pike.com_9908cfe7-94a1-4266-a5e3-982ad65ccfcc\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-VIPAPP16\\",\\"ADDV-DC01.pike.com_90813989-d8ff-4cef-99b2-a9ea72185762\\":\\"ADDV-DC01.pike.com\\",\\"ADDV-PRINT01.pike.com_24b9cd9d-d621-4a64-96ef-b9196a092274\\":\\"ADDV-PRINT01.pike.com\\",\\"ATLV-DC01.pike.com_3c61a22b-dbd8-4078-82c1-76a1e8018616\\":\\"ATLV-DC01.pike.com\\",\\"ATLV-PRINT01.pike.com_5e46df40-bd8a-44a7-a4d8-8b3e4c7fd7cc\\":\\"ATLV-PRINT01.pike.com\\",\\"AUSTV-DC01.pike.com_271cfd98-aed5-466b-a1f8-6a65ff2b3718\\":\\"AUSTV-DC01.pike.com\\",\\"AUSTV-PRINT01.pike.com_66851574-c850-4317-8eab-d3ac86c6ef4e\\":\\"AUSTV-PRINT01.pike.com\\",\\"BIRV-PRINT01.pike.com_de7de9ba-8aab-4b04-950c-9a876a28dc74\\":\\"BIRV-PRINT01.pike.com\\",\\"BURV-PRINT01.pike.com_771b9540-b848-44ed-8441-7f377dec0ea4\\":\\"BURV-PRINT01.pike.com\\",\\"BURV-PRTGPRB.pike.com_f1bb6d04-ca06-4695-ada8-4314cdf210bf\\":\\"BURV-PRTGPRB.pike.com\\",\\"DCV-PAPERCUT.pike.com_ce6ce690-3720-41fd-9b9e-65061e5c456e\\":\\"DCV-PAPERCUT.pike.com\\",\\"DCV-PCS.pike.com_0d46ae3f-0b0e-4d14-9ea2-8370312446dd\\":\\"DCV-PCS.pike.com\\",\\"DCV-PCSBI.pike.com_aac1f02b-e6dc-4b0f-bb2c-6cab5c0e6897\\":\\"DCV-PCSBI.pike.com\\",\\"DCV-PCSDP.pike.com_1a53daad-a445-4943-b3be-2a87e9df47f3\\":\\"DCV-PCSDP.pike.com\\",\\"DCV-PCSRA.pike.com_2d0f1d6e-440f-4a8a-bc3a-3044ff542080\\":\\"DCV-PCSRA.pike.com\\",\\"DCV-PCSWEB.pike.com_845dc39b-f069-483b-99b2-d6972fa290d8\\":\\"DCV-PCSWEB.pike.com\\",\\"DCV-PKWEBSER.pike.com_ff498745-68ca-4750-9cc1-c301085943b4\\":\\"DCV-PKWEBSER.pike.com\\",\\"DCV-PRINT01.pike.com_7e43dae4-4fc2-4bc8-be3f-17d1950f26fe\\":\\"DCV-PRINT01.pike.com\\",\\"DCV-PROFILES01.pike.com_6dfba5f2-4455-4a53-b9aa-bf3b3ca88865\\":\\"DCV-PROFILES01.pike.com\\",\\"DCV-SCHDFTP.pike.com_13a5c590-e068-47aa-ad76-e24d593d5fe6\\":\\"DCV-SCHDFTP.pike.com\\",\\"DCV-SFTP01.pike.com_db177438-989e-44d7-81bd-df4b435771b9\\":\\"DCV-SFTP01.pike.com\\",\\"DCV-SHRTEL-LAB.pike.com_1fef16ba-bfea-4dfb-9799-1e00add69999\\":\\"DCV-SHRTEL-LAB.pike.com\\",\\"DCV-STISIDEV01.pike.com_ca6f66cd-4df1-4077-af6a-2c23cc0f0e51\\":\\"DCV-STISIDEV01.pike.com\\",\\"DCV-STISIDEV02.pike.com_b12bced5-8d9a-4634-a39c-4644484544ba\\":\\"DCV-STISIDEV02.pike.com\\",\\"DCV-SW-NTADATA.pike.com_fcdbcc59-f7af-435a-9036-8fadfd638192\\":\\"DCV-SW-NTADATA.pike.com\\",\\"DCV-SW-NTM.pike.com_8c069b1e-0770-496a-9c6e-e7681c30dd73\\":\\"DCV-SW-NTM.pike.com\\",\\"DCV-SW-ORIONAPP.pike.com_d0efde49-d8c6-4ccf-9a04-aeae66dd6738\\":\\"DCV-SW-ORIONAPP.pike.com\\",\\"DCV-VDI-File01.pike.com_678f40a6-8878-4780-b837-dc1276a9fe03\\":\\"DCV-VDI-File01.pike.com\\",\\"DCV-VIEWCON01.pike.com_be96795e-2586-46e1-b469-b0b4027dca56\\":\\"DCV-VIEWCON01.pike.com\\",\\"DCV-VIEWCON02.pike.com_63ba0748-f4ab-4d2b-992a-01e2e2e6271c\\":\\"DCV-VIEWCON02.pike.com\\",\\"DCV-VIEWCON03.pike.com_95a1cca8-d4a6-4ed6-942b-21e0c551c0f7\\":\\"DCV-VIEWCON03.pike.com\\",\\"DCV-VIEWCON04.pike.com_445990bf-47a6-4406-8107-bc481ee3cd32\\":\\"DCV-VIEWCON04.pike.com\\",\\"FLOV-PRINT01.pike.com_d198cc76-a237-46a1-9a00-9785d00475ed\\":\\"FLOV-PRINT01.pike.com\\",\\"PEBV-PRINT01.pike.com_c1500a19-0dcc-47b5-82f5-0e7720f4caec\\":\\"PEBV-PRINT01.pike.com\\",\\"ROAV-DC01.pike.com_50cf61e8-9ac5-4bcf-96b5-1fec8ebc9786\\":\\"ROAV-DC01.pike.com\\",\\"ROAV-PRINT01.pike.com_d6154b27-c72f-45ae-b72c-0774fdf2faf1\\":\\"ROAV-PRINT01.pike.com\\",\\"SHRV-DC01.pike.com_c535f735-b4bc-4882-89a2-2f8bfbd90c85\\":\\"SHRV-DC01.pike.com\\",\\"UPLV-DC01.pike.com_e088db49-387b-4ab1-b23e-0ec08b136768\\":\\"UPLV-DC01.pike.com\\",\\"UPLV-PRINT01.pike.com_0375cc69-d5cd-4fc9-9eb5-d0c0fa7d1154\\":\\"UPLV-PRINT01.pike.com\\",\\"WILV-FILE01.pike.com_89db21c3-d8c5-495d-be4f-c246478bc651\\":\\"WILV-FILE01.pike.com\\",\\"WILV-PRINT01.pike.com_dce26ae0-34cc-42e6-b178-00551ce2cf3a\\":\\"WILV-PRINT01.pike.com\\"}"'
      SoftwareUpdateConfigurationName: '"patch 3 and 2"'
      SoftwareUpdateConfigurationSettings: '"{\\"OperatingSystem\\":1,\\"WindowsConfiguration\\":{\\"UpdateCategories\\":1,\\"ExcludedKBNumbers\\":null,\\"IncludedKBNumbers\\":null,\\"RebootSetting\\":\\"Never\\"},\\"LinuxConfiguration\\":null,\\"Targets\\":null,\\"NonAzureComputerNames\\":[\\"DCV-PRINT01.pike.com\\",\\"BURV-PRTGPRB.pike.com\\",\\"DCV-PCSDP.pike.com\\",\\"DCV-SFTP01.pike.com\\",\\"DCV-SW-ORIONAPP.pike.com\\",\\"DCV-STISIDEV01.pike.com\\",\\"DCV-PKWEBSER.pike.com\\",\\"BIRV-PRINT01.pike.com\\",\\"ATLV-DC01.pike.com\\",\\"AUSTV-PRINT01.pike.com\\",\\"ADDV-DC01.pike.com\\",\\"DCV-PCSBI.pike.com\\",\\"DCV-SCHDFTP.pike.com\\",\\"SHRV-DC01.pike.com\\",\\"DCV-SW-NTADATA.pike.com\\",\\"DCV-STISIDEV02.pike.com\\",\\"WILV-FILE01.pike.com\\",\\"FLOV-PRINT01.pike.com\\",\\"DCV-VIEWCON03.pike.com\\",\\"ATLV-PRINT01.pike.com\\",\\"DCV-VIEWCON01.pike.com\\",\\"DCV-SHRTEL-LAB.pike.com\\",\\"ADDV-PRINT01.pike.com\\",\\"DCV-PCS.pike.com\\",\\"BURV-PRINT01.pike.com\\",\\"AUSTV-DC01.pike.com\\",\\"ROAV-PRINT01.pike.com\\",\\"ROAV-DC01.pike.com\\",\\"DCV-VDI-File01.pike.com\\",\\"DCV-PCSWEB.pike.com\\",\\"UPLV-PRINT01.pike.com\\",\\"UPLV-DC01.pike.com\\",\\"PEBV-PRINT01.pike.com\\",\\"DCV-VIEWCON02.pike.com\\",\\"DCV-PROFILES01.pike.com\\",\\"DCV-PCSRA.pike.com\\",\\"DCV-VIEWCON04.pike.com\\",\\"WILV-PRINT01.pike.com\\",\\"DCV-SW-NTM.pike.com\\",\\"DCV-PAPERCUT.pike.com\\"],\\"AzureVirtualMachines\\":[\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMCFS\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-SSRS02\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMVMM\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-SSRS01\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-SCCM/providers/Microsoft.Compute/virtualMachines/DCV-SCCMSUP\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-VIPAPP16\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-SageTerm\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-SECREPORT\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-SageApp\\"],\\"Duration\\":\\"06:00:00\\"}"'
      Tasks: '"{\\"preTask\\":null,\\"postTask\\":null}"'
      WorkspaceID: '00000000-0000-0000-0000-000000000000'
      scheduleName: 'patch 3 and 2_996b8707-c19e-4b9a-aefd-0167911f9b0b'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'patch 3 and 2_996b8707-c19e-4b9a-aefd-0167911f9b0b'
    }
  }
}

resource PatchingSVC_9dce4df5_3b8b_4871_acf0_4acc61c4cace 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '9dce4df5-3b8b-4871-acf0-4acc61c4cace'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"fcb4f98f-6921-4e79-bb3e-35584b171c11\\":\\"AZUV-DMZWEBSTG\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'AZUV-DMZWEBSTG_fcb4f98f-6921-4e79-bb3e-35584b171c11=Windows'
      Duration: '03:42:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'AZY Dev Jan'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'AZY Dev Jan'
    }
  }
}

resource PatchingSVC_9df5dd47_aea7_4b93_aa68_1b587f6e5215 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '9df5dd47-aea7-4b93-aa68-1b587f6e5215'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"b4902c47-2df6-4c83-921d-5095f2e9d451\\":\\"DCV-DMZWEBAPP01\\",\\"6f12d8c2-e677-450a-8c59-654b9efd3c3b\\":\\"DCV-DMZWEB02\\",\\"86898ead-c2d5-4697-bdfb-07c131388524\\":\\"DCV-FLEETDATA\\",\\"f9e5521d-be96-4413-a9b5-f9012a7ec770\\":\\"DCV-DMZMYSQL\\",\\"3476b79c-4f0d-4964-ba62-0f2095910cd9\\":\\"DCV-ADFSPROXY01\\",\\"6add3b5e-951c-45a9-b9a8-2807a49a0c45\\":\\"DCV-DMZWEB01\\",\\"72617fc7-f5af-4845-a037-d0319cfa42a9\\":\\"dcv-dmzdc02.pikedmz.local\\",\\"1b604113-cb81-4a36-9ea7-3ae253f821ac\\":\\"DCV-DMZSQL\\",\\"791675eb-a27e-4324-97c7-4b81f0b149f7\\":\\"DCV-Webfile01\\",\\"d759d2c0-0a47-429e-b869-4ebd1b3e1516\\":\\"DCV-DMZSQLCL01\\",\\"d8b66986-0e98-47a0-b395-a0376428a72d\\":\\"DCV-DMZWEBAPP03\\",\\"e9b82451-9984-421b-8e1b-0622ccc5d19c\\":\\"MTAV-REMOTE\\",\\"9c7f6a74-fe49-4e9a-b57f-136aa2346a37\\":\\"DC-DMZWEB\\",\\"6ed27472-b4e1-4784-8237-65e75b7e072e\\":\\"DCV-KIWI\\",\\"db36b5e4-c24d-4763-9493-42f5e911920e\\":\\"DCV-DMZWEB1601\\",\\"217a5d6e-d298-4249-b785-751595ccf9c2\\":\\"DCV-DMZWEB03\\",\\"8207fcfa-f10a-4969-a170-09ea18c572ef\\":\\"DCV-VALIDATION\\",\\"561c19c4-3950-42ed-992f-3ca17f2bf3f9\\":\\"DC-FLEETWAVE.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-DMZWEBAPP01_b4902c47-2df6-4c83-921d-5095f2e9d451=Windows;DCV-DMZWEB02_6f12d8c2-e677-450a-8c59-654b9efd3c3b=Windows;DCV-FLEETDATA_86898ead-c2d5-4697-bdfb-07c131388524=Windows;DCV-DMZMYSQL_f9e5521d-be96-4413-a9b5-f9012a7ec770=Windows;DCV-ADFSPROXY01_3476b79c-4f0d-4964-ba62-0f2095910cd9=Windows;DCV-DMZWEB01_6add3b5e-951c-45a9-b9a8-2807a49a0c45=Windows;dcv-dmzdc02.pikedmz.local_72617fc7-f5af-4845-a037-d0319cfa42a9=Windows;DCV-DMZSQL_1b604113-cb81-4a36-9ea7-3ae253f821ac=Windows;DCV-Webfile01_791675eb-a27e-4324-97c7-4b81f0b149f7=Windows;DCV-DMZSQLCL01_d759d2c0-0a47-429e-b869-4ebd1b3e1516=Windows;DCV-DMZWEBAPP03_d8b66986-0e98-47a0-b395-a0376428a72d=Windows;MTAV-REMOTE_e9b82451-9984-421b-8e1b-0622ccc5d19c=Windows;DC-DMZWEB_9c7f6a74-fe49-4e9a-b57f-136aa2346a37=Windows;DCV-KIWI_6ed27472-b4e1-4784-8237-65e75b7e072e=Windows;DCV-DMZWEB1601_db36b5e4-c24d-4763-9493-42f5e911920e=Windows;DCV-DMZWEB03_217a5d6e-d298-4249-b785-751595ccf9c2=Windows;DCV-VALIDATION_8207fcfa-f10a-4969-a170-09ea18c572ef=Windows;DC-FLEETWAVE.pike.com_561c19c4-3950-42ed-992f-3ca17f2bf3f9=Windows'
      Duration: '02:40:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'April Prod 1'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'April Prod 1'
    }
  }
}

resource PatchingSVC_9f8c1e96_1dfd_4ac6_9d2c_05f3cdf71c6c 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '9f8c1e96-1dfd-4ac6-9d2c-05f3cdf71c6c'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"ca2913d6-2d9f-40c9-bcaf-859742411aa6\\":\\"DCV-LIC-MILSOFT.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-LIC-MILSOFT.pike.com_ca2913d6-2d9f-40c9-bcaf-859742411aa6=Windows'
      Duration: '03:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'Milsoft'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Milsoft'
    }
  }
}

resource PatchingSVC_9fc6439f_7e7c_4841_8d7a_fcc824ee9243 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: '9fc6439f-7e7c-4841-8d7a-fcc824ee9243'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"a95496a6-ceaa-4edb-87d4-427c89d38b3a\\":\\"DCV-VALIDATEDEV\\",\\"14ebfb4f-ecbd-46e5-b933-970b7d77c438\\":\\"DCV-DMZAPPDEV\\",\\"5df50052-8ee4-425b-b44d-fdb2ede7f09a\\":\\"DCV-VALIDATESTG\\",\\"399e44e2-54f7-4ae3-8f3c-94858da7414d\\":\\"DCV-DMZSQLDEV\\",\\"5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713\\":\\"DCV-DMZWEBAPPDEV\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-VALIDATEDEV_a95496a6-ceaa-4edb-87d4-427c89d38b3a=Windows;DCV-DMZAPPDEV_14ebfb4f-ecbd-46e5-b933-970b7d77c438=Windows;DCV-VALIDATESTG_5df50052-8ee4-425b-b44d-fdb2ede7f09a=Windows;DCV-DMZSQLDEV_399e44e2-54f7-4ae3-8f3c-94858da7414d=Windows;DCV-DMZWEBAPPDEV_5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713=Windows'
      Duration: '03:42:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'Jan Dev DMZ'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Jan Dev DMZ'
    }
  }
}

resource PatchingSVC_a04ea9df_1002_4cdf_b56c_f8d4155d7578 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'a04ea9df-1002-4cdf-b56c-f8d4155d7578'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"fcb4f98f-6921-4e79-bb3e-35584b171c11\\":\\"AZUV-DMZWEBSTG\\",\\"14ebfb4f-ecbd-46e5-b933-970b7d77c438\\":\\"DCV-DMZAPPDEV\\",\\"657c7c75-29e8-4bf7-af5e-cbe7c3c72e1a\\":\\"DCV-REMOTESTAGE.pike.com\\",\\"399e44e2-54f7-4ae3-8f3c-94858da7414d\\":\\"DCV-DMZSQLDEV\\",\\"5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713\\":\\"DCV-DMZWEBAPPDEV\\",\\"18768c5a-69a0-43bf-97d9-04137bda4139\\":\\"DCV-FleetwaveD.pike.com\\",\\"21be5d73-32a8-42b2-95cd-d4650781667f\\":\\"DCV-RPMLDev.pike.com\\",\\"514d441e-5f14-4ded-bc73-e489c0064f71\\":\\"DCV-REMOTEDEV.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'AZUV-DMZWEBSTG_fcb4f98f-6921-4e79-bb3e-35584b171c11=Windows;DCV-DMZAPPDEV_14ebfb4f-ecbd-46e5-b933-970b7d77c438=Windows;DCV-REMOTESTAGE.pike.com_657c7c75-29e8-4bf7-af5e-cbe7c3c72e1a=Windows;DCV-DMZSQLDEV_399e44e2-54f7-4ae3-8f3c-94858da7414d=Windows;DCV-DMZWEBAPPDEV_5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713=Windows;DCV-FleetwaveD.pike.com_18768c5a-69a0-43bf-97d9-04137bda4139=Windows;DCV-RPMLDev.pike.com_21be5d73-32a8-42b2-95cd-d4650781667f=Windows;DCV-REMOTEDEV.pike.com_514d441e-5f14-4ded-bc73-e489c0064f71=Windows'
      Duration: '03:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'May devstg'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'May devstg'
    }
  }
}

resource PatchingSVC_a0f1f21c_4ebe_42f1_800a_06ad5f1d9273 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'a0f1f21c-4ebe-42f1-800a-06ad5f1d9273'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"db36b5e4-c24d-4763-9493-42f5e911920e\\":\\"DCV-DMZWEB1601\\",\\"1b604113-cb81-4a36-9ea7-3ae253f821ac\\":\\"DCV-DMZSQL\\",\\"10fbce6e-a59c-427a-9e38-3e0f7f29d96a\\":\\"DCV-AZSTGPRTG.pike.com\\",\\"d8b66986-0e98-47a0-b395-a0376428a72d\\":\\"DCV-DMZWEBAPP03\\",\\"d7f51953-93c1-464c-9199-26d0737de468\\":\\"DCV-AZDMZPRTG\\",\\"b4902c47-2df6-4c83-921d-5095f2e9d451\\":\\"DCV-DMZWEBAPP01\\",\\"791675eb-a27e-4324-97c7-4b81f0b149f7\\":\\"DCV-Webfile01\\",\\"8207fcfa-f10a-4969-a170-09ea18c572ef\\":\\"DCV-VALIDATION\\",\\"f9e5521d-be96-4413-a9b5-f9012a7ec770\\":\\"DCV-DMZMYSQL\\",\\"bdb118ae-8cbd-465c-8fe3-70c0765e57ce\\":\\"DCV-DMZWEB03\\",\\"16e38386-91bd-47d7-b1aa-6c523433b414\\":\\"DCV-DMZWEB02\\",\\"1b899e0f-1bc3-415d-a525-96b841b1a3c9\\":\\"DCV-AZSQLPRTG.pike.com\\",\\"3476b79c-4f0d-4964-ba62-0f2095910cd9\\":\\"DCV-ADFSPROXY01\\",\\"6ed27472-b4e1-4784-8237-65e75b7e072e\\":\\"DCV-KIWI\\",\\"2b6ea6c2-55c3-471f-b7a8-d87d488a4782\\":\\"DCV-DMZWEBAPP02\\",\\"77e03e12-e6bd-4d68-abc7-e65df5fd8912\\":\\"DCV-DMZWEB01\\",\\"070d8dc8-0583-49e4-815f-7ab33e62df1d\\":\\"DCV-AZPRTGPRB.pike.com\\",\\"993be743-44dd-47c0-b989-69b25ea80144\\":\\"DCV-DNSDMZ1\\",\\"9f915210-24c3-415b-b4e8-9cbccb82550c\\":\\"DCV-ADFSPROXY02\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-DMZWEB1601_db36b5e4-c24d-4763-9493-42f5e911920e=Windows;DCV-DMZSQL_1b604113-cb81-4a36-9ea7-3ae253f821ac=Windows;DCV-AZSTGPRTG.pike.com_10fbce6e-a59c-427a-9e38-3e0f7f29d96a=Windows;DCV-DMZWEBAPP03_d8b66986-0e98-47a0-b395-a0376428a72d=Windows;DCV-AZDMZPRTG_d7f51953-93c1-464c-9199-26d0737de468=Windows;DCV-DMZWEBAPP01_b4902c47-2df6-4c83-921d-5095f2e9d451=Windows;DCV-Webfile01_791675eb-a27e-4324-97c7-4b81f0b149f7=Windows;DCV-VALIDATION_8207fcfa-f10a-4969-a170-09ea18c572ef=Windows;DCV-DMZMYSQL_f9e5521d-be96-4413-a9b5-f9012a7ec770=Windows;DCV-DMZWEB03_bdb118ae-8cbd-465c-8fe3-70c0765e57ce=Windows;DCV-DMZWEB02_16e38386-91bd-47d7-b1aa-6c523433b414=Windows;DCV-AZSQLPRTG.pike.com_1b899e0f-1bc3-415d-a525-96b841b1a3c9=Windows;DCV-ADFSPROXY01_3476b79c-4f0d-4964-ba62-0f2095910cd9=Windows;DCV-KIWI_6ed27472-b4e1-4784-8237-65e75b7e072e=Windows;DCV-DMZWEBAPP02_2b6ea6c2-55c3-471f-b7a8-d87d488a4782=Windows;DCV-DMZWEB01_77e03e12-e6bd-4d68-abc7-e65df5fd8912=Windows;DCV-AZPRTGPRB.pike.com_070d8dc8-0583-49e4-815f-7ab33e62df1d=Windows;DCV-DNSDMZ1_993be743-44dd-47c0-b989-69b25ea80144=Windows;DCV-ADFSPROXY02_9f915210-24c3-415b-b4e8-9cbccb82550c=Windows'
      Duration: '05:20:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'DMZ'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'DMZ'
    }
  }
}

resource PatchingSVC_a5ba888d_ea84_422a_88ae_ceffb138f51f 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'a5ba888d-ea84-422a-88ae-ceffb138f51f'
  properties: {
    parameters: {
      ComputerIdList: 'DCV-AZPRTGPRB.pike.com_070d8dc8-0583-49e4-815f-7ab33e62df1d=Windows;DCV-Deloitte08.pike.com_6a5472a2-b501-4a7f-a6b5-d25cb0ee4714=Windows;DCV-Deloitte16.pike.com_61c5ed84-3496-4caa-aa08-eb390de4b20e=Windows;DCV-LIC-ERWIN.pike.com_7febe1ca-6d9b-44de-a2f0-b547d6ca86bc=Windows;DCV-LIC-GEOEXP.pike.com_577a41a8-ebb8-47e8-a249-37128ee3749d=Windows;DCV-LIC-IPSC.pike.com_8b2c5c28-d3b9-4f56-8377-a53a355ca0ad=Windows;DCV-LIC-MCAD.pike.com_6325061c-5dc9-493a-886f-9faf5640c4fa=Windows;DCV-LIC-PTW.pike.com_1c9ced57-b6e0-4861-8bac-a26d6016d2a9=Windows;DC-LIC-SFRAME.pike.com_b3e8147e-8433-4694-ad06-e7be8c7ebc68=Windows;DCV-TRACKER-APP.pike.com_58efb75c-1040-4850-8c35-3062f106a619=Windows;MTAV-PRIMAV.pike.com_9b264710-176a-43bb-b88d-7071cc505938=Windows;DCV-TRACKER-SQL.pike.com_9e51b07d-15ac-4364-9984-a04164986824=Windows;DCV-AZURECONF01.pike.com_f6057efd-748c-4f7f-9c30-b023f7e41c6b=Windows;DCV-DC01.pike.com_3d611ad8-2d45-42ca-b76e-f6928c3e9e35=Windows;DCV-DC02.pike.com_f7800a40-37ee-414f-8db5-5e5f045e80a6=Windows;DCV-DHCPCL01.pike.com_86c1d974-a7e6-4098-94d4-70abb59cdf59=Windows;DCV-DHCPCL02.pike.com_6409f0e5-2082-4f54-a357-86fc9c6690cb=Windows;DCV-LIC-ADSK.pike.com_ad6c82f7-1aa9-4469-bbe1-32dc451e3cbd=Windows;DCV-LIC-ASPEN.pike.com_efbc0c82-268b-4c50-8e32-883d5f2dfd27=Windows;DCV-LIC-CDEGS2.pike.com_5c20a372-8d3e-41f6-81a7-f4c75378ae60=Windows;DCV-LIC-CYME.pike.com_d44b924b-0850-4c13-b610-b16d5eed222c=Windows;DCV-LIC-EMTP.pike.com_d2d3c3a2-2a0c-4289-825a-c8db41568169=Windows;DCV-LIC-FAD.pike.com_a446e45e-ef98-43bf-849c-dee03ffc3067=Windows;DCV-LIC-LPILE.pike.com_0b9c5de3-c4b4-4b3d-b1a2-a1ea5419d769=Windows;DCV-LIC-SAGEEST.pike.com_1fcf2076-da9b-4f44-8178-09328c6f78a6=Windows;DCV-PCS.pike.com_0d46ae3f-0b0e-4d14-9ea2-8370312446dd=Windows;DCV-PCSBI.pike.com_aac1f02b-e6dc-4b0f-bb2c-6cab5c0e6897=Windows;DCV-PCSDP.pike.com_1a53daad-a445-4943-b3be-2a87e9df47f3=Windows;DCV-PCSRA.pike.com_2d0f1d6e-440f-4a8a-bc3a-3044ff542080=Windows;DCV-PCSWEB.pike.com_845dc39b-f069-483b-99b2-d6972fa290d8=Windows;MTAV-EXCAS01.pike.com_9d5da4d3-d5fd-434d-a4e2-c75db22c3ebc=Windows;MTAV-EXCAS02.pike.com_4bc0280b-64df-40b1-b2c2-bf2f14d1895a=Windows;MTAV-EXCAS03.pike.com_17abd0b6-c242-4123-9c6c-802728de230d=Windows;MTAV-EXCAS04.pike.com_4b11793b-882e-4f55-bb01-0deba2416d3f=Windows;MTAV-EXHT03.pike.com_743a36bb-7f97-4d8d-b3a2-699f5454a7c5=Windows;MTAV-EXHT04.pike.com_9c001beb-f594-4397-a572-a0d67bcbdc3e=Windows;MTAV-EXMBS01.pike.com_763f9777-f8f8-4242-8401-d94e167862b3=Windows;MTAV-EXMBS02.pike.com_c6d9bb5f-bc5c-4a1c-8b7d-f6cacdbb0db2=Windows;MTAV-PRINT01.pike.com_97a79cba-e956-4d91-ab3c-ec5178b1bb02=Windows;MTAV-PRINT02.pike.com_39b34665-5960-4b6a-be89-6633504a3c7b=Windows;MTAV-PRTGPRB.pike.com_5fb04aa9-1b66-443f-9ff6-a3510b47e89f=Windows'
      Duration: '06:00:00'
      GroupNameToIdMap: '"{\\"DCV-AZPRTGPRB.pike.com_070d8dc8-0583-49e4-815f-7ab33e62df1d\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-AZPRTGPRB\\",\\"DCV-Deloitte08.pike.com_6a5472a2-b501-4a7f-a6b5-d25cb0ee4714\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-Deloitte08\\",\\"DCV-Deloitte16.pike.com_61c5ed84-3496-4caa-aa08-eb390de4b20e\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-Deloitte16\\",\\"DCV-LIC-ERWIN.pike.com_7febe1ca-6d9b-44de-a2f0-b547d6ca86bc\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-ERWIN\\",\\"DCV-LIC-GEOEXP.pike.com_577a41a8-ebb8-47e8-a249-37128ee3749d\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-GEOEXP\\",\\"DCV-LIC-IPSC.pike.com_8b2c5c28-d3b9-4f56-8377-a53a355ca0ad\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-IPSC\\",\\"DCV-LIC-MCAD.pike.com_6325061c-5dc9-493a-886f-9faf5640c4fa\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-MCAD\\",\\"DCV-LIC-PTW.pike.com_1c9ced57-b6e0-4861-8bac-a26d6016d2a9\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-PTW\\",\\"DC-LIC-SFRAME.pike.com_b3e8147e-8433-4694-ad06-e7be8c7ebc68\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-Sframe\\",\\"DCV-TRACKER-APP.pike.com_58efb75c-1040-4850-8c35-3062f106a619\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-TRACKER-APP\\",\\"MTAV-PRIMAV.pike.com_9b264710-176a-43bb-b88d-7071cc505938\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-PRIMAV\\",\\"DCV-TRACKER-SQL.pike.com_9e51b07d-15ac-4364-9984-a04164986824\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sql-production/providers/Microsoft.Compute/virtualMachines/DCV-TRACKER-SQL\\",\\"DCV-AZURECONF01.pike.com_f6057efd-748c-4f7f-9c30-b023f7e41c6b\\":\\"DCV-AZURECONF01.pike.com\\",\\"DCV-DC01.pike.com_3d611ad8-2d45-42ca-b76e-f6928c3e9e35\\":\\"DCV-DC01.pike.com\\",\\"DCV-DC02.pike.com_f7800a40-37ee-414f-8db5-5e5f045e80a6\\":\\"DCV-DC02.pike.com\\",\\"DCV-DHCPCL01.pike.com_86c1d974-a7e6-4098-94d4-70abb59cdf59\\":\\"DCV-DHCPCL01.pike.com\\",\\"DCV-DHCPCL02.pike.com_6409f0e5-2082-4f54-a357-86fc9c6690cb\\":\\"DCV-DHCPCL02.pike.com\\",\\"DCV-LIC-ADSK.pike.com_ad6c82f7-1aa9-4469-bbe1-32dc451e3cbd\\":\\"DCV-LIC-ADSK.pike.com\\",\\"DCV-LIC-ASPEN.pike.com_efbc0c82-268b-4c50-8e32-883d5f2dfd27\\":\\"DCV-LIC-ASPEN.pike.com\\",\\"DCV-LIC-CDEGS2.pike.com_5c20a372-8d3e-41f6-81a7-f4c75378ae60\\":\\"DCV-LIC-CDEGS2.pike.com\\",\\"DCV-LIC-CYME.pike.com_d44b924b-0850-4c13-b610-b16d5eed222c\\":\\"DCV-LIC-CYME.pike.com\\",\\"DCV-LIC-EMTP.pike.com_d2d3c3a2-2a0c-4289-825a-c8db41568169\\":\\"DCV-LIC-EMTP.pike.com\\",\\"DCV-LIC-FAD.pike.com_a446e45e-ef98-43bf-849c-dee03ffc3067\\":\\"DCV-LIC-FAD.pike.com\\",\\"DCV-LIC-LPILE.pike.com_0b9c5de3-c4b4-4b3d-b1a2-a1ea5419d769\\":\\"DCV-LIC-LPILE.pike.com\\",\\"DCV-LIC-SAGEEST.pike.com_1fcf2076-da9b-4f44-8178-09328c6f78a6\\":\\"DCV-LIC-SAGEEST.pike.com\\",\\"DCV-PCS.pike.com_0d46ae3f-0b0e-4d14-9ea2-8370312446dd\\":\\"DCV-PCS.pike.com\\",\\"DCV-PCSBI.pike.com_aac1f02b-e6dc-4b0f-bb2c-6cab5c0e6897\\":\\"DCV-PCSBI.pike.com\\",\\"DCV-PCSDP.pike.com_1a53daad-a445-4943-b3be-2a87e9df47f3\\":\\"DCV-PCSDP.pike.com\\",\\"DCV-PCSRA.pike.com_2d0f1d6e-440f-4a8a-bc3a-3044ff542080\\":\\"DCV-PCSRA.pike.com\\",\\"DCV-PCSWEB.pike.com_845dc39b-f069-483b-99b2-d6972fa290d8\\":\\"DCV-PCSWEB.pike.com\\",\\"MTAV-EXCAS01.pike.com_9d5da4d3-d5fd-434d-a4e2-c75db22c3ebc\\":\\"MTAV-EXCAS01.pike.com\\",\\"MTAV-EXCAS02.pike.com_4bc0280b-64df-40b1-b2c2-bf2f14d1895a\\":\\"MTAV-EXCAS02.pike.com\\",\\"MTAV-EXCAS03.pike.com_17abd0b6-c242-4123-9c6c-802728de230d\\":\\"MTAV-EXCAS03.pike.com\\",\\"MTAV-EXCAS04.pike.com_4b11793b-882e-4f55-bb01-0deba2416d3f\\":\\"MTAV-EXCAS04.pike.com\\",\\"MTAV-EXHT03.pike.com_743a36bb-7f97-4d8d-b3a2-699f5454a7c5\\":\\"MTAV-EXHT03.pike.com\\",\\"MTAV-EXHT04.pike.com_9c001beb-f594-4397-a572-a0d67bcbdc3e\\":\\"MTAV-EXHT04.pike.com\\",\\"MTAV-EXMBS01.pike.com_763f9777-f8f8-4242-8401-d94e167862b3\\":\\"MTAV-EXMBS01.pike.com\\",\\"MTAV-EXMBS02.pike.com_c6d9bb5f-bc5c-4a1c-8b7d-f6cacdbb0db2\\":\\"MTAV-EXMBS02.pike.com\\",\\"MTAV-PRINT01.pike.com_97a79cba-e956-4d91-ab3c-ec5178b1bb02\\":\\"MTAV-PRINT01.pike.com\\",\\"MTAV-PRINT02.pike.com_39b34665-5960-4b6a-be89-6633504a3c7b\\":\\"MTAV-PRINT02.pike.com\\",\\"MTAV-PRTGPRB.pike.com_5fb04aa9-1b66-443f-9ff6-a3510b47e89f\\":\\"MTAV-PRTGPRB.pike.com\\"}"'
      SoftwareUpdateConfigurationName: '"patch 4"'
      SoftwareUpdateConfigurationSettings: '"{\\"OperatingSystem\\":1,\\"WindowsConfiguration\\":{\\"UpdateCategories\\":1,\\"ExcludedKBNumbers\\":null,\\"IncludedKBNumbers\\":null,\\"RebootSetting\\":\\"Never\\"},\\"LinuxConfiguration\\":null,\\"Targets\\":null,\\"NonAzureComputerNames\\":[\\"MTAV-EXHT03.pike.com\\",\\"MTAV-EXMBS02.pike.com\\",\\"MTAV-EXCAS01.pike.com\\",\\"MTAV-PRINT02.pike.com\\",\\"MTAV-EXCAS03.pike.com\\",\\"MTAV-PRINT01.pike.com\\",\\"DCV-LIC-ASPEN.pike.com\\",\\"DCV-DC01.pike.com\\",\\"DCV-AZURECONF01.pike.com\\",\\"DCV-DC02.pike.com\\",\\"DCV-DHCPCL01.pike.com\\",\\"MTAV-EXCAS04.pike.com\\",\\"DCV-PCS.pike.com\\",\\"MTAV-EXHT04.pike.com\\",\\"DCV-LIC-SAGEEST.pike.com\\",\\"DCV-PCSBI.pike.com\\",\\"DCV-PCSRA.pike.com\\",\\"DCV-PCSWEB.pike.com\\",\\"MTAV-EXCAS02.pike.com\\",\\"DCV-LIC-FAD.pike.com\\",\\"DCV-LIC-EMTP.pike.com\\",\\"DCV-DHCPCL02.pike.com\\",\\"DCV-LIC-LPILE.pike.com\\",\\"MTAV-EXMBS01.pike.com\\",\\"DCV-LIC-CYME.pike.com\\",\\"DCV-LIC-CDEGS2.pike.com\\",\\"DCV-PCSDP.pike.com\\",\\"DCV-LIC-ADSK.pike.com\\",\\"MTAV-PRTGPRB.pike.com\\"],\\"AzureVirtualMachines\\":[\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-Deloitte08\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-PRIMAV\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-Sframe\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-MCAD\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-AZPRTGPRB\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-ERWIN\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-Deloitte16\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-GEOEXP\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-TRACKER-APP\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-IPSC\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-PTW\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sql-production/providers/Microsoft.Compute/virtualMachines/DCV-TRACKER-SQL\\"],\\"Duration\\":\\"06:00:00\\"}"'
      Tasks: '"{\\"preTask\\":null,\\"postTask\\":null}"'
      WorkspaceID: '00000000-0000-0000-0000-000000000000'
      scheduleName: 'patch 4_6239021b-9a22-4229-b977-d288807ebf7b'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'patch 4_6239021b-9a22-4229-b977-d288807ebf7b'
    }
  }
}

resource PatchingSVC_b21481d4_b8f3_43e8_85cc_4829de84d164 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'b21481d4-b8f3-43e8-85cc-4829de84d164'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"41f16511-a2e4-4296-b64b-8acf33ae68dd\\":\\"DCV-LIC-ASPEN.pike.com\\",\\"6649475f-a8bf-4cb1-975a-b4851d99a7b5\\":\\"DCV-LIC-MCAD.pike.com\\",\\"395dd057-873e-42c2-8dcd-59b92592d26b\\":\\"DCV-LIC-GEOEXP.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-LIC-ASPEN.pike.com_41f16511-a2e4-4296-b64b-8acf33ae68dd=Windows;DCV-LIC-MCAD.pike.com_6649475f-a8bf-4cb1-975a-b4851d99a7b5=Windows;DCV-LIC-GEOEXP.pike.com_395dd057-873e-42c2-8dcd-59b92592d26b=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'LIC Servers'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'LIC Servers'
    }
  }
}

resource PatchingSVC_b4760181_3379_474b_857c_11fa1ae8dc50 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'b4760181-3379-474b-857c-11fa1ae8dc50'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"2b6ea6c2-55c3-471f-b7a8-d87d488a4782\\":\\"DCV-DMZWEBAPP02\\",\\"db36b5e4-c24d-4763-9493-42f5e911920e\\":\\"DCV-DMZWEB1601\\",\\"1b604113-cb81-4a36-9ea7-3ae253f821ac\\":\\"DCV-DMZSQL\\",\\"d8b66986-0e98-47a0-b395-a0376428a72d\\":\\"DCV-DMZWEBAPP03\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-DMZWEBAPP02_2b6ea6c2-55c3-471f-b7a8-d87d488a4782=Windows;DCV-DMZWEB1601_db36b5e4-c24d-4763-9493-42f5e911920e=Windows;DCV-DMZSQL_1b604113-cb81-4a36-9ea7-3ae253f821ac=Windows;DCV-DMZWEBAPP03_d8b66986-0e98-47a0-b395-a0376428a72d=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'webapp'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'webapp'
    }
  }
}

resource PatchingSVC_b52455af_4406_4624_88c2_f14b06191afc 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'b52455af-4406-4624-88c2-f14b06191afc'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"399e44e2-54f7-4ae3-8f3c-94858da7414d\\":\\"DCV-DMZSQLDEV\\",\\"5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713\\":\\"DCV-DMZWEBAPPDEV\\",\\"14ebfb4f-ecbd-46e5-b933-970b7d77c438\\":\\"DCV-DMZAPPDEV\\",\\"4e2e0b0c-0d8d-4cae-a153-ccab6d6dd350\\":\\"MTAV-REMOTEDEV\\",\\"5df50052-8ee4-425b-b44d-fdb2ede7f09a\\":\\"DCV-VALIDATESTG\\",\\"ce0480cb-e3ae-49e5-9583-a12b2f73e530\\":\\"MTAV-REMOTESTG\\",\\"a95496a6-ceaa-4edb-87d4-427c89d38b3a\\":\\"DCV-VALIDATEDEV\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-DMZSQLDEV_399e44e2-54f7-4ae3-8f3c-94858da7414d=Windows;DCV-DMZWEBAPPDEV_5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713=Windows;DCV-DMZAPPDEV_14ebfb4f-ecbd-46e5-b933-970b7d77c438=Windows;MTAV-REMOTEDEV_4e2e0b0c-0d8d-4cae-a153-ccab6d6dd350=Windows;DCV-VALIDATESTG_5df50052-8ee4-425b-b44d-fdb2ede7f09a=Windows;MTAV-REMOTESTG_ce0480cb-e3ae-49e5-9583-a12b2f73e530=Windows;DCV-VALIDATEDEV_a95496a6-ceaa-4edb-87d4-427c89d38b3a=Windows'
      Duration: '03:40:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'Nov DMZ Dev'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Nov DMZ Dev'
    }
  }
}

resource PatchingSVC_b5db0701_2169_4157_a96d_dc056114b255 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'b5db0701-2169-4157-a96d-dc056114b255'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"bc734e30-849a-4cb3-93c8-b64e0db30a03\\":\\"MTAV-XEN3203.pike.com\\",\\"3a00bb98-0a4a-4c51-89b4-c1d2cf1f46d8\\":\\"MTA-WEBDQR.pike.com\\",\\"c282ad39-f97c-4482-acdd-22e493675ced\\":\\"AZUV-DC01.pike.com\\",\\"bf852feb-cc4d-41eb-b4d6-59c0e551cb6e\\":\\"DCV-CA-WEB.pike.com\\",\\"87f57f4b-639a-4219-91fb-68a3be5ad293\\":\\"DCV-AZUREPROC01.pike.com\\",\\"1b604113-cb81-4a36-9ea7-3ae253f821ac\\":\\"DCV-DMZSQL\\",\\"6add3b5e-951c-45a9-b9a8-2807a49a0c45\\":\\"DCV-DMZWEB01\\",\\"c5ebb8da-5e7c-4d1f-9a28-d8005df810de\\":\\"WIL-HYPER01.pike.com\\",\\"e0998bf8-01c5-460a-b2bf-a18b28964f09\\":\\"MTAV-XENLIC.pike.com\\",\\"217a5d6e-d298-4249-b785-751595ccf9c2\\":\\"DCV-DMZWEB03\\",\\"2d76cfed-cf6f-4128-a0cd-e2fa7f1e983f\\":\\"LOLV-FTP.pike.com\\",\\"e6af019f-9234-4032-bcd7-2fe25dc2b937\\":\\"DCV-AZUREPROC02.pike.com\\",\\"b1995cef-5e7e-4a06-8114-ad4394725d8f\\":\\"MTAV-XEN3201.pike.com\\",\\"3aa3f0ca-8133-41f4-bbdc-aa1e3a78b988\\":\\"DCV-365HYBRID.pike.com\\",\\"084bf2d8-06da-417c-bee2-41060cbb14c4\\":\\"MTAV-XEN6401.pike.com\\",\\"bf581345-4e88-42bb-85de-de74984b3971\\":\\"DCV-CA-ENT.pike.com\\",\\"b25d36dc-69ab-4edf-a0ef-62403b43bcb2\\":\\"DCV-VIEWSEC02\\",\\"db36b5e4-c24d-4763-9493-42f5e911920e\\":\\"DCV-DMZWEB1601\\",\\"a1b36c15-1aac-424f-a38d-4184f732f36b\\":\\"MTAV-XEN64LDC.pike.com\\",\\"619634a8-ef37-4f00-a0a1-e5eff29ac688\\":\\"MTAV-XEN64PROF.pike.com\\",\\"1fef16ba-bfea-4dfb-9799-1e00add69999\\":\\"DCV-SHRTEL-LAB.pike.com\\",\\"d759d2c0-0a47-429e-b869-4ebd1b3e1516\\":\\"DCV-DMZSQLCL01\\",\\"aeba9495-4b19-48e9-94fd-5759fbf1885d\\":\\"DCV-Carousel.pike.com\\",\\"337bae44-dadd-4c1a-b260-9300e4c72186\\":\\"CREV-PRINT01.pike.com\\",\\"a0d48526-ef83-4995-b936-89c840e11485\\":\\"MTAV-XENWEB02.pike.com\\",\\"f687083f-8a43-41b9-a3d7-8f8b580e06b7\\":\\"MTAV-XEN3206.pike.com\\",\\"eb9f1be7-1f41-40a2-a6f4-f2fbe97e3f8b\\":\\"MTAV-XENFS.pike.com\\",\\"e2330337-ec6d-4de2-b75b-2ac83e1ad560\\":\\"DCV-VIEWSEC01\\",\\"c8914664-4e01-4ddc-99d8-7806165196bb\\":\\"MTAV-XEN32STG.pike.com\\",\\"6f12d8c2-e677-450a-8c59-654b9efd3c3b\\":\\"DCV-DMZWEB02\\",\\"8207fcfa-f10a-4969-a170-09ea18c572ef\\":\\"DCV-VALIDATION\\",\\"04e58f17-2de1-4a12-bccd-640ca6ca376c\\":\\"ASR-PROCESS2\\",\\"54b0c64e-c3a7-4608-a1b2-18f81783caca\\":\\"ASR-PROCESS1\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'MTAV-XEN3203.pike.com_bc734e30-849a-4cb3-93c8-b64e0db30a03=Windows;MTA-WEBDQR.pike.com_3a00bb98-0a4a-4c51-89b4-c1d2cf1f46d8=Windows;AZUV-DC01.pike.com_c282ad39-f97c-4482-acdd-22e493675ced=Windows;DCV-CA-WEB.pike.com_bf852feb-cc4d-41eb-b4d6-59c0e551cb6e=Windows;DCV-AZUREPROC01.pike.com_87f57f4b-639a-4219-91fb-68a3be5ad293=Windows;DCV-DMZSQL_1b604113-cb81-4a36-9ea7-3ae253f821ac=Windows;DCV-DMZWEB01_6add3b5e-951c-45a9-b9a8-2807a49a0c45=Windows;WIL-HYPER01.pike.com_c5ebb8da-5e7c-4d1f-9a28-d8005df810de=Windows;MTAV-XENLIC.pike.com_e0998bf8-01c5-460a-b2bf-a18b28964f09=Windows;DCV-DMZWEB03_217a5d6e-d298-4249-b785-751595ccf9c2=Windows;LOLV-FTP.pike.com_2d76cfed-cf6f-4128-a0cd-e2fa7f1e983f=Windows;DCV-AZUREPROC02.pike.com_e6af019f-9234-4032-bcd7-2fe25dc2b937=Windows;MTAV-XEN3201.pike.com_b1995cef-5e7e-4a06-8114-ad4394725d8f=Windows;DCV-365HYBRID.pike.com_3aa3f0ca-8133-41f4-bbdc-aa1e3a78b988=Windows;MTAV-XEN6401.pike.com_084bf2d8-06da-417c-bee2-41060cbb14c4=Windows;DCV-CA-ENT.pike.com_bf581345-4e88-42bb-85de-de74984b3971=Windows;DCV-VIEWSEC02_b25d36dc-69ab-4edf-a0ef-62403b43bcb2=Windows;DCV-DMZWEB1601_db36b5e4-c24d-4763-9493-42f5e911920e=Windows;MTAV-XEN64LDC.pike.com_a1b36c15-1aac-424f-a38d-4184f732f36b=Windows;MTAV-XEN64PROF.pike.com_619634a8-ef37-4f00-a0a1-e5eff29ac688=Windows;DCV-SHRTEL-LAB.pike.com_1fef16ba-bfea-4dfb-9799-1e00add69999=Windows;DCV-DMZSQLCL01_d759d2c0-0a47-429e-b869-4ebd1b3e1516=Windows;DCV-Carousel.pike.com_aeba9495-4b19-48e9-94fd-5759fbf1885d=Windows;CREV-PRINT01.pike.com_337bae44-dadd-4c1a-b260-9300e4c72186=Windows;MTAV-XENWEB02.pike.com_a0d48526-ef83-4995-b936-89c840e11485=Windows;MTAV-XEN3206.pike.com_f687083f-8a43-41b9-a3d7-8f8b580e06b7=Windows;MTAV-XENFS.pike.com_eb9f1be7-1f41-40a2-a6f4-f2fbe97e3f8b=Windows;DCV-VIEWSEC01_e2330337-ec6d-4de2-b75b-2ac83e1ad560=Windows;MTAV-XEN32STG.pike.com_c8914664-4e01-4ddc-99d8-7806165196bb=Windows;DCV-DMZWEB02_6f12d8c2-e677-450a-8c59-654b9efd3c3b=Windows;DCV-VALIDATION_8207fcfa-f10a-4969-a170-09ea18c572ef=Windows;ASR-PROCESS2_04e58f17-2de1-4a12-bccd-640ca6ca376c=Windows;ASR-PROCESS1_54b0c64e-c3a7-4608-a1b2-18f81783caca=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'FebMisc2018'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'FebMisc2018'
    }
  }
}

resource PatchingSVC_b994520a_a408_4c36_8aeb_b6e69943068d 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'b994520a-a408-4c36-8aeb-b6e69943068d'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"1a2fd6bb-c808-4167-b652-e59482ce2a58\\":\\"DCV-REMOTEDEV.pike.com\\",\\"e775f769-8698-42fd-a9ca-ca6997a7d7c2\\":\\"DCV-FINCLDEV.pike.com\\",\\"0704c733-4401-4170-8019-903d6b7b8059\\":\\"DCV-SSRSDEV.pike.com\\",\\"7e97de4d-16a0-442a-a48a-3efb0953fe65\\":\\"DCV-SQLCLSTAGE.pike.com\\",\\"7917fd2e-1431-4255-b9a7-07fe81155d89\\":\\"DCV-SSRSSTAGE.pike.com\\",\\"2ec57d7b-09ce-4d8b-8c85-b224763ca04a\\":\\"DCV-ANLYSISDEV.pike.com\\",\\"55cde41a-d41c-4722-9f67-4e937a58b9ff\\":\\"DCV-CDEDEV.pike.com\\",\\"f22b2c3c-597b-43fd-9978-78754ef3d8b4\\":\\"DCV-DYNCLDEV.pike.com\\",\\"7c93fb0a-723b-411b-89e6-2113c1056822\\":\\"DCV-SQLCLDEV.pike.com\\",\\"1128a3e0-b2c6-4b93-82d7-c5fbedbfe9a6\\":\\"DCV-SUBVER2.pike.com\\",\\"fff1cca2-f2bd-449c-bc3e-76110d5ad106\\":\\"DCV-BIDEV.pike.com\\",\\"9fb93530-34cf-40f8-94c0-ae361e63e0bc\\":\\"DCV-TIMBERDEV.pike.com\\",\\"b0f4dc5c-669c-453f-b9df-6dfb4639c5ac\\":\\"DCV-SHRPTDBDEV.pike.com\\",\\"65bbabf3-4e1c-4868-901e-1466af3d393e\\":\\"DCV-GPUPGRADE.pike.com\\",\\"8626d17e-feb7-4d3b-9ca5-762e19d27b16\\":\\"DCV-FINCLSTAGE.pike.com\\",\\"0e6b1caa-bc9e-4535-9725-8c1294c15ea5\\":\\"DCV-SQLSTRMDEV.pike.com\\",\\"5ba6db3e-5024-46e1-a408-b6331a6ce286\\":\\"DCV-APPDEV2.pike.com\\",\\"edc401d7-48ca-4762-b2e4-162d29e15dcc\\":\\"DCV-REMOTESTAGE.pike.com\\",\\"a7adc897-ea88-4d17-847e-3050ea7ecc7e\\":\\"DCV-Deloitte16.pike.com\\",\\"acf0a3d1-337a-4f59-8d05-c97776a031f0\\":\\"DCV-SSRS05STG.pike.com\\",\\"da761f82-3821-42c9-b975-550935e69442\\":\\"DCV-SQL32DEV.pike.com\\",\\"cbd7ea3a-967c-483f-aa1f-8447af095bda\\":\\"DCV-DYNCLSTG2.pike.com\\",\\"e8ae057e-dbce-4694-a0d8-48aaf92ae7b8\\":\\"DCV-GP10TEST.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-REMOTEDEV.pike.com_1a2fd6bb-c808-4167-b652-e59482ce2a58=Windows;DCV-FINCLDEV.pike.com_e775f769-8698-42fd-a9ca-ca6997a7d7c2=Windows;DCV-SSRSDEV.pike.com_0704c733-4401-4170-8019-903d6b7b8059=Windows;DCV-SQLCLSTAGE.pike.com_7e97de4d-16a0-442a-a48a-3efb0953fe65=Windows;DCV-SSRSSTAGE.pike.com_7917fd2e-1431-4255-b9a7-07fe81155d89=Windows;DCV-ANLYSISDEV.pike.com_2ec57d7b-09ce-4d8b-8c85-b224763ca04a=Windows;DCV-CDEDEV.pike.com_55cde41a-d41c-4722-9f67-4e937a58b9ff=Windows;DCV-DYNCLDEV.pike.com_f22b2c3c-597b-43fd-9978-78754ef3d8b4=Windows;DCV-SQLCLDEV.pike.com_7c93fb0a-723b-411b-89e6-2113c1056822=Windows;DCV-SUBVER2.pike.com_1128a3e0-b2c6-4b93-82d7-c5fbedbfe9a6=Windows;DCV-BIDEV.pike.com_fff1cca2-f2bd-449c-bc3e-76110d5ad106=Windows;DCV-TIMBERDEV.pike.com_9fb93530-34cf-40f8-94c0-ae361e63e0bc=Windows;DCV-SHRPTDBDEV.pike.com_b0f4dc5c-669c-453f-b9df-6dfb4639c5ac=Windows;DCV-GPUPGRADE.pike.com_65bbabf3-4e1c-4868-901e-1466af3d393e=Windows;DCV-FINCLSTAGE.pike.com_8626d17e-feb7-4d3b-9ca5-762e19d27b16=Windows;DCV-SQLSTRMDEV.pike.com_0e6b1caa-bc9e-4535-9725-8c1294c15ea5=Windows;DCV-APPDEV2.pike.com_5ba6db3e-5024-46e1-a408-b6331a6ce286=Windows;DCV-REMOTESTAGE.pike.com_edc401d7-48ca-4762-b2e4-162d29e15dcc=Windows;DCV-Deloitte16.pike.com_a7adc897-ea88-4d17-847e-3050ea7ecc7e=Windows;DCV-SSRS05STG.pike.com_acf0a3d1-337a-4f59-8d05-c97776a031f0=Windows;DCV-SQL32DEV.pike.com_da761f82-3821-42c9-b975-550935e69442=Windows;DCV-DYNCLSTG2.pike.com_cbd7ea3a-967c-483f-aa1f-8447af095bda=Windows;DCV-GP10TEST.pike.com_e8ae057e-dbce-4694-a0d8-48aaf92ae7b8=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'Dev2016'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Dev2016'
    }
  }
}

resource PatchingSVC_c61aa6d9_508b_4774_88bd_3d91b9445354 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'c61aa6d9-508b-4774-88bd-3d91b9445354'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"070d8dc8-0583-49e4-815f-7ab33e62df1d\\":\\"DCV-AZPRTGPRB.pike.com\\",\\"10fbce6e-a59c-427a-9e38-3e0f7f29d96a\\":\\"DCV-AZSTGPRTG.pike.com\\",\\"f16ddc5e-0f5f-42db-a8db-f319457e7344\\":\\"DCV-AZDEVPRTG.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-AZPRTGPRB.pike.com_070d8dc8-0583-49e4-815f-7ab33e62df1d=Windows;DCV-AZSTGPRTG.pike.com_10fbce6e-a59c-427a-9e38-3e0f7f29d96a=Windows;DCV-AZDEVPRTG.pike.com_f16ddc5e-0f5f-42db-a8db-f319457e7344=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'az prtg2'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'az prtg2'
    }
  }
}

resource PatchingSVC_c708dc4b_6bc9_47ab_8c9c_70c559824571 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'c708dc4b-6bc9-47ab-8c9c-70c559824571'
  properties: {
    parameters: {
      ComputerIdList: 'DCV-SCCMCFS.pike.com_381c2d57-fd22-420f-a063-9a46d74ff4fd=Windows;DCV-SCCMSUP.pike.com_d09bbc89-a214-45e8-8248-6a0b83c0b60b=Windows;DCV-SCCMVMM.pike.com_8544f5eb-a7ef-4397-8670-2b14f0ebbe25=Windows'
      Duration: '04:40:00'
      GroupNameToIdMap: '"{\\"DCV-SCCMCFS.pike.com_381c2d57-fd22-420f-a063-9a46d74ff4fd\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMCFS\\",\\"DCV-SCCMSUP.pike.com_d09bbc89-a214-45e8-8248-6a0b83c0b60b\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-SCCM/providers/Microsoft.Compute/virtualMachines/DCV-SCCMSUP\\",\\"DCV-SCCMVMM.pike.com_8544f5eb-a7ef-4397-8670-2b14f0ebbe25\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMVMM\\"}"'
      SoftwareUpdateConfigurationName: '"SCCM2"'
      SoftwareUpdateConfigurationSettings: '"{\\"OperatingSystem\\":1,\\"WindowsConfiguration\\":{\\"UpdateCategories\\":3,\\"ExcludedKBNumbers\\":null,\\"IncludedKBNumbers\\":null,\\"RebootSetting\\":\\"IfRequired\\"},\\"LinuxConfiguration\\":null,\\"Targets\\":null,\\"NonAzureComputerNames\\":null,\\"AzureVirtualMachines\\":[\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMVMM\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-SCCM/providers/Microsoft.Compute/virtualMachines/DCV-SCCMSUP\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMCFS\\"],\\"Duration\\":\\"04:40:00\\"}"'
      Tasks: '"{\\"preTask\\":null,\\"postTask\\":null}"'
      WorkspaceID: '00000000-0000-0000-0000-000000000000'
      scheduleName: 'SCCM2_847f6df2-ab4f-44ac-8000-9eaeaf43d1b5'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'SCCM2_847f6df2-ab4f-44ac-8000-9eaeaf43d1b5'
    }
  }
}

resource PatchingSVC_c94e1eed_0474_4448_8258_aad5a8708180 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'c94e1eed-0474-4448-8258-aad5a8708180'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"956f3abb-5821-465e-bb85-2161ad1c6d79\\":\\"DCV-APPDEV2.pike.com\\",\\"14ebfb4f-ecbd-46e5-b933-970b7d77c438\\":\\"DCV-DMZAPPDEV\\",\\"791675eb-a27e-4324-97c7-4b81f0b149f7\\":\\"DCV-Webfile01\\",\\"e1a02ef4-d263-4d77-aed0-40a84f9610b9\\":\\"DCV-WEBDEV.pike.com\\",\\"5df50052-8ee4-425b-b44d-fdb2ede7f09a\\":\\"DCV-VALIDATESTG\\",\\"5734b291-a619-49c8-a1c4-4da93b0d09ac\\":\\"DCV-TFSDEV.pike.com\\",\\"b811a299-39cd-4ba2-b4f3-264f6d6c8f10\\":\\"DCV-WEBSTG.pike.com\\",\\"fa70da96-5f97-4963-9a86-4a9d28b1131d\\":\\"DCV-WEBSTGSQL.pike.com\\",\\"5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713\\":\\"DCV-DMZWEBAPPDEV\\",\\"d4518564-0664-4c30-9651-a553a69d3728\\":\\"DCV-BiDev.pike.com\\",\\"a95496a6-ceaa-4edb-87d4-427c89d38b3a\\":\\"DCV-VALIDATEDEV\\",\\"c282ad39-f97c-4482-acdd-22e493675ced\\":\\"AZUV-DC01.pike.com\\",\\"399e44e2-54f7-4ae3-8f3c-94858da7414d\\":\\"DCV-DMZSQLDEV\\",\\"fcb4f98f-6921-4e79-bb3e-35584b171c11\\":\\"AZUV-DMZWEBSTG\\",\\"657c7c75-29e8-4bf7-af5e-cbe7c3c72e1a\\":\\"DCV-REMOTESTAGE.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-APPDEV2.pike.com_956f3abb-5821-465e-bb85-2161ad1c6d79=Windows;DCV-DMZAPPDEV_14ebfb4f-ecbd-46e5-b933-970b7d77c438=Windows;DCV-Webfile01_791675eb-a27e-4324-97c7-4b81f0b149f7=Windows;DCV-WEBDEV.pike.com_e1a02ef4-d263-4d77-aed0-40a84f9610b9=Windows;DCV-VALIDATESTG_5df50052-8ee4-425b-b44d-fdb2ede7f09a=Windows;DCV-TFSDEV.pike.com_5734b291-a619-49c8-a1c4-4da93b0d09ac=Windows;DCV-WEBSTG.pike.com_b811a299-39cd-4ba2-b4f3-264f6d6c8f10=Windows;DCV-WEBSTGSQL.pike.com_fa70da96-5f97-4963-9a86-4a9d28b1131d=Windows;DCV-DMZWEBAPPDEV_5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713=Windows;DCV-BiDev.pike.com_d4518564-0664-4c30-9651-a553a69d3728=Windows;DCV-VALIDATEDEV_a95496a6-ceaa-4edb-87d4-427c89d38b3a=Windows;AZUV-DC01.pike.com_c282ad39-f97c-4482-acdd-22e493675ced=Windows;DCV-DMZSQLDEV_399e44e2-54f7-4ae3-8f3c-94858da7414d=Windows;AZUV-DMZWEBSTG_fcb4f98f-6921-4e79-bb3e-35584b171c11=Windows;DCV-REMOTESTAGE.pike.com_657c7c75-29e8-4bf7-af5e-cbe7c3c72e1a=Windows'
      Duration: '03:42:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'Feb 2018 DMZ dev stage'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Feb 2018 DMZ dev stage'
    }
  }
}

resource PatchingSVC_ca179b6c_1ce7_4107_a16b_ff6a48655282 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'ca179b6c-1ce7-4107-a16b-ff6a48655282'
  properties: {
    parameters: {
      ComputerIdList: 'DCV-DMZSQLCL01_d759d2c0-0a47-429e-b869-4ebd1b3e1516=Windows;DCV-DMZSQLCL02_9eead3bf-87d7-454a-aa42-6779c5ba9aa8=Windows;Dcv-Mariner01_da86492b-9f07-4058-88e1-a0de21de8283=Windows;DCV-PIKESTORM_8c772c23-f36e-41da-8e51-b32fa84e137e=Windows;DCV-PikeStorm01_4c9000e6-d2d1-41a6-8ed5-9de891afad1f=Windows;DCV-PikeStorm02_661be8e8-d20b-413d-b143-c5d11855ec45=Windows;DCV-PikeStorm03_65a07613-e0a3-4a44-b0f5-0a9a82201183=Windows;DCV-MarinerSQL.pike.com_8939b48f-3707-4e0e-b4e4-44d6619d4f90=Windows;DC-DMZWEB_9c7f6a74-fe49-4e9a-b57f-136aa2346a37=Windows;DC-FLEETWAVE.pike.com_561c19c4-3950-42ed-992f-3ca17f2bf3f9=Windows;DCV-ADFSPROXY01_3476b79c-4f0d-4964-ba62-0f2095910cd9=Windows;DCV-ADFSPROXY02_9f915210-24c3-415b-b4e8-9cbccb82550c=Windows;dcv-dmzdc02.pikedmz.local_2d6b729d-fee2-46d2-af6a-a4b70c0e1a23=Windows;DCV-DMZSQL_1b604113-cb81-4a36-9ea7-3ae253f821ac=Windows;DCV-DMZSQL01_ba44dc77-15f9-431a-b5ab-ab7624334362=Windows;DCV-DMZWEB1601_db36b5e4-c24d-4763-9493-42f5e911920e=Windows;DCV-DMZWEBAPP01_b4902c47-2df6-4c83-921d-5095f2e9d451=Windows;DCV-DMZWEBAPP02_2b6ea6c2-55c3-471f-b7a8-d87d488a4782=Windows;DCV-DNSDMZ1_993be743-44dd-47c0-b989-69b25ea80144=Windows;DCV-KIWI_6ed27472-b4e1-4784-8237-65e75b7e072e=Windows;DCV-VALIDATION_8207fcfa-f10a-4969-a170-09ea18c572ef=Windows;MTAV-REMOTE_03a25352-b0de-40dd-b3f9-dc135259ec41=Windows'
      Duration: '06:00:00'
      GroupNameToIdMap: '"{\\"DCV-DMZSQLCL01_d759d2c0-0a47-429e-b869-4ebd1b3e1516\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-dmz/providers/Microsoft.Compute/virtualMachines/DCV-DMZSQLCL01\\",\\"DCV-DMZSQLCL02_9eead3bf-87d7-454a-aa42-6779c5ba9aa8\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-dmz/providers/Microsoft.Compute/virtualMachines/DCV-DMZSQLCL02\\",\\"Dcv-Mariner01_da86492b-9f07-4058-88e1-a0de21de8283\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-dmz/providers/Microsoft.Compute/virtualMachines/Dcv-Mariner01\\",\\"DCV-PIKESTORM_8c772c23-f36e-41da-8e51-b32fa84e137e\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeter/providers/Microsoft.Compute/virtualMachines/DCV-PIKESTORM\\",\\"DCV-PikeStorm01_4c9000e6-d2d1-41a6-8ed5-9de891afad1f\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeterprod/providers/Microsoft.Compute/virtualMachines/DCV-PikeStorm01\\",\\"DCV-PikeStorm02_661be8e8-d20b-413d-b143-c5d11855ec45\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeterprod/providers/Microsoft.Compute/virtualMachines/DCV-PikeStorm02\\",\\"DCV-PikeStorm03_65a07613-e0a3-4a44-b0f5-0a9a82201183\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-PerimeterProd/providers/Microsoft.Compute/virtualMachines/DCV-PikeStorm03\\",\\"DCV-MarinerSQL.pike.com_8939b48f-3707-4e0e-b4e4-44d6619d4f90\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-MarinerSQL\\",\\"DC-DMZWEB_9c7f6a74-fe49-4e9a-b57f-136aa2346a37\\":\\"DC-DMZWEB\\",\\"DC-FLEETWAVE.pike.com_561c19c4-3950-42ed-992f-3ca17f2bf3f9\\":\\"DC-FLEETWAVE.pike.com\\",\\"DCV-ADFSPROXY01_3476b79c-4f0d-4964-ba62-0f2095910cd9\\":\\"DCV-ADFSPROXY01\\",\\"DCV-ADFSPROXY02_9f915210-24c3-415b-b4e8-9cbccb82550c\\":\\"DCV-ADFSPROXY02\\",\\"dcv-dmzdc02.pikedmz.local_2d6b729d-fee2-46d2-af6a-a4b70c0e1a23\\":\\"dcv-dmzdc02.pikedmz.local\\",\\"DCV-DMZSQL_1b604113-cb81-4a36-9ea7-3ae253f821ac\\":\\"DCV-DMZSQL\\",\\"DCV-DMZSQL01_ba44dc77-15f9-431a-b5ab-ab7624334362\\":\\"DCV-DMZSQL01\\",\\"DCV-DMZWEB1601_db36b5e4-c24d-4763-9493-42f5e911920e\\":\\"DCV-DMZWEB1601\\",\\"DCV-DMZWEBAPP01_b4902c47-2df6-4c83-921d-5095f2e9d451\\":\\"DCV-DMZWEBAPP01\\",\\"DCV-DMZWEBAPP02_2b6ea6c2-55c3-471f-b7a8-d87d488a4782\\":\\"DCV-DMZWEBAPP02\\",\\"DCV-DNSDMZ1_993be743-44dd-47c0-b989-69b25ea80144\\":\\"DCV-DNSDMZ1\\",\\"DCV-KIWI_6ed27472-b4e1-4784-8237-65e75b7e072e\\":\\"DCV-KIWI\\",\\"DCV-VALIDATION_8207fcfa-f10a-4969-a170-09ea18c572ef\\":\\"DCV-VALIDATION\\",\\"MTAV-REMOTE_03a25352-b0de-40dd-b3f9-dc135259ec41\\":\\"MTAV-REMOTE\\"}"'
      SoftwareUpdateConfigurationName: '"DMZ Prod"'
      SoftwareUpdateConfigurationSettings: '"{\\"OperatingSystem\\":1,\\"WindowsConfiguration\\":{\\"UpdateCategories\\":1,\\"ExcludedKBNumbers\\":[],\\"IncludedKBNumbers\\":[],\\"RebootSetting\\":\\"Never\\"},\\"LinuxConfiguration\\":null,\\"Targets\\":{\\"azureQueries\\":[{\\"scope\\":[\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-DMZ\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Perimeter\\"],\\"tagSettings\\":{\\"tags\\":{},\\"filterOperator\\":1},\\"locations\\":[]}],\\"nonAzureQueries\\":null},\\"NonAzureComputerNames\\":[\\"DC-DMZWEB\\",\\"DC-FLEETWAVE.pike.com\\",\\"DCV-ADFSPROXY01\\",\\"DCV-ADFSPROXY02\\",\\"dcv-dmzdc02.pikedmz.local\\",\\"DCV-DMZSQL\\",\\"DCV-DMZSQL01\\",\\"DCV-DMZWEB1601\\",\\"DCV-DMZWEBAPP01\\",\\"DCV-DMZWEBAPP02\\",\\"DCV-DNSDMZ1\\",\\"DCV-KIWI\\",\\"Dcv-Mariner01\\",\\"DCV-VALIDATION\\",\\"MTAV-REMOTE\\"],\\"AzureVirtualMachines\\":[\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-dmz/providers/Microsoft.Compute/virtualMachines/DCV-DMZSQLCL01\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-dmz/providers/Microsoft.Compute/virtualMachines/DCV-DMZSQLCL02\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-dmz/providers/Microsoft.Compute/virtualMachines/Dcv-Mariner01\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeter/providers/Microsoft.Compute/virtualMachines/DCV-PIKESTORM\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeterprod/providers/Microsoft.Compute/virtualMachines/DCV-PikeStorm01\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeterprod/providers/Microsoft.Compute/virtualMachines/DCV-PikeStorm02\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeterprod/providers/Microsoft.Compute/virtualMachines/DCV-PikeStorm03\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-MarinerSQL\\"],\\"Duration\\":\\"06:00:00\\"}"'
      Tasks: '"{\\"preTask\\":null,\\"postTask\\":null}"'
      WorkspaceID: '00000000-0000-0000-0000-000000000000'
      scheduleName: 'DMZ Prod_f4b6ed76-9b35-4d07-bbcf-048c2635bea7'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'DMZ Prod_f4b6ed76-9b35-4d07-bbcf-048c2635bea7'
    }
  }
}

resource PatchingSVC_cd26ddd0_1090_4d1f_92ca_2c0461fdccd7 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'cd26ddd0-1090-4d1f-92ca-2c0461fdccd7'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"7ddbed01-f04d-4b27-bc3d-f501a5730a9e\\":\\"MTAV-REMOTE2\\",\\"8207fcfa-f10a-4969-a170-09ea18c572ef\\":\\"DCV-VALIDATION\\",\\"e9b82451-9984-421b-8e1b-0622ccc5d19c\\":\\"MTAV-REMOTE\\",\\"52c4d737-02d8-4c6c-b211-b304335967a6\\":\\"MTAV-DUKEPORTAL\\",\\"9c7f6a74-fe49-4e9a-b57f-136aa2346a37\\":\\"DC-DMZWEB\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'MTAV-REMOTE2_7ddbed01-f04d-4b27-bc3d-f501a5730a9e=Windows;DCV-VALIDATION_8207fcfa-f10a-4969-a170-09ea18c572ef=Windows;MTAV-REMOTE_e9b82451-9984-421b-8e1b-0622ccc5d19c=Windows;MTAV-DUKEPORTAL_52c4d737-02d8-4c6c-b211-b304335967a6=Windows;DC-DMZWEB_9c7f6a74-fe49-4e9a-b57f-136aa2346a37=Windows'
      Duration: '03:40:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'DMZ Jan Prod 03'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'DMZ Jan Prod 03'
    }
  }
}

resource PatchingSVC_d806e840_c397_4280_8c09_4754a36cbf06 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'd806e840-c397-4280-8c09-4754a36cbf06'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"86898ead-c2d5-4697-bdfb-07c131388524\\":\\"DCV-FLEETDATA\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-FLEETDATA_86898ead-c2d5-4697-bdfb-07c131388524=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'fleet'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'fleet'
    }
  }
}

resource PatchingSVC_d86f571c_15be_4c29_aabf_c27eb654b06c 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'd86f571c-15be-4c29-aabf-c27eb654b06c'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"7cf05944-ebe5-40d0-bb7d-eb36dbbcf4e2\\":\\"ALCV-PRINT01.pike.com\\",\\"11fb385a-2426-4303-ae1f-e45b6b6147bf\\":\\"LONV-PRINT01.pike.com\\",\\"f9e5521d-be96-4413-a9b5-f9012a7ec770\\":\\"DCV-DMZMYSQL\\",\\"9ae90d5c-cd40-45df-bd85-6aa663395013\\":\\"DCV-DMZDC01.pikedmz.local\\",\\"dbc61609-3441-4722-905f-0c1a74994ebb\\":\\"BLAV-PRINT01.pike.com\\",\\"845dc39b-f069-483b-99b2-d6972fa290d8\\":\\"DCV-PCSWEB.pike.com\\",\\"9d5da4d3-d5fd-434d-a4e2-c75db22c3ebc\\":\\"MTAV-EXCAS01.pike.com\\",\\"f3d626d0-ab74-4587-b006-e350ba495474\\":\\"PHX-LIC-BROKER.pike.com\\",\\"a0d48526-ef83-4995-b936-89c840e11485\\":\\"MTAV-XENWEB02.pike.com\\",\\"5dc96078-253a-4187-a592-a9a715d129fe\\":\\"DCV-AZURECONF01.pike.com\\",\\"d6154b27-c72f-45ae-b72c-0774fdf2faf1\\":\\"ROAV-PRINT01.pike.com\\",\\"51ceb195-1d62-4edf-96ee-15a9fb291895\\":\\"DCV-SQLFLEET.pike.com\\",\\"337bae44-dadd-4c1a-b260-9300e4c72186\\":\\"CREV-PRINT01.pike.com\\",\\"12ca788a-d210-42d1-9fc4-042360575b77\\":\\"DCV-DMZSQL01\\",\\"e4572a87-8766-47b4-a418-939206e24ad8\\":\\"NASV-PRINT01.pike.com\\",\\"8c772c23-f36e-41da-8e51-b32fa84e137e\\":\\"DCV-PIKESTORM\\",\\"db41f7b0-6dcd-4808-b435-bf269849bf14\\":\\"MTAV-UCSWEBTOOL\\",\\"4c9000e6-d2d1-41a6-8ed5-9de891afad1f\\":\\"DCV-PikeStorm01\\",\\"4d8a2aed-de90-4081-b1f0-3626faed9919\\":\\"OWFV-PRINT01.pike.com\\",\\"c1500a19-0dcc-47b5-82f5-0e7720f4caec\\":\\"PEBV-PRINT01.pike.com\\",\\"0d84c7cd-7a50-40a7-8f00-01225e99628c\\":\\"MTAV-XENWEB01.pike.com\\",\\"3fc44ec8-7842-4280-bdf7-9403a2a365bf\\":\\"PBGV-PRINT01.pike.com\\",\\"298fc801-c92a-4e23-887f-939d4d9cc052\\":\\"ATLV-PRINT01.pike.com\\",\\"bf581345-4e88-42bb-85de-de74984b3971\\":\\"DCV-CA-ENT.pike.com\\",\\"993be743-44dd-47c0-b989-69b25ea80144\\":\\"DCV-DNSDMZ1\\",\\"b4902c47-2df6-4c83-921d-5095f2e9d451\\":\\"DCV-DMZWEBAPP01\\",\\"661be8e8-d20b-413d-b143-c5d11855ec45\\":\\"DCV-PikeStorm02\\",\\"87f57f4b-639a-4219-91fb-68a3be5ad293\\":\\"DCV-AZUREPROC01.pike.com\\",\\"16b3d9a5-c514-41b0-b0c3-e7d29f48695b\\":\\"PHXV-DC01.pike.com\\",\\"1b604113-cb81-4a36-9ea7-3ae253f821ac\\":\\"DCV-DMZSQL\\",\\"f98d79cc-ab50-439d-8eee-2c0784a8032c\\":\\"PHXV-XEN3201.pike.com\\",\\"217a5d6e-d298-4249-b785-751595ccf9c2\\":\\"DCV-DMZWEB03\\",\\"8822980b-f785-4af1-9331-94c8caa3450c\\":\\"PHX-HYPER01.pike.com\\",\\"e4dcddaa-a81b-4616-b93d-2b9fb8600803\\":\\"PHX-GATE.pike.com\\",\\"a683a020-874d-4f85-87b2-a7a803747f8c\\":\\"PHXV-PRTGPRB.pike.com\\",\\"fcdbcc59-f7af-435a-9036-8fadfd638192\\":\\"DCV-SW-NTADATA.pike.com\\",\\"4b11793b-882e-4f55-bb01-0deba2416d3f\\":\\"MTAV-EXCAS04.pike.com\\",\\"ebfd1060-5650-4d27-a996-c866434727b9\\":\\"PHXV-PRINT01.pike.com\\",\\"e419e31d-7e8b-4955-b979-1d6a601c86b7\\":\\"PHXV-TIMBER2.pike.com\\",\\"aeba9495-4b19-48e9-94fd-5759fbf1885d\\":\\"DCV-Carousel.pike.com\\",\\"8c069b1e-0770-496a-9c6e-e7681c30dd73\\":\\"DCV-SW-NTM.pike.com\\",\\"e86ed466-f105-40f7-b108-d9067d471d0b\\":\\"SEE-HYPER01.pike.com\\",\\"18768c5a-69a0-43bf-97d9-04137bda4139\\":\\"DCV-FleetwaveD.pike.com\\",\\"c282ad39-f97c-4482-acdd-22e493675ced\\":\\"AZUV-DC01.pike.com\\",\\"e6af019f-9234-4032-bcd7-2fe25dc2b937\\":\\"DCV-AZUREPROC02.pike.com\\",\\"19aabd7c-6953-4cda-bef0-ce7c454750d1\\":\\"phxv-timber.pike.com\\",\\"6aa1f430-6696-44a1-b4b9-b50c75fd99e8\\":\\"DCV-FleetSQL.pike.com\\",\\"d5b04f64-202e-48b0-b968-cdcd2825a781\\":\\"PHXV-LIC-ONCEN.pike.com\\",\\"72617fc7-f5af-4845-a037-d0319cfa42a9\\":\\"dcv-dmzdc02.pikedmz.local\\",\\"d0efde49-d8c6-4ccf-9a04-aeae66dd6738\\":\\"DCV-SW-ORIONAPP.pike.com\\",\\"6649475f-a8bf-4cb1-975a-b4851d99a7b5\\":\\"DCV-LIC-MCAD.pike.com\\",\\"86898ead-c2d5-4697-bdfb-07c131388524\\":\\"DCV-FLEETDATA\\",\\"856795ce-807d-461a-8ebc-78746bdb638b\\":\\"AZUV-DMZSQL\\",\\"0fcc004f-12f8-4e4a-ab49-ca229c65d88c\\":\\"DCV-DMZSQLCL02.pikedmz.local\\",\\"17abd0b6-c242-4123-9c6c-802728de230d\\":\\"MTAV-EXCAS03.pike.com\\",\\"65a07613-e0a3-4a44-b0f5-0a9a82201183\\":\\"DCV-PikeStorm03\\",\\"45bbff1b-37ee-402f-95de-dd8cbf6289ee\\":\\"DCV-DMZSQLCL01.pikedmz.local\\",\\"561c19c4-3950-42ed-992f-3ca17f2bf3f9\\":\\"DC-FLEETWAVE.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'ALCV-PRINT01.pike.com_7cf05944-ebe5-40d0-bb7d-eb36dbbcf4e2=Windows;LONV-PRINT01.pike.com_11fb385a-2426-4303-ae1f-e45b6b6147bf=Windows;DCV-DMZMYSQL_f9e5521d-be96-4413-a9b5-f9012a7ec770=Windows;DCV-DMZDC01.pikedmz.local_9ae90d5c-cd40-45df-bd85-6aa663395013=Windows;BLAV-PRINT01.pike.com_dbc61609-3441-4722-905f-0c1a74994ebb=Windows;DCV-PCSWEB.pike.com_845dc39b-f069-483b-99b2-d6972fa290d8=Windows;MTAV-EXCAS01.pike.com_9d5da4d3-d5fd-434d-a4e2-c75db22c3ebc=Windows;PHX-LIC-BROKER.pike.com_f3d626d0-ab74-4587-b006-e350ba495474=Windows;MTAV-XENWEB02.pike.com_a0d48526-ef83-4995-b936-89c840e11485=Windows;DCV-AZURECONF01.pike.com_5dc96078-253a-4187-a592-a9a715d129fe=Windows;ROAV-PRINT01.pike.com_d6154b27-c72f-45ae-b72c-0774fdf2faf1=Windows;DCV-SQLFLEET.pike.com_51ceb195-1d62-4edf-96ee-15a9fb291895=Windows;CREV-PRINT01.pike.com_337bae44-dadd-4c1a-b260-9300e4c72186=Windows;DCV-DMZSQL01_12ca788a-d210-42d1-9fc4-042360575b77=Windows;NASV-PRINT01.pike.com_e4572a87-8766-47b4-a418-939206e24ad8=Windows;DCV-PIKESTORM_8c772c23-f36e-41da-8e51-b32fa84e137e=Windows;MTAV-UCSWEBTOOL_db41f7b0-6dcd-4808-b435-bf269849bf14=Windows;DCV-PikeStorm01_4c9000e6-d2d1-41a6-8ed5-9de891afad1f=Windows;OWFV-PRINT01.pike.com_4d8a2aed-de90-4081-b1f0-3626faed9919=Windows;PEBV-PRINT01.pike.com_c1500a19-0dcc-47b5-82f5-0e7720f4caec=Windows;MTAV-XENWEB01.pike.com_0d84c7cd-7a50-40a7-8f00-01225e99628c=Windows;PBGV-PRINT01.pike.com_3fc44ec8-7842-4280-bdf7-9403a2a365bf=Windows;ATLV-PRINT01.pike.com_298fc801-c92a-4e23-887f-939d4d9cc052=Windows;DCV-CA-ENT.pike.com_bf581345-4e88-42bb-85de-de74984b3971=Windows;DCV-DNSDMZ1_993be743-44dd-47c0-b989-69b25ea80144=Windows;DCV-DMZWEBAPP01_b4902c47-2df6-4c83-921d-5095f2e9d451=Windows;DCV-PikeStorm02_661be8e8-d20b-413d-b143-c5d11855ec45=Windows;DCV-AZUREPROC01.pike.com_87f57f4b-639a-4219-91fb-68a3be5ad293=Windows;PHXV-DC01.pike.com_16b3d9a5-c514-41b0-b0c3-e7d29f48695b=Windows;DCV-DMZSQL_1b604113-cb81-4a36-9ea7-3ae253f821ac=Windows;PHXV-XEN3201.pike.com_f98d79cc-ab50-439d-8eee-2c0784a8032c=Windows;DCV-DMZWEB03_217a5d6e-d298-4249-b785-751595ccf9c2=Windows;PHX-HYPER01.pike.com_8822980b-f785-4af1-9331-94c8caa3450c=Windows;PHX-GATE.pike.com_e4dcddaa-a81b-4616-b93d-2b9fb8600803=Windows;PHXV-PRTGPRB.pike.com_a683a020-874d-4f85-87b2-a7a803747f8c=Windows;DCV-SW-NTADATA.pike.com_fcdbcc59-f7af-435a-9036-8fadfd638192=Windows;MTAV-EXCAS04.pike.com_4b11793b-882e-4f55-bb01-0deba2416d3f=Windows;PHXV-PRINT01.pike.com_ebfd1060-5650-4d27-a996-c866434727b9=Windows;PHXV-TIMBER2.pike.com_e419e31d-7e8b-4955-b979-1d6a601c86b7=Windows;DCV-Carousel.pike.com_aeba9495-4b19-48e9-94fd-5759fbf1885d=Windows;DCV-SW-NTM.pike.com_8c069b1e-0770-496a-9c6e-e7681c30dd73=Windows;SEE-HYPER01.pike.com_e86ed466-f105-40f7-b108-d9067d471d0b=Windows;DCV-FleetwaveD.pike.com_18768c5a-69a0-43bf-97d9-04137bda4139=Windows;AZUV-DC01.pike.com_c282ad39-f97c-4482-acdd-22e493675ced=Windows;DCV-AZUREPROC02.pike.com_e6af019f-9234-4032-bcd7-2fe25dc2b937=Windows;phxv-timber.pike.com_19aabd7c-6953-4cda-bef0-ce7c454750d1=Windows;DCV-FleetSQL.pike.com_6aa1f430-6696-44a1-b4b9-b50c75fd99e8=Windows;PHXV-LIC-ONCEN.pike.com_d5b04f64-202e-48b0-b968-cdcd2825a781=Windows;dcv-dmzdc02.pikedmz.local_72617fc7-f5af-4845-a037-d0319cfa42a9=Windows;DCV-SW-ORIONAPP.pike.com_d0efde49-d8c6-4ccf-9a04-aeae66dd6738=Windows;DCV-LIC-MCAD.pike.com_6649475f-a8bf-4cb1-975a-b4851d99a7b5=Windows;DCV-FLEETDATA_86898ead-c2d5-4697-bdfb-07c131388524=Windows;AZUV-DMZSQL_856795ce-807d-461a-8ebc-78746bdb638b=Windows;DCV-DMZSQLCL02.pikedmz.local_0fcc004f-12f8-4e4a-ab49-ca229c65d88c=Windows;MTAV-EXCAS03.pike.com_17abd0b6-c242-4123-9c6c-802728de230d=Windows;DCV-PikeStorm03_65a07613-e0a3-4a44-b0f5-0a9a82201183=Windows;DCV-DMZSQLCL01.pikedmz.local_45bbff1b-37ee-402f-95de-dd8cbf6289ee=Windows;DC-FLEETWAVE.pike.com_561c19c4-3950-42ed-992f-3ca17f2bf3f9=Windows'
      Duration: '05:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'last June'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'last June'
    }
  }
}

resource PatchingSVC_d923b026_33b8_4f96_88af_931e65df662b 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'd923b026-33b8-4f96-88af-931e65df662b'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"b811a299-39cd-4ba2-b4f3-264f6d6c8f10\\":\\"DCV-WEBSTG.pike.com\\",\\"5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713\\":\\"DCV-DMZWEBAPPDEV\\",\\"fa70da96-5f97-4963-9a86-4a9d28b1131d\\":\\"DCV-WEBSTGSQL.pike.com\\",\\"399e44e2-54f7-4ae3-8f3c-94858da7414d\\":\\"DCV-DMZSQLDEV\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-WEBSTG.pike.com_b811a299-39cd-4ba2-b4f3-264f6d6c8f10=Windows;DCV-DMZWEBAPPDEV_5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713=Windows;DCV-WEBSTGSQL.pike.com_fa70da96-5f97-4963-9a86-4a9d28b1131d=Windows;DCV-DMZSQLDEV_399e44e2-54f7-4ae3-8f3c-94858da7414d=Windows'
      Duration: '05:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'DMZDEVDEC'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'DMZDEVDEC'
    }
  }
}

resource PatchingSVC_daa2afd9_dc10_431c_a427_8dfb474c11cc 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'daa2afd9-dc10-431c-a427-8dfb474c11cc'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"b4902c47-2df6-4c83-921d-5095f2e9d451\\":\\"DCV-DMZWEBAPP01\\",\\"d759d2c0-0a47-429e-b869-4ebd1b3e1516\\":\\"DCV-DMZSQLCL01\\",\\"5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713\\":\\"DCV-DMZWEBAPPDEV\\",\\"2b6ea6c2-55c3-471f-b7a8-d87d488a4782\\":\\"DCV-DMZWEBAPP02\\",\\"86898ead-c2d5-4697-bdfb-07c131388524\\":\\"DCV-FLEETDATA\\",\\"9f915210-24c3-415b-b4e8-9cbccb82550c\\":\\"DCV-ADFSPROXY02\\",\\"d8b66986-0e98-47a0-b395-a0376428a72d\\":\\"DCV-DMZWEBAPP03\\",\\"f9e5521d-be96-4413-a9b5-f9012a7ec770\\":\\"DCV-DMZMYSQL\\",\\"18768c5a-69a0-43bf-97d9-04137bda4139\\":\\"DCV-FleetwaveD.pike.com\\",\\"db36b5e4-c24d-4763-9493-42f5e911920e\\":\\"DCV-DMZWEB1601\\",\\"8207fcfa-f10a-4969-a170-09ea18c572ef\\":\\"DCV-VALIDATION\\",\\"e9b82451-9984-421b-8e1b-0622ccc5d19c\\":\\"MTAV-REMOTE\\",\\"9eead3bf-87d7-454a-aa42-6779c5ba9aa8\\":\\"DCV-DMZSQLCL02\\",\\"217a5d6e-d298-4249-b785-751595ccf9c2\\":\\"DCV-DMZWEB03\\",\\"72617fc7-f5af-4845-a037-d0319cfa42a9\\":\\"dcv-dmzdc02.pikedmz.local\\",\\"993be743-44dd-47c0-b989-69b25ea80144\\":\\"DCV-DNSDMZ1\\",\\"d7f51953-93c1-464c-9199-26d0737de468\\":\\"DCV-AZDMZPRTG\\",\\"1b604113-cb81-4a36-9ea7-3ae253f821ac\\":\\"DCV-DMZSQL\\",\\"6f12d8c2-e677-450a-8c59-654b9efd3c3b\\":\\"DCV-DMZWEB02\\",\\"3476b79c-4f0d-4964-ba62-0f2095910cd9\\":\\"DCV-ADFSPROXY01\\",\\"9ae90d5c-cd40-45df-bd85-6aa663395013\\":\\"DCV-DMZDC01.pikedmz.local\\",\\"6aa1f430-6696-44a1-b4b9-b50c75fd99e8\\":\\"DCV-FleetSQL.pike.com\\",\\"399e44e2-54f7-4ae3-8f3c-94858da7414d\\":\\"DCV-DMZSQLDEV\\",\\"6ed27472-b4e1-4784-8237-65e75b7e072e\\":\\"DCV-KIWI\\",\\"6add3b5e-951c-45a9-b9a8-2807a49a0c45\\":\\"DCV-DMZWEB01\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-DMZWEBAPP01_b4902c47-2df6-4c83-921d-5095f2e9d451=Windows;DCV-DMZSQLCL01_d759d2c0-0a47-429e-b869-4ebd1b3e1516=Windows;DCV-DMZWEBAPPDEV_5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713=Windows;DCV-DMZWEBAPP02_2b6ea6c2-55c3-471f-b7a8-d87d488a4782=Windows;DCV-FLEETDATA_86898ead-c2d5-4697-bdfb-07c131388524=Windows;DCV-ADFSPROXY02_9f915210-24c3-415b-b4e8-9cbccb82550c=Windows;DCV-DMZWEBAPP03_d8b66986-0e98-47a0-b395-a0376428a72d=Windows;DCV-DMZMYSQL_f9e5521d-be96-4413-a9b5-f9012a7ec770=Windows;DCV-FleetwaveD.pike.com_18768c5a-69a0-43bf-97d9-04137bda4139=Windows;DCV-DMZWEB1601_db36b5e4-c24d-4763-9493-42f5e911920e=Windows;DCV-VALIDATION_8207fcfa-f10a-4969-a170-09ea18c572ef=Windows;MTAV-REMOTE_e9b82451-9984-421b-8e1b-0622ccc5d19c=Windows;DCV-DMZSQLCL02_9eead3bf-87d7-454a-aa42-6779c5ba9aa8=Windows;DCV-DMZWEB03_217a5d6e-d298-4249-b785-751595ccf9c2=Windows;dcv-dmzdc02.pikedmz.local_72617fc7-f5af-4845-a037-d0319cfa42a9=Windows;DCV-DNSDMZ1_993be743-44dd-47c0-b989-69b25ea80144=Windows;DCV-AZDMZPRTG_d7f51953-93c1-464c-9199-26d0737de468=Windows;DCV-DMZSQL_1b604113-cb81-4a36-9ea7-3ae253f821ac=Windows;DCV-DMZWEB02_6f12d8c2-e677-450a-8c59-654b9efd3c3b=Windows;DCV-ADFSPROXY01_3476b79c-4f0d-4964-ba62-0f2095910cd9=Windows;DCV-DMZDC01.pikedmz.local_9ae90d5c-cd40-45df-bd85-6aa663395013=Windows;DCV-FleetSQL.pike.com_6aa1f430-6696-44a1-b4b9-b50c75fd99e8=Windows;DCV-DMZSQLDEV_399e44e2-54f7-4ae3-8f3c-94858da7414d=Windows;DCV-KIWI_6ed27472-b4e1-4784-8237-65e75b7e072e=Windows;DCV-DMZWEB01_6add3b5e-951c-45a9-b9a8-2807a49a0c45=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'CredSSP updates DMZ'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'CredSSP updates DMZ'
    }
  }
}

resource PatchingSVC_dd4d06e1_3d4b_4c20_89c5_3809a76f7cac 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'dd4d06e1-3d4b-4c20-89c5-3809a76f7cac'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"72617fc7-f5af-4845-a037-d0319cfa42a9\\":\\"dcv-dmzdc02.pikedmz.local\\",\\"b4902c47-2df6-4c83-921d-5095f2e9d451\\":\\"DCV-DMZWEBAPP01\\",\\"6add3b5e-951c-45a9-b9a8-2807a49a0c45\\":\\"DCV-DMZWEB01\\",\\"4c9000e6-d2d1-41a6-8ed5-9de891afad1f\\":\\"DCV-PikeStorm01\\",\\"993be743-44dd-47c0-b989-69b25ea80144\\":\\"DCV-DNSDMZ1\\",\\"e6af019f-9234-4032-bcd7-2fe25dc2b937\\":\\"DCV-AZUREPROC02.pike.com\\",\\"8207fcfa-f10a-4969-a170-09ea18c572ef\\":\\"DCV-VALIDATION\\",\\"d8b66986-0e98-47a0-b395-a0376428a72d\\":\\"DCV-DMZWEBAPP03\\",\\"9f915210-24c3-415b-b4e8-9cbccb82550c\\":\\"DCV-ADFSPROXY02\\",\\"8c772c23-f36e-41da-8e51-b32fa84e137e\\":\\"DCV-PIKESTORM\\",\\"217a5d6e-d298-4249-b785-751595ccf9c2\\":\\"DCV-DMZWEB03\\",\\"2b6ea6c2-55c3-471f-b7a8-d87d488a4782\\":\\"DCV-DMZWEBAPP02\\",\\"86898ead-c2d5-4697-bdfb-07c131388524\\":\\"DCV-FLEETDATA\\",\\"1b604113-cb81-4a36-9ea7-3ae253f821ac\\":\\"DCV-DMZSQL\\",\\"6ed27472-b4e1-4784-8237-65e75b7e072e\\":\\"DCV-KIWI\\",\\"791675eb-a27e-4324-97c7-4b81f0b149f7\\":\\"DCV-Webfile01\\",\\"561c19c4-3950-42ed-992f-3ca17f2bf3f9\\":\\"DC-FLEETWAVE.pike.com\\",\\"d7f51953-93c1-464c-9199-26d0737de468\\":\\"DCV-AZDMZPRTG\\",\\"d759d2c0-0a47-429e-b869-4ebd1b3e1516\\":\\"DCV-DMZSQLCL01\\",\\"9ae90d5c-cd40-45df-bd85-6aa663395013\\":\\"DCV-DMZDC01.pikedmz.local\\",\\"6f12d8c2-e677-450a-8c59-654b9efd3c3b\\":\\"DCV-DMZWEB02\\",\\"e9b82451-9984-421b-8e1b-0622ccc5d19c\\":\\"MTAV-REMOTE\\",\\"3476b79c-4f0d-4964-ba62-0f2095910cd9\\":\\"DCV-ADFSPROXY01\\",\\"db36b5e4-c24d-4763-9493-42f5e911920e\\":\\"DCV-DMZWEB1601\\",\\"65a07613-e0a3-4a44-b0f5-0a9a82201183\\":\\"DCV-PikeStorm03\\",\\"9eead3bf-87d7-454a-aa42-6779c5ba9aa8\\":\\"DCV-DMZSQLCL02\\",\\"87f57f4b-639a-4219-91fb-68a3be5ad293\\":\\"DCV-AZUREPROC01.pike.com\\",\\"661be8e8-d20b-413d-b143-c5d11855ec45\\":\\"DCV-PikeStorm02\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'dcv-dmzdc02.pikedmz.local_72617fc7-f5af-4845-a037-d0319cfa42a9=Windows;DCV-DMZWEBAPP01_b4902c47-2df6-4c83-921d-5095f2e9d451=Windows;DCV-DMZWEB01_6add3b5e-951c-45a9-b9a8-2807a49a0c45=Windows;DCV-PikeStorm01_4c9000e6-d2d1-41a6-8ed5-9de891afad1f=Windows;DCV-DNSDMZ1_993be743-44dd-47c0-b989-69b25ea80144=Windows;DCV-AZUREPROC02.pike.com_e6af019f-9234-4032-bcd7-2fe25dc2b937=Windows;DCV-VALIDATION_8207fcfa-f10a-4969-a170-09ea18c572ef=Windows;DCV-DMZWEBAPP03_d8b66986-0e98-47a0-b395-a0376428a72d=Windows;DCV-ADFSPROXY02_9f915210-24c3-415b-b4e8-9cbccb82550c=Windows;DCV-PIKESTORM_8c772c23-f36e-41da-8e51-b32fa84e137e=Windows;DCV-DMZWEB03_217a5d6e-d298-4249-b785-751595ccf9c2=Windows;DCV-DMZWEBAPP02_2b6ea6c2-55c3-471f-b7a8-d87d488a4782=Windows;DCV-FLEETDATA_86898ead-c2d5-4697-bdfb-07c131388524=Windows;DCV-DMZSQL_1b604113-cb81-4a36-9ea7-3ae253f821ac=Windows;DCV-KIWI_6ed27472-b4e1-4784-8237-65e75b7e072e=Windows;DCV-Webfile01_791675eb-a27e-4324-97c7-4b81f0b149f7=Windows;DC-FLEETWAVE.pike.com_561c19c4-3950-42ed-992f-3ca17f2bf3f9=Windows;DCV-AZDMZPRTG_d7f51953-93c1-464c-9199-26d0737de468=Windows;DCV-DMZSQLCL01_d759d2c0-0a47-429e-b869-4ebd1b3e1516=Windows;DCV-DMZDC01.pikedmz.local_9ae90d5c-cd40-45df-bd85-6aa663395013=Windows;DCV-DMZWEB02_6f12d8c2-e677-450a-8c59-654b9efd3c3b=Windows;MTAV-REMOTE_e9b82451-9984-421b-8e1b-0622ccc5d19c=Windows;DCV-ADFSPROXY01_3476b79c-4f0d-4964-ba62-0f2095910cd9=Windows;DCV-DMZWEB1601_db36b5e4-c24d-4763-9493-42f5e911920e=Windows;DCV-PikeStorm03_65a07613-e0a3-4a44-b0f5-0a9a82201183=Windows;DCV-DMZSQLCL02_9eead3bf-87d7-454a-aa42-6779c5ba9aa8=Windows;DCV-AZUREPROC01.pike.com_87f57f4b-639a-4219-91fb-68a3be5ad293=Windows;DCV-PikeStorm02_661be8e8-d20b-413d-b143-c5d11855ec45=Windows'
      Duration: '03:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'DMZ June'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'DMZ June'
    }
  }
}

resource PatchingSVC_dd808978_eb36_4d5b_ba63_13baaeac2e90 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'dd808978-eb36-4d5b-ba63-13baaeac2e90'
  properties: {
    parameters: {
      ComputerIdList: 'DCV-SCCMCFS.pike.com_381c2d57-fd22-420f-a063-9a46d74ff4fd=Windows;DCV-SCCMSUP.pike.com_d09bbc89-a214-45e8-8248-6a0b83c0b60b=Windows;DCV-SCCMVMM.pike.com_8544f5eb-a7ef-4397-8670-2b14f0ebbe25=Windows;DCV-SageApp.pike.com_a2a3dc2d-92de-4094-887c-b4dbc1ab64cd=Windows;DCV-SageTerm.pike.com_82268adb-cbaa-4bb1-ad9c-9050873c4b1b=Windows;DCV-SECREPORT.pike.com_0aac0f9d-d623-465e-8b6f-51186664c638=Windows;DCV-SSRS01.pike.com_f04a9f39-58dd-4b8a-b3cf-43c47cfa4332=Windows;DCV-SSRS02.pike.com_061fcd24-4fdb-4c9e-a2c0-0a58fbf628f4=Windows;DCV-VIPAPP16.pike.com_9908cfe7-94a1-4266-a5e3-982ad65ccfcc=Windows;ADDV-DC01.pike.com_90813989-d8ff-4cef-99b2-a9ea72185762=Windows;ADDV-PRINT01.pike.com_24b9cd9d-d621-4a64-96ef-b9196a092274=Windows;ATLV-DC01.pike.com_3c61a22b-dbd8-4078-82c1-76a1e8018616=Windows;ATLV-PRINT01.pike.com_5e46df40-bd8a-44a7-a4d8-8b3e4c7fd7cc=Windows;AUSTV-DC01.pike.com_271cfd98-aed5-466b-a1f8-6a65ff2b3718=Windows;AUSTV-PRINT01.pike.com_66851574-c850-4317-8eab-d3ac86c6ef4e=Windows;BIRV-PRINT01.pike.com_de7de9ba-8aab-4b04-950c-9a876a28dc74=Windows;BURV-PRINT01.pike.com_771b9540-b848-44ed-8441-7f377dec0ea4=Windows;BURV-PRTGPRB.pike.com_f1bb6d04-ca06-4695-ada8-4314cdf210bf=Windows;DCV-PAPERCUT.pike.com_ce6ce690-3720-41fd-9b9e-65061e5c456e=Windows;DCV-PCS.pike.com_0d46ae3f-0b0e-4d14-9ea2-8370312446dd=Windows;DCV-PCSBI.pike.com_aac1f02b-e6dc-4b0f-bb2c-6cab5c0e6897=Windows;DCV-PCSDP.pike.com_1a53daad-a445-4943-b3be-2a87e9df47f3=Windows;DCV-PCSRA.pike.com_2d0f1d6e-440f-4a8a-bc3a-3044ff542080=Windows;DCV-PCSWEB.pike.com_845dc39b-f069-483b-99b2-d6972fa290d8=Windows;DCV-PKWEBSER.pike.com_ff498745-68ca-4750-9cc1-c301085943b4=Windows;DCV-PRINT01.pike.com_7e43dae4-4fc2-4bc8-be3f-17d1950f26fe=Windows;DCV-PROFILES01.pike.com_6dfba5f2-4455-4a53-b9aa-bf3b3ca88865=Windows;DCV-SCHDFTP.pike.com_13a5c590-e068-47aa-ad76-e24d593d5fe6=Windows;DCV-SFTP01.pike.com_db177438-989e-44d7-81bd-df4b435771b9=Windows;DCV-SHRTEL-LAB.pike.com_1fef16ba-bfea-4dfb-9799-1e00add69999=Windows;DCV-STISIDEV01.pike.com_ca6f66cd-4df1-4077-af6a-2c23cc0f0e51=Windows;DCV-STISIDEV02.pike.com_b12bced5-8d9a-4634-a39c-4644484544ba=Windows;DCV-SW-NTADATA.pike.com_fcdbcc59-f7af-435a-9036-8fadfd638192=Windows;DCV-SW-NTM.pike.com_8c069b1e-0770-496a-9c6e-e7681c30dd73=Windows;DCV-SW-ORIONAPP.pike.com_d0efde49-d8c6-4ccf-9a04-aeae66dd6738=Windows;DCV-VDI-File01.pike.com_678f40a6-8878-4780-b837-dc1276a9fe03=Windows;DCV-VIEWCON01.pike.com_be96795e-2586-46e1-b469-b0b4027dca56=Windows;DCV-VIEWCON02.pike.com_63ba0748-f4ab-4d2b-992a-01e2e2e6271c=Windows;DCV-VIEWCON03.pike.com_95a1cca8-d4a6-4ed6-942b-21e0c551c0f7=Windows;DCV-VIEWCON04.pike.com_445990bf-47a6-4406-8107-bc481ee3cd32=Windows;FLOV-PRINT01.pike.com_d198cc76-a237-46a1-9a00-9785d00475ed=Windows;PEBV-PRINT01.pike.com_c1500a19-0dcc-47b5-82f5-0e7720f4caec=Windows;ROAV-DC01.pike.com_50cf61e8-9ac5-4bcf-96b5-1fec8ebc9786=Windows;ROAV-PRINT01.pike.com_d6154b27-c72f-45ae-b72c-0774fdf2faf1=Windows;SHRV-DC01.pike.com_c535f735-b4bc-4882-89a2-2f8bfbd90c85=Windows;UPLV-DC01.pike.com_e088db49-387b-4ab1-b23e-0ec08b136768=Windows;UPLV-PRINT01.pike.com_0375cc69-d5cd-4fc9-9eb5-d0c0fa7d1154=Windows;WILV-FILE01.pike.com_89db21c3-d8c5-495d-be4f-c246478bc651=Windows;WILV-PRINT01.pike.com_dce26ae0-34cc-42e6-b178-00551ce2cf3a=Windows'
      Duration: '04:40:00'
      GroupNameToIdMap: '"{\\"DCV-SCCMCFS.pike.com_381c2d57-fd22-420f-a063-9a46d74ff4fd\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMCFS\\",\\"DCV-SCCMSUP.pike.com_d09bbc89-a214-45e8-8248-6a0b83c0b60b\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-SCCM/providers/Microsoft.Compute/virtualMachines/DCV-SCCMSUP\\",\\"DCV-SCCMVMM.pike.com_8544f5eb-a7ef-4397-8670-2b14f0ebbe25\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMVMM\\",\\"DCV-SageApp.pike.com_a2a3dc2d-92de-4094-887c-b4dbc1ab64cd\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-SageApp\\",\\"DCV-SageTerm.pike.com_82268adb-cbaa-4bb1-ad9c-9050873c4b1b\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-SageTerm\\",\\"DCV-SECREPORT.pike.com_0aac0f9d-d623-465e-8b6f-51186664c638\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-SECREPORT\\",\\"DCV-SSRS01.pike.com_f04a9f39-58dd-4b8a-b3cf-43c47cfa4332\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-SSRS01\\",\\"DCV-SSRS02.pike.com_061fcd24-4fdb-4c9e-a2c0-0a58fbf628f4\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-SSRS02\\",\\"DCV-VIPAPP16.pike.com_9908cfe7-94a1-4266-a5e3-982ad65ccfcc\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-VIPAPP16\\",\\"ADDV-DC01.pike.com_90813989-d8ff-4cef-99b2-a9ea72185762\\":\\"ADDV-DC01.pike.com\\",\\"ADDV-PRINT01.pike.com_24b9cd9d-d621-4a64-96ef-b9196a092274\\":\\"ADDV-PRINT01.pike.com\\",\\"ATLV-DC01.pike.com_3c61a22b-dbd8-4078-82c1-76a1e8018616\\":\\"ATLV-DC01.pike.com\\",\\"ATLV-PRINT01.pike.com_5e46df40-bd8a-44a7-a4d8-8b3e4c7fd7cc\\":\\"ATLV-PRINT01.pike.com\\",\\"AUSTV-DC01.pike.com_271cfd98-aed5-466b-a1f8-6a65ff2b3718\\":\\"AUSTV-DC01.pike.com\\",\\"AUSTV-PRINT01.pike.com_66851574-c850-4317-8eab-d3ac86c6ef4e\\":\\"AUSTV-PRINT01.pike.com\\",\\"BIRV-PRINT01.pike.com_de7de9ba-8aab-4b04-950c-9a876a28dc74\\":\\"BIRV-PRINT01.pike.com\\",\\"BURV-PRINT01.pike.com_771b9540-b848-44ed-8441-7f377dec0ea4\\":\\"BURV-PRINT01.pike.com\\",\\"BURV-PRTGPRB.pike.com_f1bb6d04-ca06-4695-ada8-4314cdf210bf\\":\\"BURV-PRTGPRB.pike.com\\",\\"DCV-PAPERCUT.pike.com_ce6ce690-3720-41fd-9b9e-65061e5c456e\\":\\"DCV-PAPERCUT.pike.com\\",\\"DCV-PCS.pike.com_0d46ae3f-0b0e-4d14-9ea2-8370312446dd\\":\\"DCV-PCS.pike.com\\",\\"DCV-PCSBI.pike.com_aac1f02b-e6dc-4b0f-bb2c-6cab5c0e6897\\":\\"DCV-PCSBI.pike.com\\",\\"DCV-PCSDP.pike.com_1a53daad-a445-4943-b3be-2a87e9df47f3\\":\\"DCV-PCSDP.pike.com\\",\\"DCV-PCSRA.pike.com_2d0f1d6e-440f-4a8a-bc3a-3044ff542080\\":\\"DCV-PCSRA.pike.com\\",\\"DCV-PCSWEB.pike.com_845dc39b-f069-483b-99b2-d6972fa290d8\\":\\"DCV-PCSWEB.pike.com\\",\\"DCV-PKWEBSER.pike.com_ff498745-68ca-4750-9cc1-c301085943b4\\":\\"DCV-PKWEBSER.pike.com\\",\\"DCV-PRINT01.pike.com_7e43dae4-4fc2-4bc8-be3f-17d1950f26fe\\":\\"DCV-PRINT01.pike.com\\",\\"DCV-PROFILES01.pike.com_6dfba5f2-4455-4a53-b9aa-bf3b3ca88865\\":\\"DCV-PROFILES01.pike.com\\",\\"DCV-SCHDFTP.pike.com_13a5c590-e068-47aa-ad76-e24d593d5fe6\\":\\"DCV-SCHDFTP.pike.com\\",\\"DCV-SFTP01.pike.com_db177438-989e-44d7-81bd-df4b435771b9\\":\\"DCV-SFTP01.pike.com\\",\\"DCV-SHRTEL-LAB.pike.com_1fef16ba-bfea-4dfb-9799-1e00add69999\\":\\"DCV-SHRTEL-LAB.pike.com\\",\\"DCV-STISIDEV01.pike.com_ca6f66cd-4df1-4077-af6a-2c23cc0f0e51\\":\\"DCV-STISIDEV01.pike.com\\",\\"DCV-STISIDEV02.pike.com_b12bced5-8d9a-4634-a39c-4644484544ba\\":\\"DCV-STISIDEV02.pike.com\\",\\"DCV-SW-NTADATA.pike.com_fcdbcc59-f7af-435a-9036-8fadfd638192\\":\\"DCV-SW-NTADATA.pike.com\\",\\"DCV-SW-NTM.pike.com_8c069b1e-0770-496a-9c6e-e7681c30dd73\\":\\"DCV-SW-NTM.pike.com\\",\\"DCV-SW-ORIONAPP.pike.com_d0efde49-d8c6-4ccf-9a04-aeae66dd6738\\":\\"DCV-SW-ORIONAPP.pike.com\\",\\"DCV-VDI-File01.pike.com_678f40a6-8878-4780-b837-dc1276a9fe03\\":\\"DCV-VDI-File01.pike.com\\",\\"DCV-VIEWCON01.pike.com_be96795e-2586-46e1-b469-b0b4027dca56\\":\\"DCV-VIEWCON01.pike.com\\",\\"DCV-VIEWCON02.pike.com_63ba0748-f4ab-4d2b-992a-01e2e2e6271c\\":\\"DCV-VIEWCON02.pike.com\\",\\"DCV-VIEWCON03.pike.com_95a1cca8-d4a6-4ed6-942b-21e0c551c0f7\\":\\"DCV-VIEWCON03.pike.com\\",\\"DCV-VIEWCON04.pike.com_445990bf-47a6-4406-8107-bc481ee3cd32\\":\\"DCV-VIEWCON04.pike.com\\",\\"FLOV-PRINT01.pike.com_d198cc76-a237-46a1-9a00-9785d00475ed\\":\\"FLOV-PRINT01.pike.com\\",\\"PEBV-PRINT01.pike.com_c1500a19-0dcc-47b5-82f5-0e7720f4caec\\":\\"PEBV-PRINT01.pike.com\\",\\"ROAV-DC01.pike.com_50cf61e8-9ac5-4bcf-96b5-1fec8ebc9786\\":\\"ROAV-DC01.pike.com\\",\\"ROAV-PRINT01.pike.com_d6154b27-c72f-45ae-b72c-0774fdf2faf1\\":\\"ROAV-PRINT01.pike.com\\",\\"SHRV-DC01.pike.com_c535f735-b4bc-4882-89a2-2f8bfbd90c85\\":\\"SHRV-DC01.pike.com\\",\\"UPLV-DC01.pike.com_e088db49-387b-4ab1-b23e-0ec08b136768\\":\\"UPLV-DC01.pike.com\\",\\"UPLV-PRINT01.pike.com_0375cc69-d5cd-4fc9-9eb5-d0c0fa7d1154\\":\\"UPLV-PRINT01.pike.com\\",\\"WILV-FILE01.pike.com_89db21c3-d8c5-495d-be4f-c246478bc651\\":\\"WILV-FILE01.pike.com\\",\\"WILV-PRINT01.pike.com_dce26ae0-34cc-42e6-b178-00551ce2cf3a\\":\\"WILV-PRINT01.pike.com\\"}"'
      SoftwareUpdateConfigurationName: '"prod 2 and 3"'
      SoftwareUpdateConfigurationSettings: '"{\\"OperatingSystem\\":1,\\"WindowsConfiguration\\":{\\"UpdateCategories\\":3,\\"ExcludedKBNumbers\\":null,\\"IncludedKBNumbers\\":null,\\"RebootSetting\\":\\"IfRequired\\"},\\"LinuxConfiguration\\":null,\\"Targets\\":null,\\"NonAzureComputerNames\\":[\\"DCV-PAPERCUT.pike.com\\",\\"SHRV-DC01.pike.com\\",\\"ROAV-DC01.pike.com\\",\\"ROAV-PRINT01.pike.com\\",\\"BURV-PRTGPRB.pike.com\\",\\"DCV-SFTP01.pike.com\\",\\"BIRV-PRINT01.pike.com\\",\\"UPLV-PRINT01.pike.com\\",\\"DCV-PCSBI.pike.com\\",\\"DCV-SHRTEL-LAB.pike.com\\",\\"WILV-PRINT01.pike.com\\",\\"DCV-VDI-File01.pike.com\\",\\"UPLV-DC01.pike.com\\",\\"DCV-VIEWCON02.pike.com\\",\\"DCV-STISIDEV02.pike.com\\",\\"DCV-SCHDFTP.pike.com\\",\\"DCV-SW-ORIONAPP.pike.com\\",\\"ATLV-PRINT01.pike.com\\",\\"AUSTV-DC01.pike.com\\",\\"DCV-PRINT01.pike.com\\",\\"DCV-PROFILES01.pike.com\\",\\"DCV-VIEWCON03.pike.com\\",\\"DCV-PCSWEB.pike.com\\",\\"DCV-VIEWCON04.pike.com\\",\\"AUSTV-PRINT01.pike.com\\",\\"DCV-PCS.pike.com\\",\\"DCV-PCSRA.pike.com\\",\\"WILV-FILE01.pike.com\\",\\"DCV-SW-NTADATA.pike.com\\",\\"BURV-PRINT01.pike.com\\",\\"DCV-VIEWCON01.pike.com\\",\\"DCV-STISIDEV01.pike.com\\",\\"ADDV-PRINT01.pike.com\\",\\"DCV-PCSDP.pike.com\\",\\"ATLV-DC01.pike.com\\",\\"PEBV-PRINT01.pike.com\\",\\"ADDV-DC01.pike.com\\",\\"DCV-SW-NTM.pike.com\\",\\"FLOV-PRINT01.pike.com\\",\\"DCV-PKWEBSER.pike.com\\"],\\"AzureVirtualMachines\\":[\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMCFS\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMVMM\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-VIPAPP16\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-SSRS01\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-SageTerm\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-SSRS02\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-SCCM/providers/Microsoft.Compute/virtualMachines/DCV-SCCMSUP\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-SECREPORT\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-SageApp\\"],\\"Duration\\":\\"04:40:00\\"}"'
      Tasks: '"{\\"preTask\\":null,\\"postTask\\":null}"'
      WorkspaceID: '00000000-0000-0000-0000-000000000000'
      scheduleName: 'prod 2 and 3_24389c2a-f5a8-439f-a449-a50a9c677ae1'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'prod 2 and 3_24389c2a-f5a8-439f-a449-a50a9c677ae1'
    }
  }
}

resource PatchingSVC_de34cac6_aab6_42b8_8e48_c48008402790 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'de34cac6-aab6-42b8-8e48-c48008402790'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"fb0de0a6-0608-4ab6-84f9-eadeed530631\\":\\"RAL3V-DC01.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'RAL3V-DC01.pike.com_fb0de0a6-0608-4ab6-84f9-eadeed530631=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'ral3v'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'ral3v'
    }
  }
}

resource PatchingSVC_e8fd9610_d9c3_443c_b640_1e1e6e8c0893 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'e8fd9610-d9c3-443c-b640-1e1e6e8c0893'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"3aa3f0ca-8133-41f4-bbdc-aa1e3a78b988\\":\\"DCV-365HYBRID.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-365HYBRID.pike.com_3aa3f0ca-8133-41f4-bbdc-aa1e3a78b988=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: '365hybrid'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: '365hybrid'
    }
  }
}

resource PatchingSVC_f2bc18e4_5f39_4d6f_8ac4_7a38c675c42d 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'f2bc18e4-5f39-4d6f-8ac4-7a38c675c42d'
  properties: {
    parameters: {
      ComputerIdList: 'DCV-811Dev.pike.com_312425b2-5422-47fb-ab64-814c24a38931=Windows;DCV-AZDEVPRTG.pike.com_f16ddc5e-0f5f-42db-a8db-f319457e7344=Windows;DCV-SHRPTDBDEV.pike.com_a6eb5e15-b93a-4870-b6e6-e8d98b5ae32c=Windows;DCV-DMZSQLCL02_9eead3bf-87d7-454a-aa42-6779c5ba9aa8=Windows;Dcv-Mariner01_da86492b-9f07-4058-88e1-a0de21de8283=Windows;DCV-Webfile01_791675eb-a27e-4324-97c7-4b81f0b149f7=Windows;DCV-PIKESTORM_8c772c23-f36e-41da-8e51-b32fa84e137e=Windows;DCV-PikeStorm01_4c9000e6-d2d1-41a6-8ed5-9de891afad1f=Windows;DCV-PikeStorm02_661be8e8-d20b-413d-b143-c5d11855ec45=Windows;DCV-PikeStorm03_65a07613-e0a3-4a44-b0f5-0a9a82201183=Windows;ASR-PROCESS1_54b0c64e-c3a7-4608-a1b2-18f81783caca=Windows;ASR-PROCESS2_04e58f17-2de1-4a12-bccd-640ca6ca376c=Windows;AZUV-DC01.pike.com_c282ad39-f97c-4482-acdd-22e493675ced=Windows;DCV-PikeTeamSQL_3a03bba0-1a3a-4996-8a74-df5de74b8d57=Windows;AZUV-DMZSQL_c89d47f3-5355-4d3a-9827-c0ab5ffa8463=Windows;AZUV-DMZWEBSTG_fcb4f98f-6921-4e79-bb3e-35584b171c11=Windows;Dcv-PikeTeamWeb_42755c87-e07b-4062-8d0f-78f5d361390f=Windows;DCV-AZURECONF01.pike.com_f6057efd-748c-4f7f-9c30-b023f7e41c6b=Windows;DCV-DMZSQLDEV_399e44e2-54f7-4ae3-8f3c-94858da7414d=Windows;DCV-DMZWEBAPPDEV_5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713=Windows;DCV-IBMI-SQLDEV.pike.com_14996e38-01a5-4146-91fc-249de42e8183=Windows;DCV-STISQLDEV.pike.com_1f77db02-4c12-4295-a2eb-7a0f53c3a768=Windows;MTAV-APPDEV2.pike.com_501e4a30-9ef9-4d83-8825-474d4042d152=Windows'
      Duration: '06:00:00'
      GroupNameToIdMap: '"{\\"DCV-811Dev.pike.com_312425b2-5422-47fb-ab64-814c24a38931\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-DevelopementServers/providers/Microsoft.Compute/virtualMachines/DCV-811Dev\\",\\"DCV-AZDEVPRTG.pike.com_f16ddc5e-0f5f-42db-a8db-f319457e7344\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-AZDEVPRTG\\",\\"DCV-SHRPTDBDEV.pike.com_a6eb5e15-b93a-4870-b6e6-e8d98b5ae32c\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-SHRPTDBDEV\\",\\"DCV-DMZSQLCL02_9eead3bf-87d7-454a-aa42-6779c5ba9aa8\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-dmz/providers/Microsoft.Compute/virtualMachines/DCV-DMZSQLCL02\\",\\"Dcv-Mariner01_da86492b-9f07-4058-88e1-a0de21de8283\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-dmz/providers/Microsoft.Compute/virtualMachines/Dcv-Mariner01\\",\\"DCV-Webfile01_791675eb-a27e-4324-97c7-4b81f0b149f7\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-dmz/providers/Microsoft.Compute/virtualMachines/DCV-Webfile01\\",\\"DCV-PIKESTORM_8c772c23-f36e-41da-8e51-b32fa84e137e\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeter/providers/Microsoft.Compute/virtualMachines/DCV-PIKESTORM\\",\\"DCV-PikeStorm01_4c9000e6-d2d1-41a6-8ed5-9de891afad1f\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeterprod/providers/Microsoft.Compute/virtualMachines/DCV-PikeStorm01\\",\\"DCV-PikeStorm02_661be8e8-d20b-413d-b143-c5d11855ec45\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeterprod/providers/Microsoft.Compute/virtualMachines/DCV-PikeStorm02\\",\\"DCV-PikeStorm03_65a07613-e0a3-4a44-b0f5-0a9a82201183\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-PerimeterProd/providers/Microsoft.Compute/virtualMachines/DCV-PikeStorm03\\",\\"ASR-PROCESS1_54b0c64e-c3a7-4608-a1b2-18f81783caca\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/ASR-PROCESS1\\",\\"ASR-PROCESS2_04e58f17-2de1-4a12-bccd-640ca6ca376c\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/ASR-PROCESS2\\",\\"AZUV-DC01.pike.com_c282ad39-f97c-4482-acdd-22e493675ced\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/AZUV-DC01\\",\\"DCV-PikeTeamSQL_3a03bba0-1a3a-4996-8a74-df5de74b8d57\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-PikeTeamSQL\\",\\"AZUV-DMZSQL_c89d47f3-5355-4d3a-9827-c0ab5ffa8463\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-stagingservers/providers/Microsoft.Compute/virtualMachines/AZUV-DMZSQL\\",\\"AZUV-DMZWEBSTG_fcb4f98f-6921-4e79-bb3e-35584b171c11\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-stagingservers/providers/Microsoft.Compute/virtualMachines/AZUV-DMZWEBSTG\\",\\"Dcv-PikeTeamWeb_42755c87-e07b-4062-8d0f-78f5d361390f\\":\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeTeamDashboard/providers/Microsoft.Compute/virtualMachines/Dcv-PikeTeamWeb\\",\\"DCV-AZURECONF01.pike.com_f6057efd-748c-4f7f-9c30-b023f7e41c6b\\":\\"DCV-AZURECONF01.pike.com\\",\\"DCV-DMZSQLDEV_399e44e2-54f7-4ae3-8f3c-94858da7414d\\":\\"DCV-DMZSQLDEV\\",\\"DCV-DMZWEBAPPDEV_5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713\\":\\"DCV-DMZWEBAPPDEV\\",\\"DCV-IBMI-SQLDEV.pike.com_14996e38-01a5-4146-91fc-249de42e8183\\":\\"DCV-IBMI-SQLDEV.pike.com\\",\\"DCV-STISQLDEV.pike.com_1f77db02-4c12-4295-a2eb-7a0f53c3a768\\":\\"DCV-STISQLDEV.pike.com\\",\\"MTAV-APPDEV2.pike.com_501e4a30-9ef9-4d83-8825-474d4042d152\\":\\"MTAV-APPDEV2.pike.com\\"}"'
      SoftwareUpdateConfigurationName: '"DevStage DMZ"'
      SoftwareUpdateConfigurationSettings: '"{\\"OperatingSystem\\":1,\\"WindowsConfiguration\\":{\\"UpdateCategories\\":255,\\"ExcludedKBNumbers\\":[],\\"IncludedKBNumbers\\":[],\\"RebootSetting\\":\\"Always\\"},\\"LinuxConfiguration\\":null,\\"Targets\\":{\\"azureQueries\\":null,\\"nonAzureQueries\\":null},\\"NonAzureComputerNames\\":[\\"DCV-AZURECONF01.pike.com\\",\\"DCV-DMZSQLDEV\\",\\"DCV-DMZWEBAPPDEV\\",\\"DCV-IBMI-SQLDEV.pike.com\\",\\"DCV-STISQLDEV.pike.com\\",\\"MTAV-APPDEV2.pike.com\\"],\\"AzureVirtualMachines\\":[\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-811Dev\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-AZDEVPRTG\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-SHRPTDBDEV\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-dmz/providers/Microsoft.Compute/virtualMachines/DCV-DMZSQLCL02\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-dmz/providers/Microsoft.Compute/virtualMachines/Dcv-Mariner01\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-dmz/providers/Microsoft.Compute/virtualMachines/DCV-Webfile01\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeter/providers/Microsoft.Compute/virtualMachines/DCV-PIKESTORM\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeterprod/providers/Microsoft.Compute/virtualMachines/DCV-PikeStorm01\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeterprod/providers/Microsoft.Compute/virtualMachines/DCV-PikeStorm02\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeterprod/providers/Microsoft.Compute/virtualMachines/DCV-PikeStorm03\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/ASR-PROCESS1\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/ASR-PROCESS2\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/AZUV-DC01\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-PikeTeamSQL\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-stagingservers/providers/Microsoft.Compute/virtualMachines/AZUV-DMZSQL\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-stagingservers/providers/Microsoft.Compute/virtualMachines/AZUV-DMZWEBSTG\\",\\"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeTeamDashboard/providers/Microsoft.Compute/virtualMachines/Dcv-PikeTeamWeb\\"],\\"Duration\\":\\"06:00:00\\"}"'
      Tasks: '"{\\"preTask\\":null,\\"postTask\\":null}"'
      WorkspaceID: '00000000-0000-0000-0000-000000000000'
      scheduleName: 'DevStage DMZ_da03a750-5c28-4f4c-bf3c-f9fc99e01dd7'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'DevStage DMZ_da03a750-5c28-4f4c-bf3c-f9fc99e01dd7'
    }
  }
}

resource PatchingSVC_f76d8b4c_482e_40cf_81a2_75fcb57cbaa8 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'f76d8b4c-482e-40cf-81a2-75fcb57cbaa8'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"d7f51953-93c1-464c-9199-26d0737de468\\":\\"DCV-AZDMZPRTG\\",\\"6ed27472-b4e1-4784-8237-65e75b7e072e\\":\\"DCV-KIWI\\",\\"791675eb-a27e-4324-97c7-4b81f0b149f7\\":\\"DCV-Webfile01\\",\\"9eead3bf-87d7-454a-aa42-6779c5ba9aa8\\":\\"DCV-DMZSQLCL02\\",\\"f9e5521d-be96-4413-a9b5-f9012a7ec770\\":\\"DCV-DMZMYSQL\\",\\"070d8dc8-0583-49e4-815f-7ab33e62df1d\\":\\"DCV-AZPRTGPRB.pike.com\\",\\"2b6ea6c2-55c3-471f-b7a8-d87d488a4782\\":\\"DCV-DMZWEBAPP02\\",\\"561c19c4-3950-42ed-992f-3ca17f2bf3f9\\":\\"DC-FLEETWAVE.pike.com\\",\\"db36b5e4-c24d-4763-9493-42f5e911920e\\":\\"DCV-DMZWEB1601\\",\\"b4902c47-2df6-4c83-921d-5095f2e9d451\\":\\"DCV-DMZWEBAPP01\\",\\"72617fc7-f5af-4845-a037-d0319cfa42a9\\":\\"dcv-dmzdc02.pikedmz.local\\",\\"14ebfb4f-ecbd-46e5-b933-970b7d77c438\\":\\"DCV-DMZAPPDEV\\",\\"77e03e12-e6bd-4d68-abc7-e65df5fd8912\\":\\"DCV-DMZWEB01\\",\\"bdb118ae-8cbd-465c-8fe3-70c0765e57ce\\":\\"DCV-DMZWEB03\\",\\"10fbce6e-a59c-427a-9e38-3e0f7f29d96a\\":\\"DCV-AZSTGPRTG.pike.com\\",\\"1b604113-cb81-4a36-9ea7-3ae253f821ac\\":\\"DCV-DMZSQL\\",\\"5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713\\":\\"DCV-DMZWEBAPPDEV\\",\\"f16ddc5e-0f5f-42db-a8db-f319457e7344\\":\\"DCV-AZDEVPRTG.pike.com\\",\\"16e38386-91bd-47d7-b1aa-6c523433b414\\":\\"DCV-DMZWEB02\\",\\"1b899e0f-1bc3-415d-a525-96b841b1a3c9\\":\\"DCV-AZSQLPRTG.pike.com\\",\\"993be743-44dd-47c0-b989-69b25ea80144\\":\\"DCV-DNSDMZ1\\",\\"9f915210-24c3-415b-b4e8-9cbccb82550c\\":\\"DCV-ADFSPROXY02\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-AZDMZPRTG_d7f51953-93c1-464c-9199-26d0737de468=Windows;DCV-KIWI_6ed27472-b4e1-4784-8237-65e75b7e072e=Windows;DCV-Webfile01_791675eb-a27e-4324-97c7-4b81f0b149f7=Windows;DCV-DMZSQLCL02_9eead3bf-87d7-454a-aa42-6779c5ba9aa8=Windows;DCV-DMZMYSQL_f9e5521d-be96-4413-a9b5-f9012a7ec770=Windows;DCV-AZPRTGPRB.pike.com_070d8dc8-0583-49e4-815f-7ab33e62df1d=Windows;DCV-DMZWEBAPP02_2b6ea6c2-55c3-471f-b7a8-d87d488a4782=Windows;DC-FLEETWAVE.pike.com_561c19c4-3950-42ed-992f-3ca17f2bf3f9=Windows;DCV-DMZWEB1601_db36b5e4-c24d-4763-9493-42f5e911920e=Windows;DCV-DMZWEBAPP01_b4902c47-2df6-4c83-921d-5095f2e9d451=Windows;dcv-dmzdc02.pikedmz.local_72617fc7-f5af-4845-a037-d0319cfa42a9=Windows;DCV-DMZAPPDEV_14ebfb4f-ecbd-46e5-b933-970b7d77c438=Windows;DCV-DMZWEB01_77e03e12-e6bd-4d68-abc7-e65df5fd8912=Windows;DCV-DMZWEB03_bdb118ae-8cbd-465c-8fe3-70c0765e57ce=Windows;DCV-AZSTGPRTG.pike.com_10fbce6e-a59c-427a-9e38-3e0f7f29d96a=Windows;DCV-DMZSQL_1b604113-cb81-4a36-9ea7-3ae253f821ac=Windows;DCV-DMZWEBAPPDEV_5f5e332d-7f7a-4ab0-9a8e-6f14b6fd7713=Windows;DCV-AZDEVPRTG.pike.com_f16ddc5e-0f5f-42db-a8db-f319457e7344=Windows;DCV-DMZWEB02_16e38386-91bd-47d7-b1aa-6c523433b414=Windows;DCV-AZSQLPRTG.pike.com_1b899e0f-1bc3-415d-a525-96b841b1a3c9=Windows;DCV-DNSDMZ1_993be743-44dd-47c0-b989-69b25ea80144=Windows;DCV-ADFSPROXY02_9f915210-24c3-415b-b4e8-9cbccb82550c=Windows'
      Duration: '05:20:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'Jan Prod DMZ 02'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Jan Prod DMZ 02'
    }
  }
}

resource PatchingSVC_fbb535ff_9624_4a7b_b76c_24e7bd583dfe 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'fbb535ff-9624-4a7b-b76c-24e7bd583dfe'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"10fbce6e-a59c-427a-9e38-3e0f7f29d96a\\":\\"DCV-AZSTGPRTG.pike.com\\",\\"070d8dc8-0583-49e4-815f-7ab33e62df1d\\":\\"DCV-AZPRTGPRB.pike.com\\",\\"f16ddc5e-0f5f-42db-a8db-f319457e7344\\":\\"DCV-AZDEVPRTG.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-AZSTGPRTG.pike.com_10fbce6e-a59c-427a-9e38-3e0f7f29d96a=Windows;DCV-AZPRTGPRB.pike.com_070d8dc8-0583-49e4-815f-7ab33e62df1d=Windows;DCV-AZDEVPRTG.pike.com_f16ddc5e-0f5f-42db-a8db-f319457e7344=Windows'
      Duration: '02:00:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'Az Prtg'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'Az Prtg'
    }
  }
}

resource PatchingSVC_fbe7632b_0209_46ad_a4cd_472c12ffca42 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'fbe7632b-0209-46ad-a4cd-472c12ffca42'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"8b2c5c28-d3b9-4f56-8377-a53a355ca0ad\\":\\"DCV-LIC-IPSC.pike.com\\",\\"0e66acfe-148e-40fa-a05a-3786a51b359c\\":\\"MTA-VCNTR.pike.com\\",\\"20c7fde9-ab3c-4010-85b8-776cf4bbc78c\\":\\"MTAV-MEPO.pike.com\\",\\"39dbef43-c058-419f-b53f-7073b39a4b46\\":\\"DCV-SSRSDEV.pike.com\\",\\"d0efde49-d8c6-4ccf-9a04-aeae66dd6738\\":\\"DCV-SW-ORIONAPP.pike.com\\",\\"53d1ffb6-f557-4b27-bc99-cc7e9f93e7a9\\":\\"DCV-CERT01.pike.com\\",\\"2e8ccacd-fc2d-41c4-9686-7d0b9382260e\\":\\"DCV-SageApp.pike.com\\",\\"6649475f-a8bf-4cb1-975a-b4851d99a7b5\\":\\"DCV-LIC-MCAD.pike.com\\",\\"3faa5335-d4d5-4f91-b937-ba90c3413f70\\":\\"MTAV-SHRPTDEV.pike.com\\",\\"d44b924b-0850-4c13-b610-b16d5eed222c\\":\\"DCV-LIC-CYME.pike.com\\",\\"f3d626d0-ab74-4587-b006-e350ba495474\\":\\"PHX-LIC-BROKER.pike.com\\",\\"5e33ad28-0f6f-466e-9087-d6503be8bfa5\\":\\"MTAV-NIAGARA.pike.com\\",\\"40cea4eb-5378-4d8f-b202-c0b8583f36f0\\":\\"DCV-WSUS.pike.com\\",\\"94b4fe0e-2862-45cf-8f11-d5949a4384a0\\":\\"DCV-IBMI-GPDEV.pike.com\\",\\"5e665f88-c9ac-4eb2-8e5f-abb17fa8662f\\":\\"MTAV-SSRS05STG.pike.com\\",\\"395dd057-873e-42c2-8dcd-59b92592d26b\\":\\"DCV-LIC-GEOEXP.pike.com\\",\\"a3a41660-5202-4884-a34d-d60f0188490d\\":\\"MTAV-WEBSTAGE.pike.com\\",\\"eee1ecd8-1cee-4cd1-b66b-e832e414a3da\\":\\"DCV-FINCLDEV.pike.com\\",\\"d636cc59-13ed-48db-8839-983364fd1c8c\\":\\"DCV-LIC-ERDAS.pike.com\\",\\"bf852feb-cc4d-41eb-b4d6-59c0e551cb6e\\":\\"DCV-CA-WEB.pike.com\\",\\"0fec9814-17e6-4bd8-a264-d57d3c8df6c8\\":\\"DCV-DeloitteDEV.pike.com\\",\\"7c518b1b-0662-45fe-8de3-9ca3a035e12e\\":\\"DCV-SW-ORIONSQL.pike.com\\",\\"f9b144a5-0954-4ece-bb3b-15c5a0008276\\":\\"DCV-LANSWPR.pike.com\\",\\"bdfba7b6-532c-4e03-a630-c16aed4002b4\\":\\"DCV-SSRS05STG.pike.com\\",\\"1c9ced57-b6e0-4861-8bac-a26d6016d2a9\\":\\"DCV-LIC-PTW.pike.com\\",\\"514d441e-5f14-4ded-bc73-e489c0064f71\\":\\"DCV-REMOTEDEV.pike.com\\",\\"a9eb176d-306f-493c-9414-8ff0331d6053\\":\\"MTAV-TIMBERDEV.pike.com\\",\\"ff4f0bc6-335c-4c04-a5be-55bcd33e79a2\\":\\"MTAV-SHRPTDBDEV.pike.com\\",\\"330b9fdf-d0b1-405a-a488-14ec27baa08f\\":\\"DCV-APP.pike.com\\",\\"f514d73d-d61a-402f-b992-5957a8a2c2b5\\":\\"DCV-LIC-RISA.pike.com\\",\\"e6af019f-9234-4032-bcd7-2fe25dc2b937\\":\\"DCV-AZUREPROC02.pike.com\\",\\"cc79081e-6aa9-40ff-b92d-5f1cfa333557\\":\\"MTAV-TFSDEV.pike.com\\",\\"7e43dae4-4fc2-4bc8-be3f-17d1950f26fe\\":\\"DCV-PRINT01.pike.com\\",\\"fcdbcc59-f7af-435a-9036-8fadfd638192\\":\\"DCV-SW-NTADATA.pike.com\\",\\"aeba9495-4b19-48e9-94fd-5759fbf1885d\\":\\"DCV-Carousel.pike.com\\",\\"845dc39b-f069-483b-99b2-d6972fa290d8\\":\\"DCV-PCSWEB.pike.com\\",\\"a4c93c15-8c76-434e-b215-d0cc9e1c6a6e\\":\\"MTAV-ADMIN.pike.com\\",\\"2c818900-f898-4b28-9695-d40d46a72d3f\\":\\"DCV-TIMBERDEV.pike.com\\",\\"d5b04f64-202e-48b0-b968-cdcd2825a781\\":\\"PHXV-LIC-ONCEN.pike.com\\",\\"eaf2cdb6-0991-407a-82cc-05861ec69117\\":\\"DCV-Gridasterm.pike.com\\",\\"6c265f44-4cf8-4fd5-b567-7a3502bbbbe4\\":\\"MTAV-XEN32STG.pike.com\\",\\"e1ff16c8-6f51-4aa5-abd7-63b13ee01dce\\":\\"MTAV-SCHDJOBS.pike.com\\",\\"21be5d73-32a8-42b2-95cd-d4650781667f\\":\\"DCV-RPMLDev.pike.com\\",\\"98f70c7c-b1b4-4d50-8fe5-730c15df5678\\":\\"DCV-FTP01.pike.com\\",\\"bd22ae12-a7e3-43ec-9a4b-a513bc897a9d\\":\\"MTAV-SQLSTRMDEV.pike.com\\",\\"6d148dbf-4516-41d6-bb6c-c29662b8256a\\":\\"DCV-DYNCLDEV.pike.com\\",\\"a69a98e3-a409-4773-a1d7-5f622f39364b\\":\\"DCV-SSRSSTAGE.pike.com\\",\\"02181762-984e-4539-a3d5-21e5eef56968\\":\\"DCV-KMS01.pike.com\\",\\"870a12ae-e674-498f-a184-07386e3fd017\\":\\"DCV-STIRDEV.pike.com\\",\\"a6eb5e15-b93a-4870-b6e6-e8d98b5ae32c\\":\\"DCV-SHRPTDBDEV.pike.com\\",\\"8fae8f8c-37da-49a5-9fdd-d796badf19fc\\":\\"DCV-PKWEBSERDEV.pike.com\\",\\"271ad007-5574-4fff-a3f8-1b0b235d6f48\\":\\"DC-STORAGE.pike.com\\",\\"87f57f4b-639a-4219-91fb-68a3be5ad293\\":\\"DCV-AZUREPROC01.pike.com\\",\\"87d3f6b7-7f0c-40ca-bdcb-7ef6149b00ab\\":\\"MTAV-CDEWebDev.pike.com\\",\\"a446e45e-ef98-43bf-849c-dee03ffc3067\\":\\"DCV-LIC-FAD.pike.com\\",\\"6549cbbb-1cb6-4570-b0d5-5f4e1aeb2878\\":\\"MTAV-AXESS.pike.com\\",\\"a4dc0991-c66d-49ac-a567-999c8ff11c95\\":\\"DCV-LIC-RDS.pike.com\\",\\"a8e3a8e5-cb88-43b7-83c3-9d7f8b6d0939\\":\\"DCV-PCSSTG.pike.com\\",\\"cf886460-7c77-420b-b9c9-b6b5a5479413\\":\\"DCV-PCSWEBSTG.pike.com\\",\\"5c20a372-8d3e-41f6-81a7-f4c75378ae60\\":\\"DCV-LIC-CDEGS2.pike.com\\",\\"e1a02ef4-d263-4d77-aed0-40a84f9610b9\\":\\"DCV-WEBDEV.pike.com\\",\\"8c069b1e-0770-496a-9c6e-e7681c30dd73\\":\\"DCV-SW-NTM.pike.com\\",\\"d4518564-0664-4c30-9651-a553a69d3728\\":\\"DCV-BiDev.pike.com\\",\\"fc2f1107-a4ce-4e1c-80cf-c3a7e7ce7d99\\":\\"MTAV-CDESTG.pike.com\\",\\"b811a299-39cd-4ba2-b4f3-264f6d6c8f10\\":\\"DCV-WEBSTG.pike.com\\",\\"eb740e75-a13d-4d27-9cc7-a5e9cb65764c\\":\\"MTAV-WEBDEV.pike.com\\",\\"8c3cab50-bfe1-47fa-83e0-d0b5d4e9c25c\\":\\"DCV-GridasSQL.pike.com\\",\\"764447c4-99dd-488b-8e53-f233249509b7\\":\\"DCV-ANLYSISDEV.pike.com\\",\\"f2bec2d4-1859-4366-9f9e-face9063713e\\":\\"DC-LSADMIN.pike.com\\",\\"bf581345-4e88-42bb-85de-de74984b3971\\":\\"DCV-CA-ENT.pike.com\\",\\"975c195e-e983-4972-a452-2a1e77e2c239\\":\\"DCV-PCSRASTG.pike.com\\",\\"d2d3c3a2-2a0c-4289-825a-c8db41568169\\":\\"DCV-LIC-EMTP.pike.com\\",\\"b12818de-abf7-4939-a3a4-d71266152764\\":\\"MTAV-LANSWPR.pike.com\\",\\"0b9c5de3-c4b4-4b3d-b1a2-a1ea5419d769\\":\\"DCV-LIC-LPILE.pike.com\\",\\"efbc0c82-268b-4c50-8e32-883d5f2dfd27\\":\\"DCV-LIC-ASPEN.pike.com\\",\\"53d470cd-38fb-4728-b110-df352cfe380c\\":\\"MTAV-TERM01.pike.com\\",\\"9b264710-176a-43bb-b88d-7071cc505938\\":\\"MTAV-PRIMAV.pike.com\\",\\"657c7c75-29e8-4bf7-af5e-cbe7c3c72e1a\\":\\"DCV-REMOTESTAGE.pike.com\\",\\"6b840d3e-7683-4ab7-a358-a9fe633a773a\\":\\"DCV-LIC-ARCGIS.pike.com\\",\\"543b91c2-c165-465c-90e1-62c31721a1b8\\":\\"DCV-APPSENSE.pike.com\\",\\"ad6c82f7-1aa9-4469-bbe1-32dc451e3cbd\\":\\"DCV-LIC-ADSK.pike.com\\",\\"cf887ea9-3c5c-4106-9ce8-a0f76d7f447e\\":\\"DCV-PCSBISTG.pike.com\\",\\"b45cc850-620c-442d-afb1-bbaef9e436a8\\":\\"DCV-LIC-CDEGS1.pike.com\\",\\"613cf96a-6805-470e-b4d3-ea3ab5e6a252\\":\\"DCV-LIC-ETAP.pike.com\\",\\"f04f2783-9859-4c23-a125-273660b9695d\\":\\"DCV-ADMGR.pike.com\\",\\"5734b291-a619-49c8-a1c4-4da93b0d09ac\\":\\"DCV-TFSDEV.pike.com\\",\\"ce6ce690-3720-41fd-9b9e-65061e5c456e\\":\\"DCV-PAPERCUT.pike.com\\",\\"7aa1ec89-c1be-4c32-82bc-b7ffce924dd0\\":\\"MTAV-HP-IMC.pike.com\\",\\"fab1fc6d-46f0-42ef-8c9d-48d821d06603\\":\\"MTAV-CDEWebstg.pike.com\\",\\"9ed74607-4864-458d-854d-c8dc7b182f1b\\":\\"DCV-LIC-EASYP.pike.com\\",\\"e56ddd61-669d-483b-8486-f49dc7f31005\\":\\"MTAV-SHRPTWDEV.pike.com\\",\\"93b7626a-21be-4d67-bcfa-5bf96fa618fa\\":\\"DCV-FORTICOLLEC.pike.com\\",\\"13a5c590-e068-47aa-ad76-e24d593d5fe6\\":\\"DCV-SCHDFTP.pike.com\\",\\"71f64770-717e-4eb2-b509-511ad56d59bc\\":\\"DCV-LIC-SYNERG.pike.com\\",\\"a0dbac61-8810-4ebc-9e6e-d63b80d2ee44\\":\\"DCV-FINCLSTAGE.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'DCV-LIC-IPSC.pike.com_8b2c5c28-d3b9-4f56-8377-a53a355ca0ad=Windows;MTA-VCNTR.pike.com_0e66acfe-148e-40fa-a05a-3786a51b359c=Windows;MTAV-MEPO.pike.com_20c7fde9-ab3c-4010-85b8-776cf4bbc78c=Windows;DCV-SSRSDEV.pike.com_39dbef43-c058-419f-b53f-7073b39a4b46=Windows;DCV-SW-ORIONAPP.pike.com_d0efde49-d8c6-4ccf-9a04-aeae66dd6738=Windows;DCV-CERT01.pike.com_53d1ffb6-f557-4b27-bc99-cc7e9f93e7a9=Windows;DCV-SageApp.pike.com_2e8ccacd-fc2d-41c4-9686-7d0b9382260e=Windows;DCV-LIC-MCAD.pike.com_6649475f-a8bf-4cb1-975a-b4851d99a7b5=Windows;MTAV-SHRPTDEV.pike.com_3faa5335-d4d5-4f91-b937-ba90c3413f70=Windows;DCV-LIC-CYME.pike.com_d44b924b-0850-4c13-b610-b16d5eed222c=Windows;PHX-LIC-BROKER.pike.com_f3d626d0-ab74-4587-b006-e350ba495474=Windows;MTAV-NIAGARA.pike.com_5e33ad28-0f6f-466e-9087-d6503be8bfa5=Windows;DCV-WSUS.pike.com_40cea4eb-5378-4d8f-b202-c0b8583f36f0=Windows;DCV-IBMI-GPDEV.pike.com_94b4fe0e-2862-45cf-8f11-d5949a4384a0=Windows;MTAV-SSRS05STG.pike.com_5e665f88-c9ac-4eb2-8e5f-abb17fa8662f=Windows;DCV-LIC-GEOEXP.pike.com_395dd057-873e-42c2-8dcd-59b92592d26b=Windows;MTAV-WEBSTAGE.pike.com_a3a41660-5202-4884-a34d-d60f0188490d=Windows;DCV-FINCLDEV.pike.com_eee1ecd8-1cee-4cd1-b66b-e832e414a3da=Windows;DCV-LIC-ERDAS.pike.com_d636cc59-13ed-48db-8839-983364fd1c8c=Windows;DCV-CA-WEB.pike.com_bf852feb-cc4d-41eb-b4d6-59c0e551cb6e=Windows;DCV-DeloitteDEV.pike.com_0fec9814-17e6-4bd8-a264-d57d3c8df6c8=Windows;DCV-SW-ORIONSQL.pike.com_7c518b1b-0662-45fe-8de3-9ca3a035e12e=Windows;DCV-LANSWPR.pike.com_f9b144a5-0954-4ece-bb3b-15c5a0008276=Windows;DCV-SSRS05STG.pike.com_bdfba7b6-532c-4e03-a630-c16aed4002b4=Windows;DCV-LIC-PTW.pike.com_1c9ced57-b6e0-4861-8bac-a26d6016d2a9=Windows;DCV-REMOTEDEV.pike.com_514d441e-5f14-4ded-bc73-e489c0064f71=Windows;MTAV-TIMBERDEV.pike.com_a9eb176d-306f-493c-9414-8ff0331d6053=Windows;MTAV-SHRPTDBDEV.pike.com_ff4f0bc6-335c-4c04-a5be-55bcd33e79a2=Windows;DCV-APP.pike.com_330b9fdf-d0b1-405a-a488-14ec27baa08f=Windows;DCV-LIC-RISA.pike.com_f514d73d-d61a-402f-b992-5957a8a2c2b5=Windows;DCV-AZUREPROC02.pike.com_e6af019f-9234-4032-bcd7-2fe25dc2b937=Windows;MTAV-TFSDEV.pike.com_cc79081e-6aa9-40ff-b92d-5f1cfa333557=Windows;DCV-PRINT01.pike.com_7e43dae4-4fc2-4bc8-be3f-17d1950f26fe=Windows;DCV-SW-NTADATA.pike.com_fcdbcc59-f7af-435a-9036-8fadfd638192=Windows;DCV-Carousel.pike.com_aeba9495-4b19-48e9-94fd-5759fbf1885d=Windows;DCV-PCSWEB.pike.com_845dc39b-f069-483b-99b2-d6972fa290d8=Windows;MTAV-ADMIN.pike.com_a4c93c15-8c76-434e-b215-d0cc9e1c6a6e=Windows;DCV-TIMBERDEV.pike.com_2c818900-f898-4b28-9695-d40d46a72d3f=Windows;PHXV-LIC-ONCEN.pike.com_d5b04f64-202e-48b0-b968-cdcd2825a781=Windows;DCV-Gridasterm.pike.com_eaf2cdb6-0991-407a-82cc-05861ec69117=Windows;MTAV-XEN32STG.pike.com_6c265f44-4cf8-4fd5-b567-7a3502bbbbe4=Windows;MTAV-SCHDJOBS.pike.com_e1ff16c8-6f51-4aa5-abd7-63b13ee01dce=Windows;DCV-RPMLDev.pike.com_21be5d73-32a8-42b2-95cd-d4650781667f=Windows;DCV-FTP01.pike.com_98f70c7c-b1b4-4d50-8fe5-730c15df5678=Windows;MTAV-SQLSTRMDEV.pike.com_bd22ae12-a7e3-43ec-9a4b-a513bc897a9d=Windows;DCV-DYNCLDEV.pike.com_6d148dbf-4516-41d6-bb6c-c29662b8256a=Windows;DCV-SSRSSTAGE.pike.com_a69a98e3-a409-4773-a1d7-5f622f39364b=Windows;DCV-KMS01.pike.com_02181762-984e-4539-a3d5-21e5eef56968=Windows;DCV-STIRDEV.pike.com_870a12ae-e674-498f-a184-07386e3fd017=Windows;DCV-SHRPTDBDEV.pike.com_a6eb5e15-b93a-4870-b6e6-e8d98b5ae32c=Windows;DCV-PKWEBSERDEV.pike.com_8fae8f8c-37da-49a5-9fdd-d796badf19fc=Windows;DC-STORAGE.pike.com_271ad007-5574-4fff-a3f8-1b0b235d6f48=Windows;DCV-AZUREPROC01.pike.com_87f57f4b-639a-4219-91fb-68a3be5ad293=Windows;MTAV-CDEWebDev.pike.com_87d3f6b7-7f0c-40ca-bdcb-7ef6149b00ab=Windows;DCV-LIC-FAD.pike.com_a446e45e-ef98-43bf-849c-dee03ffc3067=Windows;MTAV-AXESS.pike.com_6549cbbb-1cb6-4570-b0d5-5f4e1aeb2878=Windows;DCV-LIC-RDS.pike.com_a4dc0991-c66d-49ac-a567-999c8ff11c95=Windows;DCV-PCSSTG.pike.com_a8e3a8e5-cb88-43b7-83c3-9d7f8b6d0939=Windows;DCV-PCSWEBSTG.pike.com_cf886460-7c77-420b-b9c9-b6b5a5479413=Windows;DCV-LIC-CDEGS2.pike.com_5c20a372-8d3e-41f6-81a7-f4c75378ae60=Windows;DCV-WEBDEV.pike.com_e1a02ef4-d263-4d77-aed0-40a84f9610b9=Windows;DCV-SW-NTM.pike.com_8c069b1e-0770-496a-9c6e-e7681c30dd73=Windows;DCV-BiDev.pike.com_d4518564-0664-4c30-9651-a553a69d3728=Windows;MTAV-CDESTG.pike.com_fc2f1107-a4ce-4e1c-80cf-c3a7e7ce7d99=Windows;DCV-WEBSTG.pike.com_b811a299-39cd-4ba2-b4f3-264f6d6c8f10=Windows;MTAV-WEBDEV.pike.com_eb740e75-a13d-4d27-9cc7-a5e9cb65764c=Windows;DCV-GridasSQL.pike.com_8c3cab50-bfe1-47fa-83e0-d0b5d4e9c25c=Windows;DCV-ANLYSISDEV.pike.com_764447c4-99dd-488b-8e53-f233249509b7=Windows;DC-LSADMIN.pike.com_f2bec2d4-1859-4366-9f9e-face9063713e=Windows;DCV-CA-ENT.pike.com_bf581345-4e88-42bb-85de-de74984b3971=Windows;DCV-PCSRASTG.pike.com_975c195e-e983-4972-a452-2a1e77e2c239=Windows;DCV-LIC-EMTP.pike.com_d2d3c3a2-2a0c-4289-825a-c8db41568169=Windows;MTAV-LANSWPR.pike.com_b12818de-abf7-4939-a3a4-d71266152764=Windows;DCV-LIC-LPILE.pike.com_0b9c5de3-c4b4-4b3d-b1a2-a1ea5419d769=Windows;DCV-LIC-ASPEN.pike.com_efbc0c82-268b-4c50-8e32-883d5f2dfd27=Windows;MTAV-TERM01.pike.com_53d470cd-38fb-4728-b110-df352cfe380c=Windows;MTAV-PRIMAV.pike.com_9b264710-176a-43bb-b88d-7071cc505938=Windows;DCV-REMOTESTAGE.pike.com_657c7c75-29e8-4bf7-af5e-cbe7c3c72e1a=Windows;DCV-LIC-ARCGIS.pike.com_6b840d3e-7683-4ab7-a358-a9fe633a773a=Windows;DCV-APPSENSE.pike.com_543b91c2-c165-465c-90e1-62c31721a1b8=Windows;DCV-LIC-ADSK.pike.com_ad6c82f7-1aa9-4469-bbe1-32dc451e3cbd=Windows;DCV-PCSBISTG.pike.com_cf887ea9-3c5c-4106-9ce8-a0f76d7f447e=Windows;DCV-LIC-CDEGS1.pike.com_b45cc850-620c-442d-afb1-bbaef9e436a8=Windows;DCV-LIC-ETAP.pike.com_613cf96a-6805-470e-b4d3-ea3ab5e6a252=Windows;DCV-ADMGR.pike.com_f04f2783-9859-4c23-a125-273660b9695d=Windows;DCV-TFSDEV.pike.com_5734b291-a619-49c8-a1c4-4da93b0d09ac=Windows;DCV-PAPERCUT.pike.com_ce6ce690-3720-41fd-9b9e-65061e5c456e=Windows;MTAV-HP-IMC.pike.com_7aa1ec89-c1be-4c32-82bc-b7ffce924dd0=Windows;MTAV-CDEWebstg.pike.com_fab1fc6d-46f0-42ef-8c9d-48d821d06603=Windows;DCV-LIC-EASYP.pike.com_9ed74607-4864-458d-854d-c8dc7b182f1b=Windows;MTAV-SHRPTWDEV.pike.com_e56ddd61-669d-483b-8486-f49dc7f31005=Windows;DCV-FORTICOLLEC.pike.com_93b7626a-21be-4d67-bcfa-5bf96fa618fa=Windows;DCV-SCHDFTP.pike.com_13a5c590-e068-47aa-ad76-e24d593d5fe6=Windows;DCV-LIC-SYNERG.pike.com_71f64770-717e-4eb2-b509-511ad56d59bc=Windows;DCV-FINCLSTAGE.pike.com_a0dbac61-8810-4ebc-9e6e-d63b80d2ee44=Windows'
      Duration: '03:40:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'July Dev Admin'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'July Dev Admin'
    }
  }
}

resource PatchingSVC_ffaece91_5ff9_4383_a574_89ab166b5140 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'ffaece91-5ff9-4383-a574-89ab166b5140'
  properties: {
    parameters: {
      AdditionalOptions: '"{\\"dce26ae0-34cc-42e6-b178-00551ce2cf3a\\":\\"WILV-PRINT01.pike.com\\",\\"c66b4582-49be-4d43-a169-804c006c5a6f\\":\\"BIR-HYPER01.pike.com\\",\\"35354c71-8d03-411a-a31e-d7b20d8b9b63\\":\\"SHRV-PRTGPRB.pike.com\\",\\"907cac56-ffc0-473d-a39e-ceabafb3b07f\\":\\"SHR-HYPER01.pike.com\\",\\"dbbd7d62-d4a0-4d3c-9d0f-47606e9664c0\\":\\"SHRV-FILE01.pike.com\\",\\"d5271013-3ff7-45b4-a87a-0ca3a5db2011\\":\\"SHRV-PRINT01.pike.com\\",\\"89db21c3-d8c5-495d-be4f-c246478bc651\\":\\"WILV-FILE01.pike.com\\",\\"aec592e4-272f-445c-bb81-4245236cd1dc\\":\\"BIRV-PRTGPRB.pike.com\\",\\"c535f735-b4bc-4882-89a2-2f8bfbd90c85\\":\\"SHRV-DC01.pike.com\\",\\"c67e9fca-5b67-4d38-b09e-7d1dd709db93\\":\\"BIRV-FILE01.pike.com\\",\\"c5ebb8da-5e7c-4d1f-9a28-d8005df810de\\":\\"WIL-HYPER01.pike.com\\",\\"4d856604-195b-4d78-abfa-21d3677dfb75\\":\\"WILV-PRTGPRB.pike.com\\",\\"6839dcd3-8307-4f69-8b0d-af3caebc8668\\":\\"BIRV-PRINT01.pike.com\\",\\"Timezone\\":\\"America/New_York\\"}"'
      ComputerIdList: 'WILV-PRINT01.pike.com_dce26ae0-34cc-42e6-b178-00551ce2cf3a=Windows;BIR-HYPER01.pike.com_c66b4582-49be-4d43-a169-804c006c5a6f=Windows;SHRV-PRTGPRB.pike.com_35354c71-8d03-411a-a31e-d7b20d8b9b63=Windows;SHR-HYPER01.pike.com_907cac56-ffc0-473d-a39e-ceabafb3b07f=Windows;SHRV-FILE01.pike.com_dbbd7d62-d4a0-4d3c-9d0f-47606e9664c0=Windows;SHRV-PRINT01.pike.com_d5271013-3ff7-45b4-a87a-0ca3a5db2011=Windows;WILV-FILE01.pike.com_89db21c3-d8c5-495d-be4f-c246478bc651=Windows;BIRV-PRTGPRB.pike.com_aec592e4-272f-445c-bb81-4245236cd1dc=Windows;SHRV-DC01.pike.com_c535f735-b4bc-4882-89a2-2f8bfbd90c85=Windows;BIRV-FILE01.pike.com_c67e9fca-5b67-4d38-b09e-7d1dd709db93=Windows;WIL-HYPER01.pike.com_c5ebb8da-5e7c-4d1f-9a28-d8005df810de=Windows;WILV-PRTGPRB.pike.com_4d856604-195b-4d78-abfa-21d3677dfb75=Windows;BIRV-PRINT01.pike.com_6839dcd3-8307-4f69-8b0d-af3caebc8668=Windows'
      Duration: '03:40:00'
      WorkspaceID: 'PatchingSVC'
      scheduleName: 'NewSitesFeb2018'
    }
    runbook: {
      name: 'Patch-MicrosoftOMSComputers'
    }
    schedule: {
      name: 'NewSitesFeb2018'
    }
  }
}

resource PatchingSVC_AuditPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'AuditPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_modules_PatchingSVC_Azure 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Azure'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_Azure_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Azure.Storage'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_AzureRM_Automation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'AzureRM.Automation'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_AzureRM_Compute 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'AzureRM.Compute'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_AzureRM_Profile 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'AzureRM.Profile'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_AzureRM_Resources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'AzureRM.Resources'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_AzureRM_Sql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'AzureRM.Sql'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_AzureRM_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'AzureRM.Storage'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_ComputerManagementDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'ComputerManagementDsc'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_GPRegistryPolicyParser 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'GPRegistryPolicyParser'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_Microsoft_PowerShell_Core 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Microsoft.PowerShell.Core'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_Microsoft_PowerShell_Diagnostics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Microsoft.PowerShell.Diagnostics'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_Microsoft_PowerShell_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Microsoft.PowerShell.Management'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_Microsoft_PowerShell_Security 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Microsoft.PowerShell.Security'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_Microsoft_PowerShell_Utility 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Microsoft.PowerShell.Utility'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_Microsoft_WSMan_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Microsoft.WSMan.Management'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_Orchestrator_AssetManagement_Cmdlets 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Orchestrator.AssetManagement.Cmdlets'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_PSDscResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'PSDscResources'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_SecurityPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'SecurityPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_StateConfigCompositeResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'StateConfigCompositeResources'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_xDSCDomainjoin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'xDSCDomainjoin'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_xPowerShellExecutionPolicy 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'xPowerShellExecutionPolicy'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_xRemoteDesktopAdmin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PatchingSVC
  name: 'xRemoteDesktopAdmin'
  properties: {
    contentLink: {}
  }
}

resource PatchingSVC_AzureAutomationTutorial 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: PatchingSVC
  location: 'eastus2'
  name: 'AzureAutomationTutorial'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'GraphPowerShell'
  }
}

resource PatchingSVC_AzureAutomationTutorialScript 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: PatchingSVC
  location: 'eastus2'
  name: 'AzureAutomationTutorialScript'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource PatchingSVC_AzureClassicAutomationTutorial 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: PatchingSVC
  location: 'eastus2'
  name: 'AzureClassicAutomationTutorial'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'GraphPowerShell'
  }
}

resource PatchingSVC_AzureClassicAutomationTutorialScript 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: PatchingSVC
  location: 'eastus2'
  name: 'AzureClassicAutomationTutorialScript'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource PatchingSVC_PowerShell_5_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: PatchingSVC
  location: 'eastus2'
  name: 'PowerShell-5.1'
  properties: {
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: PowerShell & Runtime version: 5.1. It automatically populates Packages defined for PowerShell 5.1 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'PowerShell'
      version: '5.1'
    }
  }
}

resource PatchingSVC_PowerShell_7_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: PatchingSVC
  location: 'eastus2'
  name: 'PowerShell-7.1'
  properties: {
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: PowerShell & Runtime version: 7.1. It automatically populates Packages defined for PowerShell 7.1 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'PowerShell'
      version: '7.1'
    }
  }
}

resource PatchingSVC_PowerShell_7_2 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: PatchingSVC
  location: 'eastus2'
  name: 'PowerShell-7.2'
  properties: {
    defaultPackages: {
      az: '8.3.0'
      'azure cli': '2.56.0'
    }
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: PowerShell & Runtime version: 7.2. It automatically populates Packages defined for PowerShell 7.2 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'PowerShell'
      version: '7.2'
    }
  }
}

resource PatchingSVC_Python_2_7 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: PatchingSVC
  location: 'eastus2'
  name: 'Python-2.7'
  properties: {
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: Python & Runtime version: 2.7. It automatically populates Packages defined for Python 2.7 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'Python'
      version: '2.7'
    }
  }
}

resource PatchingSVC_Python_3_10 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: PatchingSVC
  location: 'eastus2'
  name: 'Python-3.10'
  properties: {
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: Python & Runtime version: 3.10. It automatically populates Packages defined for Python 3.10 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'Python'
      version: '3.10'
    }
  }
}

resource PatchingSVC_Python_3_8 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: PatchingSVC
  location: 'eastus2'
  name: 'Python-3.8'
  properties: {
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: Python & Runtime version: 3.8. It automatically populates Packages defined for Python 3.8 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'Python'
      version: '3.8'
    }
  }
}

resource PatchingSVC_2020_jan_14_MTA_webdqr_14f2c0ec_2bbd_4985_98ab_f7e468e50e1a 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: '2020 jan 14 MTA-webdqr_14f2c0ec-2bbd-4985-98ab-f7e468e50e1a'
  properties: {
    expiryTime: '2020-01-14T16:00:00-05:00'
    frequency: 'OneTime'
    startTime: '2020-01-14T16:00:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_2nd_Aug_DMZ_3dbee5a1_4f22_47e9_974d_41bcf2d59433 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: '2nd Aug DMZ_3dbee5a1-4f22-47e9-974d-41bcf2d59433'
  properties: {
    expiryTime: '2018-08-18T08:04:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-08-18T08:04:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_365hybrid 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: '365hybrid'
  properties: {
    expiryTime: '2018-05-19T00:30:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-05-19T00:30:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Admin_3_e6e59317_9144_4a4b_bc75_8b5aef2f294a 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Admin 3_e6e59317-9144-4a4b-bc75-8b5aef2f294a'
  properties: {
    expiryTime: '2019-10-19T18:36:00-04:00'
    frequency: 'OneTime'
    startTime: '2019-10-19T18:36:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Admin_697f9979_1cfb_4c4a_aaee_75b966641a15 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Admin_697f9979-1cfb-4c4a-aaee-75b966641a15'
  properties: {
    expiryTime: '2019-10-19T18:19:00-04:00'
    frequency: 'OneTime'
    startTime: '2019-10-19T18:19:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_admin2_d9b8ccde_3b9c_462e_a444_77f751fa6201 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'admin2_d9b8ccde-3b9c-462e-a444-77f751fa6201'
  properties: {
    expiryTime: '2019-10-19T18:28:00-04:00'
    frequency: 'OneTime'
    startTime: '2019-10-19T18:28:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_admn_43414c51_bb8d_412d_9050_d167f190e061 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'admn_43414c51-bb8d-412d-9050-d167f190e061'
  properties: {
    expiryTime: '2019-10-19T10:29:00-04:00'
    frequency: 'OneTime'
    startTime: '2019-10-19T10:29:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_April_Prod_1 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'April Prod 1'
  properties: {
    expiryTime: '2018-04-20T20:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-04-20T20:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_April_Prod_2 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'April Prod 2'
  properties: {
    expiryTime: '2018-04-21T02:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-04-21T02:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Aug_DMZ_0c66ee1f_742b_42ca_91c7_870369c67f94 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Aug DMZ_0c66ee1f-742b-42ca-91c7-870369c67f94'
  properties: {
    expiryTime: '2018-08-17T21:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-08-17T21:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Aug_DMZ_3cbd8290_c1ad_4ffb_a068_541fc7a01d40 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Aug DMZ_3cbd8290-c1ad-4ffb-a068-541fc7a01d40'
  properties: {
    expiryTime: '2018-08-18T21:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-08-18T21:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Aug_DMZ_fa55085e_678d_4859_8ae6_9e6823eb5780 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Aug DMZ_fa55085e-678d-4859-8ae6-9e6823eb5780'
  properties: {
    expiryTime: '2018-08-17T21:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-08-17T21:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Aug_DMZ_fca03b40_4f51_4e2b_82f7_023db15432f9 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Aug DMZ_fca03b40-4f51-4e2b-82f7-023db15432f9'
  properties: {
    expiryTime: '2018-08-17T21:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-08-17T21:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Aug_Prod_5_364ffd78_7095_433e_b47f_cdcd99fed98f 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Aug Prod 5_364ffd78-7095-433e-b47f-cdcd99fed98f'
  properties: {
    expiryTime: '2018-08-17T19:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-08-17T19:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Aug_Prod_5_d1ab95de_5774_47a0_b5eb_36c43ac0dd2f 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Aug Prod 5_d1ab95de-5774-47a0-b5eb-36c43ac0dd2f'
  properties: {
    expiryTime: '2018-08-17T21:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-08-17T21:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Az_Prtg 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Az Prtg'
  properties: {
    expiryTime: '2017-10-02T10:35:00-04:00'
    frequency: 'OneTime'
    startTime: '2017-10-02T10:35:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_az_prtg2 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'az prtg2'
  properties: {
    expiryTime: '2017-10-10T10:57:00-04:00'
    frequency: 'OneTime'
    startTime: '2017-10-10T10:57:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_azure_and_patch_5_f3cc6009_bec6_4ec8_9968_c49939c37b2d 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'azure and patch 5_f3cc6009-bec6-4ec8-9968-c49939c37b2d'
  properties: {
    expiryTime: '2019-10-19T10:23:00-04:00'
    frequency: 'OneTime'
    startTime: '2019-10-19T10:23:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_azuv 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'azuv'
  properties: {
    expiryTime: '2018-05-22T11:21:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-05-22T11:21:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_AZY_Dev_Jan 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'AZY Dev Jan'
  properties: {
    expiryTime: '2018-01-05T18:32:00-05:00'
    frequency: 'OneTime'
    startTime: '2018-01-05T18:32:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_catchup 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'catchup'
  properties: {
    expiryTime: '2018-06-16T09:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-06-16T09:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_citrix 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'citrix'
  properties: {
    expiryTime: '2018-06-16T13:19:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-06-16T13:19:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_CredSSP_updates_DMZ 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'CredSSP updates DMZ'
  properties: {
    expiryTime: '2018-05-19T00:30:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-05-19T00:30:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_DecSQL 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'DecSQL'
  properties: {
    expiryTime: '2017-12-15T23:00:00-05:00'
    frequency: 'OneTime'
    startTime: '2017-12-15T23:00:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_DecSQL2 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'DecSQL2'
  properties: {
    expiryTime: '2017-12-15T21:30:00-05:00'
    frequency: 'OneTime'
    startTime: '2017-12-15T21:30:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Dev2016 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Dev2016'
  properties: {
    expiryTime: '2017-07-25T16:59:00-04:00'
    frequency: 'OneTime'
    startTime: '2017-07-25T16:59:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_DevStage_2018 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'DevStage 2018'
  properties: {
    expiryTime: '2018-04-07T00:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-04-07T00:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_DevStage_DMZ_da03a750_5c28_4f4c_bf3c_f9fc99e01dd7 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'DevStage DMZ_da03a750-5c28-4f4c-bf3c-f9fc99e01dd7'
  properties: {
    expiryTime: '2019-10-06T07:55:00-04:00'
    frequency: 'Day'
    interval: 1
    startTime: '2019-10-04T23:55:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_DMZ 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'DMZ'
  properties: {
    expiryTime: '2017-12-16T02:00:00-05:00'
    frequency: 'OneTime'
    startTime: '2017-12-16T02:00:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_DMZ_DEV_STG 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'DMZ DEV STG'
  properties: {
    expiryTime: '2017-10-06T22:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2017-10-06T22:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_DMZ_Jan_Prod_03 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'DMZ Jan Prod 03'
  properties: {
    expiryTime: '2018-01-20T01:00:00-05:00'
    frequency: 'OneTime'
    startTime: '2018-01-20T01:00:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_DMZ_June 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'DMZ June'
  properties: {
    expiryTime: '2018-06-15T21:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-06-15T21:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_DMZ_Nov 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'DMZ Nov'
  properties: {
    expiryTime: '2017-11-17T20:00:00-05:00'
    frequency: 'OneTime'
    startTime: '2017-11-17T20:00:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_DMZ_Prod_f4b6ed76_9b35_4d07_bbcf_048c2635bea7 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'DMZ Prod_f4b6ed76-9b35-4d07-bbcf-048c2635bea7'
  properties: {
    expiryTime: '2019-10-20T01:30:00-04:00'
    frequency: 'OneTime'
    startTime: '2019-10-20T01:30:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_dmzandSCCM 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'dmzandSCCM'
  properties: {
    expiryTime: '2018-07-21T18:30:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-07-21T18:30:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_DMZDEVDEC 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'DMZDEVDEC'
  properties: {
    expiryTime: '2017-12-03T13:49:00-05:00'
    frequency: 'OneTime'
    startTime: '2017-12-03T13:49:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_DMZSQL01 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'DMZSQL01'
  properties: {
    expiryTime: '2018-06-15T20:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-06-15T20:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Feb_2018_DMZ_dev_stage 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Feb 2018 DMZ dev stage'
  properties: {
    expiryTime: '2018-02-03T08:40:00-05:00'
    frequency: 'OneTime'
    startTime: '2018-02-03T08:40:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Feb2018Misc 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Feb2018Misc'
  properties: {
    expiryTime: '2018-02-17T11:52:00-05:00'
    frequency: 'OneTime'
    startTime: '2018-02-17T11:52:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Feb2018rd1 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Feb2018rd1'
  properties: {
    expiryTime: '2018-02-16T21:00:00-05:00'
    frequency: 'OneTime'
    startTime: '2018-02-16T21:00:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Feb2018rd2 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Feb2018rd2'
  properties: {
    expiryTime: '2018-02-17T02:00:00-05:00'
    frequency: 'OneTime'
    startTime: '2018-02-17T02:00:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_FebMisc2018 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'FebMisc2018'
  properties: {
    expiryTime: '2018-02-17T13:30:00-05:00'
    frequency: 'OneTime'
    startTime: '2018-02-17T13:30:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_fleet 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'fleet'
  properties: {
    expiryTime: '2018-03-16T20:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-03-16T20:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Grid 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Grid'
  properties: {
    expiryTime: '2017-11-19T09:21:00-05:00'
    frequency: 'OneTime'
    startTime: '2017-11-19T09:21:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Jan_Dev_DMZ 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Jan Dev DMZ'
  properties: {
    expiryTime: '2018-01-05T18:30:00-05:00'
    frequency: 'OneTime'
    startTime: '2018-01-05T18:30:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Jan_Prod_DMZ_01 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Jan Prod DMZ 01'
  properties: {
    expiryTime: '2018-01-19T19:00:00-05:00'
    frequency: 'OneTime'
    startTime: '2018-01-19T19:00:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Jan_Prod_DMZ_02 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Jan Prod DMZ 02'
  properties: {
    expiryTime: '2018-01-20T00:30:00-05:00'
    frequency: 'OneTime'
    startTime: '2018-01-20T00:30:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_July_dev_2018 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'July dev 2018'
  properties: {
    expiryTime: '2018-07-06T20:30:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-07-06T20:30:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_July_Dev_Admin 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'July Dev Admin'
  properties: {
    expiryTime: '2018-07-07T13:01:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-07-07T13:01:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Jyly_Admin_2 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Jyly Admin 2'
  properties: {
    expiryTime: '2018-07-08T01:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-07-08T01:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_last_June 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'last June'
  properties: {
    expiryTime: '2018-06-17T11:30:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-06-17T11:30:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Last_of_June 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Last of June'
  properties: {
    expiryTime: '2018-06-16T21:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-06-16T21:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_LIC_Servers 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'LIC Servers'
  properties: {
    expiryTime: '2017-08-25T10:22:00-04:00'
    frequency: 'OneTime'
    startTime: '2017-08-25T10:22:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_March2018cleanup 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'March2018cleanup'
  properties: {
    expiryTime: '2018-03-17T12:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-03-17T12:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_MarchDevStage 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'MarchDevStage'
  properties: {
    expiryTime: '2018-03-03T08:35:00-05:00'
    frequency: 'OneTime'
    startTime: '2018-03-03T08:35:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_MarchProd01 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'MarchProd01'
  properties: {
    expiryTime: '2018-03-16T23:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-03-16T23:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_MarchProd02 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'MarchProd02'
  properties: {
    expiryTime: '2018-03-17T04:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-03-17T04:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_MarchRound2 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'MarchRound2'
  properties: {
    expiryTime: '2018-03-03T08:44:00-05:00'
    frequency: 'OneTime'
    startTime: '2018-03-03T08:44:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_May_dev_2 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'May dev 2'
  properties: {
    expiryTime: '2018-05-05T08:29:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-05-05T08:29:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_May_devstg 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'May devstg'
  properties: {
    expiryTime: '2018-05-05T01:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-05-05T01:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Milsoft 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Milsoft'
  properties: {
    expiryTime: '2017-09-21T12:01:00-04:00'
    frequency: 'OneTime'
    startTime: '2017-09-21T12:01:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_NewSitesFeb2018 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'NewSitesFeb2018'
  properties: {
    expiryTime: '2018-02-16T22:00:00-05:00'
    frequency: 'OneTime'
    startTime: '2018-02-16T22:00:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Nov_DMZ_2 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Nov DMZ 2'
  properties: {
    expiryTime: '2017-11-04T23:26:00-04:00'
    frequency: 'OneTime'
    startTime: '2017-11-04T23:26:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Nov_DMZ_2018_00024dbf_988e_4123_9337_4f839995c17f 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Nov DMZ 2018_00024dbf-988e-4123-9337-4f839995c17f'
  properties: {
    expiryTime: '2018-11-18T01:00:00-05:00'
    frequency: 'OneTime'
    startTime: '2018-11-18T01:00:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Nov_DMZ_Dev 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Nov DMZ Dev'
  properties: {
    expiryTime: '2017-11-03T21:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2017-11-03T21:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Oct_DMZ_b83993b2_0c35_43fc_bd40_135cd8f297bf 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Oct DMZ_b83993b2-0c35-43fc-bd40-135cd8f297bf'
  properties: {
    expiryTime: '2018-10-21T09:10:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-10-21T09:10:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_OctDMZ 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'OctDMZ'
  properties: {
    expiryTime: '2017-10-21T01:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2017-10-21T01:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_OctDMZ2 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'OctDMZ2'
  properties: {
    expiryTime: '2017-10-22T01:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2017-10-22T01:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Other_Domains_Fri_Sat_0eec7f09_d4fe_4828_b63e_8871944ae786 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Other Domains Fri-Sat_0eec7f09-d4fe-4828-b63e-8871944ae786'
  properties: {
    expiryTime: '2019-10-20T01:07:00-04:00'
    frequency: 'OneTime'
    startTime: '2019-10-20T01:07:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_patch_3_and_2_996b8707_c19e_4b9a_aefd_0167911f9b0b 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'patch 3 and 2_996b8707-c19e-4b9a-aefd-0167911f9b0b'
  properties: {
    expiryTime: '2019-10-19T10:19:00-04:00'
    frequency: 'OneTime'
    startTime: '2019-10-19T10:19:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_patch_4_6239021b_9a22_4229_b977_d288807ebf7b 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'patch 4_6239021b-9a22-4229-b977-d288807ebf7b'
  properties: {
    expiryTime: '2019-10-20T00:31:00-04:00'
    frequency: 'OneTime'
    startTime: '2019-10-20T00:31:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Patch_5_and_SQL_2_d1c2ff53_4da8_4b1d_afa4_815c52ab310a 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Patch 5 and SQL 2_d1c2ff53-4da8-4b1d-afa4-815c52ab310a'
  properties: {
    expiryTime: '2018-08-17T04:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-08-17T04:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Patch_6_2_143c1f8c_ec5a_4e5a_80a6_3dced7134395 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Patch 6 2_143c1f8c-ec5a-4e5a-80a6-3dced7134395'
  properties: {
    expiryTime: '2019-10-20T10:51:00-04:00'
    frequency: 'OneTime'
    startTime: '2019-10-20T10:51:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_patch_6_57981592_4c4d_44a1_bfc5_42fb5add8cdc 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'patch 6_57981592-4c4d-44a1-bfc5-42fb5add8cdc'
  properties: {
    expiryTime: '2019-10-20T06:27:00-04:00'
    frequency: 'OneTime'
    startTime: '2019-10-20T06:27:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Patch_Prod_1_ee92983b_8d55_482d_a4f1_5958a40c9ed5 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Patch Prod 1_ee92983b-8d55-482d-a4f1-5958a40c9ed5'
  properties: {
    expiryTime: '2019-10-19T10:22:00-04:00'
    frequency: 'OneTime'
    startTime: '2019-10-19T10:22:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Perimeter 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Perimeter'
  properties: {
    expiryTime: '2018-05-19T01:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-05-19T01:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Prod_1_SQL_2_prod_4_d4640477_dc57_4bb4_9977_5ddf808d9e92 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Prod 1, SQL 2, prod 4_d4640477-dc57-4bb4-9977-5ddf808d9e92'
  properties: {
    expiryTime: '2019-10-19T10:13:00-04:00'
    frequency: 'OneTime'
    startTime: '2019-10-19T10:13:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_prod_2_and_3_24389c2a_f5a8_439f_a449_a50a9c677ae1 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'prod 2 and 3_24389c2a-f5a8-439f-a449-a50a9c677ae1'
  properties: {
    expiryTime: '2019-10-20T10:54:00-04:00'
    frequency: 'OneTime'
    startTime: '2019-10-20T10:54:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Prod_5_try_2_070712e5_14e5_4929_9121_1d749949e28f 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Prod 5 try 2_070712e5-14e5-4929-9121-1d749949e28f'
  properties: {
    expiryTime: '2019-10-19T18:38:00-04:00'
    frequency: 'OneTime'
    startTime: '2019-10-19T18:38:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_prod05_a81caa96_5b50_4fde_a999_9dcc86141de1 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'prod05_a81caa96-5b50-4fde-a999-9dcc86141de1'
  properties: {
    expiryTime: '2019-10-19T23:24:00-04:00'
    frequency: 'OneTime'
    startTime: '2019-10-19T23:24:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_ral3v 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'ral3v'
  properties: {
    expiryTime: '2017-11-19T09:56:00-05:00'
    frequency: 'OneTime'
    startTime: '2017-11-19T09:56:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_RPL 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'RPL'
  properties: {
    expiryTime: '2018-07-22T08:09:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-07-22T08:09:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_SCCM_VMM 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'SCCM VMM'
  properties: {
    expiryTime: '2018-06-22T08:22:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-06-22T08:22:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_SCCM_53b72b8e_8142_4a7b_87b2_a959e3b8674f 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'SCCM_53b72b8e-8142-4a7b-87b2-a959e3b8674f'
  properties: {
    expiryTime: '2019-10-20T01:30:00-04:00'
    frequency: 'OneTime'
    startTime: '2019-10-20T01:30:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_SCCM2_847f6df2_ab4f_44ac_8000_9eaeaf43d1b5 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'SCCM2_847f6df2-ab4f-44ac-8000-9eaeaf43d1b5'
  properties: {
    expiryTime: '2019-10-20T10:50:00-04:00'
    frequency: 'OneTime'
    startTime: '2019-10-20T10:50:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Sept_Patch_5_and_SQL_1_af8aab92_b956_4e78_886c_1f50b345c2d0 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Sept Patch 5 and SQL 1_af8aab92-b956-4e78-886c-1f50b345c2d0'
  properties: {
    expiryTime: '2018-09-15T14:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-09-15T14:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Sept_Patch_5_and_SQL_1_b8d080cf_d3b0_4c97_b584_559530d48873 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Sept Patch 5 and SQL 1_b8d080cf-d3b0-4c97-b584-559530d48873'
  properties: {
    expiryTime: '2018-09-15T14:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-09-15T14:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Sept_Patch_5_and_SQL_1_eed17db3_dbed_41e6_af59_98ebefc07c58 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Sept Patch 5 and SQL 1_eed17db3-dbed-41e6-af59-98ebefc07c58'
  properties: {
    expiryTime: '2018-09-15T14:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-09-15T14:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Sept_Patch_5_08fb8f8f_e0e2_4a30_b610_0a0d1457a0b5 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Sept Patch 5_08fb8f8f-e0e2-4a30-b610-0a0d1457a0b5'
  properties: {
    expiryTime: '2018-09-15T14:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-09-15T14:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Sept_Patch_6_3a2132bd_0e71_4937_9400_828f96b10e1e 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Sept Patch 6_3a2132bd-0e71-4937-9400-828f96b10e1e'
  properties: {
    expiryTime: '2018-09-15T14:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-09-15T14:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Sept_Patch_6_915247e1_e18c_4c4f_9286_1bc28b153e75 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Sept Patch 6_915247e1-e18c-4c4f-9286-1bc28b153e75'
  properties: {
    expiryTime: '2018-09-15T14:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-09-15T14:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Sept_Patch_6_a4d93c59_8e4b_4330_84db_93c975d9c3a6 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Sept Patch 6_a4d93c59-8e4b-4330-84db-93c975d9c3a6'
  properties: {
    expiryTime: '2018-09-15T16:00:00-04:00'
    frequency: 'OneTime'
    startTime: '2018-09-15T16:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_SHR 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'SHR'
  properties: {
    expiryTime: '2017-11-16T20:00:00-05:00'
    frequency: 'OneTime'
    startTime: '2017-11-16T20:00:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_term01 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'term01'
  properties: {
    expiryTime: '2017-10-10T23:30:00-04:00'
    frequency: 'OneTime'
    startTime: '2017-10-10T23:30:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_Test 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'Test'
  properties: {
    expiryTime: '2017-01-11T01:00:00-05:00'
    frequency: 'OneTime'
    startTime: '2017-01-11T01:00:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_ViewSec 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'ViewSec'
  properties: {
    expiryTime: '2017-09-27T11:40:00-04:00'
    frequency: 'OneTime'
    startTime: '2017-09-27T11:40:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_webapp 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PatchingSVC
  name: 'webapp'
  properties: {
    expiryTime: '2017-11-19T09:16:00-05:00'
    frequency: 'OneTime'
    startTime: '2017-11-19T09:16:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource PatchingSVC_2020_jan_14_MTA_webdqr 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: '2020 jan 14 MTA-webdqr'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2020-01-14T20:19:54.563+00:00'
      description: null
      expiryTime: '2020-01-14T16:00:00-05:00'
      expiryTimeOffsetMinutes: -300
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2020-01-14T20:19:54.563+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2020-01-14T16:00:00-05:00'
      startTimeOffsetMinutes: -300
      timeZone: 'America/New_York'
    }
    error: {
      code: null
      message: 'You have requested to create an update configuration on a machine that is not registered for Update Management.  Assure that the machine is registered for Update Management.  Machine Name(s) or Id(s): MTA-WEBDQR.pike.com.'
    }
    tasks: {}
    updateConfiguration: {
      duration: 'PT4H'
      nonAzureComputerNames: [
        'MTA-WEBDQR.pike.com'
      ]
      operatingSystem: 'Windows'
      windows: {
        includedUpdateClassifications: 'Critical, Security, UpdateRollup, FeaturePack, ServicePack, Definition, Tools, Updates'
        rebootSetting: 'IfRequired'
      }
    }
  }
}

resource PatchingSVC_2020_MTA_WEBDQR_test_01 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: '2020 MTA-WEBDQR test 01'
  properties: {
    scheduleInfo: null
    error: {
      code: null
      message: 'You have requested to create an update configuration on a machine that is not registered for Update Management.  Assure that the machine is registered for Update Management.  Machine Name(s) or Id(s): MTA-WEBDQR.pike.com.'
    }
    tasks: {}
    updateConfiguration: {
      duration: 'PT2H'
      nonAzureComputerNames: [
        'MTA-WEBDQR.pike.com'
      ]
      operatingSystem: 'Windows'
      windows: {
        includedUpdateClassifications: 'Critical, Security'
        rebootSetting: 'IfRequired'
      }
    }
  }
}

resource PatchingSVC_DevStage_DMZ 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'DevStage DMZ'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-01-03T21:21:16.47+00:00'
      description: null
      expiryTime: '2019-10-06T07:55:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'Day'
      interval: 1
      isEnabled: true
      lastModifiedTime: '2019-10-01T14:26:27.467+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-04T23:55:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: [
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-811Dev'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-AZDEVPRTG'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-SHRPTDBDEV'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-dmz/providers/Microsoft.Compute/virtualMachines/DCV-DMZSQLCL02'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-dmz/providers/Microsoft.Compute/virtualMachines/Dcv-Mariner01'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-dmz/providers/Microsoft.Compute/virtualMachines/DCV-Webfile01'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeter/providers/Microsoft.Compute/virtualMachines/DCV-PIKESTORM'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeterprod/providers/Microsoft.Compute/virtualMachines/DCV-PikeStorm01'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeterprod/providers/Microsoft.Compute/virtualMachines/DCV-PikeStorm02'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeterprod/providers/Microsoft.Compute/virtualMachines/DCV-PikeStorm03'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/ASR-PROCESS1'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/ASR-PROCESS2'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/AZUV-DC01'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-PikeTeamSQL'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-stagingservers/providers/Microsoft.Compute/virtualMachines/AZUV-DMZSQL'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-stagingservers/providers/Microsoft.Compute/virtualMachines/AZUV-DMZWEBSTG'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeTeamDashboard/providers/Microsoft.Compute/virtualMachines/Dcv-PikeTeamWeb'
      ]
      duration: 'PT6H'
      nonAzureComputerNames: [
        'DCV-AZURECONF01.pike.com'
        'DCV-DMZSQLDEV'
        'DCV-DMZWEBAPPDEV'
        'DCV-IBMI-SQLDEV.pike.com'
        'DCV-STISQLDEV.pike.com'
        'MTAV-APPDEV2.pike.com'
      ]
      operatingSystem: 'Windows'
      targets: {}
      windows: {
        excludedKbNumbers: []
        includedKbNumbers: []
        includedUpdateClassifications: 'Critical, Security, UpdateRollup, FeaturePack, ServicePack, Definition, Tools, Updates'
        rebootSetting: 'Always'
      }
    }
  }
}

resource PatchingSVC_DMZ_Prod 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'DMZ Prod'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-01-15T15:06:27.633+00:00'
      description: null
      expiryTime: '2019-10-20T01:30:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2019-10-20T03:48:17.41+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-20T01:30:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: [
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-dmz/providers/Microsoft.Compute/virtualMachines/DCV-DMZSQLCL01'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-dmz/providers/Microsoft.Compute/virtualMachines/DCV-DMZSQLCL02'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-dmz/providers/Microsoft.Compute/virtualMachines/Dcv-Mariner01'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeter/providers/Microsoft.Compute/virtualMachines/DCV-PIKESTORM'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeterprod/providers/Microsoft.Compute/virtualMachines/DCV-PikeStorm01'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeterprod/providers/Microsoft.Compute/virtualMachines/DCV-PikeStorm02'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-perimeterprod/providers/Microsoft.Compute/virtualMachines/DCV-PikeStorm03'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-MarinerSQL'
      ]
      duration: 'PT6H'
      nonAzureComputerNames: [
        'DC-DMZWEB'
        'DC-FLEETWAVE.pike.com'
        'DCV-ADFSPROXY01'
        'DCV-ADFSPROXY02'
        'dcv-dmzdc02.pikedmz.local'
        'DCV-DMZSQL'
        'DCV-DMZSQL01'
        'DCV-DMZWEB1601'
        'DCV-DMZWEBAPP01'
        'DCV-DMZWEBAPP02'
        'DCV-DNSDMZ1'
        'DCV-KIWI'
        'Dcv-Mariner01'
        'DCV-VALIDATION'
        'MTAV-REMOTE'
      ]
      operatingSystem: 'Windows'
      targets: {
        azureQueries: [
          {
            locations: []
            scope: [
              '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-DMZ'
              '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Perimeter'
            ]
            tagSettings: {
              filterOperator: 'All'
              tags: {}
            }
          }
        ]
      }
      windows: {
        excludedKbNumbers: []
        includedKbNumbers: []
        includedUpdateClassifications: 'Critical'
        rebootSetting: 'Never'
      }
    }
  }
}

resource PatchingSVC_Other_Domains_Fri_Sat 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'Other Domains Fri-Sat'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-08-09T20:11:51.657+00:00'
      description: null
      expiryTime: '2019-10-20T01:07:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2019-10-20T03:46:29.45+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-20T01:07:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: []
      duration: 'PT6H'
      nonAzureComputerNames: [
        'DCV-PLLC-CAsb.powerllc.local'
        'DCV-PLLC-DC01.powerllc.local'
        'DCV-PLLC-DC02.powerllc.local'
        'DCV-PLLC-MBX1.powerllc.local'
        'DCV-PLLC-MBX2.powerllc.local'
        'DCV-PLLC-SFB1.powerllc.local'
        'DCV-PLLC-SFB2.powerllc.local'
        'DCV-PMI-DC01.pmies.local'
        'DCV-PMI-DC02.pmies.local'
      ]
      operatingSystem: 'Windows'
      targets: {}
      windows: {
        excludedKbNumbers: []
        includedKbNumbers: []
        includedUpdateClassifications: 'Critical'
        rebootSetting: 'Never'
      }
    }
  }
}

resource PatchingSVC_SCCM 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'SCCM'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-07-23T20:59:46.43+00:00'
      description: null
      expiryTime: '2019-10-20T01:30:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2019-10-20T03:51:44.77+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-20T01:30:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: [
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMCFS'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-SCCM/providers/Microsoft.Compute/virtualMachines/DCV-SCCMSUP'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMVMM'
      ]
      duration: 'PT6H'
      nonAzureComputerNames: []
      operatingSystem: 'Windows'
      targets: {}
      windows: {
        excludedKbNumbers: []
        includedKbNumbers: []
        includedUpdateClassifications: 'Critical'
        rebootSetting: 'Always'
      }
    }
  }
}

resource PatchingSVC_SCCM2 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'SCCM2'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-10-20T14:21:21.94+00:00'
      description: null
      expiryTime: '2019-10-20T10:50:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2019-10-20T14:21:21.94+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-20T10:50:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: [
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMVMM'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-SCCM/providers/Microsoft.Compute/virtualMachines/DCV-SCCMSUP'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMCFS'
      ]
      duration: 'PT4H40M'
      operatingSystem: 'Windows'
      windows: {
        includedUpdateClassifications: 'Critical, Security'
        rebootSetting: 'IfRequired'
      }
    }
  }
}

resource UIPath_availabilitySet 'Microsoft.Compute/availabilitySets@2026-03-01' = {
  location: 'eastus'
  name: 'UIPath_availabilitySet'
  properties: {
    platformFaultDomainCount: 3
    platformUpdateDomainCount: 6
  }
  sku: {
    name: 'Aligned'
  }
  dependsOn: []
}

resource DCV_DeloitteDEV_PHYSICALDRIVE0_0141ae6d82964b8bbaa469d612144607 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-DeloitteDEV_PHYSICALDRIVE0_0141ae6d82964b8bbaa469d612144607'
  properties: {
    creationData: {
      createOption: 'Import'
      sourceUri: 'https://pikeasr.blob.core.windows.net/wahvda183fe4e0c8a85bcc/copied-1108581457.vhd'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 60
    diskSizeGB: 100
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    osType: 'Windows'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
  dependsOn: [
    pikeasr
  ]
}

resource DCV_DeloitteDEV_PHYSICALDRIVE1_57e5329080a14e05b0c48e4330ae3860 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-DeloitteDEV_PHYSICALDRIVE1_57e5329080a14e05b0c48e4330ae3860'
  properties: {
    creationData: {
      createOption: 'Import'
      sourceUri: 'https://pikeasr.blob.core.windows.net/wahvda183fe4e0c8a85bcc/copied-109427884.vhd'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 60
    diskSizeGB: 250
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
  dependsOn: [
    pikeasr
  ]
}

resource dcv_ivanti_fee38f513f3a4a659e323d8c134b1f70 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'dcv-ivanti_fee38f513f3a4a659e323d8c134b1f70'
  properties: {
    creationData: {
      createOption: 'Import'
      sourceUri: 'https://pikeproddisks.blob.core.windows.net/vhds/dcv-ivanti20181011102306.vhd'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 127
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    osType: 'Windows'
    publicNetworkAccess: 'Enabled'
    tier: 'P10'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    application: 'ivanti'
  }
  dependsOn: [
    pikeproddisks
  ]
}

resource DCV_T4E_14023138abc44afe8ba41096aee1d7a7 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'DCV-T4E_14023138abc44afe8ba41096aee1d7a7'
  properties: {
    creationData: {
      createOption: 'Import'
      sourceUri: 'https://pikeproddisks.blob.core.windows.net/vhds/DCV-T4E20171128095928.vhd'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 127
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    osType: 'Windows'
    publicNetworkAccess: 'Enabled'
    tier: 'P10'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  dependsOn: [
    pikeproddisks
  ]
}

resource AZU_Thycotic 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'AZU-Thycotic'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D4s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: azu_thycotic118.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'AZU-Thycotic'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2019-datacenter-smalldisk-g2'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 64
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'AZU-Thycotic_OsDisk_1_7a4a7f1c999748c78e72e0d2c2a12ac5')
          storageAccountType: 'StandardSSD_LRS'
        }
        name: 'AZU-Thycotic_OsDisk_1_7a4a7f1c999748c78e72e0d2c2a12ac5'
        osType: 'Windows'
      }
    }
  }
  tags: {
    'Thycotic ': ' Distributed Engine'
    aum: 'prod'
  }
}

resource DCV_APP 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-APP'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D4s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: DCV_APP7b1fb7a0_119f_42c9_854c_a4008f3f7d54.id
          properties: {
            primary: true
          }
        }
      ]
    }
    osProfile: {
      windowsConfiguration: {
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'Attach'
        diskSizeGB: 200
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-APP_PHYSICALDRIVE0_f75509ddc8d043669923fd75c8b0338e')
          storageAccountType: 'StandardSSD_LRS'
        }
        name: 'DCV-APP_PHYSICALDRIVE0_f75509ddc8d043669923fd75c8b0338e'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'prod'
  }
}

resource DCV_LIC_3DLaserScanner 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-LIC-3DLaserScanner'
  properties: {
    additionalCapabilities: {
      hibernationEnabled: false
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v5'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_lic_3dlaserscanner657_z1.id
          properties: {
            deleteOption: 'Detach'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'DCV-LIC-3DLaser'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
            rebootSetting: 'IfRequired'
          }
          enableHotpatching: false
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2025-datacenter-azure-edition'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-LIC-3DLaserScanner_OsDisk_1_3656a67cddcc43f9885090c04248f3c7')
          storageAccountType: 'StandardSSD_LRS'
        }
        name: 'DCV-LIC-3DLaserScanner_OsDisk_1_3656a67cddcc43f9885090c04248f3c7'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: '3D Laser Scanner License Server'
    aum: 'prod'
  }
  zones: [
    '1'
  ]
}

resource DCV_LIC_GEOEXP 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-LIC-GEOEXP'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikedevserversdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_lic_geoexp845.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-LIC-GEOEXP'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-LIC-GEOEXP_ee33e197659e4b1fbd5828fe7f99bad0')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-LIC-GEOEXP_ee33e197659e4b1fbd5828fe7f99bad0'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'GeoExp'
    aum: 'prod'
  }
}

resource DCV_LIC_MCAD 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-LIC-MCAD'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikedevserversdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_lic_mcad611.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-LIC-MCAD'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-LIC-MCAD_cbcf2f0ad2104587b27cfadfcf93da12')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-LIC-MCAD_cbcf2f0ad2104587b27cfadfcf93da12'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'MCAD'
    aum: 'prod'
  }
}

resource DCV_SageTerm1 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-SageTerm1'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D4s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: DCV_SageTerm1_nic_b5cba5119b6c4439a63590b46018457b.id
          properties: {
            primary: true
          }
        }
      ]
    }
    osProfile: {
      windowsConfiguration: {
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'Attach'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId(
            'Microsoft.Compute/disks',
            'DCV-SageTerm1_dcvsageterm1-osdisk-20201106-0436_02039f8ec7954926b6351900046eb898'
          )
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-SageTerm1_dcvsageterm1-osdisk-20201106-0436_02039f8ec7954926b6351900046eb898'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'prod'
  }
}

resource DCV_STMLW 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-STMLW'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikedevserversdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D4s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_stmlw134.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-STMLW'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-STMLW_ee9e94e3d2cc435fa145727ec0ac7925')
        }
        name: 'DCV-STMLW_ee9e94e3d2cc435fa145727ec0ac7925'
        osType: 'Windows'
      }
    }
  }
  tags: {
    vmdeletedate: '2026/09/05'
  }
}

resource DCV_Airwatch_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_Airwatch
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikeiaasdisks'
      WadCfg: {
        DiagnosticMonitorConfiguration: {
          DiagnosticInfrastructureLogs: {
            scheduledTransferLogLevelFilter: 'Error'
          }
          Metrics: {
            MetricAggregation: [
              {
                scheduledTransferPeriod: 'PT1H'
              }
              {
                scheduledTransferPeriod: 'PT1M'
              }
            ]
            resourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-Airwatch'
          }
          PerformanceCounters: {
            PerformanceCounterConfiguration: [
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Processor Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Privileged Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% User Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\Processor Frequency'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Thread Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Handle Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\System Up Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Context Switches/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processor Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\% Committed Bytes In Use'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Available Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Committed Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Cache Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Paged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Nonpaged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pages/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Page Faults/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set - Private'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Read Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Write Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Idle Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Read Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Write Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Transfers/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Reads/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Writes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Transfer'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Read'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Write'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Read Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Write Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Free Space'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Free Megabytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Total/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Outbound Errors'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received Errors'
                sampleRate: 'PT1M'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          WindowsEventLog: {
            DataSource: [
              {
                name: 'Application!*[System[(Level = 1 or Level = 2 or Level = 3)]]'
              }
              {
                name: 'Security!*[System[band(Keywords,4503599627370496)]]'
              }
              {
                name: 'System!*[System[(Level = 1 or Level = 2 or Level = 3)]]'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          overallQuotaInMB: 5120
        }
      }
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_Deloitte16_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_Deloitte16
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikeiaasdisks'
      WadCfg: {
        DiagnosticMonitorConfiguration: {
          DiagnosticInfrastructureLogs: {
            scheduledTransferLogLevelFilter: 'Error'
          }
          Metrics: {
            MetricAggregation: [
              {
                scheduledTransferPeriod: 'PT1H'
              }
              {
                scheduledTransferPeriod: 'PT1M'
              }
            ]
            resourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-Deloitte16'
          }
          PerformanceCounters: {
            PerformanceCounterConfiguration: [
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Processor Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Privileged Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% User Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\Processor Frequency'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Thread Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Handle Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\System Up Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Context Switches/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processor Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Available Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Committed Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Cache Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Paged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Nonpaged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pages/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Page Faults/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set - Private'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Read Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Write Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Idle Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Read Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Write Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Transfers/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Reads/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Writes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Transfer'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Read'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Write'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Read Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Write Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Free Space'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Free Megabytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Total/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Outbound Errors'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received Errors'
                sampleRate: 'PT1M'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          WindowsEventLog: {
            DataSource: [
              {
                name: 'Application!*[Application[(Level = 1 or Level = 2 or Level = 3)]]'
              }
              {
                name: 'Security!*[System[band(Keywords,4503599627370496)]]'
              }
              {
                name: 'System!*[System[(Level = 1 or Level = 2 or Level = 3)]]'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          overallQuotaInMB: 5120
        }
      }
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_LIC_GEOEXP_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_LIC_GEOEXP
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikedevserversdiag'
      WadCfg: {
        DiagnosticMonitorConfiguration: {
          DiagnosticInfrastructureLogs: {
            scheduledTransferLogLevelFilter: 'Error'
          }
          Metrics: {
            MetricAggregation: [
              {
                scheduledTransferPeriod: 'PT1H'
              }
              {
                scheduledTransferPeriod: 'PT1M'
              }
            ]
            resourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-GEOEXP'
          }
          PerformanceCounters: {
            PerformanceCounterConfiguration: [
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Processor Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Privileged Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% User Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\Processor Frequency'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Thread Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Handle Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\System Up Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Context Switches/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processor Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Available Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Committed Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Cache Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Paged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Nonpaged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pages/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Page Faults/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set - Private'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Read Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Write Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Idle Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Read Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Write Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Transfers/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Reads/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Writes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Transfer'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Read'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Write'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Read Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Write Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Free Space'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Free Megabytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Total/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Outbound Errors'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received Errors'
                sampleRate: 'PT1M'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          WindowsEventLog: {
            DataSource: [
              {
                name: 'Application!*[Application[(Level = 1 or Level = 2 or Level = 3)]]'
              }
              {
                name: 'Security!*[System[band(Keywords,4503599627370496)]]'
              }
              {
                name: 'System!*[System[(Level = 1 or Level = 2 or Level = 3)]]'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          overallQuotaInMB: 5120
        }
      }
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_LIC_MCAD_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_LIC_MCAD
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikedevserversdiag'
      WadCfg: {
        DiagnosticMonitorConfiguration: {
          DiagnosticInfrastructureLogs: {
            scheduledTransferLogLevelFilter: 'Error'
          }
          Metrics: {
            MetricAggregation: [
              {
                scheduledTransferPeriod: 'PT1H'
              }
              {
                scheduledTransferPeriod: 'PT1M'
              }
            ]
            resourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-MCAD'
          }
          PerformanceCounters: {
            PerformanceCounterConfiguration: [
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Processor Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Privileged Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% User Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\Processor Frequency'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Thread Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Handle Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\System Up Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Context Switches/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processor Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Available Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Committed Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Cache Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Paged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Nonpaged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pages/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Page Faults/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set - Private'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Read Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Write Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Idle Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Read Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Write Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Transfers/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Reads/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Writes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Transfer'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Read'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Write'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Read Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Write Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Free Space'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Free Megabytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Total/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Outbound Errors'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received Errors'
                sampleRate: 'PT1M'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          WindowsEventLog: {
            DataSource: [
              {
                name: 'Application!*[Application[(Level = 1 or Level = 2 or Level = 3)]]'
              }
              {
                name: 'Security!*[System[band(Keywords,4503599627370496)]]'
              }
              {
                name: 'System!*[System[(Level = 1 or Level = 2 or Level = 3)]]'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          overallQuotaInMB: 5120
        }
      }
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_RPML01_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_RPML01
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikeiaasdisks'
      WadCfg: {
        DiagnosticMonitorConfiguration: {
          DiagnosticInfrastructureLogs: {
            scheduledTransferLogLevelFilter: 'Error'
          }
          Metrics: {
            MetricAggregation: [
              {
                scheduledTransferPeriod: 'PT1H'
              }
              {
                scheduledTransferPeriod: 'PT1M'
              }
            ]
            resourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-RPML01'
          }
          PerformanceCounters: {
            PerformanceCounterConfiguration: [
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Processor Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Privileged Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% User Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\Processor Frequency'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Thread Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Handle Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\System Up Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Context Switches/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processor Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\% Committed Bytes In Use'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Available Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Committed Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Cache Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Paged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Nonpaged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pages/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Page Faults/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set - Private'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Read Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Write Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Idle Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Read Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Write Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Transfers/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Reads/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Writes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Transfer'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Read'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Write'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Read Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Write Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Free Space'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Free Megabytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Total/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Outbound Errors'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received Errors'
                sampleRate: 'PT1M'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          WindowsEventLog: {
            DataSource: [
              {
                name: 'Application!*[System[(Level = 1 or Level = 2 or Level = 3)]]'
              }
              {
                name: 'Security!*[System[band(Keywords,4503599627370496)]]'
              }
              {
                name: 'System!*[System[(Level = 1 or Level = 2 or Level = 3)]]'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          overallQuotaInMB: 5120
        }
      }
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_SageApp_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_SageApp
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikeiaasdiag'
      WadCfg: {
        DiagnosticMonitorConfiguration: {
          DiagnosticInfrastructureLogs: {
            scheduledTransferLogLevelFilter: 'Error'
          }
          Metrics: {
            MetricAggregation: [
              {
                scheduledTransferPeriod: 'PT1H'
              }
              {
                scheduledTransferPeriod: 'PT1M'
              }
            ]
            resourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-SageApp'
          }
          PerformanceCounters: {
            PerformanceCounterConfiguration: [
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Processor Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Privileged Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% User Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\Processor Frequency'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Thread Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Handle Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\System Up Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Context Switches/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processor Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\% Committed Bytes In Use'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Available Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Committed Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Cache Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Paged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Nonpaged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pages/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Page Faults/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set - Private'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Read Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Write Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Idle Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Read Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Write Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Transfers/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Reads/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Writes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Transfer'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Read'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Write'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Read Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Write Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Free Space'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Free Megabytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Total/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Outbound Errors'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received Errors'
                sampleRate: 'PT1M'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          WindowsEventLog: {
            DataSource: [
              {
                name: 'Application!*[System[(Level = 1 or Level = 2 or Level = 3)]]'
              }
              {
                name: 'Security!*[System[band(Keywords,4503599627370496)]]'
              }
              {
                name: 'System!*[System[(Level = 1 or Level = 2 or Level = 3)]]'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          overallQuotaInMB: 5120
        }
      }
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_SSRS01_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_SSRS01
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikeiaasdiag'
      WadCfg: {
        DiagnosticMonitorConfiguration: {
          DiagnosticInfrastructureLogs: {
            scheduledTransferLogLevelFilter: 'Error'
          }
          Metrics: {
            MetricAggregation: [
              {
                scheduledTransferPeriod: 'PT1H'
              }
              {
                scheduledTransferPeriod: 'PT1M'
              }
            ]
            resourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-SSRS01'
          }
          PerformanceCounters: {
            PerformanceCounterConfiguration: [
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Processor Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Privileged Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% User Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\Processor Frequency'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Thread Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Handle Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\System Up Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Context Switches/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processor Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Available Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Committed Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Cache Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Paged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Nonpaged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pages/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Page Faults/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set - Private'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Read Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Write Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Idle Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Read Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Write Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Transfers/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Reads/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Writes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Transfer'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Read'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Write'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Read Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Write Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Free Space'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Free Megabytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Total/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Outbound Errors'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received Errors'
                sampleRate: 'PT1M'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          WindowsEventLog: {
            DataSource: [
              {
                name: 'Application!*[Application[(Level = 1 or Level = 2 or Level = 3)]]'
              }
              {
                name: 'Security!*[System[band(Keywords,4503599627370496)]]'
              }
              {
                name: 'System!*[System[(Level = 1 or Level = 2 or Level = 3)]]'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          overallQuotaInMB: 5120
        }
      }
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_STMLW_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_STMLW
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikedevserversdiag'
      WadCfg: {
        DiagnosticMonitorConfiguration: {
          DiagnosticInfrastructureLogs: {
            scheduledTransferLogLevelFilter: 'Error'
          }
          Metrics: {
            MetricAggregation: [
              {
                scheduledTransferPeriod: 'PT1H'
              }
              {
                scheduledTransferPeriod: 'PT1M'
              }
            ]
            resourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-STMLW'
          }
          PerformanceCounters: {
            PerformanceCounterConfiguration: [
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Processor Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Privileged Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% User Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\Processor Frequency'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Thread Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Handle Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\System Up Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Context Switches/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processor Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\% Committed Bytes In Use'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Available Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Committed Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Cache Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Paged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Nonpaged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pages/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Page Faults/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set - Private'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Read Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Write Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Idle Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Read Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Write Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Transfers/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Reads/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Writes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Transfer'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Read'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Write'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Read Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Write Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Free Space'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Free Megabytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Total/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Outbound Errors'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received Errors'
                sampleRate: 'PT1M'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          WindowsEventLog: {
            DataSource: [
              {
                name: 'Application!*[System[(Level = 1 or Level = 2 or Level = 3)]]'
              }
              {
                name: 'Security!*[System[band(Keywords,4503599627370496)]]'
              }
              {
                name: 'System!*[System[(Level = 1 or Level = 2 or Level = 3)]]'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          overallQuotaInMB: 5120
        }
      }
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource DCV_TRACKER_APP_AzureNetworkWatcherExtension 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_TRACKER_APP
  location: 'eastus'
  name: 'AzureNetworkWatcherExtension'
  properties: {
    autoUpgradeMinorVersion: true
    publisher: 'Microsoft.Azure.NetworkWatcher'
    type: 'NetworkWatcherAgentWindows'
    typeHandlerVersion: '1.4'
  }
}

resource DCV_VIPAPP16_IaaSDiagnostics 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DCV_VIPAPP16
  location: 'eastus'
  name: 'IaaSDiagnostics'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {
      storageAccountEndPoint: null
      storageAccountKey: null
      storageAccountName: null
    }
    publisher: 'Microsoft.Azure.Diagnostics'
    settings: {
      StorageAccount: 'pikeiaasdiag'
      WadCfg: {
        DiagnosticMonitorConfiguration: {
          DiagnosticInfrastructureLogs: {
            scheduledTransferLogLevelFilter: 'Error'
          }
          Metrics: {
            MetricAggregation: [
              {
                scheduledTransferPeriod: 'PT1H'
              }
              {
                scheduledTransferPeriod: 'PT1M'
              }
            ]
            resourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-VIPAPP16'
          }
          PerformanceCounters: {
            PerformanceCounterConfiguration: [
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Processor Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% Privileged Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\% User Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Processor Information(_Total)\\Processor Frequency'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Thread Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Handle Count'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\System Up Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Context Switches/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\System\\Processor Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\% Committed Bytes In Use'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Available Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Committed Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Cache Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Paged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pool Nonpaged Bytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Pages/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Memory\\Page Faults/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Process(_Total)\\Working Set - Private'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Read Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Disk Write Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Idle Time'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Read Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Write Bytes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Transfers/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Reads/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Disk Writes/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Transfer'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Read'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk sec/Write'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Read Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Avg. Disk Write Queue Length'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\% Free Space'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\LogicalDisk(_Total)\\Free Megabytes'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Total/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Bytes Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Sent/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received/sec'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Outbound Errors'
                sampleRate: 'PT1M'
              }
              {
                counterSpecifier: '\\Network Interface(*)\\Packets Received Errors'
                sampleRate: 'PT1M'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          WindowsEventLog: {
            DataSource: [
              {
                name: 'Application!*[System[(Level = 1 or Level = 2 or Level = 3)]]'
              }
              {
                name: 'Security!*[System[band(Keywords,4503599627370496)]]'
              }
              {
                name: 'System!*[System[(Level = 1 or Level = 2 or Level = 3)]]'
              }
            ]
            scheduledTransferPeriod: 'PT1M'
          }
          overallQuotaInMB: 5120
        }
      }
    }
    type: 'IaaSDiagnostics'
    typeHandlerVersion: '1.5'
  }
}

resource shutdown_computevm_dcv_lic_milsoft 'microsoft.devtestlab/schedules@2018-09-15' = {
  location: 'eastus'
  name: 'shutdown-computevm-dcv-lic-milsoft'
  properties: {
    dailyRecurrence: {
      time: '0300'
    }
    notificationSettings: {
      notificationLocale: 'en'
      status: 'Disabled'
      timeInMinutes: 30
    }
    status: 'Disabled'
    targetResourceId: DCV_LIC_MILSOFT.id
    taskType: 'ComputeVmShutdownTask'
    timeZoneId: 'Eastern Standard Time'
  }
}

resource dcv_stmlw134 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'dcv-stmlw134'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'dcv-stmlw134', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.40.8.56'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Production'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: DCV_STMLW_nsg.id
    }
    nicType: 'Standard'
  }
}

resource Test3488mastersite 'Microsoft.OffAzure/MasterSites@2024-12-01-preview' = {
  kind: 'Migrate'
  location: 'westus2'
  name: 'Test3488mastersite'
  properties: {
    allowMultipleSites: true
    publicNetworkAccess: 'Enabled'
    sites: [
      AzureMigrate2100site.id
    ]
  }
  tags: {
    'Migrate Project': 'Test'
  }
}

resource AzureMigrate2100site 'Microsoft.OffAzure/VMwareSites@2024-12-01-preview' = {
  kind: 'Migrate'
  location: 'westus2'
  name: 'AzureMigrate2100site'
  properties: {
    agentDetails: {
      keyVaultId: Test3488kv.id
      keyVaultUri: 'https://Test3488kv.vault.azure.net'
    }
    applianceName: 'AzureMigrate'
    discoveryScenario: 'Migrate'
    discoverySolutionId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Migrate/MigrateProjects/Test/Solutions/Servers-Discovery-ServerDiscovery'
    servicePrincipalIdentityDetails: {
      aadAuthority: 'https://login.microsoftonline.com/9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      applicationId: 'f7288c53-2973-4610-ad34-729b4c7bc127'
      audience: 'f7288c53-2973-4610-ad34-729b4c7bc127'
      objectId: 'ba11962c-1245-4cf9-a41c-983294844447'
      rawCertData: 'MIIDNDCCAhygAwIBAgIQO/FL4JleSzmo0UdfDEsfpzANBgkqhkiG9w0BAQsFADAXMRUwEwYDVQQDEwxBZ2VudFNwbkNlcnQwHhcNMjMwOTI4MTMwNDU5WhcNMjQwOTI4MTMxNDU5WjAXMRUwEwYDVQQDEwxBZ2VudFNwbkNlcnQwggEiMA0GCSqGSIb3DQEBAQUAA4IBDwAwggEKAoIBAQDiKEtddzuk8U45IYm1+uBjLgZ0QT05AyiUv6gEWOROXeBCD4lF/aDRfe263nTjPaCZ5mBiDkP2584zVaG6lykgbkAcS/0ONuesa8rmCwaSQIhgW1XyRNd4+M4hJyBKbUOBpKRC3yF4VdSU5E9W9Ppehs0hBS5DbA/E9I/0OXTjw8HcQcpjTLkkfSgTRIDpVE72AobR4LJet5N/JES8ppEoBlV3jrcY+8QfSJS/AMjp3u9IbtCnlMMgUn/wiECYdr4qx8xOF7tpV2Ki09mEh2NWNRIc+Ow6xVBA5CWrsHrql6d5aGEZEccM89H0O5Hsy/bF0hHA9L2J8hVJw8keM6nRAgMBAAGjfDB6MA4GA1UdDwEB/wQEAwIFoDAJBgNVHRMEAjAAMB0GA1UdJQQWMBQGCCsGAQUFBwMBBggrBgEFBQcDAjAfBgNVHSMEGDAWgBRsC4yOD9aAIEVMKWXrWl1SbswktTAdBgNVHQ4EFgQUbAuMjg/WgCBFTCll61pdUm7MJLUwDQYJKoZIhvcNAQELBQADggEBAAsuTnSwCkeLBPitFJn38KtA209M5skHdDl/0O+Rm1jziTEkwv7RxZxo3Bh6fgHjQIJPhctVVXl4PnwKp11hl6n8/UnTTRRXcdeJ9xg09bT8fICVk6lG5t14KR5046CKPDP0aCwM/su/oUtLcaknDunajuN06/shqsVlWa1UugUEZXSr3UTqriFIlYJilNbLFo/XTvxG9XaMlyVMD0cOVHcaxDY8m39oPt+xUOIVanB2Pb17CQ8IscKlv6JSOPiwXQOIdXIdk0wvTa6DwhvNv7kQonNC2iF21ErbFnQ8HZ448w9dmOHONGTDLarAwtGVljmI8woOgVWNSrKT1pPyFG0='
      tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
    siteAppliancePropertiesCollection: []
  }
}

resource pike_servers_EnterpriseTelemetry 'Microsoft.OperationalInsights/workspaces/linkedservices@2025-07-01' = {
  parent: pike_servers
  location: 'eastus'
  name: 'EnterpriseTelemetry'
  properties: {
    provisioningState: 'Succeeded'
    resourceId: 'EnterpriseTelemetryResource'
    resourceMetadata: '<EnterpriseTelemetryMetadata xmlns:i="http://www.w3.org/2001/XMLSchema-instance" xmlns="http://schemas.datacontract.org/2004/07/Microsoft.ManagementServices.Analytics.CommonLibrary.EnterpriseTelemetryLibrary.Contracts">\r\n  <SubscriptionTypes xmlns:d2p1="http://schemas.microsoft.com/2003/10/Serialization/Arrays">\r\n    <d2p1:string>EnterpriseCompat</d2p1:string>\r\n  </SubscriptionTypes>\r\n  <commercialIdList xmlns:d2p1="http://schemas.microsoft.com/2003/10/Serialization/Arrays">\r\n    <d2p1:guid>b5f334ff-006f-47ba-96c9-bdbb473a2078</d2p1:guid>\r\n  </commercialIdList>\r\n</EnterpriseTelemetryMetadata>'
  }
}

resource pike_servers_OfficeActivity 'Microsoft.OperationalInsights/workspaces/linkedservices@2025-07-01' = {
  parent: pike_servers
  location: 'eastus'
  name: 'OfficeActivity'
  properties: {
    provisioningState: 'Succeeded'
    resourceId: 'OfficeActivityResource'
    resourceMetadata: '<OfficeMetadata xmlns:i="http://www.w3.org/2001/XMLSchema-instance" xmlns="http://schemas.datacontract.org/2004/07/Microsoft.ManagementServices.Analytics.CommonLibrary.OfficeActivityClientLibrary.Contracts">\r\n  <Subscriptions>\r\n    <OfficeSubscriptionMetadata>\r\n      <ContentTypes>\r\n        <OfficeContentTypeMetadata>\r\n          <Name>Audit.AzureActiveDirectory</Name>\r\n          <Status>active</Status>\r\n        </OfficeContentTypeMetadata>\r\n        <OfficeContentTypeMetadata>\r\n          <Name>Audit.Exchange</Name>\r\n          <Status>active</Status>\r\n        </OfficeContentTypeMetadata>\r\n        <OfficeContentTypeMetadata>\r\n          <Name>Audit.SharePoint</Name>\r\n          <Status>active</Status>\r\n        </OfficeContentTypeMetadata>\r\n      </ContentTypes>\r\n      <DisplayableId>kschrantz@pike.com</DisplayableId>\r\n      <SubscriptionTypes xmlns:d4p1="http://schemas.microsoft.com/2003/10/Serialization/Arrays" i:nil="true" />\r\n      <TenantId>9fbce44f-d64c-4f7e-bbe0-19479c36278b</TenantId>\r\n    </OfficeSubscriptionMetadata>\r\n  </Subscriptions>\r\n  <Version>1</Version>\r\n</OfficeMetadata>'
  }
}

resource ADAssessment_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'ADAssessment(pike-servers)'
  plan: {
    name: 'ADAssessment(pike-servers)'
    product: 'OMSGallery/ADAssessment'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-servers', 'ADAssessment(pike-servers)')
    ]
    workspaceResourceId: pike_servers.id
  }
}

resource ADReplication_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'ADReplication(pike-servers)'
  plan: {
    name: 'ADReplication(pike-servers)'
    product: 'OMSGallery/ADReplication'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-servers', 'ADReplication(pike-servers)')
    ]
    workspaceResourceId: pike_servers.id
  }
}

resource AgentHealthAssessment_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'AgentHealthAssessment(pike-servers)'
  plan: {
    name: 'AgentHealthAssessment(pike-servers)'
    product: 'OMSGallery/AgentHealthAssessment'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId(
        'microsoft.operationalinsights/workspaces/views',
        'pike-servers',
        'AgentHealthAssessment(pike-servers)'
      )
    ]
    workspaceResourceId: pike_servers.id
  }
}

resource AlertManagement_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'AlertManagement(pike-servers)'
  plan: {
    name: 'AlertManagement(pike-servers)'
    product: 'OMSGallery/AlertManagement'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-servers', 'AlertManagement(pike-servers)')
    ]
    workspaceResourceId: pike_servers.id
  }
}

resource AzureActivity_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'AzureActivity(pike-servers)'
  plan: {
    name: 'AzureActivity(pike-servers)'
    product: 'OMSGallery/AzureActivity'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-servers', 'AzureActivity(pike-servers)')
    ]
    workspaceResourceId: pike_servers.id
  }
}

resource AzureAutomation_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'AzureAutomation(pike-servers)'
  plan: {
    name: 'AzureAutomation(pike-servers)'
    product: 'OMSGallery/AzureAutomation'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-servers', 'AzureAutomation(pike-servers)')
    ]
    workspaceResourceId: pike_servers.id
  }
}

resource AzureDataFactoryAnalytics_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'AzureDataFactoryAnalytics(pike-servers)'
  plan: {
    name: 'AzureDataFactoryAnalytics(pike-servers)'
    product: 'OMSGallery/AzureDataFactoryAnalytics'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId(
        'microsoft.operationalinsights/workspaces/views',
        'pike-servers',
        'AzureDataFactoryAnalytics(pike-servers)'
      )
    ]
    workspaceResourceId: pike_servers.id
  }
}

resource CapacityPerformance_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'CapacityPerformance(pike-servers)'
  plan: {
    name: 'CapacityPerformance(pike-servers)'
    product: 'OMSGallery/CapacityPerformance'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-servers', 'CapacityPerformance(pike-servers)')
    ]
    workspaceResourceId: pike_servers.id
  }
}

resource ChangeTracking_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'ChangeTracking(pike-servers)'
  plan: {
    name: 'ChangeTracking(pike-servers)'
    product: 'OMSGallery/ChangeTracking'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-servers', 'ChangeTracking(pike-servers)')
    ]
    workspaceResourceId: pike_servers.id
  }
}

resource DnsAnalytics_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'DnsAnalytics(pike-servers)'
  plan: {
    name: 'DnsAnalytics(pike-servers)'
    product: 'OMSGallery/DnsAnalytics'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-servers', 'DnsAnalytics(pike-servers)')
    ]
    workspaceResourceId: pike_servers.id
  }
}

resource NetworkMonitoring_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'NetworkMonitoring(pike-servers)'
  plan: {
    name: 'NetworkMonitoring(pike-servers)'
    product: 'OMSGallery/NetworkMonitoring'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-servers', 'NetworkMonitoring(pike-servers)')
    ]
    workspaceResourceId: pike_servers.id
  }
}

resource Office365_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'Office365(pike-servers)'
  plan: {
    name: 'Office365(pike-servers)'
    product: 'OMSGallery/Office365'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-servers', 'Office365(pike-servers)')
    ]
    workspaceResourceId: pike_servers.id
  }
}

resource SCOMAssessment_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'SCOMAssessment(pike-servers)'
  plan: {
    name: 'SCOMAssessment(pike-servers)'
    product: 'OMSGallery/SCOMAssessment'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-servers', 'SCOMAssessment(pike-servers)')
    ]
    workspaceResourceId: pike_servers.id
  }
}

resource SecurityCenterFree_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'SecurityCenterFree(pike-servers)'
  plan: {
    name: 'SecurityCenterFree(pike-servers)'
    product: 'OMSGallery/SecurityCenterFree'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: []
    workspaceResourceId: pike_servers.id
  }
}

resource ServiceMap_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'ServiceMap(pike-servers)'
  plan: {
    name: 'ServiceMap(pike-servers)'
    product: 'OMSGallery/ServiceMap'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-servers', 'ServiceMap(pike-servers)')
    ]
    workspaceResourceId: pike_servers.id
  }
}

resource SiteRecovery_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'SiteRecovery(pike-servers)'
  plan: {
    name: 'SiteRecovery(pike-servers)'
    product: 'OMSGallery/SiteRecovery'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-servers', 'SiteRecovery(pike-servers)')
    ]
    workspaceResourceId: pike_servers.id
  }
}

resource SQLAssessment_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'SQLAssessment(pike-servers)'
  plan: {
    name: 'SQLAssessment(pike-servers)'
    product: 'OMSGallery/SQLAssessment'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-servers', 'SQLAssessment(pike-servers)')
    ]
    workspaceResourceId: pike_servers.id
  }
}

resource Updates_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'Updates(pike-servers)'
  plan: {
    name: 'Updates(pike-servers)'
    product: 'OMSGallery/Updates'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-servers', 'Updates(pike-servers)')
    ]
    workspaceResourceId: pike_servers.id
  }
}

resource VMInsights_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'VMInsights(pike-servers)'
  plan: {
    name: 'VMInsights(pike-servers)'
    product: 'OMSGallery/VMInsights'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: []
    workspaceResourceId: pike_servers.id
  }
}

resource WaaSUpdateInsights_pike_servers 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'WaaSUpdateInsights(pike-servers)'
  plan: {
    name: 'WaaSUpdateInsights(pike-servers)'
    product: 'OMSGallery/WaaSUpdateInsights'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-servers', 'WaaSUpdateInsights(pike-servers)')
    ]
    workspaceResourceId: pike_servers.id
  }
}

resource AzureMigrate2100vault_DefaultPolicy 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: AzureMigrate2100vault
  name: 'DefaultPolicy'
  properties: {
    backupManagementType: 'AzureIaasVM'
    instantRPDetails: {}
    instantRpRetentionRangeInDays: 2
    protectedItemsCount: 0
    retentionPolicy: {
      dailySchedule: {
        retentionDuration: {
          count: 30
          durationType: 'Days'
        }
        retentionTimes: [
          '2023-09-28T02:00:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
    }
    schedulePolicy: {
      schedulePolicyType: 'SimpleSchedulePolicy'
      scheduleRunFrequency: 'Daily'
      scheduleRunTimes: [
        '2023-09-28T02:00:00Z'
      ]
      scheduleWeeklyFrequency: 0
    }
    timeZone: 'UTC'
  }
}

resource AzureMigrate2100vault_EnhancedPolicy 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: AzureMigrate2100vault
  name: 'EnhancedPolicy'
  properties: {
    backupManagementType: 'AzureIaasVM'
    instantRPDetails: {}
    instantRpRetentionRangeInDays: 2
    policyType: 'V2'
    protectedItemsCount: 0
    retentionPolicy: {
      dailySchedule: {
        retentionDuration: {
          count: 30
          durationType: 'Days'
        }
        retentionTimes: [
          '2023-09-28T08:00:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
    }
    schedulePolicy: {
      hourlySchedule: {
        interval: 4
        scheduleWindowDuration: 12
        scheduleWindowStartTime: '2023-09-28T08:00:00Z'
      }
      schedulePolicyType: 'SimpleSchedulePolicyV2'
      scheduleRunFrequency: 'Hourly'
    }
    timeZone: 'UTC'
  }
}

resource AzureMigrate2100vault_HourlyLogBackup 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: AzureMigrate2100vault
  name: 'HourlyLogBackup'
  properties: {
    backupManagementType: 'AzureWorkload'
    protectedItemsCount: 0
    settings: {
      isCompression: false
      issqlcompression: false
      timeZone: 'UTC'
    }
    subProtectionPolicy: [
      {
        policyType: 'Full'
        retentionPolicy: {
          dailySchedule: {
            retentionDuration: {
              count: 30
              durationType: 'Days'
            }
            retentionTimes: [
              '2023-09-28T02:00:00Z'
            ]
          }
          retentionPolicyType: 'LongTermRetentionPolicy'
        }
        schedulePolicy: {
          schedulePolicyType: 'SimpleSchedulePolicy'
          scheduleRunFrequency: 'Daily'
          scheduleRunTimes: [
            '2023-09-28T02:00:00Z'
          ]
          scheduleWeeklyFrequency: 0
        }
      }
      {
        policyType: 'Log'
        retentionPolicy: {
          retentionDuration: {
            count: 30
            durationType: 'Days'
          }
          retentionPolicyType: 'SimpleRetentionPolicy'
        }
        schedulePolicy: {
          scheduleFrequencyInMins: 60
          schedulePolicyType: 'LogSchedulePolicy'
        }
      }
    ]
    workLoadType: 'SQLDataBase'
  }
}

resource Pike_Backup_Daily_7DayRetention 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: Pike_Backup
  name: 'Daily-7DayRetention'
  properties: {
    backupManagementType: 'AzureIaasVM'
    instantRPDetails: {}
    instantRpRetentionRangeInDays: 2
    protectedItemsCount: 0
    retentionPolicy: {
      dailySchedule: {
        retentionDuration: {
          count: 7
          durationType: 'Days'
        }
        retentionTimes: [
          '2016-12-21T08:00:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
      weeklySchedule: {
        daysOfTheWeek: [
          'Sunday'
        ]
        retentionDuration: {
          count: 4
          durationType: 'Weeks'
        }
        retentionTimes: [
          '2016-12-21T08:00:00Z'
        ]
      }
    }
    schedulePolicy: {
      schedulePolicyType: 'SimpleSchedulePolicy'
      scheduleRunFrequency: 'Daily'
      scheduleRunTimes: [
        '2016-12-21T08:00:00Z'
      ]
      scheduleWeeklyFrequency: 0
    }
  }
}

resource Pike_Backup_Daily9PMEST_2Inst_90Day 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: Pike_Backup
  name: 'Daily9PMEST-2Inst-90Day'
  properties: {
    backupManagementType: 'AzureIaasVM'
    instantRPDetails: {}
    instantRpRetentionRangeInDays: 2
    policyType: 'V2'
    protectedItemsCount: 0
    retentionPolicy: {
      dailySchedule: {
        retentionDuration: {
          count: 90
          durationType: 'Days'
        }
        retentionTimes: [
          '2025-03-24T21:00:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
    }
    schedulePolicy: {
      dailySchedule: {
        scheduleRunTimes: [
          '2025-03-24T21:00:00Z'
        ]
      }
      schedulePolicyType: 'SimpleSchedulePolicyV2'
      scheduleRunFrequency: 'Daily'
    }
    timeZone: 'Eastern Standard Time'
  }
}

resource Pike_Backup_DefaultPolicy 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: Pike_Backup
  name: 'DefaultPolicy'
  properties: {
    backupManagementType: 'AzureIaasVM'
    instantRPDetails: {}
    instantRpRetentionRangeInDays: 2
    protectedItemsCount: 0
    retentionPolicy: {
      dailySchedule: {
        retentionDuration: {
          count: 90
          durationType: 'Days'
        }
        retentionTimes: [
          '2018-05-29T21:00:00Z'
        ]
      }
      monthlySchedule: {
        retentionDuration: {
          count: 3
          durationType: 'Months'
        }
        retentionScheduleFormatType: 'Weekly'
        retentionScheduleWeekly: {
          daysOfTheWeek: [
            'Sunday'
          ]
          weeksOfTheMonth: [
            'First'
          ]
        }
        retentionTimes: [
          '2018-05-29T21:00:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
    }
    schedulePolicy: {
      schedulePolicyType: 'SimpleSchedulePolicy'
      scheduleRunFrequency: 'Daily'
      scheduleRunTimes: [
        '2018-05-29T21:00:00Z'
      ]
      scheduleWeeklyFrequency: 0
    }
    timeZone: 'Eastern Standard Time'
  }
}

resource Pike_Backup_DefaultPolicy2 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: Pike_Backup
  name: 'DefaultPolicy2'
  properties: {
    backupManagementType: 'AzureIaasVM'
    instantRPDetails: {}
    instantRpRetentionRangeInDays: 2
    protectedItemsCount: 0
    retentionPolicy: {
      dailySchedule: {
        retentionDuration: {
          count: 90
          durationType: 'Days'
        }
        retentionTimes: [
          '2017-10-06T21:30:00Z'
        ]
      }
      monthlySchedule: {
        retentionDuration: {
          count: 3
          durationType: 'Months'
        }
        retentionScheduleFormatType: 'Weekly'
        retentionScheduleWeekly: {
          daysOfTheWeek: [
            'Sunday'
          ]
          weeksOfTheMonth: [
            'First'
          ]
        }
        retentionTimes: [
          '2017-10-06T21:30:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
    }
    schedulePolicy: {
      schedulePolicyType: 'SimpleSchedulePolicy'
      scheduleRunFrequency: 'Daily'
      scheduleRunTimes: [
        '2017-10-06T21:30:00Z'
      ]
      scheduleWeeklyFrequency: 0
    }
    timeZone: 'Eastern Standard Time'
  }
}

resource Pike_Backup_DefaultPolicy3 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: Pike_Backup
  name: 'DefaultPolicy3'
  properties: {
    backupManagementType: 'AzureIaasVM'
    instantRPDetails: {}
    instantRpRetentionRangeInDays: 2
    protectedItemsCount: 0
    retentionPolicy: {
      dailySchedule: {
        retentionDuration: {
          count: 90
          durationType: 'Days'
        }
        retentionTimes: [
          '2018-01-10T21:00:00Z'
        ]
      }
      monthlySchedule: {
        retentionDuration: {
          count: 3
          durationType: 'Months'
        }
        retentionScheduleFormatType: 'Weekly'
        retentionScheduleWeekly: {
          daysOfTheWeek: [
            'Sunday'
          ]
          weeksOfTheMonth: [
            'First'
          ]
        }
        retentionTimes: [
          '2018-01-10T21:00:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
    }
    schedulePolicy: {
      schedulePolicyType: 'SimpleSchedulePolicy'
      scheduleRunFrequency: 'Daily'
      scheduleRunTimes: [
        '2018-01-10T21:00:00Z'
      ]
      scheduleWeeklyFrequency: 0
    }
    timeZone: 'Eastern Standard Time'
  }
}

resource Pike_Backup_HourlyLogBackup 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: Pike_Backup
  name: 'HourlyLogBackup'
  properties: {
    backupManagementType: 'AzureWorkload'
    protectedItemsCount: 0
    settings: {
      isCompression: false
      issqlcompression: false
      timeZone: 'UTC'
    }
    subProtectionPolicy: [
      {
        policyType: 'Full'
        retentionPolicy: {
          dailySchedule: {
            retentionDuration: {
              count: 30
              durationType: 'Days'
            }
            retentionTimes: [
              '2017-11-07T01:00:00Z'
            ]
          }
          retentionPolicyType: 'LongTermRetentionPolicy'
        }
        schedulePolicy: {
          schedulePolicyType: 'SimpleSchedulePolicy'
          scheduleRunFrequency: 'Daily'
          scheduleRunTimes: [
            '2017-11-07T01:00:00Z'
          ]
          scheduleWeeklyFrequency: 0
        }
      }
      {
        policyType: 'Log'
        retentionPolicy: {
          retentionDuration: {
            count: 30
            durationType: 'Days'
          }
          retentionPolicyType: 'SimpleRetentionPolicy'
        }
        schedulePolicy: {
          scheduleFrequencyInMins: 60
          schedulePolicyType: 'LogSchedulePolicy'
        }
      }
    ]
    workLoadType: 'SQLDataBase'
  }
}

resource AzureMigrate2100vault_defaultAlertSetting 'Microsoft.RecoveryServices/vaults/replicationAlertSettings@2026-05-31-preview' = {
  parent: AzureMigrate2100vault
  name: 'defaultAlertSetting'
  properties: {
    customEmailAddresses: []
    sendToOwners: 'DoNotSend'
  }
}

resource Pike_Backup_defaultAlertSetting 'Microsoft.RecoveryServices/vaults/replicationAlertSettings@2026-05-31-preview' = {
  parent: Pike_Backup
  name: 'defaultAlertSetting'
  properties: {
    customEmailAddresses: []
    sendToOwners: 'DoNotSend'
  }
}

resource Pike_Backup_Hyper_V 'Microsoft.RecoveryServices/vaults/replicationFabrics@2026-05-31-preview' = {
  parent: Pike_Backup
  name: 'Hyper-V'
  properties: {
    customDetails: {}
  }
}

resource Pike_Backup_30MinSnapshot_12HrRetention 'Microsoft.RecoveryServices/vaults/replicationPolicies@2026-05-31-preview' = {
  parent: Pike_Backup
  name: '30MinSnapshot-12HrRetention'
  properties: {}
}

resource Pike_Backup_30MinSnapshot_12HrRetention_failback 'Microsoft.RecoveryServices/vaults/replicationPolicies@2026-05-31-preview' = {
  parent: Pike_Backup
  name: '30MinSnapshot-12HrRetention-failback'
  properties: {}
}

resource Pike_Backup_60MinSnapshot_24HrRetention 'Microsoft.RecoveryServices/vaults/replicationPolicies@2026-05-31-preview' = {
  parent: Pike_Backup
  name: '60MinSnapshot-24HrRetention'
  properties: {}
}

resource Pike_Backup_60MinSnapshot_24HrRetention_failback 'Microsoft.RecoveryServices/vaults/replicationPolicies@2026-05-31-preview' = {
  parent: Pike_Backup
  name: '60MinSnapshot-24HrRetention-failback'
  properties: {}
}

resource Pike_Backup_asr_hv_policy 'Microsoft.RecoveryServices/vaults/replicationPolicies@2026-05-31-preview' = {
  parent: Pike_Backup
  name: 'asr_hv_policy'
  properties: {}
}

resource AzureMigrate2100vault_default 'Microsoft.RecoveryServices/vaults/replicationVaultSettings@2026-05-31-preview' = {
  parent: AzureMigrate2100vault
  name: 'default'
  properties: {}
}

resource Pike_Backup_default 'Microsoft.RecoveryServices/vaults/replicationVaultSettings@2026-05-31-preview' = {
  parent: Pike_Backup
  name: 'default'
  properties: {}
}

resource asrhv_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: asrhv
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
    name: 'Standard_GRS'
    tier: 'Standard'
  }
}

resource pikeasr_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikeasr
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
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource pikeasr2_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikeasr2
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
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource pikediagtest_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikediagtest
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

resource pikeiaasdiag_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikeiaasdiag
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

resource pikeiaasdisks_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikeiaasdisks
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
    name: 'Standard_GRS'
    tier: 'Standard'
  }
}

resource pikeiaastest_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikeiaastest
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
    name: 'Standard_GRS'
    tier: 'Standard'
  }
}

resource pikeproddisks_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: pikeproddisks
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

resource Microsoft_Storage_storageAccounts_fileServices_asrhv_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: asrhv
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
    name: 'Standard_GRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_pikeasr_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikeasr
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
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_pikeasr2_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikeasr2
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
    name: 'Standard_RAGRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_pikediagtest_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikediagtest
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

resource Microsoft_Storage_storageAccounts_fileServices_pikeiaasdiag_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikeiaasdiag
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

resource Microsoft_Storage_storageAccounts_fileServices_pikeiaasdisks_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikeiaasdisks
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
    name: 'Standard_GRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_pikeiaastest_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: pikeiaastest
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
    name: 'Standard_GRS'
    tier: 'Standard'
  }
}

resource PatchingSVC_AZUV_DMZSQL_78bfe4bd_09a5_4c04_8733_443fef484ea8_78bfe4bd_09a5_4c04_8733_443fef484ea8 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_AZUV_DMZSQL_78bfe4bd_09a5_4c04_8733_443fef484ea8
  name: '78bfe4bd-09a5-4c04-8733-443fef484ea8'
  properties: {
    vmResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PIKE-STAGINGSERVERS/providers/Microsoft.Compute/virtualMachines/AZUV-DMZSQL'
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_AZUV_DMZWEBSTG_b99a4d53_4189_4212_a1cb_661787913ade_b99a4d53_4189_4212_a1cb_661787913ade 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_AZUV_DMZWEBSTG_b99a4d53_4189_4212_a1cb_661787913ade
  name: 'b99a4d53-4189-4212-a1cb-661787913ade'
  properties: {
    vmResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-stagingservers/providers/Microsoft.Compute/virtualMachines/AZUV-DMZWEBSTG'
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_AnalyticsD_pike_com_e9722688_2771_4e27_afdc_db31f8be3c2c_e9722688_2771_4e27_afdc_db31f8be3c2c 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_AnalyticsD_pike_com_e9722688_2771_4e27_afdc_db31f8be3c2c
  name: 'e9722688-2771-4e27-afdc-db31f8be3c2c'
  properties: {
    vmResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-AnalyticsD'
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_CA_ENT_pike_com_12eb54c7_19d7_4b23_ae31_430c2479d0db_12eb54c7_19d7_4b23_ae31_430c2479d0db 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_CA_ENT_pike_com_12eb54c7_19d7_4b23_ae31_430c2479d0db
  name: '12eb54c7-19d7-4b23-ae31-430c2479d0db'
  properties: {}
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_CMPSS_pike_com_3c45cef3_dee6_475b_91dc_5f04a6bf7129_3c45cef3_dee6_475b_91dc_5f04a6bf7129 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_CMPSS_pike_com_3c45cef3_dee6_475b_91dc_5f04a6bf7129
  name: '3c45cef3-dee6-475b-91dc-5f04a6bf7129'
  properties: {}
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_DMZDC01_pikedmz_local_a431c8ab_22ad_4e34_a0ca_c0630708f0b4_a431c8ab_22ad_4e34_a0ca_c0630708f0b4 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_DMZDC01_pikedmz_local_a431c8ab_22ad_4e34_a0ca_c0630708f0b4
  name: 'a431c8ab-22ad-4e34-a0ca-c0630708f0b4'
  properties: {}
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_dcv_dmzdc02_pikedmz_local_04b116a4_1b02_4fa0_b5f8_da39a4a818c5_04b116a4_1b02_4fa0_b5f8_da39a4a818c5 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_dcv_dmzdc02_pikedmz_local_04b116a4_1b02_4fa0_b5f8_da39a4a818c5
  name: '04b116a4-1b02-4fa0-b5f8-da39a4a818c5'
  properties: {}
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_DMZSQL01_992d10a4_b22b_4b63_8f5b_77dd45129057_992d10a4_b22b_4b63_8f5b_77dd45129057 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_DMZSQL01_992d10a4_b22b_4b63_8f5b_77dd45129057
  name: '992d10a4-b22b-4b63-8f5b-77dd45129057'
  properties: {}
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_DMZSQLNode2_pike_com_5466b74e_b83a_4bfd_81c9_044271bb5a36_5466b74e_b83a_4bfd_81c9_044271bb5a36 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_DMZSQLNode2_pike_com_5466b74e_b83a_4bfd_81c9_044271bb5a36
  name: '5466b74e-b83a-4bfd-81c9-044271bb5a36'
  properties: {}
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_DMZWEBAPPDEV_971affa7_8089_4a51_8f3b_1e2cc78926b5_971affa7_8089_4a51_8f3b_1e2cc78926b5 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_DMZWEBAPPDEV_971affa7_8089_4a51_8f3b_1e2cc78926b5
  name: '971affa7-8089-4a51-8f3b-1e2cc78926b5'
  properties: {}
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_DYNCLSTG2_pike_com_48d5c255_4594_4a66_9bbc_d03817bd9165_48d5c255_4594_4a66_9bbc_d03817bd9165 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_DYNCLSTG2_pike_com_48d5c255_4594_4a66_9bbc_d03817bd9165
  name: '48d5c255-4594-4a66-9bbc-d03817bd9165'
  properties: {
    vmResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PIKE-SQL-STAGING/providers/Microsoft.Compute/virtualMachines/DCV-DYNCLSTG2'
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_FAPPSQL_pike_com_3d2af6d6_7701_4cc9_88e8_63001e8e28b2_3d2af6d6_7701_4cc9_88e8_63001e8e28b2 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_FAPPSQL_pike_com_3d2af6d6_7701_4cc9_88e8_63001e8e28b2
  name: '3d2af6d6-7701-4cc9-88e8-63001e8e28b2'
  properties: {}
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_FINCLSTAGE_pike_com_0135f97d_3060_4249_ab5a_159bf1ba7c89_0135f97d_3060_4249_ab5a_159bf1ba7c89 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_FINCLSTAGE_pike_com_0135f97d_3060_4249_ab5a_159bf1ba7c89
  name: '0135f97d-3060-4249-ab5a-159bf1ba7c89'
  properties: {
    vmResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sql-staging/providers/Microsoft.Compute/virtualMachines/DCV-FINCLSTAGE'
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_FleetwaveD_pike_com_f3d83b9f_2675_42da_bfcc_6f0a8d681c3c_f3d83b9f_2675_42da_bfcc_6f0a8d681c3c 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_FleetwaveD_pike_com_f3d83b9f_2675_42da_bfcc_6f0a8d681c3c
  name: 'f3d83b9f-2675-42da-bfcc-6f0a8d681c3c'
  properties: {
    vmResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-FleetwaveD'
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_FORTICOLLEC_pike_com_93b7626a_21be_4d67_bcfa_5bf96fa618fa_93b7626a_21be_4d67_bcfa_5bf96fa618fa 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_FORTICOLLEC_pike_com_93b7626a_21be_4d67_bcfa_5bf96fa618fa
  name: '93b7626a-21be-4d67-bcfa-5bf96fa618fa'
  properties: {}
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_RPMLDev_pike_com_170c5238_f383_423c_849e_b95752294c6a_170c5238_f383_423c_849e_b95752294c6a 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_RPMLDev_pike_com_170c5238_f383_423c_849e_b95752294c6a
  name: '170c5238-f383-423c-849e-b95752294c6a'
  properties: {
    vmResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-RPMLDev'
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_SHRPTDBDEV_pike_com_1b75df68_745f_4258_87b3_664585667c32_1b75df68_745f_4258_87b3_664585667c32 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_SHRPTDBDEV_pike_com_1b75df68_745f_4258_87b3_664585667c32
  name: '1b75df68-745f-4258-87b3-664585667c32'
  properties: {
    vmResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-SHRPTDBDEV'
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_SQL32DEV_pike_com_1753e138_7451_4853_9c6b_5e890e032562_1753e138_7451_4853_9c6b_5e890e032562 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_SQL32DEV_pike_com_1753e138_7451_4853_9c6b_5e890e032562
  name: '1753e138-7451-4853-9c6b-5e890e032562'
  properties: {
    vmResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-SQL32DEV'
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_SQLCLSTAGE_pike_com_0a34cba3_5f9c_49b8_a62b_16ed44aae65f_0a34cba3_5f9c_49b8_a62b_16ed44aae65f 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_SQLCLSTAGE_pike_com_0a34cba3_5f9c_49b8_a62b_16ed44aae65f
  name: '0a34cba3-5f9c-49b8-a62b-16ed44aae65f'
  properties: {
    vmResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sql-staging/providers/Microsoft.Compute/virtualMachines/DCV-SQLCLSTAGE'
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_SQLStorDMZ_abb2e6b2_f985_4761_8be8_a60a44bb3e85_abb2e6b2_f985_4761_8be8_a60a44bb3e85 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_SQLStorDMZ_abb2e6b2_f985_4761_8be8_a60a44bb3e85
  name: 'abb2e6b2-f985-4761-8be8-a60a44bb3e85'
  properties: {}
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_SQLSTRMDEV_pike_com_1725f40b_3695_4083_9323_bc2bdf46bbef_1725f40b_3695_4083_9323_bc2bdf46bbef 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_SQLSTRMDEV_pike_com_1725f40b_3695_4083_9323_bc2bdf46bbef
  name: '1725f40b-3695-4083-9323-bc2bdf46bbef'
  properties: {
    vmResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-SQLSTRMDEV'
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_TFSDEV_pike_com_18457d41_119c_4ff9_bbfa_d105174cbf44_18457d41_119c_4ff9_bbfa_d105174cbf44 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_TFSDEV_pike_com_18457d41_119c_4ff9_bbfa_d105174cbf44
  name: '18457d41-119c-4ff9-bbfa-d105174cbf44'
  properties: {
    vmResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-TFSDEV'
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_WEBDEV_pike_com_e60f9b64_9c70_4d23_83e3_22f496926eee_e60f9b64_9c70_4d23_83e3_22f496926eee 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_WEBDEV_pike_com_e60f9b64_9c70_4d23_83e3_22f496926eee
  name: 'e60f9b64-9c70-4d23-83e3-22f496926eee'
  properties: {
    vmResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PIKE-DEVELOPEMENTSERVERS/providers/Microsoft.Compute/virtualMachines/DCV-WEBDEV'
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_WEBDEVSQL_pike_com_c3b99df0_d39b_4cb5_8705_2a6bbf2aad82_c3b99df0_d39b_4cb5_8705_2a6bbf2aad82 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_WEBDEVSQL_pike_com_c3b99df0_d39b_4cb5_8705_2a6bbf2aad82
  name: 'c3b99df0-d39b-4cb5-8705-2a6bbf2aad82'
  properties: {
    vmResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PIKE-DEVELOPEMENTSERVERS/providers/Microsoft.Compute/virtualMachines/DCV-WEBDEVSQL'
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_WEBSTG_pike_com_aa556bdc_bf97_46ad_8b10_c86fb81eb045_aa556bdc_bf97_46ad_8b10_c86fb81eb045 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_WEBSTG_pike_com_aa556bdc_bf97_46ad_8b10_c86fb81eb045
  name: 'aa556bdc-bf97-46ad-8b10-c86fb81eb045'
  properties: {
    vmResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PIKE-STAGINGSERVERS/providers/Microsoft.Compute/virtualMachines/DCV-WEBSTG'
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_WEBSTGSQL_pike_com_afbf3ebf_d1e5_42e3_92b1_1667edea70e0_afbf3ebf_d1e5_42e3_92b1_1667edea70e0 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_WEBSTGSQL_pike_com_afbf3ebf_d1e5_42e3_92b1_1667edea70e0
  name: 'afbf3ebf-d1e5-42e3-92b1-1667edea70e0'
  properties: {
    vmResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PIKE-SQL-STAGING/providers/Microsoft.Compute/virtualMachines/DCV-WEBSTGSQL'
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_azure_and_patch_5 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'azure and patch 5'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-10-19T13:57:16.54+00:00'
      description: null
      expiryTime: '2019-10-19T10:23:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2019-10-19T13:57:16.54+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-19T10:23:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    error: {
      code: null
      message: 'You have requested to create an update configuration on a machine that is not registered for Update Management.  Assure that the machine is registered for Update Management.  Machine Name(s) or Id(s): MTA-WEBDQR.pike.com.'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: [
        DCV_RPML01.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-T4E'
      ]
      duration: 'PT6H'
      nonAzureComputerNames: [
        'DCV-PRTGPRBPR2.pike.com'
        'DCV-PRTGPRBPR3.pike.com'
        'DCV-FILE01.pike.com'
        'PORTV-FILE01.pike.com'
        'DCV-TALEOCONN.pike.com'
        'DCV-PRTGPRBPR4.pike.com'
        'DCV-PRTGPRBIN.pike.com'
        'DCV-PRTGPRBSQL.pike.com'
        'DCV-PRTGPRBPR7.pike.com'
        'DCV-PRTGPRBPR6.pike.com'
        'DCV-PRTGPRBDV1.pike.com'
        'DCV-PRTGPRBATT.pike.com'
        'DCV-PRTGPRBADM.pike.com'
        'DCV-IT-FILE01.pike.com'
        'DCV-PRTGPRBDV3.pike.com'
        'DCV-VDI-File01.pike.com'
        'DCV-REPORTSINV.pike.com'
        'DCV-TERM01.pike.com'
        'MTA-WEBDQR.pike.com'
        'DCV-PRTGPRBPR1.pike.com'
        'DCV-PRTGPRBDV5.pike.com'
        'DCV-PRTGPRBVDI.pike.com'
        'DCV-PRTGPRBDV4.pike.com'
        'DCV-PRTGPRBEXC.pike.com'
        'WILV-FILE01.pike.com'
        'DCV-PRTGPRBDV2.pike.com'
        'DCV-PRTGPRBPR5.pike.com'
        'DCV-PRTGPRBXEN.pike.com'
        'DCV-PRTGPRBPR8.pike.com'
      ]
      operatingSystem: 'Windows'
      targets: {
        azureQueries: [
          {
            locations: []
            scope: [
              '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Perimeter'
              '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-PerimeterProd'
              '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers'
            ]
            tagSettings: {
              filterOperator: 'All'
              tags: {}
            }
          }
        ]
      }
      windows: {
        includedUpdateClassifications: 'Critical'
        rebootSetting: 'Never'
      }
    }
  }
}

resource PatchingSVC_patch_6 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'patch 6'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-10-19T13:58:35.767+00:00'
      description: null
      expiryTime: '2019-10-20T06:27:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2019-10-20T03:45:33.74+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-20T06:27:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: [
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/AZUV-DC01'
        DCV_STMLW.id
      ]
      duration: 'PT6H'
      nonAzureComputerNames: [
        'ADDV-DC01.pike.com'
        'ATLV-DC01.pike.com'
        'AUSTV-DC01.pike.com'
        'CINV-DC01.pike.com'
        'CLEV-DC01.pike.com'
        'CLVV-DC01.pike.com'
        'COLV-DC01.pike.com'
        'DCV-DC01.pike.com'
        'DENV-DC01.pike.com'
        'EXTV-DC01.pike.com'
        'FTLV-DC01.pike.com'
        'GLEV-DC01.pike.com'
        'LITV-DC01.pike.com'
        'LOLV-DC01.pike.com'
        'LONV-DC01.pike.com'
        'LOUV-DC01.pike.com'
        'MANV-DC01.pike.com'
        'MGAV-DC01.pike.com'
        'MTA-HYPER01.pike.com'
        'MTAV-DC01.pike.com'
        'NASV-DC01.pike.com'
        'PBGV-DC01.pike.com'
        'PHXV-DC01.pike.com'
        'PINV-DC01.pike.com'
        'ROAV-DC01.pike.com'
        'SHRV-DC01.pike.com'
        'UPLV-DC01.pike.com'
      ]
      operatingSystem: 'Windows'
      targets: {}
      windows: {
        excludedKbNumbers: []
        includedKbNumbers: []
        includedUpdateClassifications: 'Critical'
        rebootSetting: 'Never'
      }
    }
  }
}

resource PatchingSVC_Patch_6_2 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'Patch 6 2'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-10-20T14:22:48.15+00:00'
      description: null
      expiryTime: '2019-10-20T10:51:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2019-10-20T14:22:48.15+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-20T10:51:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: [
        DCV_STMLW.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/AZUV-DC01'
      ]
      duration: 'PT4H40M'
      nonAzureComputerNames: [
        'CLEV-DC01.pike.com'
        'ROAV-DC01.pike.com'
        'ATLV-DC01.pike.com'
        'COLV-DC01.pike.com'
        'MANV-DC01.pike.com'
        'CLVV-DC01.pike.com'
        'PINV-DC01.pike.com'
        'SHRV-DC01.pike.com'
        'DENV-DC01.pike.com'
        'DCV-DC01.pike.com'
        'MTAV-DC01.pike.com'
        'EXTV-DC01.pike.com'
        'MTA-HYPER01.pike.com'
        'LITV-DC01.pike.com'
        'PBGV-DC01.pike.com'
        'ADDV-DC01.pike.com'
        'CINV-DC01.pike.com'
        'GLEV-DC01.pike.com'
        'PHXV-DC01.pike.com'
        'AUSTV-DC01.pike.com'
        'LOUV-DC01.pike.com'
        'LONV-DC01.pike.com'
        'UPLV-DC01.pike.com'
        'FTLV-DC01.pike.com'
        'LOLV-DC01.pike.com'
        'MGAV-DC01.pike.com'
        'NASV-DC01.pike.com'
      ]
      operatingSystem: 'Windows'
      windows: {
        includedUpdateClassifications: 'Critical, Security'
        rebootSetting: 'IfRequired'
      }
    }
  }
}

resource PatchingSVC_Patch_Prod_1 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'Patch Prod 1'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-10-19T13:53:15.61+00:00'
      description: null
      expiryTime: '2019-10-19T10:22:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2019-10-19T13:53:15.61+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-19T10:22:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    error: {
      code: null
      message: 'You have requested to create an update configuration on a machine that is not registered for Update Management.  Assure that the machine is registered for Update Management.  Machine Name(s) or Id(s): /subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-ADMGR.'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: [
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-FleetwaveD'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-LANSWPR'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-Gridasterm'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-Carousel'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-ERWIN'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-INTRNLWWW1'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-AnalyticsD'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-ADMGR'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sql-production/providers/Microsoft.Compute/virtualMachines/DCV-Zonar'
        DCV_APP.id
      ]
      duration: 'PT6H'
      nonAzureComputerNames: [
        'COMV-PRINT02.pike.com'
        'CLEV-PRINT01.pike.com'
        'DCV-APPSENSE.pike.com'
        'DCV-FILE01.pike.com'
        'NASV-PRINT01.pike.com'
        'LONV-PRINT01.pike.com'
        'PITTV-PRINT01.pike.com'
        'COLV-PRINT01.pike.com'
        'PBGV-PRINT01.pike.com'
        'MGAV-PRINT01.pike.com'
        'PHXV-PRINT01.pike.com'
        'DENV-PRINT01.pike.com'
        'DCV-KMS01.pike.com'
        'DCV-ULTISQL.pike.com'
        'EXTV-PRINT01.pike.com'
        'PINV-PRINT01.pike.com'
        'DCV-IT-FILE01.pike.com'
        'DCV-CA-WEB.pike.com'
        'CHARV-PRINT01.pike.com'
        'OWFV-PRINT01.pike.com'
        'DCV-KOFAX.pike.com'
        'DCV-EVAULTPORT.pike.com'
        'CINV-PRINT01.pike.com'
        'CREV-PRINT01.pike.com'
        'JKNV-PRINT01.pike.com'
        'BLAV-PRINT01.pike.com'
        'DCV-FORTICOLLEC.pike.com'
        'DCV-ADFS01.pike.com'
        'LITV-PRINT01.pike.com'
        'GLEV-PRINT01.pike.com'
        'DCV-FTP01.pike.com'
        'DCV-ADFS02.pike.com'
        'LOUV-PRINT01.pike.com'
        'DCV-CERT01.pike.com'
        'CLVV-PRINT01.pike.com'
        'MANV-PRINT01.pike.com'
        'DCV-EXCH2K16.pike.com'
        'LAKV-PRINT01.pike.com'
        'DULV-PRINT01.pike.com'
      ]
      operatingSystem: 'Windows'
      windows: {
        includedUpdateClassifications: 'Critical'
        rebootSetting: 'Never'
      }
    }
  }
}

resource PatchingSVC_Prod_5_try_2 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'Prod 5 try 2'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-10-19T22:09:13.86+00:00'
      description: null
      expiryTime: '2019-10-19T18:38:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2019-10-19T22:09:13.86+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-19T18:38:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    error: {
      code: null
      message: 'You have requested to create an update configuration on a machine that is not registered for Update Management.  Assure that the machine is registered for Update Management.  Machine Name(s) or Id(s): MTA-WEBDQR.pike.com.'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: [
        DCV_RPML01.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-T4E'
      ]
      duration: 'PT6H'
      nonAzureComputerNames: [
        'DCV-PRTGPRBPR7.pike.com'
        'DCV-TERM01.pike.com'
        'DCV-PRTGPRBDV3.pike.com'
        'DCV-PRTGPRBPR8.pike.com'
        'DCV-PRTGPRBATT.pike.com'
        'DCV-PRTGPRBPR2.pike.com'
        'DCV-PRTGPRBDV5.pike.com'
        'DCV-FILE01.pike.com'
        'DCV-TALEOCONN.pike.com'
        'DCV-PRTGPRBDV1.pike.com'
        'PORTV-FILE01.pike.com'
        'DCV-PRTGPRBPR1.pike.com'
        'DCV-PRTGPRBDV2.pike.com'
        'DCV-PRTGPRBPR3.pike.com'
        'DCV-REPORTSINV.pike.com'
        'DCV-PRTGPRBPR5.pike.com'
        'DCV-PRTGPRBVDI.pike.com'
        'DCV-PRTGPRBIN.pike.com'
        'DCV-PRTGPRBADM.pike.com'
        'DCV-PRTGPRBSQL.pike.com'
        'DCV-PRTGPRBDV4.pike.com'
        'DCV-PRTGPRBXEN.pike.com'
        'DCV-PRTGPRBPR4.pike.com'
        'DCV-PRTGPRBPR6.pike.com'
        'DCV-IT-FILE01.pike.com'
        'WILV-FILE01.pike.com'
        'DCV-VDI-File01.pike.com'
        'MTA-WEBDQR.pike.com'
        'DCV-PRTGPRBEXC.pike.com'
      ]
      operatingSystem: 'Windows'
      windows: {
        includedUpdateClassifications: 'Critical'
        rebootSetting: 'Never'
      }
    }
  }
}

resource PatchingSVC_prod05 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'prod05'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-10-20T02:55:29.213+00:00'
      description: null
      expiryTime: '2019-10-19T23:24:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2019-10-20T02:55:29.213+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-19T23:24:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    error: {
      code: null
      message: 'You have requested to create an update configuration on a machine that is not registered for Update Management.  Assure that the machine is registered for Update Management.  Machine Name(s) or Id(s): MTA-WEBDQR.pike.com.'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: [
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-T4E'
        DCV_RPML01.id
      ]
      duration: 'PT2H'
      nonAzureComputerNames: [
        'DCV-PRTGPRBIN.pike.com'
        'DCV-PRTGPRBADM.pike.com'
        'DCV-PRTGPRBPR4.pike.com'
        'MTA-WEBDQR.pike.com'
        'DCV-PRTGPRBDV3.pike.com'
        'DCV-PRTGPRBVDI.pike.com'
        'DCV-IT-FILE01.pike.com'
        'DCV-PRTGPRBPR8.pike.com'
        'DCV-VDI-File01.pike.com'
        'DCV-PRTGPRBPR1.pike.com'
        'DCV-PRTGPRBDV5.pike.com'
        'DCV-PRTGPRBATT.pike.com'
        'DCV-FILE01.pike.com'
        'DCV-PRTGPRBPR3.pike.com'
        'DCV-PRTGPRBDV4.pike.com'
        'PORTV-FILE01.pike.com'
        'DCV-PRTGPRBPR6.pike.com'
        'DCV-PRTGPRBXEN.pike.com'
        'DCV-PRTGPRBSQL.pike.com'
        'DCV-TERM01.pike.com'
        'DCV-TALEOCONN.pike.com'
        'DCV-REPORTSINV.pike.com'
        'DCV-PRTGPRBPR7.pike.com'
        'DCV-PRTGPRBPR2.pike.com'
        'DCV-PRTGPRBPR5.pike.com'
        'DCV-PRTGPRBDV1.pike.com'
        'DCV-PRTGPRBEXC.pike.com'
        'DCV-PRTGPRBDV2.pike.com'
        'WILV-FILE01.pike.com'
      ]
      operatingSystem: 'Windows'
      windows: {
        includedUpdateClassifications: 'Critical'
        rebootSetting: 'IfRequired'
      }
    }
  }
}

resource AZUV_DC01NEW 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'AZUV-DC01NEW'
  properties: {
    availabilitySet: {
      id: UIPath_availabilitySet.id
    }
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: azuv_dc01new125.id
          properties: {
            deleteOption: 'Delete'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'AZUV-DC01NEW'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          enableHotpatching: false
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    storageProfile: {
      dataDisks: []
      diskControllerType: 'SCSI'
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2019-datacenter-gensecond'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'AZUV-DC01NEW_OsDisk_1_58150647b3c04461800cdc631d6c540f')
          storageAccountType: 'Premium_LRS'
        }
        name: 'AZUV-DC01NEW_OsDisk_1_58150647b3c04461800cdc631d6c540f'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'dc-friday'
  }
}

resource DCV_Airwatch 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-Airwatch'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikeiaasdisks.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D4s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_airwatch899.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-Airwatch'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-Airwatch_OsDisk_1_6fd525e8977a4d5299df25c1ffaf68db')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-Airwatch_OsDisk_1_6fd525e8977a4d5299df25c1ffaf68db'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'Application'
    aum: 'prod'
  }
  dependsOn: [
    pikeiaasdisks
  ]
}

resource DCV_Deloitte16 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-Deloitte16'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikeiaasdisks.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_deloitte16167.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-Deloitte16'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-Deloitte16_584d05fe5701431b8f93c6f3205b74f1')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-Deloitte16_584d05fe5701431b8f93c6f3205b74f1'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'prod'
  }
  dependsOn: [
    pikeiaasdisks
  ]
}

resource DCV_LIC_IPSC 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-LIC-IPSC'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikeiaasdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_lic_ipsc335.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-LIC-IPSC'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-LIC-IPSC_cedb93371bc848bb8454c3a906f0d8ef')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-LIC-IPSC_cedb93371bc848bb8454c3a906f0d8ef'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'IPSC'
    aum: 'prod'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource DCV_LIC_MILSOFT 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-LIC-MILSOFT'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikeiaasdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_lic_milsoft3.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'Padmin'
      computerName: 'DCV-LIC-MILSOFT'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-LIC-MILSOFT_503738f660db41b785818c76c548148b')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-LIC-MILSOFT_503738f660db41b785818c76c548148b'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'Milsoft'
    aum: 'prod'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource DCV_LIC_RDS_16 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-LIC-RDS-16'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikeiaasdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_lic_rds_16493.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-LIC-RDS-16'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-LIC-RDS-16_OsDisk_1_ee80fddd90244184a19df76dcf024aec')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-LIC-RDS-16_OsDisk_1_ee80fddd90244184a19df76dcf024aec'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'prod'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource DCV_RPML01 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-RPML01'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikeiaasdisks.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D4s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_rpml01177.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-RPML01'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-RPML01_9e90004c53d946d8946f0f24dc4d8922')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-RPML01_9e90004c53d946d8946f0f24dc4d8922'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'prod'
  }
  dependsOn: [
    pikeiaasdisks
  ]
}

resource DCV_SageApp 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-SageApp'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikeiaasdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D4s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_sageapp846.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-SageApp'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: [
        {
          caching: 'ReadOnly'
          createOption: 'Empty'
          diskSizeGB: 500
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-SageApp-20171213-135232_9864d83c227d410fbd14c49d4596e257')
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-SageApp-20171213-135232_9864d83c227d410fbd14c49d4596e257'
          toBeDetached: false
        }
        {
          caching: 'None'
          createOption: 'Attach'
          diskSizeGB: 512
          lun: 1
          managedDisk: {
            id: resourceId(
              'Microsoft.Compute/disks',
              'DCV-SageApp_DCV-TRACKER-SQL-20180810-215231_41675fb6c19b4d7296eb62b8767a7f7c'
            )
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-SageApp_DCV-TRACKER-SQL-20180810-215231_41675fb6c19b4d7296eb62b8767a7f7c'
          toBeDetached: false
        }
      ]
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 256
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-SageApp_833ef6fddbd14263b73268661572842f')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-SageApp_833ef6fddbd14263b73268661572842f'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'prod'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource DCV_SSRS01 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-SSRS01'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikeiaasdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D4s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_ssrs01300.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-SSRS01'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-SSRS01_85fe29e03264458f95c048b542396b6f')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-SSRS01_85fe29e03264458f95c048b542396b6f'
        osType: 'Windows'
      }
    }
  }
  tags: {
    aum: 'prod'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource DCV_TRACKER_APP 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-TRACKER-APP'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikeiaasdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_tracker_app477.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-TRACKER-APP'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: []
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-TRACKER-APP_edefb0c6d7414c0d884d11593d6098dc')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-TRACKER-APP_edefb0c6d7414c0d884d11593d6098dc'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'Tracker'
    aum: 'prod'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pike_servers_1534345b_3ac1_4d0f_a370_3868d8c6c7d0_366820f8_e47d_4181_a99f_dab95a31a369_d8644da2_387c_4ff7_9352_e2adf0bc64f0 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'pike-servers|1534345b-3ac1-4d0f-a370-3868d8c6c7d0|366820f8-e47d-4181-a99f-dab95a31a369|d8644da2-387c-4ff7-9352-e2adf0bc64f0'
  properties: {
    actions: {
      actionGroups: [
        pike_servers_ag_1.id
      ]
    }
    criteria: {
      allOf: [
        {
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'SecurityEvent | where (EventID == 1102 or EventID == 517) and EventSourceName == "Microsoft-Windows-Eventlog" | summarize AggregatedValue = count() by Computer\n// Oql: Type=SecurityEvent (EventID=1102 OR EventID=517) EventSourceName=Microsoft-Windows-Eventlog | measure count() by Computer'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    description: 'System logs cleared by a user'
    displayName: 'Cleared event logs'
    enabled: false
    evaluationFrequency: 'PT5M'
    scopes: [
      pike_servers.id
    ]
    severity: 0
    windowSize: 'PT5M'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.OperationalInsights/workspaces/pike-servers': 'Resource'
  }
}

resource pike_servers_29bdfef6_e103_4b30_baaa_b67457cb58cd_d5e3f3fa_3d9a_434e_99d6_cfd8f82b952d_cd66a673_117a_46ee_9288_342752d1dc0b 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'pike-servers|29bdfef6-e103-4b30-baaa-b67457cb58cd|d5e3f3fa-3d9a-434e-99d6-cfd8f82b952d|cd66a673-117a-46ee-9288-342752d1dc0b'
  properties: {
    actions: {
      actionGroups: [
        pike_servers_AG_2.id
      ]
    }
    criteria: {
      allOf: [
        {
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'ProtectionStatus | where ThreatStatusRank > 199 and ThreatStatusRank != 470 | summarize Rank = max(ThreatStatusRank) by Computer | limit 50000\n// Oql: Type=ProtectionStatus ThreatStatusRank > 199 ThreatStatusRank != 470 | measure max(ThreatStatusRank) as Rank by Computer | Top 50000'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    description: 'These computers that are currently are compromised for one or more threats detected by the malware assessment solution. Administrator should review the malware assessment solution dashboard for further information regarding these threats.'
    displayName: 'Computers with detected threats'
    enabled: false
    evaluationFrequency: 'PT5M'
    scopes: [
      pike_servers.id
    ]
    severity: 0
    windowSize: 'PT5M'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.OperationalInsights/workspaces/pike-servers': 'Resource'
  }
}

resource pike_servers_45f9ffec_7d71_4b3c_94bc_38ca28835015_555e50b4_4522_4afa_bed1_6b961314be0c_c0030602_d813_419d_9820_1d577183fba4 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'pike-servers|45f9ffec-7d71-4b3c-94bc-38ca28835015|555e50b4-4522-4afa-bed1-6b961314be0c|c0030602-d813-419d-9820-1d577183fba4'
  properties: {
    actions: {
      actionGroups: [
        pike_servers_ag_1.id
      ]
    }
    criteria: {
      allOf: [
        {
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'SecurityEvent | where EventID == 4723 or EventID == 4724 | summarize AggregatedValue = count() by TargetAccount\n// Oql: Type=SecurityEvent EventID=4723 OR EventID=4724 | Measure Count() by TargetAccount'
          threshold: json('10')
          timeAggregation: 'Count'
        }
      ]
    }
    description: 'this is for 10 failed attempts in a 15 min timespan'
    displayName: 'Failed passsword resets'
    enabled: false
    evaluationFrequency: 'PT15M'
    scopes: [
      pike_servers.id
    ]
    severity: 0
    windowSize: 'PT15M'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.OperationalInsights/workspaces/pike-servers': 'Resource'
  }
}

resource pike_servers_46158869_1cd6_47ac_96e0_90ce26415e69_ca0b5e30_bc08_4f62_8c78_c60707beeeb0_8a329309_95a0_41e8_87da_9a2981cba946 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'pike-servers|46158869-1cd6-47ac-96e0-90ce26415e69|ca0b5e30-bc08-4f62-8c78-c60707beeeb0|8a329309-95a0-41e8-87da-9a2981cba946'
  properties: {
    actions: {
      actionGroups: [
        pike_servers_AG_2.id
      ]
    }
    criteria: {
      allOf: [
        {
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'SecurityEvent | where (EventID == 1102 or EventID == 517) and EventSourceName == "Microsoft-Windows-Eventlog" | summarize AggregatedValue = count() by Computer\n// Oql: Type=SecurityEvent (EventID=1102 OR EventID=517) EventSourceName=Microsoft-Windows-Eventlog | measure count() by Computer'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    description: 'The security event log on these computers was cleaned. It might be a result of a valid administrator procedure or an attacker trying to masquerade his steps. Investigate if this is part of regular administrative procedure or if it was done without authorization.'
    displayName: 'Computers with cleaned event logs'
    enabled: false
    evaluationFrequency: 'PT5M'
    scopes: [
      pike_servers.id
    ]
    severity: 0
    windowSize: 'PT5M'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.OperationalInsights/workspaces/pike-servers': 'Resource'
  }
}

resource pike_servers_6fd54b57_39b7_4df0_a34e_d8ff68dbc178_9d4ca5f5_e777_4de3_9a60_13dad2f932f6_df0e0436_9d80_4019_8589_d277eaa814e4 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'pike-servers|6fd54b57-39b7-4df0-a34e-d8ff68dbc178|9d4ca5f5-e777-4de3-9a60-13dad2f932f6|df0e0436-9d80-4019-8589-d277eaa814e4'
  properties: {
    actions: {
      actionGroups: [
        pike_servers_AG_2.id
      ]
    }
    criteria: {
      allOf: [
        {
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'SecurityEvent | where EventID == 4624 and (LogonType == 10 or LogonType == 3) and TargetUserName == "Guest" | summarize AggregatedValue = count() by Computer\n// Oql: Type=SecurityEvent EventID=4624 (LogonType=10 or LogonType=3) TargetUserName="Guest" | Measure count() by Computer'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    description: 'It was detected that these computers have the guest account enabled and one or more attempts to use this account to logon were performed. For security reasons it is recommended to disable this account since there are still many attacks that are still exploiting known vulnerabilities that were already fixed.'
    displayName: 'Computers with guest account logons'
    enabled: false
    evaluationFrequency: 'PT5M'
    scopes: [
      pike_servers.id
    ]
    severity: 0
    windowSize: 'PT5M'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.OperationalInsights/workspaces/pike-servers': 'Resource'
  }
}

resource pike_servers_8d64dfd6_1947_4913_9738_4153775c3206_ceabd7ec_2d54_4ee0_b5ec_3ca7398ce7ba_a3af49ec_c5c4_4d76_9a16_0b376d8ea1a2 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'pike-servers|8d64dfd6-1947-4913-9738-4153775c3206|ceabd7ec-2d54-4ee0-b5ec-3ca7398ce7ba|a3af49ec-c5c4-4d76-9a16-0b376d8ea1a2'
  properties: {
    actions: {
      actionGroups: [
        pike_servers_ag_1.id
      ]
    }
    criteria: {
      allOf: [
        {
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'union (search isnotempty(MaliciousIP) and Direction == "Outbound" | extend Type = $table | where Type == "WireData"), (search isnotempty(MaliciousIP) and CommunicationDirection == "SEND" | extend Type = $table | where Type == "WindowsFirewall") | summarize Count = count() by MaliciousIP\r\n// Oql: MaliciousIP>0 (Type=WireData AND Direction= Outbound) OR (Type=WindowsFirewall AND CommunicationDirection=SEND) | measure count() as Count by MaliciousIP'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    description: 'A suspicious activity was originated from these computers. An outbound access to a suspicious IP address was performed. Such traffic might result from a malicious code or activity that is leaking information or contact malware command and control. It is recommended to review the threat intelligence center for further understanding of this threat.'
    displayName: 'Distinct malicious IP addresses accessed'
    enabled: false
    evaluationFrequency: 'PT5M'
    scopes: [
      pike_servers.id
    ]
    severity: 0
    windowSize: 'PT5M'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.OperationalInsights/workspaces/pike-servers': 'Resource'
  }
}

resource pike_servers_a651911f_d08b_468a_92bd_af63f456316b_5a960d98_ce51_4d06_a518_5a12a1deb435_adfcdfeb_ef62_42a8_8c97_e1e37d553b99 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'pike-servers|a651911f-d08b-468a-92bd-af63f456316b|5a960d98-ce51-4d06-a518-5a12a1deb435|adfcdfeb-ef62-42a8-8c97-e1e37d553b99'
  properties: {
    actions: {
      actionGroups: [
        pike_servers_ag_1.id
      ]
    }
    criteria: {
      allOf: [
        {
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'union (search isnotempty(MaliciousIP) and (isnotempty(RemoteIPCountry) or isnotempty(MaliciousIPCountry)) and Direction == "Outbound" | extend Type = $table | where Type == "WireData"), (search isnotempty(MaliciousIP) and (isnotempty(RemoteIPCountry) or isnotempty(MaliciousIPCountry)) and CommunicationDirection == "SEND" | extend Type = $table | where Type == "WindowsFirewall"), (search isnotempty(MaliciousIP) and (isnotempty(RemoteIPCountry) or isnotempty(MaliciousIPCountry)) and CommunicationDirection == "Outbound" | extend Type = $table | where Type == "CommonSecurityLog") | summarize AggregatedValue = count() by Computer\r\n// Oql: MaliciousIP=* AND (RemoteIPCountry=* OR MaliciousIPCountry=*) AND ((Type=WireData AND Direction=Outbound) OR (Type=WindowsFirewall AND CommunicationDirection=SEND) OR (Type=CommonSecurityLog AND CommunicationDirection=Outbound)) | measure count() by Computer'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    description: 'Malicious IP Traffic on a Server'
    displayName: 'Malicious IP Traffic'
    enabled: false
    evaluationFrequency: 'PT15M'
    scopes: [
      pike_servers.id
    ]
    severity: 0
    windowSize: 'PT15M'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.OperationalInsights/workspaces/pike-servers': 'Resource'
  }
}

resource pike_servers_b0ddc255_8e94_470b_a1e2_ced00346996a_091b26a4_2b79_4ba9_83fe_22c700952fa6_0f29614b_75e8_4262_a31a_3c80c043b732 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'pike-servers|b0ddc255-8e94-470b-a1e2-ced00346996a|091b26a4-2b79-4ba9-83fe-22c700952fa6|0f29614b-75e8-4262-a31a-3c80c043b732'
  properties: {
    actions: {
      actionGroups: [
        pike_servers_AG_2.id
      ]
    }
    criteria: {
      allOf: [
        {
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'Update | where UpdateState =~ "Needed" and iff(isnotnull(toint(Optional)), Optional == false, Optional == "false") == true and Classification == "Security Updates" and iff(isnotnull(toint(Approved)), Approved != false, Approved != "false") == true | summarize AggregatedValue = count() by Computer\n// Oql: Type=Update UpdateState=Needed Optional=false Classification="Security Updates" Approved!=false | measure count() by Computer'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    description: 'These computers do not have the latest security updates installed. There are many attacks that are exploiting known vulnerabilities that were already fixed, therefore it is strongly recommended to always have your computers up to date.'
    displayName: 'Computers missing security updates'
    enabled: false
    evaluationFrequency: 'PT5M'
    scopes: [
      pike_servers.id
    ]
    severity: 0
    windowSize: 'PT5M'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.OperationalInsights/workspaces/pike-servers': 'Resource'
  }
}

resource pike_servers_b7b22c2c_84c5_425c_8587_dd97cd4e1550_79fed495_accc_4ae1_b074_fcb24b76a97d_7a49aed2_5e9d_40cc_92fa_e95ee401641d 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'pike-servers|b7b22c2c-84c5-425c-8587-dd97cd4e1550|79fed495-accc-4ae1-b074-fcb24b76a97d|7a49aed2-5e9d-40cc-92fa-e95ee401641d'
  properties: {
    actions: {
      actionGroups: [
        pike_servers_ag_1.id
      ]
    }
    criteria: {
      allOf: [
        {
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'ProtectionStatus | where ThreatStatusRank != 150 and ThreatStatusRank != 470 | summarize Rank = max(ThreatStatusRank) by Computer | limit 50000 | sort by Rank desc\n// Oql: Type=ProtectionStatus ThreatStatusRank != 150 ThreatStatusRank != 470 | measure max(ThreatStatusRank) as Rank by Computer | Top 50000 | sort Rank desc'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    description: 'Servers with detected threats'
    displayName: 'Servers with detected threats'
    enabled: false
    evaluationFrequency: 'PT15M'
    scopes: [
      pike_servers.id
    ]
    severity: 0
    windowSize: 'PT15M'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.OperationalInsights/workspaces/pike-servers': 'Resource'
  }
}

resource pike_servers_da475abb_f945_4dbb_8e7e_3c59177e4e3a_d7944d17_0824_405c_b018_bc5dd5f52e80_36d642c5_31f0_4654_bda9_fed97433dc95 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'pike-servers|da475abb-f945-4dbb-8e7e-3c59177e4e3a|d7944d17-0824-405c-b018-bc5dd5f52e80|36d642c5-31f0-4654-bda9-fed97433dc95'
  properties: {
    actions: {
      actionGroups: [
        pike_servers_ag_1.id
      ]
    }
    criteria: {
      allOf: [
        {
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'ADReplicationResult | where LastSyncResult != 0 | summarize AggregatedValue = count() by SourceServer\n// Oql: Type=ADReplicationResult LastSyncResult!=0 | measure count() by SourceServer'
          threshold: json('1')
          timeAggregation: 'Count'
        }
      ]
    }
    description: 'AD Replication Failure'
    displayName: 'AD Replication Failure'
    enabled: true
    evaluationFrequency: 'PT15M'
    scopes: [
      pike_servers.id
    ]
    severity: 0
    windowSize: 'PT15M'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.OperationalInsights/workspaces/pike-servers': 'Resource'
  }
}

resource pike_servers_e4315674_49ae_4fcf_ba0e_ef9be27ef61a_ff42527b_48fc_4faa_9d46_3d1a07df30e9_9e88ef7e_ec17_4a0c_867c_db223ff80d5b 'microsoft.insights/scheduledqueryrules@2026-03-01' = {
  location: 'eastus'
  name: 'pike-servers|e4315674-49ae-4fcf-ba0e-ef9be27ef61a|ff42527b-48fc-4faa-9d46-3d1a07df30e9|9e88ef7e-ec17-4a0c-867c-db223ff80d5b'
  properties: {
    actions: {
      actionGroups: [
        pike_servers_ag_1.id
      ]
    }
    criteria: {
      allOf: [
        {
          failingPeriods: {
            minFailingPeriodsToAlert: 1
            numberOfEvaluationPeriods: 1
          }
          operator: 'GreaterThan'
          query: 'SecurityDetection | where AlertSeverity =~ "Medium" and AlertTitle == "Failed RDP Brute Force Attack"\n// Oql: Type=SecurityDetection AlertSeverity=Medium AlertTitle="Failed RDP Brute Force Attack"'
          threshold: json('0')
          timeAggregation: 'Count'
        }
      ]
    }
    displayName: 'Brute Force Detected'
    enabled: false
    evaluationFrequency: 'PT30M'
    scopes: [
      pike_servers.id
    ]
    severity: 0
    windowSize: 'PT30M'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.OperationalInsights/workspaces/pike-servers': 'Resource'
  }
}

resource AzureMigrate2100project_AzureMigrate0ee5sqlsitecollector 'Microsoft.Migrate/assessmentprojects/sqlcollectors@2024-03-03-preview' = {
  parent: AzureMigrate2100project
  name: 'AzureMigrate0ee5sqlsitecollector'
  properties: {
    agentProperties: {
      id: '5cfb06f4-f2b7-43ed-992f-36d00b0a85ef-agent'
      lastHeartbeatUtc: '2023-09-28T14:10:48.9453066Z'
      spnDetails: {
        applicationId: 'f7288c53-2973-4610-ad34-729b4c7bc127'
        audience: 'f7288c53-2973-4610-ad34-729b4c7bc127'
        authority: 'https://login.microsoftonline.com/9fbce44f-d64c-4f7e-bbe0-19479c36278b'
        objectId: 'ba11962c-1245-4cf9-a41c-983294844447'
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      version: '2.0.2444.116'
    }
    discoverySiteId: Test3488mastersite_Test3488sqlsites.id
  }
}

resource AzureMigrate2100project_AzureMigrate0ee5collector 'Microsoft.Migrate/assessmentprojects/vmwarecollectors@2024-03-03-preview' = {
  parent: AzureMigrate2100project
  name: 'AzureMigrate0ee5collector'
  properties: {
    agentProperties: {
      id: '00f18dae-a37f-4b90-9693-2e8106061f48'
      lastHeartbeatUtc: '2023-09-28T14:20:52.0222866Z'
      spnDetails: {
        applicationId: 'f7288c53-2973-4610-ad34-729b4c7bc127'
        audience: 'f7288c53-2973-4610-ad34-729b4c7bc127'
        authority: 'https://login.microsoftonline.com/9fbce44f-d64c-4f7e-bbe0-19479c36278b'
        objectId: 'ba11962c-1245-4cf9-a41c-983294844447'
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      version: '2.0.2355.103'
    }
    discoverySiteId: AzureMigrate2100site.id
  }
}

resource AzureMigrate2100project_AzureMigrate0ee5webappsitecollector 'Microsoft.Migrate/assessmentprojects/webappcollectors@2024-03-03-preview' = {
  parent: AzureMigrate2100project
  name: 'AzureMigrate0ee5webappsitecollector'
  properties: {
    agentProperties: {
      id: 'bc3ba427-33aa-4c56-a24c-469d1dd2f03f-agent'
      spnDetails: {
        applicationId: 'f7288c53-2973-4610-ad34-729b4c7bc127'
        audience: 'f7288c53-2973-4610-ad34-729b4c7bc127'
        authority: 'https://login.microsoftonline.com/9fbce44f-d64c-4f7e-bbe0-19479c36278b'
        objectId: 'ba11962c-1245-4cf9-a41c-983294844447'
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
    }
    discoverySiteId: Test3488mastersite_Test3488webappsites.id
  }
}

resource Test3488mastersite_Test3488sqlsites 'Microsoft.OffAzure/MasterSites/SqlSites@2024-12-01-preview' = {
  parent: Test3488mastersite
  location: 'westus2'
  name: 'Test3488sqlsites'
  properties: {
    discoveryScenario: 'Migrate'
    siteAppliancePropertiesCollection: [
      {
        agentDetails: {
          keyVaultId: Test3488kv.id
          keyVaultUri: 'https://Test3488kv.vault.azure.net'
        }
        applianceName: 'azuremigrate'
        servicePrincipalIdentityDetails: {
          aadAuthority: 'https://login.microsoftonline.com/9fbce44f-d64c-4f7e-bbe0-19479c36278b'
          applicationId: 'f7288c53-2973-4610-ad34-729b4c7bc127'
          audience: 'f7288c53-2973-4610-ad34-729b4c7bc127'
          objectId: 'ba11962c-1245-4cf9-a41c-983294844447'
          rawCertData: 'MIIDNDCCAhygAwIBAgIQO/FL4JleSzmo0UdfDEsfpzANBgkqhkiG9w0BAQsFADAXMRUwEwYDVQQDEwxBZ2VudFNwbkNlcnQwHhcNMjMwOTI4MTMwNDU5WhcNMjQwOTI4MTMxNDU5WjAXMRUwEwYDVQQDEwxBZ2VudFNwbkNlcnQwggEiMA0GCSqGSIb3DQEBAQUAA4IBDwAwggEKAoIBAQDiKEtddzuk8U45IYm1+uBjLgZ0QT05AyiUv6gEWOROXeBCD4lF/aDRfe263nTjPaCZ5mBiDkP2584zVaG6lykgbkAcS/0ONuesa8rmCwaSQIhgW1XyRNd4+M4hJyBKbUOBpKRC3yF4VdSU5E9W9Ppehs0hBS5DbA/E9I/0OXTjw8HcQcpjTLkkfSgTRIDpVE72AobR4LJet5N/JES8ppEoBlV3jrcY+8QfSJS/AMjp3u9IbtCnlMMgUn/wiECYdr4qx8xOF7tpV2Ki09mEh2NWNRIc+Ow6xVBA5CWrsHrql6d5aGEZEccM89H0O5Hsy/bF0hHA9L2J8hVJw8keM6nRAgMBAAGjfDB6MA4GA1UdDwEB/wQEAwIFoDAJBgNVHRMEAjAAMB0GA1UdJQQWMBQGCCsGAQUFBwMBBggrBgEFBQcDAjAfBgNVHSMEGDAWgBRsC4yOD9aAIEVMKWXrWl1SbswktTAdBgNVHQ4EFgQUbAuMjg/WgCBFTCll61pdUm7MJLUwDQYJKoZIhvcNAQELBQADggEBAAsuTnSwCkeLBPitFJn38KtA209M5skHdDl/0O+Rm1jziTEkwv7RxZxo3Bh6fgHjQIJPhctVVXl4PnwKp11hl6n8/UnTTRRXcdeJ9xg09bT8fICVk6lG5t14KR5046CKPDP0aCwM/su/oUtLcaknDunajuN06/shqsVlWa1UugUEZXSr3UTqriFIlYJilNbLFo/XTvxG9XaMlyVMD0cOVHcaxDY8m39oPt+xUOIVanB2Pb17CQ8IscKlv6JSOPiwXQOIdXIdk0wvTa6DwhvNv7kQonNC2iF21ErbFnQ8HZ448w9dmOHONGTDLarAwtGVljmI8woOgVWNSrKT1pPyFG0='
          tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
        }
      }
    ]
  }
}

resource Test3488mastersite_Test3488webappsites 'Microsoft.OffAzure/MasterSites/WebAppSites@2024-12-01-preview' = {
  parent: Test3488mastersite
  location: 'westus2'
  name: 'Test3488webappsites'
  properties: {
    discoveryScenario: 'Migrate'
    siteAppliancePropertiesCollection: [
      {
        agentDetails: {
          keyVaultId: Test3488kv.id
          keyVaultUri: 'https://Test3488kv.vault.azure.net'
        }
        applianceName: 'azuremigrate'
        servicePrincipalIdentityDetails: {
          aadAuthority: 'https://login.microsoftonline.com/9fbce44f-d64c-4f7e-bbe0-19479c36278b'
          applicationId: 'f7288c53-2973-4610-ad34-729b4c7bc127'
          audience: 'f7288c53-2973-4610-ad34-729b4c7bc127'
          objectId: 'ba11962c-1245-4cf9-a41c-983294844447'
          rawCertData: 'MIIDNDCCAhygAwIBAgIQO/FL4JleSzmo0UdfDEsfpzANBgkqhkiG9w0BAQsFADAXMRUwEwYDVQQDEwxBZ2VudFNwbkNlcnQwHhcNMjMwOTI4MTMwNDU5WhcNMjQwOTI4MTMxNDU5WjAXMRUwEwYDVQQDEwxBZ2VudFNwbkNlcnQwggEiMA0GCSqGSIb3DQEBAQUAA4IBDwAwggEKAoIBAQDiKEtddzuk8U45IYm1+uBjLgZ0QT05AyiUv6gEWOROXeBCD4lF/aDRfe263nTjPaCZ5mBiDkP2584zVaG6lykgbkAcS/0ONuesa8rmCwaSQIhgW1XyRNd4+M4hJyBKbUOBpKRC3yF4VdSU5E9W9Ppehs0hBS5DbA/E9I/0OXTjw8HcQcpjTLkkfSgTRIDpVE72AobR4LJet5N/JES8ppEoBlV3jrcY+8QfSJS/AMjp3u9IbtCnlMMgUn/wiECYdr4qx8xOF7tpV2Ki09mEh2NWNRIc+Ow6xVBA5CWrsHrql6d5aGEZEccM89H0O5Hsy/bF0hHA9L2J8hVJw8keM6nRAgMBAAGjfDB6MA4GA1UdDwEB/wQEAwIFoDAJBgNVHRMEAjAAMB0GA1UdJQQWMBQGCCsGAQUFBwMBBggrBgEFBQcDAjAfBgNVHSMEGDAWgBRsC4yOD9aAIEVMKWXrWl1SbswktTAdBgNVHQ4EFgQUbAuMjg/WgCBFTCll61pdUm7MJLUwDQYJKoZIhvcNAQELBQADggEBAAsuTnSwCkeLBPitFJn38KtA209M5skHdDl/0O+Rm1jziTEkwv7RxZxo3Bh6fgHjQIJPhctVVXl4PnwKp11hl6n8/UnTTRRXcdeJ9xg09bT8fICVk6lG5t14KR5046CKPDP0aCwM/su/oUtLcaknDunajuN06/shqsVlWa1UugUEZXSr3UTqriFIlYJilNbLFo/XTvxG9XaMlyVMD0cOVHcaxDY8m39oPt+xUOIVanB2Pb17CQ8IscKlv6JSOPiwXQOIdXIdk0wvTa6DwhvNv7kQonNC2iF21ErbFnQ8HZ448w9dmOHONGTDLarAwtGVljmI8woOgVWNSrKT1pPyFG0='
          tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
        }
      }
    ]
  }
}

resource pike_servers_Automation 'Microsoft.OperationalInsights/workspaces/linkedservices@2025-07-01' = {
  parent: pike_servers
  location: 'eastus'
  name: 'Automation'
  properties: {
    provisioningState: 'Succeeded'
    resourceId: PatchingSVC.id
  }
}

resource AzureMigrate2100vault_AzureMigrate0ee5replicationfabric 'Microsoft.RecoveryServices/vaults/replicationFabrics@2026-05-31-preview' = {
  parent: AzureMigrate2100vault
  name: 'AzureMigrate0ee5replicationfabric'
  properties: {
    customDetails: {
      instanceType: 'VMwareV2'
      migrationSolutionId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Migrate/MigrateProjects/Test/Solutions/Servers-Migration-ServerMigration'
      vmwareSiteId: AzureMigrate2100site.id
    }
  }
}

resource Pike_Backup_Hyper_V_cloud_03e89ad5_48d5_501b_b065_d54daa06409e 'Microsoft.RecoveryServices/vaults/replicationFabrics/replicationProtectionContainers@2026-05-31-preview' = {
  parent: Pike_Backup_Hyper_V
  name: 'cloud_03e89ad5-48d5-501b-b065-d54daa06409e'
  properties: {}
  dependsOn: [
    Pike_Backup
  ]
}

resource Pike_Backup_Hyper_V_b9c821fd_463c_420e_8ff1_5e92b2bc9982 'Microsoft.RecoveryServices/vaults/replicationFabrics/replicationRecoveryServicesProviders@2026-05-31-preview' = {
  parent: Pike_Backup_Hyper_V
  name: 'b9c821fd-463c-420e-8ff1-5e92b2bc9982'
  properties: {
    authenticationIdentityInput: {
      aadAuthority: null
      applicationId: null
      audience: null
      objectId: null
      tenantId: null
    }
    machineName: 'dc-storage_pike_com'
    resourceAccessIdentityInput: {
      aadAuthority: null
      applicationId: null
      audience: null
      objectId: null
      tenantId: null
    }
  }
  dependsOn: [
    Pike_Backup
  ]
}

resource asrhv_default_bootdiagnostics_dcv811_2c35736b_d6d9_4f08_82fe_5b553fc689fc 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: asrhv_default
  name: 'bootdiagnostics-dcv811-2c35736b-d6d9-4f08-82fe-5b553fc689fc'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    asrhv
  ]
}

resource asrhv_default_bootdiagnostics_dcvfpater_7989d0aa_7189_4af8_8def_1a328e609bb7 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: asrhv_default
  name: 'bootdiagnostics-dcvfpater-7989d0aa-7189-4af8-8def-1a328e609bb7'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    asrhv
  ]
}

resource asrhv_default_bootdiagnostics_dcvfpater_87b85cc2_ef12_471d_ba94_c9ec7bf640ed 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: asrhv_default
  name: 'bootdiagnostics-dcvfpater-87b85cc2-ef12-471d-ba94-c9ec7bf640ed'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    asrhv
  ]
}

resource asrhv_default_bootdiagnostics_dcvfpater_d978c6f9_4471_4496_9da5_1d471e833ddf 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: asrhv_default
  name: 'bootdiagnostics-dcvfpater-d978c6f9-4471-4496-9da5-1d471e833ddf'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    asrhv
  ]
}

resource asrhv_default_bootdiagnostics_rh8splunk_c85ff13c_03ce_43a9_b564_09bf08cf31bb 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: asrhv_default
  name: 'bootdiagnostics-rh8splunk-c85ff13c-03ce-43a9-b564-09bf08cf31bb'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    asrhv
  ]
}

resource asrhv_default_bootdiagnostics_rhel8splu_8d52dd0e_c7c4_4dda_a556_77118fc8e710 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: asrhv_default
  name: 'bootdiagnostics-rhel8splu-8d52dd0e-c7c4-4dda-a556-77118fc8e710'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    asrhv
  ]
}

resource pikeasr_default_3689274213948818460_508971_52776593020526 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: '3689274213948818460-508971-52776593020526'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_3689274213948818460_508971_52776594867619 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: '3689274213948818460-508971-52776594867619'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_3689274213948818460_508971_52776641652202 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: '3689274213948818460-508971-52776641652202'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_3689274213948818460_508971_52776804213854 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: '3689274213948818460-508971-52776804213854'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_3689274213948818460_508971_52776905287935 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: '3689274213948818460-508971-52776905287935'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_3689274213948818460_508971_52777205619006 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: '3689274213948818460-508971-52777205619006'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_3689274213948818460_508971_52777376166739 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: '3689274213948818460-508971-52777376166739'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_3689274213948818460_508971_52777513182915 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: '3689274213948818460-508971-52777513182915'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_3689274213948818460_508971_52777764320507 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: '3689274213948818460-508971-52777764320507'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_3689274213948818460_508971_52777888996581 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: '3689274213948818460-508971-52777888996581'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_3689274213948818460_508971_52778130139899 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: '3689274213948818460-508971-52778130139899'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_3689274213948818460_508971_52778225099483 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: '3689274213948818460-508971-52778225099483'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_3689274213948818460_508971_52778480162585 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: '3689274213948818460-508971-52778480162585'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_3689274213948818460_508971_52778500054308 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: '3689274213948818460-508971-52778500054308'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_3689274213948818460_508971_52778574785094 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: '3689274213948818460-508971-52778574785094'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_3689274213948818460_508971_52778599488272 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: '3689274213948818460-508971-52778599488272'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_asr_254ad3cd_421e_9b77_0ccfb919371a 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'asr-254ad3cd-421e-9b77-0ccfb919371a'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_azurebackup_19328804c24c878_c8040003ca1126e 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'azurebackup-19328804c24c878-c8040003ca1126e'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_azurebackup_19328804c24c878_c80400058e7200d 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'azurebackup-19328804c24c878-c80400058e7200d'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvadmgr_1ebdf3a2_2757_4d3c_8924_70751fbad696 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvadmgr-1ebdf3a2-2757-4d3c-8924-70751fbad696'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvadmgrt_da2393e0_ca07_4e62_83dd_d045114bccd9 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvadmgrt-da2393e0-ca07-4e62-83dd-d045114bccd9'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvapp_82a57916_be9a_4c09_b4cf_128c0f804b2b 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvapp-82a57916-be9a-4c09-b4cf-128c0f804b2b'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvapptes_23be8672_7117_4d20_ae12_f2f80f399928 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvapptes-23be8672-7117-4d20-ae12-f2f80f399928'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvata_4ac40986_3382_4a84_a23f_6b6497429983 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvata-4ac40986-3382-4a84-a23f-6b6497429983'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvata_4cdcd83d_88de_4195_a31d_2b078c86e94a 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvata-4cdcd83d-88de-4195-a31d-2b078c86e94a'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvata_9caec7a3_adde_401d_a688_0de7a717718a 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvata-9caec7a3-adde-401d-a688-0de7a717718a'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvata_caf1d9d0_1448_489c_8af6_f56a266eca9f 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvata-caf1d9d0-1448-489c-8af6-f56a266eca9f'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvcarous_3db71a88_9021_4eb7_9c8e_a9e16cea90ae 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvcarous-3db71a88-9021-4eb7-9c8e-a9e16cea90ae'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvcarous_ce1f7c08_22a7_48a3_bd93_8d0c20831a96 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvcarous-ce1f7c08-22a7-48a3-bd93-8d0c20831a96'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvdeloit_0552040b_fa3d_4d28_ac6e_921f40243511 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvdeloit-0552040b-fa3d-4d28-ac6e-921f40243511'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvdeloit_5dcf037d_d905_460e_b38f_207b671173e8 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvdeloit-5dcf037d-d905-460e-b38f-207b671173e8'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvdeloit_64ef68ea_2a79_41a9_811f_705116862d4e 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvdeloit-64ef68ea-2a79-41a9-811f-705116862d4e'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvlicptw_6b648212_49cc_4f41_a792_4ec1d68a0592 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvlicptw-6b648212-49cc-4f41-a792-4ec1d68a0592'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvlicptw_ffd1a762_6f6c_4024_9f97_327221e014cb 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvlicptw-ffd1a762-6f6c-4024-9f97-327221e014cb'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvlicsfr_2bcfc2d8_d9fb_4b80_84d6_e812647d13c4 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvlicsfr-2bcfc2d8-d9fb-4b80-84d6-e812647d13c4'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvlicsfr_34459b1d_c9d6_47b9_b054_5d7f3012ce92 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvlicsfr-34459b1d-c9d6-47b9-b054-5d7f3012ce92'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvlicsfr_4aee5d5a_4aca_47b3_b5f9_127e129154ba 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvlicsfr-4aee5d5a-4aca-47b3-b5f9-127e129154ba'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvlicsfr_975019df_111c_4586_a1fe_46fa6c602789 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvlicsfr-975019df-111c-4586-a1fe-46fa6c602789'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvpaperc_28d72721_e0a0_4f00_af5b_e9b06b2a58cc 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvpaperc-28d72721-e0a0-4f00-af5b-e9b06b2a58cc'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvpaperc_8e8f1713_7ab7_4b8c_9131_979cd115c781 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvpaperc-8e8f1713-7ab7-4b8c-9131-979cd115c781'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvsqlsys_49706659_3c74_44d1_9ada_76df741a81e9 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvsqlsys-49706659-3c74-44d1-9ada-76df741a81e9'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvsqlsys_8c3ead68_c7df_4857_b782_85818c8469c7 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvsqlsys-8c3ead68-c7df-4857-b782-85818c8469c7'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvsqlsys_b74eb3c9_9ff1_48fa_ad65_7c8b2c136b0f 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvsqlsys-b74eb3c9-9ff1-48fa-ad65-7c8b2c136b0f'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvsqlsys_ca150de4_863f_443b_8216_13cf2a30af7c 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvsqlsys-ca150de4-863f-443b-8216-13cf2a30af7c'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvwsus_d82dc3a7_9104_4aff_89c2_5fbcadf9bc75 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvwsus-d82dc3a7-9104-4aff-89c2-5fbcadf9bc75'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_dcvwsuste_86c37bf5_adc6_487e_b385_ac748cbcb328 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-dcvwsuste-86c37bf5-adc6-487e-b385-ac748cbcb328'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_mtavadmin_dc9bcac3_656d_4e2b_8590_5f461c72dbd9 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-mtavadmin-dc9bcac3-656d-4e2b-8590-5f461c72dbd9'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_mtavprima_b0bd8b9d_6af9_47a3_8e04_af22d415e41b 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-mtavprima-b0bd8b9d-6af9-47a3-8e04-af22d415e41b'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_mtavprima_f8c5894e_ed18_4638_9a50_189c63c7705d 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-mtavprima-f8c5894e-ed18-4638-9a50-189c63c7705d'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_bootdiagnostics_mtavterm0_918745fd_d590_4404_8516_91862c6329ee 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'bootdiagnostics-mtavterm0-918745fd-d590-4404-8516-91862c6329ee'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_vhds 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'vhds'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_wahv11dc19971eb4a34fd9 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'wahv11dc19971eb4a34fd9'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_wahv17b131596693895e48 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'wahv17b131596693895e48'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_wahv2d36d94eb018f7a826 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'wahv2d36d94eb018f7a826'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_wahv37e167e3d366afe238 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'wahv37e167e3d366afe238'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_wahv4a5473b05fa8fbcaef 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'wahv4a5473b05fa8fbcaef'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_wahv7a62f329496a82d242 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'wahv7a62f329496a82d242'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_wahv7f49921d25986f975e 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'wahv7f49921d25986f975e'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_wahv854a139b0cb7978c8f 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'wahv854a139b0cb7978c8f'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_wahv9118589d60715dbe67 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'wahv9118589d60715dbe67'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_wahva16fed482b93dd17e1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'wahva16fed482b93dd17e1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_wahvae42af006af3e8db5a 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'wahvae42af006af3e8db5a'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_wahvb22b9093c5591c58ad 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'wahvb22b9093c5591c58ad'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_wahvcc2beb0122146cf8f7 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'wahvcc2beb0122146cf8f7'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_wahvd0cf671a9770a00b55 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'wahvd0cf671a9770a00b55'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_wahvda183fe4e0c8a85bcc 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'wahvda183fe4e0c8a85bcc'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_wahve22b34075c3889423d 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'wahve22b34075c3889423d'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_wahve5341f98802335d6e0 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'wahve5341f98802335d6e0'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr_default_wahvf1c7c3a0c30250ab4c 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr_default
  name: 'wahvf1c7c3a0c30250ab4c'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr
  ]
}

resource pikeasr2_default_3689274213948818460_508971_52776876710708 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr2_default
  name: '3689274213948818460-508971-52776876710708'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr2
  ]
}

resource pikeasr2_default_test 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeasr2_default
  name: 'test'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeasr2
  ]
}

resource pikediagtest_default_bootdiagnostics_asrtest_2f12f352_d6bd_41ee_a8f3_93f25ba62abb 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikediagtest_default
  name: 'bootdiagnostics-asrtest-2f12f352-d6bd-41ee-a8f3-93f25ba62abb'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikediagtest
  ]
}

resource pikediagtest_default_bootdiagnostics_dcvmarine_f1cdff3b_5145_449a_8d33_0446d9ac5ec4 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikediagtest_default
  name: 'bootdiagnostics-dcvmarine-f1cdff3b-5145-449a-8d33-0446d9ac5ec4'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikediagtest
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_azuvasrpr_141c304b_f6a3_4655_a143_c3334a61f31f 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-azuvasrpr-141c304b-f6a3-4655-a143-c3334a61f31f'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_azuvdc01_28b12b25_aa38_424a_bcfb_305a0fe06c69 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-azuvdc01-28b12b25-aa38-424a-bcfb-305a0fe06c69'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_azuvdc01_d67c4171_8dd3_41bc_aa52_f6a2f6796ed1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-azuvdc01-d67c4171-8dd3-41bc-aa52-f6a2f6796ed1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvazprtg_e0ed7bd1_5b67_4eaf_8e84_fde7a0dd3d7e 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvazprtg-e0ed7bd1-5b67-4eaf-8e84-fde7a0dd3d7e'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvgrisas_808ab5b9_a9c4_4401_844b_0a69c7c31d83 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvgrisas-808ab5b9-a9c4-4401-844b-0a69c7c31d83'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvintrnl_ac072e1d_c48a_469d_9b95_0a7f3e9e35ab 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvintrnl-ac072e1d-c48a-469d-9b95-0a7f3e9e35ab'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvivanti_a4e580e1_89a0_4d91_bcd5_e130d1508e9f 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvivanti-a4e580e1-89a0-4d91-bcd5-e130d1508e9f'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvlicips_be9a3216_f7ae_4bf9_a535_7cd9cc51765e 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvlicips-be9a3216-f7ae-4bf9-a535-7cd9cc51765e'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvlicmil_82948b3d_3d32_4fc0_b76a_7bfc121cabee 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvlicmil-82948b3d-3d32-4fc0-b76a-7bfc121cabee'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvlicrds_9378d3a6_26fd_43c3_aeb7_8d4d9446d830 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvlicrds-9378d3a6-26fd-43c3-aeb7-8d4d9446d830'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvmarine_02b29483_a380_4c0b_b434_c522a2872bd1 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvmarine-02b29483-a380-4c0b-b434-c522a2872bd1'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvmarine_e2f29d38_bd50_4cf4_be13_2406a0007d68 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvmarine-e2f29d38-bd50-4cf4-be13-2406a0007d68'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvmoodle_67681783_610d_460e_940e_c4f11eeb3b3a 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvmoodle-67681783-610d-460e-940e-c4f11eeb3b3a'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvmoodle_7ba770a8_3b62_4648_b302_db5ab122fe9d 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvmoodle-7ba770a8-3b62-4648-b302-db5ab122fe9d'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvpcses_72b811fa_f9a9_4572_8423_367e77232852 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvpcses-72b811fa-f9a9-4572-8423-367e77232852'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvpowerb_35b15786_e337_433d_bb74_2edc7a877048 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvpowerb-35b15786-e337-433d-bb74-2edc7a877048'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvrpbot0_86002610_532e_408a_8e81_c1c2e087b7d5 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvrpbot0-86002610-532e-408a-8e81-c1c2e087b7d5'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvrpml_018254cd_e051_4805_b49e_da62d897511a 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvrpml-018254cd-e051-4805-b49e-da62d897511a'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvrpml_6416930d_efe9_4946_ac0d_c26487f60d2c 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvrpml-6416930d-efe9-4946-ac0d-c26487f60d2c'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvsageap_e14b4a0a_1aba_4827_8bef_e65b59b7c268 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvsageap-e14b4a0a-1aba-4827-8bef-e65b59b7c268'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvsagete_142aede0_f6cf_4b36_b085_6fe4a1b06d27 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvsagete-142aede0-f6cf-4b36-b085-6fe4a1b06d27'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvsccmca_10aa8b47_44e4_41d8_be5d_ae1c3faf1983 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvsccmca-10aa8b47-44e4-41d8-be5d-ae1c3faf1983'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvsccmcf_4e6634d9_fccd_45da_8820_28c38aadd0a5 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvsccmcf-4e6634d9-fccd-45da-8820-28c38aadd0a5'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvsccmps_088ea6d5_ec16_4d8b_b888_3dacc0d8785e 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvsccmps-088ea6d5-ec16-4d8b-b888-3dacc0d8785e'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvsccmvm_189f1e50_b36d_49e2_879a_d6ff26d65e99 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvsccmvm-189f1e50-b36d-49e2-879a-d6ff26d65e99'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvssrs01_f283db4e_b63e_4bed_8e28_e8f3e707cad2 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvssrs01-f283db4e-b63e-4bed-8e28-e8f3e707cad2'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvssrs02_fc804f97_793c_4756_bd25_06e4a9d8276b 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvssrs02-fc804f97-793c-4756-bd25-06e4a9d8276b'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvt4e_7e014f1b_5332_4a32_96bd_6b33bf24dc38 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvt4e-7e014f1b-5332-4a32-96bd-6b33bf24dc38'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvtracke_b6d47ad8_6c08_424d_b4a4_5f9198452498 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvtracke-b6d47ad8-6c08-424d-b4a4-5f9198452498'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvubmood_0dc94ee3_94a3_405d_970b_88759d71b800 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvubmood-0dc94ee3-94a3-405d-970b-88759d71b800'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvuiporc_15481ec8_5433_4b70_b21a_60d6f2ea1f7a 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvuiporc-15481ec8-5433-4b70-b21a-60d6f2ea1f7a'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvuiporc_61d6a385_dc4f_4c1c_a57b_65ad33abe35d 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvuiporc-61d6a385-dc4f-4c1c-a57b-65ad33abe35d'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvuiporc_fdeffc03_5c19_44be_a4f0_8717cf9c5b51 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvuiporc-fdeffc03-5c19-44be-a4f0-8717cf9c5b51'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvvipapp_731400b8_bef6_4b89_88f8_ec0f1913a4b6 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvvipapp-731400b8-bef6-4b89-88f8-ec0f1913a4b6'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvwebstg_0d3cbc73_9481_457d_a385_bc12477c5146 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvwebstg-0d3cbc73-9481-457d-a385-bc12477c5146'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdiag_default_bootdiagnostics_dcvzertoa_d2a25345_7ffb_4256_86ad_f9f49a35d92b 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdiag_default
  name: 'bootdiagnostics-dcvzertoa-d2a25345-7ffb-4256-86ad-f9f49a35d92b'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource pikeiaasdisks_default_azurebackup_3332ef59d96d841c_20003cc8d0cd 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdisks_default
  name: 'azurebackup-3332ef59d96d841c-20003cc8d0cd'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdisks
  ]
}

resource pikeiaasdisks_default_bootdiagnostics_dcvairwat_cb12cbfa_2416_4c62_af88_15bf37e8c40f 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdisks_default
  name: 'bootdiagnostics-dcvairwat-cb12cbfa-2416-4c62-af88-15bf37e8c40f'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdisks
  ]
}

resource pikeiaasdisks_default_bootdiagnostics_dcvdeloit_84568a98_80cc_4283_9789_e9458c94c699 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdisks_default
  name: 'bootdiagnostics-dcvdeloit-84568a98-80cc-4283-9789-e9458c94c699'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdisks
  ]
}

resource pikeiaasdisks_default_bootdiagnostics_dcvdeloit_c03c9049_7476_48ba_b85f_e74250629bfc 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdisks_default
  name: 'bootdiagnostics-dcvdeloit-c03c9049-7476-48ba-b85f-e74250629bfc'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdisks
  ]
}

resource pikeiaasdisks_default_bootdiagnostics_dcvrpml01_b5ec3355_5800_4e22_abf8_27c6e5b81658 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdisks_default
  name: 'bootdiagnostics-dcvrpml01-b5ec3355-5800-4e22-abf8-27c6e5b81658'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdisks
  ]
}

resource pikeiaasdisks_default_bootdiagnostics_dcvsubver_0393d171_6059_4c5e_826f_41f5f15c36d0 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdisks_default
  name: 'bootdiagnostics-dcvsubver-0393d171-6059-4c5e-826f-41f5f15c36d0'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdisks
  ]
}

resource pikeiaasdisks_default_bootdiagnostics_dcvsubver_db49612d_dee2_4244_9059_a5a5d59ed23c 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdisks_default
  name: 'bootdiagnostics-dcvsubver-db49612d-dee2-4244-9059-a5a5d59ed23c'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdisks
  ]
}

resource pikeiaasdisks_default_bootdiagnostics_mtavfpadm_fa797305_6737_4728_95b3_8aadf053214a 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdisks_default
  name: 'bootdiagnostics-mtavfpadm-fa797305-6737-4728-95b3-8aadf053214a'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdisks
  ]
}

resource pikeiaasdisks_default_bootdiagnostics_mtavterm0_9bee3ca1_4819_4168_bc77_9e56aff283e3 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdisks_default
  name: 'bootdiagnostics-mtavterm0-9bee3ca1-4819-4168-bc77-9e56aff283e3'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdisks
  ]
}

resource pikeiaasdisks_default_dcvata2_f0cb76a5e5534839aed3129231601cf0 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdisks_default
  name: 'dcvata2-f0cb76a5e5534839aed3129231601cf0'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdisks
  ]
}

resource pikeiaasdisks_default_dcvwsus_a25b0e3c9a914b0a8f910fd4c1a4b4ec 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdisks_default
  name: 'dcvwsus-a25b0e3c9a914b0a8f910fd4c1a4b4ec'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdisks
  ]
}

resource pikeiaasdisks_default_promotionlogs 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdisks_default
  name: 'promotionlogs'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdisks
  ]
}

resource pikeiaasdisks_default_vhds 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdisks_default
  name: 'vhds'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdisks
  ]
}

resource pikeiaasdisks_default_zerto_protection_continuity 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaasdisks_default
  name: 'zerto-protection-continuity'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaasdisks
  ]
}

resource pikeiaastest_default_dcvwsus2_386207a6076d48d4b4dd95c18074f9ad 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaastest_default
  name: 'dcvwsus2-386207a6076d48d4b4dd95c18074f9ad'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaastest
  ]
}

resource pikeiaastest_default_vhd1d9a36ce9eb643febbb89b24706e690c 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaastest_default
  name: 'vhd1d9a36ce9eb643febbb89b24706e690c'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaastest
  ]
}

resource pikeiaastest_default_vhdb9038ed1e09a4d338e644f15466a40bf 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaastest_default
  name: 'vhdb9038ed1e09a4d338e644f15466a40bf'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaastest
  ]
}

resource pikeiaastest_default_vhds 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeiaastest_default
  name: 'vhds'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeiaastest
  ]
}

resource pikeproddisks_default_vhds 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: pikeproddisks_default
  name: 'vhds'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    pikeproddisks
  ]
}

resource PatchingSVC_DCV_Airwatch_pike_com_69070d97_8e80_47c4_87ba_a491d2035b95_69070d97_8e80_47c4_87ba_a491d2035b95 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_Airwatch_pike_com_69070d97_8e80_47c4_87ba_a491d2035b95
  name: '69070d97-8e80-47c4-87ba-a491d2035b95'
  properties: {
    vmResourceId: DCV_Airwatch.id
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_Deloitte16_pike_com_0eba2351_f06e_4041_b23f_6895d51b9263_0eba2351_f06e_4041_b23f_6895d51b9263 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_Deloitte16_pike_com_0eba2351_f06e_4041_b23f_6895d51b9263
  name: '0eba2351-f06e-4041-b23f-6895d51b9263'
  properties: {
    vmResourceId: DCV_Deloitte16.id
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_LIC_GEOEXP_pike_com_23bddf07_c178_4c26_8667_3ae0275a04a2_23bddf07_c178_4c26_8667_3ae0275a04a2 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_LIC_GEOEXP_pike_com_23bddf07_c178_4c26_8667_3ae0275a04a2
  name: '23bddf07-c178-4c26-8667-3ae0275a04a2'
  properties: {
    vmResourceId: DCV_LIC_GEOEXP.id
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_LIC_IPSC_pike_com_164c775a_c2a0_4d44_8d9c_62ddae41ad92_164c775a_c2a0_4d44_8d9c_62ddae41ad92 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_LIC_IPSC_pike_com_164c775a_c2a0_4d44_8d9c_62ddae41ad92
  name: '164c775a-c2a0-4d44-8d9c-62ddae41ad92'
  properties: {
    vmResourceId: DCV_LIC_IPSC.id
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_LIC_MCAD_pike_com_ed6efbd7_e974_40c4_85a7_b1998dd23e6a_ed6efbd7_e974_40c4_85a7_b1998dd23e6a 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_LIC_MCAD_pike_com_ed6efbd7_e974_40c4_85a7_b1998dd23e6a
  name: 'ed6efbd7-e974-40c4-85a7-b1998dd23e6a'
  properties: {
    vmResourceId: DCV_LIC_MCAD.id
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_LIC_MILSOFT_pike_com_b23b50be_a80f_42f8_9f11_fe65053fa110_b23b50be_a80f_42f8_9f11_fe65053fa110 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_LIC_MILSOFT_pike_com_b23b50be_a80f_42f8_9f11_fe65053fa110
  name: 'b23b50be-a80f-42f8-9f11-fe65053fa110'
  properties: {
    vmResourceId: DCV_LIC_MILSOFT.id
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_LIC_RDS_16_pike_com_60a82a94_2ace_4298_91ee_6e9c8ae56e03_60a82a94_2ace_4298_91ee_6e9c8ae56e03 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_LIC_RDS_16_pike_com_60a82a94_2ace_4298_91ee_6e9c8ae56e03
  name: '60a82a94-2ace-4298-91ee-6e9c8ae56e03'
  properties: {
    vmResourceId: DCV_LIC_RDS_16.id
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_RPML01_pike_com_fb5c0cdc_c254_42c3_a3a1_245fe4685e86_fb5c0cdc_c254_42c3_a3a1_245fe4685e86 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_RPML01_pike_com_fb5c0cdc_c254_42c3_a3a1_245fe4685e86
  name: 'fb5c0cdc-c254-42c3-a3a1-245fe4685e86'
  properties: {
    vmResourceId: DCV_RPML01.id
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_SageApp_pike_com_7b1f90e7_e2fe_4225_843a_0ed359fdd401_7b1f90e7_e2fe_4225_843a_0ed359fdd401 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_SageApp_pike_com_7b1f90e7_e2fe_4225_843a_0ed359fdd401
  name: '7b1f90e7-e2fe-4225-843a-0ed359fdd401'
  properties: {
    vmResourceId: DCV_SageApp.id
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_TRACKER_APP_pike_com_af8d10a6_14ad_4f19_8357_680546280e61_af8d10a6_14ad_4f19_8357_680546280e61 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_TRACKER_APP_pike_com_af8d10a6_14ad_4f19_8357_680546280e61
  name: 'af8d10a6-14ad-4f19-8357-680546280e61'
  properties: {
    vmResourceId: DCV_TRACKER_APP.id
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource PatchingSVC_DCV_VIPAPP16_pike_com_99934584_d893_48c2_a473_033781cba397_99934584_d893_48c2_a473_033781cba397 'Microsoft.Automation/automationAccounts/hybridRunbookWorkerGroups/hybridRunbookWorkers@2024-10-23' = {
  parent: PatchingSVC_DCV_VIPAPP16_pike_com_99934584_d893_48c2_a473_033781cba397
  name: '99934584-d893-48c2-a473-033781cba397'
  properties: {
    vmResourceId: DCV_VIPAPP16.id
  }
  dependsOn: [
    PatchingSVC
  ]
}

resource DCV_VIPAPP16 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-VIPAPP16'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
        storageUri: 'https://pikeiaasdiag.blob.core.windows.net/'
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: dcv_vipapp16333.id
          properties: {
            primary: true
          }
        }
        {
          id: www_pikeperceptive_com.id
          properties: {
            primary: false
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      computerName: 'DCV-VIPAPP16'
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: true
          }
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: [
        {
          caching: 'ReadOnly'
          createOption: 'Empty'
          diskSizeGB: 500
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-VIPAPP16-Data_786b625d38bd4c198427bea271708708')
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-VIPAPP16-Data_786b625d38bd4c198427bea271708708'
          toBeDetached: false
        }
      ]
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2016-Datacenter'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-VIPAPP16_60d4c16a23504930a0777909f2eb38df')
          storageAccountType: 'Standard_LRS'
        }
        name: 'DCV-VIPAPP16_60d4c16a23504930a0777909f2eb38df'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'Fleetwave'
    aum: 'prod'
  }
  dependsOn: [
    pikeiaasdiag
  ]
}

resource Test3488mastersite_Test3488sqlsites_azuremigrate2100siteSQLdiscdatasource 'Microsoft.OffAzure/MasterSites/SqlSites/DiscoverySiteDataSources@2024-12-01-preview' = {
  parent: Test3488mastersite_Test3488sqlsites
  name: 'azuremigrate2100siteSQLdiscdatasource'
  properties: {
    discoverySiteId: AzureMigrate2100site.id
  }
  dependsOn: [
    Test3488mastersite
  ]
}

resource Test3488mastersite_Test3488webappsites_azuremigrate2100siteWebdiscdatasource 'Microsoft.OffAzure/MasterSites/WebAppSites/DiscoverySiteDataSources@2024-12-01-preview' = {
  parent: Test3488mastersite_Test3488webappsites
  name: 'azuremigrate2100siteWebdiscdatasource'
  properties: {
    discoverySiteId: AzureMigrate2100site.id
  }
  dependsOn: [
    Test3488mastersite
  ]
}

resource PatchingSVC_patch_3_and_2 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'patch 3 and 2'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-10-19T13:52:00.253+00:00'
      description: null
      expiryTime: '2019-10-19T10:19:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2019-10-19T13:52:00.253+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-19T10:19:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: [
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMCFS'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-SSRS02'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMVMM'
        DCV_SSRS01.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-SCCM/providers/Microsoft.Compute/virtualMachines/DCV-SCCMSUP'
        DCV_VIPAPP16.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-SageTerm'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-SECREPORT'
        DCV_SageApp.id
      ]
      duration: 'PT6H'
      nonAzureComputerNames: [
        'DCV-PRINT01.pike.com'
        'BURV-PRTGPRB.pike.com'
        'DCV-PCSDP.pike.com'
        'DCV-SFTP01.pike.com'
        'DCV-SW-ORIONAPP.pike.com'
        'DCV-STISIDEV01.pike.com'
        'DCV-PKWEBSER.pike.com'
        'BIRV-PRINT01.pike.com'
        'ATLV-DC01.pike.com'
        'AUSTV-PRINT01.pike.com'
        'ADDV-DC01.pike.com'
        'DCV-PCSBI.pike.com'
        'DCV-SCHDFTP.pike.com'
        'SHRV-DC01.pike.com'
        'DCV-SW-NTADATA.pike.com'
        'DCV-STISIDEV02.pike.com'
        'WILV-FILE01.pike.com'
        'FLOV-PRINT01.pike.com'
        'DCV-VIEWCON03.pike.com'
        'ATLV-PRINT01.pike.com'
        'DCV-VIEWCON01.pike.com'
        'DCV-SHRTEL-LAB.pike.com'
        'ADDV-PRINT01.pike.com'
        'DCV-PCS.pike.com'
        'BURV-PRINT01.pike.com'
        'AUSTV-DC01.pike.com'
        'ROAV-PRINT01.pike.com'
        'ROAV-DC01.pike.com'
        'DCV-VDI-File01.pike.com'
        'DCV-PCSWEB.pike.com'
        'UPLV-PRINT01.pike.com'
        'UPLV-DC01.pike.com'
        'PEBV-PRINT01.pike.com'
        'DCV-VIEWCON02.pike.com'
        'DCV-PROFILES01.pike.com'
        'DCV-PCSRA.pike.com'
        'DCV-VIEWCON04.pike.com'
        'WILV-PRINT01.pike.com'
        'DCV-SW-NTM.pike.com'
        'DCV-PAPERCUT.pike.com'
      ]
      operatingSystem: 'Windows'
      windows: {
        includedUpdateClassifications: 'Critical'
        rebootSetting: 'Never'
      }
    }
  }
}

resource PatchingSVC_prod_2_and_3 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'prod 2 and 3'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-10-20T14:26:20.27+00:00'
      description: null
      expiryTime: '2019-10-20T10:54:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2019-10-20T14:26:20.27+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-20T10:54:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: [
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMCFS'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sccm/providers/Microsoft.Compute/virtualMachines/DCV-SCCMVMM'
        DCV_VIPAPP16.id
        DCV_SSRS01.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-SageTerm'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-SSRS02'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-SCCM/providers/Microsoft.Compute/virtualMachines/DCV-SCCMSUP'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-SECREPORT'
        DCV_SageApp.id
      ]
      duration: 'PT4H40M'
      nonAzureComputerNames: [
        'DCV-PAPERCUT.pike.com'
        'SHRV-DC01.pike.com'
        'ROAV-DC01.pike.com'
        'ROAV-PRINT01.pike.com'
        'BURV-PRTGPRB.pike.com'
        'DCV-SFTP01.pike.com'
        'BIRV-PRINT01.pike.com'
        'UPLV-PRINT01.pike.com'
        'DCV-PCSBI.pike.com'
        'DCV-SHRTEL-LAB.pike.com'
        'WILV-PRINT01.pike.com'
        'DCV-VDI-File01.pike.com'
        'UPLV-DC01.pike.com'
        'DCV-VIEWCON02.pike.com'
        'DCV-STISIDEV02.pike.com'
        'DCV-SCHDFTP.pike.com'
        'DCV-SW-ORIONAPP.pike.com'
        'ATLV-PRINT01.pike.com'
        'AUSTV-DC01.pike.com'
        'DCV-PRINT01.pike.com'
        'DCV-PROFILES01.pike.com'
        'DCV-VIEWCON03.pike.com'
        'DCV-PCSWEB.pike.com'
        'DCV-VIEWCON04.pike.com'
        'AUSTV-PRINT01.pike.com'
        'DCV-PCS.pike.com'
        'DCV-PCSRA.pike.com'
        'WILV-FILE01.pike.com'
        'DCV-SW-NTADATA.pike.com'
        'BURV-PRINT01.pike.com'
        'DCV-VIEWCON01.pike.com'
        'DCV-STISIDEV01.pike.com'
        'ADDV-PRINT01.pike.com'
        'DCV-PCSDP.pike.com'
        'ATLV-DC01.pike.com'
        'PEBV-PRINT01.pike.com'
        'ADDV-DC01.pike.com'
        'DCV-SW-NTM.pike.com'
        'FLOV-PRINT01.pike.com'
        'DCV-PKWEBSER.pike.com'
      ]
      operatingSystem: 'Windows'
      windows: {
        includedUpdateClassifications: 'Critical, Security'
        rebootSetting: 'IfRequired'
      }
    }
  }
}

resource Pike_Backup_Hyper_V_cloud_03e89ad5_48d5_501b_b065_d54daa06409e_1acceb10_ee7d_4027_aba4_193ef1e7358b 'Microsoft.RecoveryServices/vaults/replicationFabrics/replicationProtectionContainers/replicationProtectionContainerMappings@2026-05-31-preview' = {
  parent: Pike_Backup_Hyper_V_cloud_03e89ad5_48d5_501b_b065_d54daa06409e
  name: '1acceb10-ee7d-4027-aba4-193ef1e7358b'
  properties: {
    policyId: Pike_Backup_asr_hv_policy.id
    targetProtectionContainerId: 'Microsoft Azure'
  }
  dependsOn: [
    Pike_Backup_Hyper_V
    Pike_Backup
  ]
}

resource PatchingSVC_Admin 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'Admin'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-10-19T21:50:29.693+00:00'
      description: null
      expiryTime: '2019-10-19T18:19:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2019-10-19T21:50:29.693+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-19T18:19:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    error: {
      code: null
      message: 'You have requested to create an update configuration on a machine that is not registered for Update Management.  Assure that the machine is registered for Update Management.  Machine Name(s) or Id(s): /subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-ADMGR,/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-Term01.'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: [
        DCV_SageApp.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-ADMIN'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-Term01'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-PRIMAV'
        DCV_APP.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-ADMGR'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sql-production/providers/Microsoft.Compute/virtualMachines/DCV-GridasSQL'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-LANSWPR'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-Carousel'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-PTW'
        DCV_LIC_GEOEXP.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-Gridasterm'
        DCV_LIC_MCAD.id
        DCV_LIC_IPSC.id
      ]
      duration: 'PT6H'
      nonAzureComputerNames: [
        'DCV-SW-NTADATA.pike.com'
        'DCV-LIC-ADSK.pike.com'
        'DCV-CA-WEB.pike.com'
        'DC-STORAGE.pike.com'
        'DCV-PAPERCUT.pike.com'
        'DCV-LIC-FAD.pike.com'
        'DCV-CERT01.pike.com'
        'DCV-SCHDFTP.pike.com'
        'DCV-LIC-LPILE.pike.com'
        'MTAV-HP-IMC.pike.com'
        'PHX-LIC-BROKER.pike.com'
        'DCV-LIC-ASPEN.pike.com'
        'DCV-SW-NTM.pike.com'
        'MTAV-MEPO.pike.com'
        'DCV-KMS01.pike.com'
        'DCV-APPSENSE.pike.com'
        'PHXV-LIC-ONCEN.pike.com'
        'MTAV-LANSWPR.pike.com'
        'DCV-FTP01.pike.com'
        'MTAV-NIAGARA.pike.com'
        'DCV-SW-ORIONAPP.pike.com'
        'DCV-LIC-CDEGS2.pike.com'
        'DCV-FORTICOLLEC.pike.com'
        'MTAV-AXESS.pike.com'
        'DCV-SW-ORIONSQL.pike.com'
        'DCV-PRINT01.pike.com'
        'DCV-LIC-CYME.pike.com'
        'DCV-LIC-EMTP.pike.com'
      ]
      operatingSystem: 'Windows'
      windows: {
        includedUpdateClassifications: 'Critical'
        rebootSetting: 'Never'
      }
    }
  }
}

resource PatchingSVC_Admin_3 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'Admin 3'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-10-19T22:07:16.66+00:00'
      description: null
      expiryTime: '2019-10-19T18:36:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2019-10-19T22:07:16.66+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-19T18:36:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    error: {
      code: null
      message: 'You have requested to create an update configuration on a machine that is not registered for Update Management.  Assure that the machine is registered for Update Management.  Machine Name(s) or Id(s): /subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-ADMGR,/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-Term01.'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: [
        DCV_LIC_MCAD.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sql-production/providers/Microsoft.Compute/virtualMachines/DCV-GridasSQL'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-Term01'
        DCV_APP.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-Gridasterm'
        DCV_LIC_GEOEXP.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-ADMGR'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-PTW'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-LANSWPR'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-PRIMAV'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-Carousel'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-ADMIN'
        DCV_LIC_IPSC.id
        DCV_SageApp.id
      ]
      duration: 'PT6H'
      nonAzureComputerNames: [
        'DCV-FTP01.pike.com'
        'DCV-KMS01.pike.com'
        'DCV-CERT01.pike.com'
        'MTAV-AXESS.pike.com'
        'DCV-LIC-CYME.pike.com'
        'MTAV-LANSWPR.pike.com'
        'DCV-SW-ORIONAPP.pike.com'
        'DCV-PRINT01.pike.com'
        'DCV-LIC-FAD.pike.com'
        'DCV-LIC-ADSK.pike.com'
        'DCV-LIC-EMTP.pike.com'
        'PHX-LIC-BROKER.pike.com'
        'MTAV-NIAGARA.pike.com'
        'DCV-SW-NTADATA.pike.com'
        'DCV-SW-ORIONSQL.pike.com'
        'DCV-SW-NTM.pike.com'
        'DCV-PAPERCUT.pike.com'
        'DCV-CA-WEB.pike.com'
        'DCV-APPSENSE.pike.com'
        'DCV-LIC-ASPEN.pike.com'
        'PHXV-LIC-ONCEN.pike.com'
        'DCV-FORTICOLLEC.pike.com'
        'MTAV-HP-IMC.pike.com'
        'DCV-LIC-LPILE.pike.com'
        'DC-STORAGE.pike.com'
        'DCV-LIC-CDEGS2.pike.com'
        'DCV-SCHDFTP.pike.com'
        'MTAV-MEPO.pike.com'
      ]
      operatingSystem: 'Windows'
      targets: {}
      windows: {
        includedUpdateClassifications: 'Critical'
        rebootSetting: 'Never'
      }
    }
  }
}

resource PatchingSVC_admin2 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'admin2'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-10-19T21:59:30.44+00:00'
      description: null
      expiryTime: '2019-10-19T18:28:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2019-10-19T21:59:30.44+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-19T18:28:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    error: {
      code: null
      message: 'You have requested to create an update configuration on a machine that is not registered for Update Management.  Assure that the machine is registered for Update Management.  Machine Name(s) or Id(s): /subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-ADMGR,/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-Term01.'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: [
        DCV_SageApp.id
        DCV_LIC_IPSC.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-PRIMAV'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-Carousel'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-ADMGR'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sql-production/providers/Microsoft.Compute/virtualMachines/DCV-GridasSQL'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-ADMIN'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-Gridasterm'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-LANSWPR'
        DCV_LIC_GEOEXP.id
        DCV_APP.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-PTW'
        DCV_LIC_MCAD.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-Term01'
      ]
      duration: 'PT2H'
      nonAzureComputerNames: [
        'MTAV-AXESS.pike.com'
        'DCV-APPSENSE.pike.com'
        'DCV-PRINT01.pike.com'
        'DCV-FTP01.pike.com'
        'DCV-SW-ORIONAPP.pike.com'
        'DCV-FORTICOLLEC.pike.com'
        'PHXV-LIC-ONCEN.pike.com'
        'MTAV-HP-IMC.pike.com'
        'DCV-LIC-CDEGS2.pike.com'
        'MTAV-NIAGARA.pike.com'
        'DCV-LIC-CYME.pike.com'
        'DCV-CA-WEB.pike.com'
        'DCV-KMS01.pike.com'
        'MTAV-MEPO.pike.com'
        'DCV-LIC-FAD.pike.com'
        'DCV-LIC-ADSK.pike.com'
        'DC-STORAGE.pike.com'
        'DCV-PAPERCUT.pike.com'
        'DCV-CERT01.pike.com'
        'DCV-SCHDFTP.pike.com'
        'MTAV-LANSWPR.pike.com'
        'DCV-SW-NTADATA.pike.com'
        'DCV-LIC-ASPEN.pike.com'
        'DCV-SW-NTM.pike.com'
        'DCV-LIC-LPILE.pike.com'
        'DCV-LIC-EMTP.pike.com'
        'DCV-SW-ORIONSQL.pike.com'
        'PHX-LIC-BROKER.pike.com'
      ]
      operatingSystem: 'Windows'
      windows: {
        includedUpdateClassifications: 'Critical'
        rebootSetting: 'IfRequired'
      }
    }
  }
}

resource PatchingSVC_admn 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'admn'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-10-19T14:00:23.45+00:00'
      description: null
      expiryTime: '2019-10-19T10:29:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2019-10-19T14:00:23.45+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-19T10:29:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    error: {
      code: null
      message: 'You have requested to create an update configuration on a machine that is not registered for Update Management.  Assure that the machine is registered for Update Management.  Machine Name(s) or Id(s): /subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-ADMGR,/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-Term01.'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: [
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-PTW'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-LANSWPR'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-Carousel'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-ADMGR'
        DCV_APP.id
        DCV_LIC_IPSC.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-Term01'
        DCV_LIC_GEOEXP.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sql-production/providers/Microsoft.Compute/virtualMachines/DCV-GridasSQL'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-ADMIN'
        DCV_SageApp.id
        DCV_LIC_MCAD.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-Gridasterm'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-PRIMAV'
      ]
      duration: 'PT6H'
      nonAzureComputerNames: [
        'DC-STORAGE.pike.com'
        'DCV-LIC-FAD.pike.com'
        'DCV-SW-ORIONAPP.pike.com'
        'DCV-CERT01.pike.com'
        'DCV-LIC-ASPEN.pike.com'
        'DCV-SW-NTADATA.pike.com'
        'DCV-SCHDFTP.pike.com'
        'DCV-SW-NTM.pike.com'
        'DCV-SW-ORIONSQL.pike.com'
        'DCV-PRINT01.pike.com'
        'MTAV-MEPO.pike.com'
        'DCV-LIC-CDEGS2.pike.com'
        'DCV-PAPERCUT.pike.com'
        'DCV-LIC-ADSK.pike.com'
        'DCV-LIC-LPILE.pike.com'
        'DCV-CA-WEB.pike.com'
        'DCV-APPSENSE.pike.com'
        'PHXV-LIC-ONCEN.pike.com'
        'DCV-KMS01.pike.com'
        'MTAV-LANSWPR.pike.com'
        'DCV-FTP01.pike.com'
        'MTAV-NIAGARA.pike.com'
        'MTAV-HP-IMC.pike.com'
        'DCV-LIC-CYME.pike.com'
        'DCV-FORTICOLLEC.pike.com'
        'PHX-LIC-BROKER.pike.com'
        'MTAV-AXESS.pike.com'
        'DCV-LIC-EMTP.pike.com'
      ]
      operatingSystem: 'Windows'
      windows: {
        includedUpdateClassifications: 'Critical'
        rebootSetting: 'Never'
      }
    }
  }
}

resource PatchingSVC_patch_4 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'patch 4'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-10-20T04:02:33.427+00:00'
      description: null
      expiryTime: '2019-10-20T00:31:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2019-10-20T04:02:33.427+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-20T00:31:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: [
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-Deloitte08'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-PRIMAV'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-Sframe'
        DCV_LIC_MCAD.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-AZPRTGPRB'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-ERWIN'
        DCV_Deloitte16.id
        DCV_LIC_GEOEXP.id
        DCV_TRACKER_APP.id
        DCV_LIC_IPSC.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-PTW'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sql-production/providers/Microsoft.Compute/virtualMachines/DCV-TRACKER-SQL'
      ]
      duration: 'PT6H'
      nonAzureComputerNames: [
        'MTAV-EXHT03.pike.com'
        'MTAV-EXMBS02.pike.com'
        'MTAV-EXCAS01.pike.com'
        'MTAV-PRINT02.pike.com'
        'MTAV-EXCAS03.pike.com'
        'MTAV-PRINT01.pike.com'
        'DCV-LIC-ASPEN.pike.com'
        'DCV-DC01.pike.com'
        'DCV-AZURECONF01.pike.com'
        'DCV-DC02.pike.com'
        'DCV-DHCPCL01.pike.com'
        'MTAV-EXCAS04.pike.com'
        'DCV-PCS.pike.com'
        'MTAV-EXHT04.pike.com'
        'DCV-LIC-SAGEEST.pike.com'
        'DCV-PCSBI.pike.com'
        'DCV-PCSRA.pike.com'
        'DCV-PCSWEB.pike.com'
        'MTAV-EXCAS02.pike.com'
        'DCV-LIC-FAD.pike.com'
        'DCV-LIC-EMTP.pike.com'
        'DCV-DHCPCL02.pike.com'
        'DCV-LIC-LPILE.pike.com'
        'MTAV-EXMBS01.pike.com'
        'DCV-LIC-CYME.pike.com'
        'DCV-LIC-CDEGS2.pike.com'
        'DCV-PCSDP.pike.com'
        'DCV-LIC-ADSK.pike.com'
        'MTAV-PRTGPRB.pike.com'
      ]
      operatingSystem: 'Windows'
      windows: {
        includedUpdateClassifications: 'Critical'
        rebootSetting: 'Never'
      }
    }
  }
}

resource PatchingSVC_Prod_1_SQL_2_prod_4 'Microsoft.Automation/automationAccounts/softwareUpdateConfigurations@2024-10-23' = {
  parent: PatchingSVC
  name: 'Prod 1, SQL 2, prod 4'
  properties: {
    scheduleInfo: {
      advancedSchedule: null
      creationTime: '2019-10-19T13:46:34.84+00:00'
      description: null
      expiryTime: '2019-10-19T10:13:00-04:00'
      expiryTimeOffsetMinutes: -240
      frequency: 'OneTime'
      interval: null
      isEnabled: true
      lastModifiedTime: '2019-10-19T13:46:34.84+00:00'
      nextRun: null
      nextRunOffsetMinutes: 0
      startTime: '2019-10-19T10:13:00-04:00'
      startTimeOffsetMinutes: -240
      timeZone: 'America/New_York'
    }
    error: {
      code: null
      message: 'You have requested to create an update configuration on a machine that is not registered for Update Management.  Assure that the machine is registered for Update Management.  Machine Name(s) or Id(s): /subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-ADMGR.'
    }
    tasks: {}
    updateConfiguration: {
      azureVirtualMachines: [
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sql-production/providers/Microsoft.Compute/virtualMachines/DCV-FleetSQL'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-AnalyticsD'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-LANSWPR'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-ERWIN'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-developementservers/providers/Microsoft.Compute/virtualMachines/DCV-FleetwaveD'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-INTRNLWWW1'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/MTAV-PRIMAV'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-AZPRTGPRB'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-ERWIN'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-Carousel'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sql-production/providers/Microsoft.Compute/virtualMachines/DCV-Zonar'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/virtualMachines/DCV-ADMGR'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sql-production/providers/Microsoft.Compute/virtualMachines/DCV-GridasSQL'
        DCV_Deloitte16.id
        DCV_LIC_GEOEXP.id
        DCV_TRACKER_APP.id
        DCV_LIC_IPSC.id
        DCV_APP.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-Gridasterm'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sql-production/providers/Microsoft.Compute/virtualMachines/DCV-RPSQL02'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-PTW'
        DCV_LIC_MCAD.id
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-Deloitte08'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-SQL-Production/providers/Microsoft.Compute/virtualMachines/DCV-SQLSYSCL02'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/virtualMachines/DCV-LIC-Sframe'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-sql-production/providers/Microsoft.Compute/virtualMachines/DCV-TRACKER-SQL'
      ]
      duration: 'PT6H'
      nonAzureComputerNames: [
        'DCV-PCS.pike.com'
        'LONV-PRINT01.pike.com'
        'PITTV-PRINT01.pike.com'
        'DCV-LIC-EMTP.pike.com'
        'DCV-ADFS02.pike.com'
        'COMV-PRINT02.pike.com'
        'CLEV-PRINT01.pike.com'
        'DCV-EVAULTPORT.pike.com'
        'DCV-CA-WEB.pike.com'
        'MTAV-EXMBS02.pike.com'
        'DCV-KMS01.pike.com'
        'MTAV-PRINT01.pike.com'
        'DCV-PCSBI.pike.com'
        'PINV-PRINT01.pike.com'
        'MTAV-EXHT04.pike.com'
        'DCV-CERT01.pike.com'
        'DCV-PCSWEB.pike.com'
        'JKNV-PRINT01.pike.com'
        'MTAV-EXCAS01.pike.com'
        'DCV-PCSDP.pike.com'
        'MTAV-EXMBS01.pike.com'
        'LOUV-PRINT01.pike.com'
        'DCV-SQLCL02.pike.com'
        'EXTV-PRINT01.pike.com'
        'COLV-PRINT01.pike.com'
        'DCV-LIC-ADSK.pike.com'
        'LAKV-PRINT01.pike.com'
        'DCV-SQLSYS02.pike.com'
        'DCV-IT-FILE01.pike.com'
        'GLEV-PRINT01.pike.com'
        'MTAV-PRINT02.pike.com'
        'MGAV-PRINT01.pike.com'
        'PBGV-PRINT01.pike.com'
        'LITV-PRINT01.pike.com'
        'DCV-KOFAX.pike.com'
        'DCV-LIC-SAGEEST.pike.com'
        'OWFV-PRINT01.pike.com'
        'DCV-LIC-LPILE.pike.com'
        'DCV-LIC-FAD.pike.com'
        'DCV-APPSENSE.pike.com'
        'DCV-FTP01.pike.com'
        'CINV-PRINT01.pike.com'
        'MTAV-EXHT03.pike.com'
        'DCV-DC02.pike.com'
        'DCV-ADFS01.pike.com'
        'DCV-DHCPCL01.pike.com'
        'MTAV-PRTGPRB.pike.com'
        'DCV-ULTISQL.pike.com'
        'CLVV-PRINT01.pike.com'
        'MANV-PRINT01.pike.com'
        'CHARV-PRINT01.pike.com'
        'DCV-LIC-CYME.pike.com'
        'DCV-LIC-ASPEN.pike.com'
        'DCV-DC01.pike.com'
        'DCV-AZURECONF01.pike.com'
        'MTAV-EXCAS02.pike.com'
        'DENV-PRINT01.pike.com'
        'DCV-LIC-CDEGS2.pike.com'
        'NASV-PRINT01.pike.com'
        'CREV-PRINT01.pike.com'
        'DCV-DHCPCL02.pike.com'
        'MTAV-EXCAS03.pike.com'
        'MTAV-EXCAS04.pike.com'
        'DULV-PRINT01.pike.com'
        'PHXV-PRINT01.pike.com'
        'DCV-PCSRA.pike.com'
        'DCV-EXCH2K16.pike.com'
        'DCV-FILE01.pike.com'
        'BLAV-PRINT01.pike.com'
        'DCV-FORTICOLLEC.pike.com'
      ]
      operatingSystem: 'Windows'
      windows: {
        includedUpdateClassifications: 'Critical, Security'
        rebootSetting: 'Never'
      }
    }
  }
}

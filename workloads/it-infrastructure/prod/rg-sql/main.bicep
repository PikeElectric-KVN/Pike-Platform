// workloads/it-infrastructure/prod/rg-sql/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-sql' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (10 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   10  asr-seed-disk: Azure Site Recovery seed disk (asrseeddisk-*) from the Azure Migrate replication; Azure-managed runtime state, created and deleted by Server Migration Service. Removed here after replication deleted it live (2026-10-29)

resource asrseeddisk_DCV_FAPP_DCV_FAPP_0bbdac37_8499_4ac1_a62c_fafb042f5729 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_FAPP-DCV_FAPP-0bbdac37-8499-4ac1-a62c-fafb042f5729'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 1100
    diskMBpsReadWrite: 125
    diskSizeGB: 150
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P15'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-f8ace76b-1a8f-51e2-840f-4e26cf3a70b4': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_FAPP_DCV_FAPP_47886aff_528b_4d6f_b683_802f877dce17 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_FAPP-DCV_FAPP-47886aff-528b-4d6f-b683-802f877dce17'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 80
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P10'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-f8ace76b-1a8f-51e2-840f-4e26cf3a70b4': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_Intl_DCV_Intl_288d1fb2_3596_4c28_b4c9_cff7a9349d78 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_Intl-DCV_Intl-288d1fb2-3596-4c28-b4c9-cff7a9349d78'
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
    tier: 'P15'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-f0b35319-4174-5977-a984-e7661a93d95a': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_Intl_DCV_Intl_2bd5b706_2c06_4d01_8c42_58b9c8899d81 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_Intl-DCV_Intl-2bd5b706-2c06-4d01-8c42-58b9c8899d81'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 7500
    diskMBpsReadWrite: 250
    diskSizeGB: 2560
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P50'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-f0b35319-4174-5977-a984-e7661a93d95a': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_Intl_DCV_Intl_4f69d889_4302_4b67_8065_b56e5c9a1c80 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_Intl-DCV_Intl-4f69d889-4302-4b67-8065-b56e5c9a1c80'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 7500
    diskMBpsReadWrite: 250
    diskSizeGB: 1639
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P40'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-f0b35319-4174-5977-a984-e7661a93d95a': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_Intl_DCV_Intl_731bea2e_dbbb_46ef_85a8_8e294af31629 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_Intl-DCV_Intl-731bea2e-dbbb-46ef-85a8-8e294af31629'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 5000
    diskMBpsReadWrite: 200
    diskSizeGB: 1024
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P30'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-f0b35319-4174-5977-a984-e7661a93d95a': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_Intl_DCV_Intl_8894622e_ad9e_4d8d_9f78_ac949b70a930 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_Intl-DCV_Intl-8894622e-ad9e-4d8d-9f78-ac949b70a930'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 1100
    diskMBpsReadWrite: 125
    diskSizeGB: 150
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P15'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-f0b35319-4174-5977-a984-e7661a93d95a': 'This resource is in use by Server Migration Service.'
  }
}

resource nic_DCV_FAPPSQL_00_test 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-FAPPSQL-00-test'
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
          'nic-DCV-FAPPSQL-00-test',
          'nic-DCV-FAPPSQL-00-test-ipConfig'
        )
        name: 'nic-DCV-FAPPSQL-00-test-ipConfig'
        properties: {
          primary: true
          privateIPAddress: '10.0.0.10'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-migration-test/providers/Microsoft.Network/virtualNetworks/vnet-migration-test/subnets/default'
            resourceGroup: 'rg-migration-test'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  tags: {
    MigrateProject: 'proj-lift-and-shift'
  }
}

resource DCV_FAPPSQL_test 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-FAPPSQL-test'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_F4s_v2'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: nic_DCV_FAPPSQL_00_test.id
          properties: {
            primary: true
          }
        }
      ]
    }
    securityProfile: {
      securityType: 'Standard'
    }
    storageProfile: {
      dataDisks: [
        {
          caching: 'None'
          createOption: 'Attach'
          deleteOption: 'Detach'
          diskSizeGB: 256
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-FAPPSQL-datadisk-01-test')
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-FAPPSQL-datadisk-01-test'
          toBeDetached: false
        }
      ]
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'Attach'
        deleteOption: 'Detach'
        diskSizeGB: 80
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-FAPPSQL-OSdisk-00-test')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-FAPPSQL-OSdisk-00-test'
        osType: 'Windows'
      }
    }
  }
  tags: {
    MigrateProject: 'proj-lift-and-shift'
  }
}

resource Microsoft_SqlVirtualMachine_sqlVirtualMachines_dcv_fappsql_test 'Microsoft.SqlVirtualMachine/sqlVirtualMachines@2023-10-01' = {
  location: 'eastus'
  name: 'dcv-fappsql-test'
  properties: {
    enableAutomaticUpgrade: true
    leastPrivilegeMode: 'NotSet'
    sqlImageOffer: 'SQL2017-WS2016'
    sqlImageSku: 'Standard'
    sqlManagement: 'LightWeight'
    sqlServerLicenseType: 'AHUB'
    virtualMachineResourceId: DCV_FAPPSQL_test.id
  }
}

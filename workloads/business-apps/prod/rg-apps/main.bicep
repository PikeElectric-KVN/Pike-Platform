// workloads/business-apps/prod/rg-apps/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-apps' (87f4a1d8-571b-4676-b2c8-42b7c0d75cf5), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource asrseeddisk_DCV_DOCU_DCV_DOCU_08bfc92a_3aea_473d_b45c_b15d0a4951ea 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_DOCU-DCV_DOCU-08bfc92a-3aea-473d-b45c-b15d0a4951ea'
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
    'asrseeddisk-a72f16c4-4364-5adf-ab3f-0c6067b8d5d4': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_FIEL_DCV_FIEL_723c7f34_82fe_4346_bd5d_a33264c6279b 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_FIEL-DCV_FIEL-723c7f34-82fe-4346-bd5d-a33264c6279b'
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
    'asrseeddisk-8da161fc-076b-5c58-ac9a-d46cc906d1c2': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_FIEL_DCV_FIEL_ca836cd5_8982_4fdf_95d9_17800e7b46b7 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_FIEL-DCV_FIEL-ca836cd5-8982-4fdf-95d9-17800e7b46b7'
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
    'asrseeddisk-8da161fc-076b-5c58-ac9a-d46cc906d1c2': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_INTL_DCV_INTL_0c8a7d3e_ada7_4046_a2d8_323386c727fb 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_INTL-DCV_INTL-0c8a7d3e-ada7-4046-a2d8-323386c727fb'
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
    'asrseeddisk-f11d0ed6-6ec3-5543-9c4e-91bc3bc88015': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_INTL_DCV_INTL_ecc2c3a0_c088_4891_9dd2_10f2aa7f8ac9 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_INTL-DCV_INTL-ecc2c3a0-c088-4891-9dd2-10f2aa7f8ac9'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 100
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
    'asrseeddisk-f11d0ed6-6ec3-5543-9c4e-91bc3bc88015': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_PCGW_DCV_PCGW_9411316f_c2a2_483b_96e3_2db6aeef34a7 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PCGW-DCV_PCGW-9411316f-c2a2-483b-96e3-2db6aeef34a7'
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
    'asrseeddisk-2fd78570-e0d9-5689-9736-8e70f759050f': 'This resource is in use by Server Migration Service.'
  }
}

resource nic_DCV_FIELDAPP_00_test 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-FIELDAPP-00-test'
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
          'nic-DCV-FIELDAPP-00-test',
          'nic-DCV-FIELDAPP-00-test-ipConfig'
        )
        name: 'nic-DCV-FIELDAPP-00-test-ipConfig'
        properties: {
          primary: true
          privateIPAddress: '10.0.0.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/87f4a1d8-571b-4676-b2c8-42b7c0d75cf5/resourceGroups/rg-migration-test/providers/Microsoft.Network/virtualNetworks/vnet-migration-test/subnets/default'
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

resource DCV_FIELDAPP_test 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-FIELDAPP-test'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2as_v5'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: nic_DCV_FIELDAPP_00_test.id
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
          diskSizeGB: 150
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-FIELDAPP-datadisk-01-test')
            storageAccountType: 'Premium_LRS'
          }
          name: 'DCV-FIELDAPP-datadisk-01-test'
          toBeDetached: false
        }
      ]
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'Attach'
        deleteOption: 'Detach'
        diskSizeGB: 128
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-FIELDAPP-OSdisk-00-test')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-FIELDAPP-OSdisk-00-test'
        osType: 'Windows'
      }
    }
  }
  tags: {
    MigrateProject: 'proj-lift-and-shift'
  }
}

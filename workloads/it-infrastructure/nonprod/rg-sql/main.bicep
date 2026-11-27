// workloads/it-infrastructure/nonprod/rg-sql/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-sql' (a3622407-6bc6-44ec-a6b1-5f6dc1100f03), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (11 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  inline-duplicate: also declared inline in its parent; the inline form is kept
//   10  asr-seed-disk: Azure Site Recovery seed disk (asrseeddisk-*) from the Azure Migrate replication; Azure-managed runtime state, created and deleted by Server Migration Service. Removed here after replication deleted it live (2026-10-29)

resource asrseeddisk_DCV_SQLC_DCV_SQLC_3cfa7fdf_7a3d_4a58_9951_c894d656c641 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_SQLC-DCV_SQLC-3cfa7fdf-7a3d-4a58-9951-c894d656c641'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 20
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'StandardSSD_LRS'
    tier: 'Standard'
  }
  tags: {
    'asrseeddisk-28b203b6-b809-54d2-9def-06d8a8ba2055': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_SQLC_DCV_SQLC_6a16ab1b_6736_4aad_84e4_20723e8d96b6 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_SQLC-DCV_SQLC-6a16ab1b-6736-4aad-84e4-20723e8d96b6'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 180
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'StandardSSD_LRS'
    tier: 'Standard'
  }
  tags: {
    'asrseeddisk-28b203b6-b809-54d2-9def-06d8a8ba2055': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_SQLC_DCV_SQLC_aaabe0cd_f1b2_44d3_b4a0_ef02bc41ec12 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_SQLC-DCV_SQLC-aaabe0cd-f1b2-44d3-b4a0-ef02bc41ec12'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 500
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'StandardSSD_LRS'
    tier: 'Standard'
  }
  tags: {
    'asrseeddisk-28b203b6-b809-54d2-9def-06d8a8ba2055': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_SQLC_DCV_SQLC_bdcbf1b5_f002_47a8_a90d_fd52e570b855 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_SQLC-DCV_SQLC-bdcbf1b5-f002-47a8-a90d-fd52e570b855'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 1229
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'StandardSSD_LRS'
    tier: 'Standard'
  }
  tags: {
    'asrseeddisk-28b203b6-b809-54d2-9def-06d8a8ba2055': 'This resource is in use by Server Migration Service.'
  }
}

resource lb_sqlag_dev_eastus_01 'Microsoft.Network/loadBalancers@2025-07-01' = {
  location: 'eastus'
  name: 'lb-sqlag-dev-eastus-01'
  properties: {
    backendAddressPools: [
      {
        id: resourceId(
          'Microsoft.Network/loadBalancers/backendAddressPools',
          'lb-sqlag-dev-eastus-01',
          'be-sqlag-dev-eastus-01'
        )
        name: 'be-sqlag-dev-eastus-01'
        properties: {
          loadBalancerBackendAddresses: [
            {
              name: 'rg-sql_nic-DCV-SQLDEV-01A-00nic-DCV-SQLDEV-01A-00-ipConfig'
              properties: {}
            }
            {
              name: 'rg-sql_nic-DCV-SQLDEV-01B-00nic-DCV-SQLDEV-01B-00-ipConfig'
              properties: {}
            }
          ]
        }
      }
    ]
    frontendIPConfigurations: [
      {
        id: resourceId(
          'Microsoft.Network/loadBalancers/frontendIPConfigurations',
          'lb-sqlag-dev-eastus-01',
          'fe-sqlag-dev-eastus-01'
        )
        name: 'fe-sqlag-dev-eastus-01'
        properties: {
          privateIPAddress: '10.240.0.134'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/a3622407-6bc6-44ec-a6b1-5f6dc1100f03/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure-dev/subnets/snet-default'
            resourceGroup: 'rg-infrastructure-shared'
          }
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/loadBalancers/frontendIPConfigurations',
          'lb-sqlag-dev-eastus-01',
          'fe-sqlclu-dev-eastus-01'
        )
        name: 'fe-sqlclu-dev-eastus-01'
        properties: {
          privateIPAddress: '10.240.0.135'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/a3622407-6bc6-44ec-a6b1-5f6dc1100f03/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure-dev/subnets/snet-default'
            resourceGroup: 'rg-infrastructure-shared'
          }
        }
      }
    ]
    inboundNatPools: []
    inboundNatRules: []
    loadBalancingRules: [
      {
        id: resourceId(
          'Microsoft.Network/loadBalancers/loadBalancingRules',
          'lb-sqlag-dev-eastus-01',
          'lbr-sqlag-dev-eastus-01'
        )
        name: 'lbr-sqlag-dev-eastus-01'
        properties: {
          backendAddressPool: {
            id: resourceId(
              'Microsoft.Network/loadBalancers/backendAddressPools',
              'lb-sqlag-dev-eastus-01',
              'be-sqlag-dev-eastus-01'
            )
          }
          backendAddressPools: [
            {
              id: resourceId(
                'Microsoft.Network/loadBalancers/backendAddressPools',
                'lb-sqlag-dev-eastus-01',
                'be-sqlag-dev-eastus-01'
              )
            }
          ]
          backendPort: 1433
          disableOutboundSnat: false
          enableConnectionTracking: false
          enableFloatingIP: true
          enableTcpReset: true
          frontendIPConfiguration: {
            id: resourceId(
              'Microsoft.Network/loadBalancers/frontendIPConfigurations',
              'lb-sqlag-dev-eastus-01',
              'fe-sqlag-dev-eastus-01'
            )
          }
          frontendPort: 1433
          idleTimeoutInMinutes: 4
          loadDistribution: 'Default'
          probe: {
            id: resourceId('Microsoft.Network/loadBalancers/probes', 'lb-sqlag-dev-eastus-01', 'hp-sqlag-dev-eastus-01')
          }
          protocol: 'Tcp'
        }
      }
    ]
    outboundRules: []
    probes: [
      {
        id: resourceId('Microsoft.Network/loadBalancers/probes', 'lb-sqlag-dev-eastus-01', 'hp-sqlag-dev-eastus-01')
        name: 'hp-sqlag-dev-eastus-01'
        properties: {
          intervalInSeconds: 5
          noHealthyBackendsBehavior: 'AllProbedDown'
          numberOfProbes: 2
          port: 59999
          probeThreshold: 1
          protocol: 'Tcp'
        }
      }
    ]
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource DCV_SQLDEV_01A 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-SQLDEV-01A'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_NV8as_v4'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: nic_DCV_SQLDEV_01A_00.id
          properties: {
            primary: true
          }
        }
      ]
    }
    securityProfile: {
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    storageProfile: {
      dataDisks: [
        {
          caching: 'None'
          createOption: 'Attach'
          deleteOption: 'Detach'
          diskSizeGB: 2048
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-SQLDEV-01A-datadisk-01')
            storageAccountType: 'StandardSSD_LRS'
          }
          name: 'DCV-SQLDEV-01A-datadisk-01'
          toBeDetached: false
        }
        {
          caching: 'None'
          createOption: 'Attach'
          deleteOption: 'Detach'
          diskSizeGB: 1024
          lun: 1
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-SQLDEV-01A-datadisk-00')
            storageAccountType: 'StandardSSD_LRS'
          }
          name: 'DCV-SQLDEV-01A-datadisk-00'
          toBeDetached: false
        }
        {
          caching: 'None'
          createOption: 'Attach'
          deleteOption: 'Detach'
          diskSizeGB: 1024
          lun: 2
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-SQLDEV-01A-datadisk-01-cb635afd-43ea-446c-a7a0-e932e7ddc5f0')
            storageAccountType: 'StandardSSD_LRS'
          }
          name: 'DCV-SQLDEV-01A-datadisk-01-cb635afd-43ea-446c-a7a0-e932e7ddc5f0'
          toBeDetached: false
        }
        {
          caching: 'None'
          createOption: 'Attach'
          deleteOption: 'Detach'
          diskSizeGB: 128
          lun: 3
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-SQLDEV-01A-datadisk-02')
            storageAccountType: 'StandardSSD_LRS'
          }
          name: 'DCV-SQLDEV-01A-datadisk-02'
          toBeDetached: false
        }
      ]
      diskControllerType: 'SCSI'
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'Attach'
        deleteOption: 'Detach'
        diskSizeGB: 100
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-SQLDEV-01A-OSdisk-00')
          storageAccountType: 'StandardSSD_LRS'
        }
        name: 'DCV-SQLDEV-01A-OSdisk-00'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'SQL Server'
    aum: 'dev-sql-primary'
    businesscriticality: 'Medium'
    businessunit: 'Pike Corp Business Unit'
    costcenter: '4340 - Infrastructure - IT'
    environment: 'Dev'
    owner: 'DBA Team'
    region: 'EastUs'
    resourcetype: 'Dedicated'
  }
  zones: [
    '1'
  ]
}

resource DCV_SQLDEV_01B 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-SQLDEV-01B'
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
          id: nic_DCV_SQLDEV_01B_00.id
          properties: {
            primary: true
          }
        }
      ]
    }
    securityProfile: {
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    storageProfile: {
      dataDisks: [
        {
          caching: 'None'
          createOption: 'Attach'
          deleteOption: 'Detach'
          diskSizeGB: 2048
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-SQLDEV-01B-datadisk-01')
            storageAccountType: 'StandardSSD_LRS'
          }
          name: 'DCV-SQLDEV-01B-datadisk-01'
          toBeDetached: false
        }
        {
          caching: 'None'
          createOption: 'Attach'
          deleteOption: 'Detach'
          diskSizeGB: 1024
          lun: 1
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-SQLDEV-01B-datadisk-00')
            storageAccountType: 'StandardSSD_LRS'
          }
          name: 'DCV-SQLDEV-01B-datadisk-00'
          toBeDetached: false
        }
        {
          caching: 'None'
          createOption: 'Attach'
          deleteOption: 'Detach'
          diskSizeGB: 1024
          lun: 2
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-SQLDEV-01B-datadisk-01-35f5e24e-d093-4359-87c2-d24aeb543eb2')
            storageAccountType: 'StandardSSD_LRS'
          }
          name: 'DCV-SQLDEV-01B-datadisk-01-35f5e24e-d093-4359-87c2-d24aeb543eb2'
          toBeDetached: false
        }
        {
          caching: 'None'
          createOption: 'Attach'
          deleteOption: 'Detach'
          diskSizeGB: 128
          lun: 3
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DCV-SQLDEV-01B-datadisk-02')
            storageAccountType: 'StandardSSD_LRS'
          }
          name: 'DCV-SQLDEV-01B-datadisk-02'
          toBeDetached: false
        }
      ]
      diskControllerType: 'SCSI'
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'Attach'
        deleteOption: 'Detach'
        diskSizeGB: 100
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-SQLDEV-01B-OSdisk-00')
          storageAccountType: 'StandardSSD_LRS'
        }
        name: 'DCV-SQLDEV-01B-OSdisk-00'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'SQL Server'
    aum: 'dev-sql-secondary'
    businesscriticality: 'Medium'
    businessunit: 'Pike Corp Business Unit'
    costcenter: '4340 - Infrastructure - IT'
    environment: 'Dev'
    owner: 'DBA Team'
    region: 'EastUs'
    resourcetype: 'Dedicated'
  }
  zones: [
    '2'
  ]
}

resource nic_DCV_SQLDEV_01A_00 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-SQLDEV-01A-00'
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
          'nic-DCV-SQLDEV-01A-00',
          'nic-DCV-SQLDEV-01A-00-ipConfig'
        )
        name: 'nic-DCV-SQLDEV-01A-00-ipConfig'
        properties: {
          loadBalancerBackendAddressPools: [
            {
              id: resourceId(
                'Microsoft.Network/loadBalancers/backendAddressPools',
                'lb-sqlag-dev-eastus-01',
                'be-sqlag-dev-eastus-01'
              )
            }
          ]
          primary: true
          privateIPAddress: '10.240.0.132'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/a3622407-6bc6-44ec-a6b1-5f6dc1100f03/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure-dev/subnets/snet-default'
            resourceGroup: 'rg-infrastructure-shared'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  dependsOn: []
}

resource nic_DCV_SQLDEV_01B_00 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-SQLDEV-01B-00'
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
          'nic-DCV-SQLDEV-01B-00',
          'nic-DCV-SQLDEV-01B-00-ipConfig'
        )
        name: 'nic-DCV-SQLDEV-01B-00-ipConfig'
        properties: {
          loadBalancerBackendAddressPools: [
            {
              id: resourceId(
                'Microsoft.Network/loadBalancers/backendAddressPools',
                'lb-sqlag-dev-eastus-01',
                'be-sqlag-dev-eastus-01'
              )
            }
          ]
          primary: true
          privateIPAddress: '10.240.0.133'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/a3622407-6bc6-44ec-a6b1-5f6dc1100f03/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure-dev/subnets/snet-default'
            resourceGroup: 'rg-infrastructure-shared'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  dependsOn: []
}

resource Microsoft_SqlVirtualMachine_sqlVirtualMachines_dcv_sqldev_01a 'Microsoft.SqlVirtualMachine/sqlVirtualMachines@2023-10-01' = {
  location: 'eastus'
  name: 'dcv-sqldev-01a'
  properties: {
    enableAutomaticUpgrade: true
    leastPrivilegeMode: 'NotSet'
    sqlImageOffer: 'SQL2022-WS2025'
    sqlImageSku: 'Developer'
    sqlManagement: 'LightWeight'
    sqlServerLicenseType: 'PAYG'
    virtualMachineResourceId: DCV_SQLDEV_01A.id
  }
}

resource Microsoft_SqlVirtualMachine_sqlVirtualMachines_dcv_sqldev_01b 'Microsoft.SqlVirtualMachine/sqlVirtualMachines@2023-10-01' = {
  location: 'eastus'
  name: 'dcv-sqldev-01b'
  properties: {
    enableAutomaticUpgrade: true
    leastPrivilegeMode: 'NotSet'
    sqlImageOffer: 'SQL2022-WS2025'
    sqlImageSku: 'Developer'
    sqlManagement: 'LightWeight'
    sqlServerLicenseType: 'PAYG'
    virtualMachineResourceId: DCV_SQLDEV_01B.id
  }
}

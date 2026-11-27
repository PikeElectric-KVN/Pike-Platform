// workloads/pike-it-security/prod/rg-itsec/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-itsec' (d6d77122-e24c-4324-872c-ef9856238764), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource asrseeddisk_DCV_DMZT_DCV_DMZT_9dd17484_ea65_418c_a99f_b37e2e166ce0 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_DMZT-DCV_DMZT-9dd17484-ea65-418c-a99f-b37e2e166ce0'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 240
    diskMBpsReadWrite: 50
    diskSizeGB: 60
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P6'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-1321e6c2-ffd4-50f8-9e2f-63dc6e1291a2': 'This resource is in use by Server Migration Service.'
  }
}

resource nic_DCV_DCE01_00 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'nic-DCV-DCE01-00'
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
          'nic-DCV-DCE01-00',
          'nic-DCV-DCE01-00-ipConfig'
        )
        name: 'nic-DCV-DCE01-00-ipConfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.10.132'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-itsec/subnets/default'
            resourceGroup: 'rg-itsec-infrastructure'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
}

resource DCV_DCE01 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'DCV-DCE01'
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
          id: nic_DCV_DCE01_00.id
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
      dataDisks: []
      diskControllerType: 'SCSI'
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'Attach'
        deleteOption: 'Detach'
        diskSizeGB: 128
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DCV-DCE01-OSdisk-00')
          storageAccountType: 'Premium_LRS'
        }
        name: 'DCV-DCE01-OSdisk-00'
        osType: 'Windows'
      }
    }
  }
  tags: {
    application: 'Delinea'
    aum: 'prod'
    businesscriticality: 'Medium'
    businessunit: 'Pike Corp Business Unit'
    costcenter: '4335 - Security and Compliance - IT'
    environment: 'Prod'
    owner: 'Security Team'
    region: 'EastUs'
    resourcetype: 'Dedicated'
  }
}

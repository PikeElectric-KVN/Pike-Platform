// workloads/it-infrastructure/prod/rg-vm-intune-cert-connector/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-vm-intune-cert-connector' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (1 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  inline-duplicate: also declared inline in its parent; the inline form is kept

resource lb_certconn 'Microsoft.Network/loadBalancers@2025-07-01' = {
  location: 'eastus'
  name: 'lb-certconn'
  properties: {
    backendAddressPools: [
      {
        id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'lb-certconn', 'be-certconn')
        name: 'be-certconn'
        properties: {
          loadBalancerBackendAddresses: [
            {
              name: 'rg-vm-intune-cert-connector_azuv-certconn0160_z1ipconfig1'
              properties: {}
            }
            {
              name: 'rg-vm-intune-cert-connector_azuv-certconn02665_z2ipconfig1'
              properties: {}
            }
          ]
        }
      }
    ]
    frontendIPConfigurations: [
      {
        id: resourceId('Microsoft.Network/loadBalancers/frontendIPConfigurations', 'lb-certconn', 'lb-certconn-ip')
        name: 'lb-certconn-ip'
        properties: {
          privateIPAddress: '10.240.0.6'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure/subnets/default'
            resourceGroup: 'rg-infrastructure-shared'
          }
        }
        zones: [
          '1'
          '2'
          '3'
        ]
      }
    ]
    inboundNatPools: []
    inboundNatRules: []
    loadBalancingRules: [
      {
        id: resourceId('Microsoft.Network/loadBalancers/loadBalancingRules', 'lb-certconn', 'lbr-certconn-https')
        name: 'lbr-certconn-https'
        properties: {
          backendAddressPool: {
            id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'lb-certconn', 'be-certconn')
          }
          backendAddressPools: [
            {
              id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'lb-certconn', 'be-certconn')
            }
          ]
          backendPort: 443
          disableOutboundSnat: true
          enableConnectionTracking: false
          enableFloatingIP: false
          enableTcpReset: false
          frontendIPConfiguration: {
            id: resourceId('Microsoft.Network/loadBalancers/frontendIPConfigurations', 'lb-certconn', 'lb-certconn-ip')
          }
          frontendPort: 443
          idleTimeoutInMinutes: 4
          loadDistribution: 'Default'
          probe: {
            id: resourceId('Microsoft.Network/loadBalancers/probes', 'lb-certconn', 'hp-certconn-https')
          }
          protocol: 'Tcp'
        }
      }
      {
        id: resourceId('Microsoft.Network/loadBalancers/loadBalancingRules', 'lb-certconn', 'lbr-certconn')
        name: 'lbr-certconn'
        properties: {
          backendAddressPool: {
            id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'lb-certconn', 'be-certconn')
          }
          backendAddressPools: [
            {
              id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'lb-certconn', 'be-certconn')
            }
          ]
          backendPort: 80
          disableOutboundSnat: true
          enableConnectionTracking: false
          enableFloatingIP: false
          enableTcpReset: false
          frontendIPConfiguration: {
            id: resourceId('Microsoft.Network/loadBalancers/frontendIPConfigurations', 'lb-certconn', 'lb-certconn-ip')
          }
          frontendPort: 80
          idleTimeoutInMinutes: 4
          loadDistribution: 'Default'
          probe: {
            id: resourceId('Microsoft.Network/loadBalancers/probes', 'lb-certconn', 'hp-certconn-https')
          }
          protocol: 'Tcp'
        }
      }
    ]
    outboundRules: []
    probes: [
      {
        id: resourceId('Microsoft.Network/loadBalancers/probes', 'lb-certconn', 'hp-certconn-https')
        name: 'hp-certconn-https'
        properties: {
          intervalInSeconds: 5
          noHealthyBackendsBehavior: 'AllProbedDown'
          numberOfProbes: 1
          port: 443
          probeThreshold: 1
          protocol: 'Https'
          requestPath: '/ndes-healthcheck'
        }
      }
    ]
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource azuv_certconn01 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'azuv-certconn01'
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
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: azuv_certconn0160_z1.id
          properties: {
            deleteOption: 'Delete'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'azuv-certconn01'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: false
            rebootSetting: 'IfRequired'
          }
          enableHotpatching: true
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
        sku: '2022-datacenter-azure-edition-hotpatch'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'azuv-certconn01_OsDisk_1_e2af322430964c1198e4df41efa0ddb8')
          storageAccountType: 'StandardSSD_LRS'
        }
        name: 'azuv-certconn01_OsDisk_1_e2af322430964c1198e4df41efa0ddb8'
        osType: 'Windows'
      }
    }
  }
  zones: [
    '1'
  ]
}

resource azuv_certconn02 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'azuv-certconn02'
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
      vmSize: 'Standard_D2s_v3'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: azuv_certconn02665_z2.id
          properties: {
            deleteOption: 'Detach'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'padmin'
      allowExtensionOperations: true
      computerName: 'azuv-certconn02'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            bypassPlatformSafetyChecksOnUserSchedule: false
            rebootSetting: 'IfRequired'
          }
          enableHotpatching: true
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
        sku: '2022-datacenter-azure-edition-hotpatch'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'azuv-certconn02_OsDisk_1_e0998e3537fa47089e2afa119c08859b')
          storageAccountType: 'StandardSSD_LRS'
        }
        name: 'azuv-certconn02_OsDisk_1_e0998e3537fa47089e2afa119c08859b'
        osType: 'Windows'
      }
    }
  }
  zones: [
    '2'
  ]
}

resource azuv_certconn0160_z1 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'azuv-certconn0160_z1'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'azuv-certconn0160_z1', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          loadBalancerBackendAddressPools: [
            {
              id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'lb-certconn', 'be-certconn')
            }
          ]
          primary: true
          privateIPAddress: '10.240.0.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure/subnets/default'
            resourceGroup: 'rg-infrastructure-shared'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  dependsOn: []
}

resource azuv_certconn02665_z2 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'azuv-certconn02665_z2'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'azuv-certconn02665_z2', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          loadBalancerBackendAddressPools: [
            {
              id: resourceId('Microsoft.Network/loadBalancers/backendAddressPools', 'lb-certconn', 'be-certconn')
            }
          ]
          primary: true
          privateIPAddress: '10.240.0.7'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure/subnets/default'
            resourceGroup: 'rg-infrastructure-shared'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  dependsOn: []
}

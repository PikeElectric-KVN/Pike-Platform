// workloads/microsoft-azure-enterprise/prod/Pike-Security/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Pike-Security' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (1); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Network/publicIPAddresses properties.natGateway
//
// Curated out of the export (7 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  dns-soa: SOA record is created automatically with the zone
//   4  inline-duplicate: also declared inline in its parent; the inline form is kept
//   2  secret: secrets never belong in code; values are managed outside Git

resource AVSecurity 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'AVSecurity'
  properties: {
    accessPolicies: [
      {
        objectId: 'c61ee526-20f9-4b0b-a368-ae0e31722769'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '6790ff34-f708-43a8-82c9-bb618ea8f1b5'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '48efeeea-5033-469b-809d-017f9e6feb7d'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '9120a0fc-dfb9-4751-b3b7-a61969cc5ee3'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '1a0546c9-f4fc-4515-b4ff-e75bcf3c710b'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
    ]
    enablePurgeProtection: true
    enableRbacAuthorization: false
    enableSoftDelete: true
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: true
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://avsecurity.vault.azure.net/'
  }
}

resource ServerSecurity 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'ServerSecurity'
  properties: {
    accessPolicies: [
      {
        objectId: '48efeeea-5033-469b-809d-017f9e6feb7d'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '9120a0fc-dfb9-4751-b3b7-a61969cc5ee3'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '27a32648-fd31-4cdc-859b-3c56f7b08445'
        permissions: {
          certificates: []
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          secrets: []
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: 'f798b26b-e932-4416-95ae-ef0552b81aa4'
        permissions: {
          certificates: []
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          secrets: []
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: 'c61ee526-20f9-4b0b-a368-ae0e31722769'
        permissions: {
          certificates: []
          keys: []
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '1a0546c9-f4fc-4515-b4ff-e75bcf3c710b'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
    ]
    enablePurgeProtection: true
    enableRbacAuthorization: false
    enableSoftDelete: true
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: false
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://serversecurity.vault.azure.net/'
  }
}

resource azuv_sec_pp_lnx_nsg 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'azuv-sec-pp-lnx-nsg'
  properties: {
    securityRules: []
  }
  tags: {
    used_by: 'normalyze-k08ktmn0xvzwptf85v06'
  }
}

resource privatelink_blob_core_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.blob.core.windows.net'
  properties: {}
  tags: {
    used_by: 'normalyze-k08ktmn0xvzwptf85v06'
  }
}

resource azuv_sec_pp_lnx_ip 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'azuv-sec-pp-lnx-ip'
  properties: {
    ddosSettings: {
      protectionMode: 'VirtualNetworkInherited'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '57.154.208.244'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  tags: {
    used_by: 'normalyze-k08ktmn0xvzwptf85v06'
  }
  zones: [
    '1'
  ]
}

resource vnet_itsec_proofpoint_IPv4 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-itsec-proofpoint-IPv4'
  properties: {
    idleTimeoutInMinutes: 4
    ipAddress: '13.90.9.102'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  zones: [
    '1'
    '2'
    '3'
  ]
}

resource azuv_sec_pp_lnx 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'azuv-sec-pp-lnx'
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
      vmSize: 'Standard_D8s_v6'
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: azuv_sec_pp_lnx7.id
          properties: {
            deleteOption: 'Detach'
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
      diskControllerType: 'NVMe'
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'Attach'
        deleteOption: 'Delete'
        diskSizeGB: 64
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'azuv-sec-pp-lnx-osdisk')
          storageAccountType: 'Premium_LRS'
        }
        name: 'azuv-sec-pp-lnx-osdisk'
        osType: 'Linux'
      }
    }
  }
  tags: {
    used_by: 'normalyze-k08ktmn0xvzwptf85v06'
  }
  zones: [
    '1'
  ]
}

resource normalyze_vm_natgw 'Microsoft.Network/natGateways@2025-07-01' = {
  location: 'eastus'
  name: 'normalyze-vm-natgw'
  properties: {
    idleTimeoutInMinutes: 10
    publicIpAddresses: [
      {
        id: normalyze_vm_natgw_pip.id
      }
    ]
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource privatelink_blob_core_windows_net_azuv_sec_pp_lnx 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  name: 'azuv-sec-pp-lnx'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.245.10.84'
      }
    ]
    ttl: 10
  }
}

resource privatelink_blob_core_windows_net_vm000000 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  name: 'vm000000'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.245.10.4'
      }
    ]
    ttl: 10
  }
}

resource privatelink_blob_core_windows_net_vm000001 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  name: 'vm000001'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.245.10.5'
      }
    ]
    ttl: 10
  }
}

resource normalyze_vm_natgw_pip 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'normalyze-vm-natgw-pip'
  properties: {
    ddosSettings: {
      protectionMode: 'VirtualNetworkInherited'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '20.172.150.18'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  dependsOn: []
}

resource vnet_itsec_proofpoint 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-itsec-proofpoint'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.245.10.0/24'
      ]
    }
    dhcpOptions: {
      dnsServers: []
    }
    enableDdosProtection: false
    encryption: {
      enabled: false
      enforcement: 'AllowUnencrypted'
    }
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-itsec-proofpoint', 'default')
        name: 'default'
        properties: {
          addressPrefixes: [
            '10.245.10.64/29'
          ]
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-itsec-proofpoint', 'normalyze-functionapp')
        name: 'normalyze-functionapp'
        properties: {
          addressPrefixes: [
            '10.245.10.128/28'
          ]
          defaultOutboundAccess: false
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vnet-itsec-proofpoint','normalyze-functionapp')}/delegations/Microsoft.Web/serverFarms'
              name: 'Microsoft.Web/serverFarms'
              properties: {
                serviceName: 'Microsoft.Web/serverFarms'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.Storage.Global'
            }
          ]
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-itsec-proofpoint', 'AzureBastionSubnet')
        name: 'AzureBastionSubnet'
        properties: {
          addressPrefixes: [
            '10.245.10.0/26'
          ]
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-itsec-proofpoint', 'normalyze-vm')
        name: 'normalyze-vm'
        properties: {
          addressPrefixes: [
            '10.245.10.80/28'
          ]
          defaultOutboundAccess: false
          delegations: []
          natGateway: {
            id: normalyze_vm_natgw.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: [
            {
              locations: [
                '*'
              ]
              service: 'Microsoft.Storage.Global'
            }
          ]
        }
      }
    ]
    virtualNetworkPeerings: []
  }
  tags: {
    used_by: 'normalyze-k08ktmn0xvzwptf85v06'
  }
}

resource vnet_itsec_proofpoint_bastion 'Microsoft.Network/bastionHosts@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-itsec-proofpoint-bastion'
  properties: {
    disableCopyPaste: false
    dnsName: 'bst-d43001d9-7450-4f65-825e-8e0dc24febc7.bastion.azure.com'
    enableIpConnect: false
    enableKerberos: false
    enablePrivateOnlyBastion: false
    enableSessionRecording: false
    enableShareableLink: false
    enableTunneling: false
    ipConfigurations: [
      {
        id: resourceId(
          'Microsoft.Network/bastionHosts/bastionHostIpConfigurations',
          'vnet-itsec-proofpoint-bastion',
          'IpConf'
        )
        name: 'IpConf'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: vnet_itsec_proofpoint_IPv4.id
          }
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-itsec-proofpoint', 'AzureBastionSubnet')
          }
        }
      }
    ]
    scaleUnits: 2
  }
  sku: {
    name: 'Standard'
  }
  zones: [
    '1'
    '2'
    '3'
  ]
}

resource azuv_sec_pp_lnx7 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'azuv-sec-pp-lnx7'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: true
    enableIPForwarding: true
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'azuv-sec-pp-lnx7', 'ipconfig1')
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.245.10.84'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-itsec-proofpoint', 'normalyze-vm')
          }
        }
      }
    ]
    networkSecurityGroup: {
      id: azuv_sec_pp_lnx_nsg.id
    }
    nicType: 'Standard'
  }
  tags: {
    used_by: 'normalyze-k08ktmn0xvzwptf85v06'
  }
}

resource privatelink_blob_core_windows_net_dns_link 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_blob_core_windows_net
  location: 'global'
  name: 'dns-link'
  properties: {
    registrationEnabled: true
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: vnet_itsec_proofpoint.id
    }
  }
}

// workloads/sandbox/nonprod/rg-az104-samodule/main.bicep
// DRAFT scaffolded 2026-10-06 from an export of resource group
// 'rg-az104-samodule' (97a2e368-ded8-4eaf-8033-4bd359b219b2), in mode: adoption.
// Hand-authored from the curated export JSON instead of `az bicep decompile`
// output: the decompiler produced a genuine 3-way symbolic-reference cycle
// among the NSG's inline `securityRules` entry, the separately-decompiled
// `networkSecurityGroups/securityRules` child resource, and the VNet's own
// subnet/NSG back-references (BCP080/BCP062), the same class of decompiler
// limitation recorded in GAPS.md item 82 for `rg-migration`. Unlike that
// item, this RG's resource graph is small enough to hand-author safely:
// security rules are declared inline on the NSG (not as a separate child
// resource) and subnets are declared inline on the virtual network,
// referencing the NSG by `resourceId()`, mirroring the pattern already used
// in workloads/it-infrastructure/prod/rg-infrastructure-shared/main.bicep.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8) -- none
// of these resources carry tags live.
//
// Curated out of the export (2 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  storage-service-default: this service child carries no configuration
//      (empty CORS only), while live also returns logging and metrics
//      defaults the export omits (queueServices, tableServices)
//
// Not codified here: the `AADSSHLoginForLinux` VM extension is live
// (confirmed via `az vm extension show`) but `az group export` does not
// support exporting it ("Virtual machine extension ... is not supported for
// template export"). It carries no configurable properties beyond
// `autoUpgradeMinorVersion`, so it's hand-added below from the live
// `az vm extension show` output -- not exported, but not a secret either.

resource vm_az104_sa01_key 'Microsoft.Compute/sshPublicKeys@2026-03-01' = {
  location: 'eastus2'
  name: 'vm-az104-sa01_key'
  properties: {
    publicKey: 'ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCxEI7IXU5aiU3IwKrKZ+w3uuvU7GOdmvWKUR5yHZV68l0vMZSz5Iered4OmXBW0eYBvmEeYeNpFnL1QftCCIjgtJi4rMHPjMOvOTrjJzCtxfkEsjafIj+aE+3Nayr3D5ECiZpg3y+ZOZkwowXBLRAvsGWka3sv8fSKEgu4Pa5QuztZ+QEPB7j3TvEszLqZnXZq+ztznEh73JFAnGpO0u/nN02tN9Wd7VRZ5YRwO6/RjhcZGtgIPNnDWVtTv3FWKqZ8efo6pIPSdrLrHowwUgXgtQv3hh/R6xZWr0N6xcAgF6CsenkLD3I9rXIZfd00povyM08lHaOSUf2/EpdqY5HQPG+m9BGMn+1WHH9S+Ljq35EY9wXMddoSL+D7W5QQGd3u8eVFtCsmDNseMa3jbi2PJYe6TEzFm5qyH88w/2wPO6HZr4Oz0nuVW+YShwLkDhQtmFstmXzKfwLW8L5e+G96Cu5bwKAkZ5JopumMmIiWBew1xI8VqAxxpSXOdf4m4Vk= generated-by-azure'
  }
}

resource newkey 'Microsoft.Compute/sshPublicKeys@2026-03-01' = {
  location: 'eastus2'
  name: 'newkey'
  properties: {
    publicKey: 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF0xCbFGguBDGreIoh7cqf29Aw84SHmgWvW/U0zanjvr generated-by-azure'
  }
}

resource vm_az104_sa01_nsg 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus2'
  name: 'vm-az104-sa01-nsg'
  properties: {
    securityRules: [
      {
        name: 'default-allow-ssh'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '22'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1000
          protocol: 'TCP'
          sourceAddressPrefix: '71.143.149.142'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
}

resource vm_az104_sa01_ip 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus2'
  name: 'vm-az104-sa01-ip'
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  properties: {
    ddosSettings: {
      protectionMode: 'VirtualNetworkInherited'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '20.7.160.99'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
}

resource az104_lab_vnet 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus2'
  name: 'az104-lab-vnet'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.0.0/16'
      ]
    }
    enableDdosProtection: false
    encryption: {
      enabled: false
      enforcement: 'AllowUnencrypted'
    }
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        name: 'default'
        properties: {
          addressPrefixes: [
            '10.0.0.0/24'
          ]
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        name: 'pe-subnet'
        properties: {
          addressPrefixes: [
            '10.0.1.0/24'
          ]
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        name: 'vm-subnet'
        properties: {
          addressPrefixes: [
            '10.0.2.0/24'
          ]
          defaultOutboundAccess: false
          delegations: []
          networkSecurityGroup: {
            id: vm_az104_sa01_nsg.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
    ]
    virtualNetworkPeerings: []
  }
}

resource vm_az104_sa01461 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  location: 'eastus2'
  kind: 'Regular'
  name: 'vm-az104-sa01461'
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
        name: 'ipconfig1'
        properties: {
          primary: true
          privateIPAddress: '10.0.2.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: vm_az104_sa01_ip.id
            properties: {
              deleteOption: 'Detach'
            }
          }
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'az104-lab-vnet', 'vm-subnet')
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  dependsOn: [
    az104_lab_vnet
  ]
}

resource sapbaz104test 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus2'
  name: 'sapbaz104test'
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    allowSharedKeyAccess: true
    azureFilesIdentityBasedAuthentication: {
      directoryServiceOptions: 'None'
      smbOAuthSettings: {
        isSmbOAuthEnabled: true
      }
    }
    defaultToOAuthAuthentication: true
    dnsEndpointType: 'Standard'
    dualStackEndpointPreference: {
      publishIpv6Endpoint: false
    }
    encryption: {
      keySource: 'Microsoft.Storage'
      requireInfrastructureEncryption: false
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
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    publicNetworkAccess: 'Enabled'
    supportsHttpsTrafficOnly: true
  }
}

resource sapbaz104test_blob 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: sapbaz104test
  name: 'default'
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
  properties: {
    changeFeed: {
      enabled: true
      retentionInDays: 7
    }
    containerDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      days: 7
      enabled: true
    }
    isVersioningEnabled: true
    staticWebsite: {
      enabled: false
    }
  }
}

resource sapbaz104test_file 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: sapbaz104test
  name: 'default'
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {
        encryptionInTransit: {
          required: true
        }
      }
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
}

resource vm_az104_sa01 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  location: 'eastus2'
  name: 'vm-az104-sa01'
  identity: {
    type: 'SystemAssigned'
  }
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
      vmSize: 'Standard_B2ls_v2'
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: vm_az104_sa01461.id
          properties: {
            deleteOption: 'Delete'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'pbinkley'
      allowExtensionOperations: true
      computerName: 'vm-az104-sa01'
      linuxConfiguration: {
        disablePasswordAuthentication: true
        patchSettings: {
          assessmentMode: 'ImageDefault'
          patchMode: 'ImageDefault'
        }
        provisionVMAgent: true
        ssh: {
          publicKeys: [
            {
              keyData: 'ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCxEI7IXU5aiU3IwKrKZ+w3uuvU7GOdmvWKUR5yHZV68l0vMZSz5Iered4OmXBW0eYBvmEeYeNpFnL1QftCCIjgtJi4rMHPjMOvOTrjJzCtxfkEsjafIj+aE+3Nayr3D5ECiZpg3y+ZOZkwowXBLRAvsGWka3sv8fSKEgu4Pa5QuztZ+QEPB7j3TvEszLqZnXZq+ztznEh73JFAnGpO0u/nN02tN9Wd7VRZ5YRwO6/RjhcZGtgIPNnDWVtTv3FWKqZ8efo6pIPSdrLrHowwUgXgtQv3hh/R6xZWr0N6xcAgF6CsenkLD3I9rXIZfd00povyM08lHaOSUf2/EpdqY5HQPG+m9BGMn+1WHH9S+Ljq35EY9wXMddoSL+D7W5QQGd3u8eVFtCsmDNseMa3jbi2PJYe6TEzFm5qyH88w/2wPO6HZr4Oz0nuVW+YShwLkDhQtmFstmXzKfwLW8L5e+G96Cu5bwKAkZ5JopumMmIiWBew1xI8VqAxxpSXOdf4m4Vk= generated-by-azure'
              path: '/home/pbinkley/.ssh/authorized_keys'
            }
          ]
        }
      }
      requireGuestProvisionSignal: true
      secrets: []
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
        offer: 'ubuntu-24_04-lts'
        publisher: 'canonical'
        sku: 'server'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'vm-az104-sa01_OsDisk_1_012d73a12c65482b808b4d26ae7c5430')
        }
        name: 'vm-az104-sa01_OsDisk_1_012d73a12c65482b808b4d26ae7c5430'
        osType: 'Linux'
      }
    }
  }
}

// protectedSettings values are never present in an export (Azure never
// returns them); this is the same no-default SecureString shape the
// original export produced. There is no secret value to protect here --
// there's no value at all.
resource vm_az104_sa01_enablevmAccess 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: vm_az104_sa01
  name: 'enablevmAccess'
  location: 'eastus2'
  properties: {
    autoUpgradeMinorVersion: true
    publisher: 'Microsoft.OSTCExtensions'
    type: 'VMAccessForLinux'
    typeHandlerVersion: '1.5'
    settings: {}
  }
}

// Not exported by `az group export` (decompiler/export limitation noted
// above); added from live `az vm extension show` output, which returns no
// secret-bearing properties for this extension type.
resource vm_az104_sa01_AADSSHLoginForLinux 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: vm_az104_sa01
  name: 'AADSSHLoginForLinux'
  location: 'eastus2'
  properties: {
    autoUpgradeMinorVersion: true
    publisher: 'Microsoft.Azure.ActiveDirectory'
    type: 'AADSSHLoginForLinux'
    typeHandlerVersion: '1.0'
    settings: {}
  }
}

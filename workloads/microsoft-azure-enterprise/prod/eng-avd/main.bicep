// workloads/microsoft-azure-enterprise/prod/eng-avd/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'eng-avd' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (1 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  avd-session-host: a registration created when a VM joins the host pool; its state is runtime telemetry (sessions, heartbeat, agent version) and the fleet is managed by the host pool and scaling plans, not by code
//
// Excluded by hand, not by the scaffolder (2026-10-05, post-merge-review
// finding): avd_eng_0's 'Microsoft.PowerShell.DSC' VM extension
// (Microsoft.Compute/virtualMachines/extensions) carried a literal AVD
// host-pool registration token in plaintext at
// properties.settings.properties.registrationInfoToken -- not the benign
// 'PrivateSettingsRef:RegistrationInfoToken' placeholder the Transmission
// AVD / IT Infrastructure adoptions use (that string is Azure's own
// protectedSettings-redirect marker, not a credential); this host pool was
// provisioned through the older Hostpool Wizard flow, which embeds the raw
// JWT directly in `settings`, not `protectedSettings` -- so it was already
// readable via a plain ARM GET by anyone with Reader on this RG,
// independently of Git. Decoded: issued/expired 2023-01-24/25, so dead
// before this adoption batch existed -- no live exploitation risk, but
// per docs/runbooks/credential-in-code-remediation.md the precedent is to
// exclude credential values from Git regardless of expiry. Cannot be fixed
// in place: this is mode: adoption, and the gate requires an exact match to
// live, so replacing the literal with a reference or blanking it would be a
// real change to a running resource. Logged in GAPS.md #79. Re-add once
// the cloud team rotates the registration (or removes the stale extension,
// since the token is already dead and the VM presumably registered through
// some other, later path).

resource eng_avd 'Microsoft.DesktopVirtualization/hostpools@2026-04-01-preview' = {
  identity: {
    type: 'None'
  }
  location: 'eastus'
  name: 'eng-avd'
  properties: {
    allowRDPShortPathWithPrivateLink: 'Disabled'
    customRdpProperty: 'drivestoredirect:s:*;audiomode:i:0;videoplaybackmode:i:1;redirectclipboard:i:1;redirectprinters:i:1;devicestoredirect:s:*;redirectcomports:i:1;redirectsmartcards:i:1;usbdevicestoredirect:s:*;enablecredsspsupport:i:1;redirectwebauthn:i:1;use multimon:i:0;screen mode id:i:1;dynamic resolution:i:1;desktop size id:i:3;desktopscalefactor:i:100;enablerdsaadauth:i:1;'
    deploymentScope: 'Geographical'
    description: 'Created through the Azure Virtual Desktop extension'
    directUDP: 'Default'
    hostPoolType: 'Pooled'
    loadBalancerType: 'DepthFirst'
    managedPrivateUDP: 'Default'
    managementType: 'Standard'
    maxSessionLimit: 8
    preferredAppGroupType: 'Desktop'
    publicNetworkAccess: 'Enabled'
    publicUDP: 'Default'
    relayUDP: 'Default'
    ring: 1
    startVMOnConnect: false
    validationEnvironment: false
    vmTemplate: '{"domain":"pike.com","galleryImageOffer":null,"galleryImagePublisher":null,"galleryImageSKU":null,"imageType":"CustomImage","customImageId":"/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/avd-image/providers/Microsoft.Compute/galleries/AvdImageGallery/images/Win10-Multisession-22H2-Gen2-M365/versions/0.0.1","namePrefix":"avd-eng","osDiskType":"Premium_LRS","vmSize":{"id":"Standard_D4as_v4","cores":4,"ram":16,"rdmaEnabled":false,"supportsMemoryPreservingMaintenance":true},"galleryItemId":null,"hibernate":false,"diskSizeGB":0,"securityType":"Standard","secureBoot":false,"vTPM":false}'
  }
}

resource avd_eng_0_nic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'avd-eng-0-nic'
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
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'avd-eng-0-nic', 'ipconfig')
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.40.28.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Pike-AVDS-svnet'
            resourceGroup: 'Pike-Network-Group'
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  tags: {
    'cm-resource-parent': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/eng-avd/providers/Microsoft.DesktopVirtualization/eng-avd'
  }
}

resource engavdb4910eb4 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'FileStorage'
  location: 'eastus'
  name: 'engavdb4910eb4'
  properties: {
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
    allowSharedKeyAccess: true
    azureFilesIdentityBasedAuthentication: {
      activeDirectoryProperties: {
        azureStorageSid: ' '
        domainGuid: 'a2f98510-f6ca-4f90-8a82-845fe1fb0ac6'
        domainName: 'pike.com'
        domainSid: ' '
        forestName: ' '
        netBiosDomainName: ' '
      }
      defaultSharePermission: 'StorageFileDataSmbShareContributor'
      directoryServiceOptions: 'AADKERB'
    }
    defaultToOAuthAuthentication: false
    dnsEndpointType: 'Standard'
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
    largeFileSharesState: 'Enabled'
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      bypass: 'AzureServices'
      defaultAction: 'Deny'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    publicNetworkAccess: 'Disabled'
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource avd_eng_0 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'avd-eng-0'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D4ads_v5'
    }
    licenseType: 'Windows_Client'
    networkProfile: {
      networkInterfaces: [
        {
          id: avd_eng_0_nic.id
        }
      ]
    }
    osProfile: {
      adminUsername: 'avdadmin'
      allowExtensionOperations: true
      computerName: 'avd-eng-0'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          patchMode: 'AutomaticByOS'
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
        id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/avd-image/providers/Microsoft.Compute/galleries/AvdImageGallery/images/Win10-Multisession-22H2-Gen2-M365/versions/0.0.1'
        resourceGroup: 'avd-image'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Detach'
        diskSizeGB: 127
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'avd-eng-0_OsDisk_1_b5001101fa58479183248e152a12f145')
          storageAccountType: 'Premium_LRS'
        }
        name: 'avd-eng-0_OsDisk_1_b5001101fa58479183248e152a12f145'
        osType: 'Windows'
      }
    }
  }
  tags: {
    'cm-resource-parent': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/eng-avd/providers/Microsoft.DesktopVirtualization/eng-avd'
  }
  zones: [
    '1'
  ]
}

resource avd_eng_0_enablevmaccess 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: avd_eng_0
  location: 'eastus'
  name: 'enablevmaccess'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Compute'
    settings: {
      UserName: 'avdadmin'
    }
    type: 'VMAccessAgent'
    typeHandlerVersion: '2.0'
  }
}

resource eng_avd_DAG 'Microsoft.DesktopVirtualization/applicationgroups@2026-04-01-preview' = {
  kind: 'Desktop'
  location: 'eastus'
  name: 'eng-avd-DAG'
  properties: {
    applicationGroupType: 'Desktop'
    description: 'Desktop Application Group created through the Hostpool Wizard'
    friendlyName: 'Default Desktop'
    hostPoolArmPath: eng_avd.id
  }
  tags: {
    'cm-resource-parent': '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/eng-avd/providers/Microsoft.DesktopVirtualization/eng-avd'
  }
}

resource avd_eng 'Microsoft.DesktopVirtualization/workspaces@2026-04-01-preview' = {
  location: 'eastus'
  name: 'avd-eng'
  properties: {
    applicationGroupReferences: [
      eng_avd_DAG.id
    ]
    deploymentScope: 'Geographical'
    friendlyName: 'Engineering - Desktop'
    publicNetworkAccess: 'Enabled'
  }
}

resource eng_avd_files 'Microsoft.Network/privateEndpoints@2025-07-01' = {
  location: 'eastus'
  name: 'eng-avd-files'
  properties: {
    customDnsConfigs: []
    customNetworkInterfaceName: 'eng-avd-files-nic'
    ipConfigurations: []
    ipVersionType: 'IPv4'
    manualPrivateLinkServiceConnections: []
    privateLinkServiceConnections: [
      {
        id: resourceId(
          'Microsoft.Network/privateEndpoints/privateLinkServiceConnections',
          'eng-avd-files',
          'eng-avd-files'
        )
        name: 'eng-avd-files'
        properties: {
          groupIds: [
            'file'
          ]
          privateLinkServiceConnectionState: {
            actionsRequired: 'None'
            description: 'Auto-Approved'
            status: 'Approved'
          }
          privateLinkServiceId: engavdb4910eb4.id
        }
      }
    ]
    subnet: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/Pike-AVDS-svnet'
      resourceGroup: 'Pike-Network-Group'
    }
  }
}

resource eng_avd_files_default 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2025-07-01' = {
  parent: eng_avd_files
  name: 'default'
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-file-core-windows-net'
        properties: {
          privateDnsZoneId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/core-shared/providers/Microsoft.Network/privateDnsZones/privatelink.file.core.windows.net'
        }
      }
    ]
  }
}

resource engavdb4910eb4_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: engavdb4910eb4
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {
        multichannel: {
          enabled: true
        }
      }
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
}

resource engavdb4910eb4_engavdb4910eb4_feb32aed_5371_45cc_9ee4_f0bd793f8e38 'Microsoft.Storage/storageAccounts/privateEndpointConnections@2026-04-01' = {
  parent: engavdb4910eb4
  name: 'engavdb4910eb4.feb32aed-5371-45cc-9ee4-f0bd793f8e38'
  properties: {
    privateEndpoint: {}
    privateLinkServiceConnectionState: {
      actionRequired: 'None'
      description: 'Auto-Approved'
      status: 'Approved'
    }
  }
}

resource engavdb4910eb4_default_fsl_office 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: engavdb4910eb4_default
  name: 'fsl-office'
  properties: {
    accessTier: 'Premium'
    enabledProtocols: 'SMB'
    fileSharePaidBursting: {
      paidBurstingEnabled: false
    }
    shareQuota: 100
  }
  dependsOn: [
    engavdb4910eb4
  ]
}

resource engavdb4910eb4_default_fsl_profile 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: engavdb4910eb4_default
  name: 'fsl-profile'
  properties: {
    accessTier: 'Premium'
    enabledProtocols: 'SMB'
    fileSharePaidBursting: {
      paidBurstingEnabled: false
    }
    shareQuota: 100
  }
  dependsOn: [
    engavdb4910eb4
  ]
}

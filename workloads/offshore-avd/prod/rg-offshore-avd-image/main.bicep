// workloads/offshore-avd/prod/rg-offshore-avd-image/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-offshore-avd-image' (f504c438-d687-4ff1-9477-20f902726e3a), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (1); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (1 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  secret: secrets never belong in code; values are managed outside Git

resource OffshoreAVD_prod 'Microsoft.Compute/galleries@2025-12-03' = {
  location: 'eastus'
  name: 'OffshoreAVD_prod'
  properties: {
    identifier: {}
  }
}

resource kv_os_avd_ib_prod_aywt6t 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-os-avd-ib-prod-aywt6t'
  properties: {
    accessPolicies: []
    enableRbacAuthorization: true
    enableSoftDelete: true
    enabledForDeployment: false
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kv-os-avd-ib-prod-aywt6t.vault.azure.net/'
  }
}

resource offshore_avd_imagebuilder_prod 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  location: 'eastus'
  name: 'offshore-avd-imagebuilder-prod'
  properties: {
    assignmentRestrictions: {
      providers: []
    }
    isolationScope: 'None'
  }
}

resource offshoreavdibprodaywt6ta 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'offshoreavdibprodaywt6ta'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowCrossTenantReplication: false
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
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      bypass: 'None'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource OffshoreAVD_prod_OffshoreAVD_image_prod 'Microsoft.Compute/galleries/images@2025-12-03' = {
  parent: OffshoreAVD_prod
  location: 'eastus'
  name: 'OffshoreAVD_image_prod'
  properties: {
    architecture: 'x64'
    features: [
      {
        name: 'SecurityType'
        value: 'TrustedLaunch'
      }
    ]
    hyperVGeneration: 'V2'
    identifier: {
      offer: 'avd'
      publisher: 'Pike-IT'
      sku: 'offshore'
    }
    osState: 'Generalized'
    osType: 'Windows'
  }
}

resource offshoreavdibprodaywt6ta_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: offshoreavdibprodaywt6ta
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
    staticWebsite: {
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_offshoreavdibprodaywt6ta_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: offshoreavdibprodaywt6ta
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
    shareDeleteRetentionPolicy: {
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_queueServices_offshoreavdibprodaywt6ta_default 'Microsoft.Storage/storageAccounts/queueServices@2026-04-01' = {
  parent: offshoreavdibprodaywt6ta
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    // Live values (logging off); omitted by the export (adoption, 2026-09-28).
    logging: {
      delete: false
      read: false
      write: false
      version: '1.0'
      retentionPolicy: {
        enabled: false
      }
    }
  }
}

resource Microsoft_Storage_storageAccounts_tableServices_offshoreavdibprodaywt6ta_default 'Microsoft.Storage/storageAccounts/tableServices@2026-04-01' = {
  parent: offshoreavdibprodaywt6ta
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
  }
}

resource OffshoreAVD_prod_OffshoreAVD_image_prod_1_0_0 'Microsoft.Compute/galleries/images/versions@2025-12-03' = {
  parent: OffshoreAVD_prod_OffshoreAVD_image_prod
  location: 'eastus'
  name: '1.0.0'
  properties: {
    publishingProfile: {
      excludeFromLatest: false
      replicaCount: 1
      storageAccountType: 'Standard_LRS'
      targetRegions: [
        {
          name: 'East US'
          regionalReplicaCount: 1
          storageAccountType: 'Standard_LRS'
        }
      ]
    }
    safetyProfile: {
      allowDeletionOfReplicatedLocations: false
    }
    storageProfile: {
      osDiskImage: {
        hostCaching: 'ReadWrite'
        source: {
          storageAccountId: '/subscriptions/f504c438-d687-4ff1-9477-20f902726e3a/resourcegroups/rg-offshore-avd-image-staging/providers/Microsoft.Storage/storageAccounts/7wurwdh2dr1qgsvbzk0r2aj4'
          uri: 'https://7wurwdh2dr1qgsvbzk0r2aj4.blob.core.windows.net/vhds/fb041cb8-3476-453e-b13f-2f63b81fe5fd.vhd'
        }
      }
    }
  }
  tags: {
    VMImageBuilderSource: 'PlatformImage MicrosoftWindowsDesktop::office-365::win11-23h2-avd-m365::latest (22631.3155.240213)'
    correlationId: 'f93b537e-447e-4cfa-a235-b21b53b3e2ff'
  }
  dependsOn: [
    OffshoreAVD_prod
  ]
}

resource OffshoreAVD_prod_OffshoreAVD_image_prod_1_0_1 'Microsoft.Compute/galleries/images/versions@2025-12-03' = {
  parent: OffshoreAVD_prod_OffshoreAVD_image_prod
  location: 'eastus'
  name: '1.0.1'
  properties: {
    publishingProfile: {
      excludeFromLatest: false
      replicaCount: 1
      storageAccountType: 'Standard_LRS'
      targetRegions: [
        {
          name: 'East US'
          regionalReplicaCount: 1
          storageAccountType: 'Standard_LRS'
        }
      ]
    }
    safetyProfile: {
      allowDeletionOfReplicatedLocations: false
    }
    storageProfile: {
      osDiskImage: {
        hostCaching: 'ReadWrite'
        source: {
          storageAccountId: '/subscriptions/f504c438-d687-4ff1-9477-20f902726e3a/resourcegroups/rg-offshore-avd-image-staging/providers/Microsoft.Storage/storageAccounts/a4f8cflmxzoa6joaatonsmkv'
          uri: 'https://a4f8cflmxzoa6joaatonsmkv.blob.core.windows.net/vhds/c49fd6e7-5320-459b-a419-46978e60481a.vhd'
        }
      }
    }
  }
  tags: {
    VMImageBuilderSource: 'PlatformImage MicrosoftWindowsDesktop::office-365::win11-23h2-avd-m365::latest (22631.3155.240213)'
    correlationId: 'ce243abe-c25d-45da-b87c-5fac84de6169'
  }
  dependsOn: [
    OffshoreAVD_prod
  ]
}

resource OffshoreAVD_prod_OffshoreAVD_image_prod_1_0_2 'Microsoft.Compute/galleries/images/versions@2025-12-03' = {
  parent: OffshoreAVD_prod_OffshoreAVD_image_prod
  location: 'eastus'
  name: '1.0.2'
  properties: {
    publishingProfile: {
      excludeFromLatest: false
      replicaCount: 1
      storageAccountType: 'Standard_LRS'
      targetRegions: [
        {
          name: 'East US'
          regionalReplicaCount: 1
          storageAccountType: 'Standard_LRS'
        }
        {
          name: 'Central India'
          regionalReplicaCount: 1
          storageAccountType: 'Standard_LRS'
        }
      ]
    }
    safetyProfile: {
      allowDeletionOfReplicatedLocations: false
    }
    storageProfile: {
      osDiskImage: {
        hostCaching: 'ReadWrite'
        source: {
          storageAccountId: '/subscriptions/f504c438-d687-4ff1-9477-20f902726e3a/resourcegroups/rg-offshore-avd-image-staging/providers/Microsoft.Storage/storageAccounts/ytv3hs84sny91r0djpj58f50'
          uri: 'https://ytv3hs84sny91r0djpj58f50.blob.core.windows.net/vhds/9de56373-a6dc-4289-b882-b4f4d1b69166.vhd'
        }
      }
    }
  }
  tags: {
    VMImageBuilderSource: 'PlatformImage MicrosoftWindowsDesktop::office-365::win11-23h2-avd-m365::22631.3737.240611'
    correlationId: '0cb570c1-f62c-4311-b252-fc1766ba1cff'
  }
  dependsOn: [
    OffshoreAVD_prod
  ]
}

resource offshoreavdibprodaywt6ta_default_imagefiles 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: offshoreavdibprodaywt6ta_default
  name: 'imagefiles'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    offshoreavdibprodaywt6ta
  ]
}

resource offshore_avd_template_prod 'Microsoft.VirtualMachineImages/imageTemplates@2025-10-01' = {
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '/subscriptions/f504c438-d687-4ff1-9477-20f902726e3a/resourceGroups/rg-offshore-avd-image/providers/Microsoft.ManagedIdentity/userAssignedIdentities/offshore-avd-imagebuilder-prod': {}
    }
  }
  location: 'eastus'
  name: 'offshore-avd-template-prod'
  properties: {
    buildTimeoutInMinutes: 0
    customize: [
      {
        inline: [
          'mkdir C:\\scripts'
          'attrib +h C:\\scripts'
        ]
        name: 'CreateScriptsFolder'
        runAsSystem: false
        runElevated: false
        type: 'PowerShell'
      }
      {
        destination: 'C:\\scripts\\Invoke-TicketRefresh.ps1'
        name: 'InvokeTicketRefreshScript'
        sha256Checksum: '469250df0dac33606dcae51d918daa173c739030d894e81962bd46b0964ef25c'
        sourceUri: 'https://offshoreavdibprodaywt6ta.blob.core.windows.net/imagefiles/Invoke-TicketRefresh.ps1'
        type: 'File'
      }
      {
        inline: [
          'Set-TimeZone -Id "Eastern Standard Time"'
        ]
        name: 'SetTimeZone'
        runAsSystem: true
        runElevated: true
        type: 'PowerShell'
      }
      {
        name: 'InstallPreReqs'
        runAsSystem: true
        runElevated: true
        scriptUri: 'https://offshoreavdibprodaywt6ta.blob.core.windows.net/imagefiles/Install-PreReqs.ps1'
        sha256Checksum: '248052a568721899e9ea290944f46154d362176b4ff3294f33b093f7f1c2bd1f'
        type: 'PowerShell'
      }
      {
        name: 'InstallWinget'
        runAsSystem: false
        runElevated: true
        scriptUri: 'https://offshoreavdibprodaywt6ta.blob.core.windows.net/imagefiles/Install-Winget.ps1'
        sha256Checksum: 'a43b5581b22f4e25b74e92390a171bd49d91ebfcb02467d7593f889a5081f933'
        type: 'PowerShell'
      }
      {
        name: 'GetVsConfigFile'
        runAsSystem: false
        runElevated: true
        scriptUri: 'https://offshoreavdibprodaywt6ta.blob.core.windows.net/imagefiles/Get-VsConfigFile.ps1'
        sha256Checksum: 'c5557e5232e7eeace2b3f7c0c20729bbeb375a2fa1a166678f8e2804613b0bc7'
        type: 'PowerShell'
      }
      {
        name: 'InstallWingetApps'
        runAsSystem: false
        runElevated: true
        scriptUri: 'https://offshoreavdibprodaywt6ta.blob.core.windows.net/imagefiles/Install-WingetApps.ps1'
        sha256Checksum: '2e39f174e785b167b6c3e2c6e4ec499cdaee6267b34d937818c4f35b7dd434ed'
        type: 'PowerShell'
      }
      {
        name: 'InstallDotNet'
        runAsSystem: true
        runElevated: true
        scriptUri: 'https://offshoreavdibprodaywt6ta.blob.core.windows.net/imagefiles/Install-DotNet.ps1'
        sha256Checksum: 'e87df0da1b98df7aceb30b24132217542c8a3f0adca0886036a80bd954167aea'
        type: 'PowerShell'
      }
      {
        inline: [
          'dotnet --list-sdks'
        ]
        name: 'ListDotNetSDKs'
        runAsSystem: false
        runElevated: true
        type: 'PowerShell'
      }
      {
        name: 'InstallRedgateApps'
        runAsSystem: true
        runElevated: true
        scriptUri: 'https://offshoreavdibprodaywt6ta.blob.core.windows.net/imagefiles/Install-RedgateApps.ps1'
        sha256Checksum: '7319fa5738a6714e9b7051c88deceb9472da2ea3f4d935d977c5a6b5770468dc'
        type: 'PowerShell'
      }
      {
        name: 'EnableAADKerberos'
        runAsSystem: true
        runElevated: true
        scriptUri: 'https://offshoreavdibprodaywt6ta.blob.core.windows.net/imagefiles/Set-AADKerberos.ps1'
        sha256Checksum: '02830eafec7a6c1ce4044db63eeb9f2621210879714c1a8590da793da4cdef21'
        type: 'PowerShell'
      }
      {
        name: 'InstallFsLogix'
        runAsSystem: true
        runElevated: true
        scriptUri: 'https://offshoreavdibprodaywt6ta.blob.core.windows.net/imagefiles/Install-FsLogix.ps1'
        sha256Checksum: '244936a75d66889b27430ac91beb19c1fdeb9b968ae1813c4ccef36baee823ba'
        type: 'PowerShell'
      }
      {
        name: ''
        restartCheckCommand: ''
        restartCommand: ''
        restartTimeout: '10m'
        type: 'WindowsRestart'
      }
      {
        filters: [
          'exclude:$_.Title -like \'*Preview*\''
          'exclude:$_.Title -like \'*Insider*\''
          'exclude:$_.Title -like \'*Defender*\''
          'include:$true'
        ]
        name: ''
        searchCriteria: 'IsInstalled=0'
        type: 'WindowsUpdate'
        updateLimit: 40
      }
      {
        inline: [
          'Remove-AppxPackage -Package Microsoft.WindowsTerminal_1.19.10573.0_x64__8wekyb3d8bbwe'
          'Remove-AppxPackage -Package Microsoft.Winget.Source_2024.313.922.10_neutral__8wekyb3d8bbwe'
          'Remove-AppxPackage -Package NotepadPlusPlus_1.0.0.0_neutral__7njy0v32s6xk6'
          'Remove-AppxPackage -Package WinRAR.ShellExtension_1.0.0.2_x64__d9ma7nkbkv4rp'
        ]
        name: 'RemoveUserAppxPackages'
        runAsSystem: false
        runElevated: true
        type: 'PowerShell'
      }
      {
        inline: [
          'Remove-Item -Path "C:\\vstemp" -Recurse -Force'
        ]
        name: 'CleanUpVsTemp'
        runAsSystem: false
        runElevated: true
        type: 'PowerShell'
      }
    ]
    distribute: [
      {
        artifactTags: {}
        excludeFromLatest: false
        galleryImageId: OffshoreAVD_prod_OffshoreAVD_image_prod.id
        replicationRegions: [
          'eastus'
          'centralindia'
        ]
        runOutputName: 'OffshoreAVD_prod-OffshoreAVD_image_prod'
        type: 'SharedImage'
      }
    ]
    optimize: {
      vmBoot: {
        state: 'Enabled'
      }
    }
    source: {
      exactVersion: '22631.3737.240611'
      offer: 'office-365'
      publisher: 'MicrosoftWindowsDesktop'
      sku: 'win11-23h2-avd-m365'
      type: 'PlatformImage'
      version: '22631.3737.240611'
    }
    stagingResourceGroup: '/subscriptions/f504c438-d687-4ff1-9477-20f902726e3a/resourceGroups/rg-offshore-avd-image-staging'
    vmProfile: {
      osDiskSizeGB: 128
      userAssignedIdentities: [
        offshore_avd_imagebuilder_prod.id
      ]
      vmSize: 'Standard_D4ads_v5'
    }
  }
  dependsOn: [
    offshoreavdibprodaywt6ta
  ]
}

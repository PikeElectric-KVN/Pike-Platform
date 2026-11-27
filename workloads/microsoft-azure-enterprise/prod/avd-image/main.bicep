// workloads/microsoft-azure-enterprise/prod/avd-image/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'avd-image' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (2 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  secret: secrets never belong in code; values are managed outside Git

resource AvdImageGallery 'Microsoft.Compute/galleries@2025-12-03' = {
  location: 'eastus'
  name: 'AvdImageGallery'
  properties: {
    identifier: {}
  }
}

resource eng_avd_kv 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'eng-avd-kv'
  properties: {
    accessPolicies: []
    enableRbacAuthorization: true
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
    vaultUri: 'https://eng-avd-kv.vault.azure.net/'
  }
}

resource AvdImageGallery_Win10_Multisession_22H2_Gen2_M365 'Microsoft.Compute/galleries/images@2025-12-03' = {
  parent: AvdImageGallery
  location: 'eastus'
  name: 'Win10-Multisession-22H2-Gen2-M365'
  properties: {
    architecture: 'x64'
    features: [
      {
        name: 'DiskControllerTypes'
        value: 'SCSI'
      }
    ]
    hyperVGeneration: 'V2'
    identifier: {
      offer: 'office-365'
      publisher: 'microsoftwindowsdesktop'
      sku: 'win10-22h2-avd-m365-g2'
    }
    osState: 'Generalized'
    osType: 'Windows'
    recommended: {
      memory: {
        max: 32
        min: 1
      }
      vCPUs: {
        max: 16
        min: 1
      }
    }
  }
}

resource AvdImageGallery_Win10_Multisession_22H2_Gen2_M365_0_0_1 'Microsoft.Compute/galleries/images/versions@2025-12-03' = {
  parent: AvdImageGallery_Win10_Multisession_22H2_Gen2_M365
  location: 'eastus'
  name: '0.0.1'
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
      allowDeletionOfReplicatedLocations: true
    }
    storageProfile: {
      osDiskImage: {
        hostCaching: 'ReadWrite'
        source: {}
      }
      source: {
        virtualMachineId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/avd-image/providers/Microsoft.Compute/virtualMachines/avd-image'
      }
    }
  }
  dependsOn: [
    AvdImageGallery
  ]
}

resource AvdImageGallery_Win10_Multisession_22H2_Gen2_M365_0_0_2 'Microsoft.Compute/galleries/images/versions@2025-12-03' = {
  parent: AvdImageGallery_Win10_Multisession_22H2_Gen2_M365
  location: 'eastus'
  name: '0.0.2'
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
      allowDeletionOfReplicatedLocations: true
    }
    storageProfile: {
      osDiskImage: {
        hostCaching: 'ReadWrite'
        source: {}
      }
      source: {
        virtualMachineId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/avd-image/providers/Microsoft.Compute/virtualMachines/avd-image-0'
      }
    }
  }
  dependsOn: [
    AvdImageGallery
  ]
}

resource AvdImageGallery_Win10_Multisession_22H2_Gen2_M365_0_0_3 'Microsoft.Compute/galleries/images/versions@2025-12-03' = {
  parent: AvdImageGallery_Win10_Multisession_22H2_Gen2_M365
  location: 'eastus'
  name: '0.0.3'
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
      allowDeletionOfReplicatedLocations: true
    }
    storageProfile: {
      osDiskImage: {
        hostCaching: 'ReadWrite'
        source: {}
      }
      source: {
        virtualMachineId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/avd-image/providers/Microsoft.Compute/virtualMachines/avd-image-0'
      }
    }
  }
  dependsOn: [
    AvdImageGallery
  ]
}

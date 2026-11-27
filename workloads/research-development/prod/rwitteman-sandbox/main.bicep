// workloads/research-development/prod/rwitteman-sandbox/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rwitteman-sandbox' (2fa45aec-148d-4cf7-b03e-5447c5a84162), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// MANUALLY adjusted, not scaffolder output as-is (2026-10-05): the raw export's
// 'Microsoft.DevCenter/devcenters/galleries' resource (devbox-test/Default) sets
// properties.galleryResourceId to a resourceId(...) expression pointing at its own
// declaration -- confirmed live via 'az resource show' that the resource's
// galleryResourceId really is a self-reference (its own resource ID), not an export
// artifact pointing at the wrong resource. Bicep's compiler rejects an expression
// referencing its own symbolic declaration (BCP079), so az bicep decompile failed
// outright. Replaced the resourceId(...) expression with the literal resource ID
// string (same value, just not computed via a self-referencing function call) so
// the unit compiles. No behavior change: the deployed value is identical either way.
//
// Read-only back-references stripped (5); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   3  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//   1  microsoft.insights/actionGroups properties.logicAppReceivers
//   1  microsoft.insights/actionGroups properties.webhookReceivers
//
// Curated out of the export (17 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   13  app-insights-default: default smart-detection rules
//   4  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource testgallery 'Microsoft.Compute/galleries@2025-12-03' = {
  location: 'eastus'
  name: 'testgallery'
  properties: {
    identifier: {}
  }
}

resource devbox_test 'Microsoft.DevCenter/devcenters@2026-01-01-preview' = {
  identity: {
    type: 'None'
  }
  location: 'eastus'
  name: 'devbox-test'
  properties: {
    devBoxProvisioningSettings: {
      installAzureMonitorAgentEnableStatus: 'Enabled'
    }
    networkSettings: {
      microsoftHostedNetworkEnableStatus: 'Enabled'
    }
    projectCatalogSettings: {
      catalogItemSyncEnableStatus: 'Enabled'
    }
  }
}

resource Application_Insights_Smart_Detection 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'Application Insights Smart Detection'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: []
    enabled: true
    eventHubReceivers: []
    groupShortName: 'SmartDetect'
    itsmReceivers: []
    smsReceivers: []
    voiceReceivers: []
  }
}

resource rwtestingcron 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'rwtestingcron'
  properties: {
    Application_Type: 'web'
    Flow_Type: 'Redfield'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaWebAppExtensionCreate'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourcegroups/defaultresourcegroup-eus/providers/microsoft.operationalinsights/workspaces/defaultworkspace-2fa45aec-148d-4cf7-b03e-5447c5a84162-eus'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource rw_imagebuilder 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  location: 'eastus'
  name: 'rw-imagebuilder'
  properties: {
    assignmentRestrictions: {
      providers: []
    }
    isolationScope: 'None'
  }
}

resource cloudshell24bc21b0 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'cloudshell24bc21b0'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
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
  tags: {
    'ms-resource-usage': 'azure-cloud-shell'
  }
}

resource rwittemansandbox9d03 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'StorageV2'
  location: 'eastus'
  name: 'rwittemansandbox9d03'
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: true
    allowSharedKeyAccess: true
    defaultToOAuthAuthentication: true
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
    largeFileSharesState: 'Enabled'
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

resource failure_anomalies_rwwebapp 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - rwwebapp'
  properties: {
    actionGroups: {
      groupIds: [
        Application_Insights_Smart_Detection.id
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourcegroups/rwitteman-sandbox/providers/microsoft.insights/components/rwwebapp'
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource testgallery_testimage 'Microsoft.Compute/galleries/images@2025-12-03' = {
  parent: testgallery
  location: 'eastus'
  name: 'testimage'
  properties: {
    architecture: 'x64'
    hyperVGeneration: 'V2'
    identifier: {
      offer: 'windows'
      publisher: 'microsoft'
      sku: '22h2'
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

resource devbox_test_quickstart_devbox_tasks 'Microsoft.DevCenter/devcenters/catalogs@2026-01-01-preview' = {
  parent: devbox_test
  name: 'quickstart-devbox-tasks'
  properties: {
    gitHub: {
      branch: 'main'
      path: 'Tasks'
      uri: 'https://github.com/microsoft/devcenter-catalog.git'
    }
  }
}

resource devbox_test_quickstart_environment_definitions 'Microsoft.DevCenter/devcenters/catalogs@2026-01-01-preview' = {
  parent: devbox_test
  name: 'quickstart-environment-definitions'
  properties: {
    gitHub: {
      branch: 'main'
      path: 'Environment-Definitions'
      uri: 'https://github.com/microsoft/devcenter-catalog.git'
    }
  }
}

resource devbox_test_Default 'Microsoft.DevCenter/devcenters/galleries@2026-01-01-preview' = {
  parent: devbox_test
  name: 'Default'
  properties: {
    galleryResourceId: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourcegroups/rwitteman-sandbox/providers/Microsoft.DevCenter/devcenters/devbox-test/galleries/Default'
  }
}

resource dev_proj_test 'Microsoft.DevCenter/projects@2026-01-01-preview' = {
  location: 'eastus'
  name: 'dev-proj-test'
  properties: {
    catalogSettings: {
      catalogItemSyncTypes: [
        'EnvironmentDefinition'
      ]
    }
    devCenterId: devbox_test.id
    displayName: 'dev-proj-test'
    maxDevBoxesPerUser: 2
  }
  tags: {
    'hidden-title': 'dev-proj-test'
  }
}

resource dev_proj_test_dev_pool_test 'Microsoft.DevCenter/projects/pools@2026-01-01-preview' = {
  parent: dev_proj_test
  location: 'eastus'
  name: 'dev-pool-test'
  properties: {
    devBoxDefinitionName: 'dev-vm-def-test'
    devBoxDefinitionType: 'Reference'
    displayName: 'dev-pool-test'
    licenseType: 'Windows_Client'
    localAdministrator: 'Enabled'
    managedVirtualNetworkRegions: [
      'eastus'
    ]
    networkConnectionName: 'managedNetwork'
    singleSignOnStatus: 'Enabled'
    stopOnDisconnect: {
      gracePeriodMinutes: 60
      status: 'Enabled'
    }
    virtualNetworkType: 'Managed'
  }
  tags: {
    'hidden-title': 'dev-pool-test'
  }
}

resource cloudshell24bc21b0_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: cloudshell24bc21b0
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

resource rwittemansandbox9d03_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: rwittemansandbox9d03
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

resource Microsoft_Storage_storageAccounts_fileServices_cloudshell24bc21b0_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: cloudshell24bc21b0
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

resource Microsoft_Storage_storageAccounts_fileServices_rwittemansandbox9d03_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: rwittemansandbox9d03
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

resource failure_anomalies_rwtestingcron 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - rwtestingcron'
  properties: {
    actionGroups: {
      groupIds: [
        Application_Insights_Smart_Detection.id
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      rwtestingcron.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource testgallery_testimage_0_25570_50846 'Microsoft.Compute/galleries/images/versions@2025-12-03' = {
  parent: testgallery_testimage
  location: 'eastus'
  name: '0.25570.50846'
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
        source: {
          id: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourcegroups/IT_rwitteman-sandbox_aibtemplate_d52e4a71-a77f-4505-a0a6-23ab0cb26049/providers/Microsoft.Storage/storageAccounts/hlzjrin2yuw20kttouxg4ayg'
          resourceGroup: 'IT_rwitteman-sandbox_aibtemplate_d52e4a71-a77f-4505-a0a6-23ab0cb26049'
          uri: 'https://hlzjrin2yuw20kttouxg4ayg.blob.core.windows.net/vhds/ad868b90-ca82-41c7-9688-b68b4845cf7d.vhd'
        }
      }
    }
  }
  tags: {
    correlationId: 'ffb0e092-22fa-400f-b8a7-1ad31131a81c'
  }
  dependsOn: [
    testgallery
  ]
}

resource testgallery_testimage_0_25571_44271 'Microsoft.Compute/galleries/images/versions@2025-12-03' = {
  parent: testgallery_testimage
  location: 'eastus'
  name: '0.25571.44271'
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
        source: {
          id: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourcegroups/IT_rwitteman-sandbox_aibtemplate_63a97c8b-eace-4761-80b9-3fa5d3e754aa/providers/Microsoft.Storage/storageAccounts/5uk86uu12omjiz9qgk7o3w5t'
          resourceGroup: 'IT_rwitteman-sandbox_aibtemplate_63a97c8b-eace-4761-80b9-3fa5d3e754aa'
          uri: 'https://5uk86uu12omjiz9qgk7o3w5t.blob.core.windows.net/vhds/14863f72-09a6-4bcb-a8b1-e5a972bd02e5.vhd'
        }
      }
    }
  }
  tags: {
    correlationId: '870a2200-ac7e-47d2-adf7-11d96d3557f5'
  }
  dependsOn: [
    testgallery
  ]
}

resource testgallery_testimage_0_25573_30357 'Microsoft.Compute/galleries/images/versions@2025-12-03' = {
  parent: testgallery_testimage
  location: 'eastus'
  name: '0.25573.30357'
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
        source: {
          id: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourcegroups/IT_rwitteman-sandbox_aibtemplate2_84e238a8-bea6-4d36-b650-9daaf21433de/providers/Microsoft.Storage/storageAccounts/unyzwyw0s5qhtw0cvndwe0j7'
          resourceGroup: 'IT_rwitteman-sandbox_aibtemplate2_84e238a8-bea6-4d36-b650-9daaf21433de'
          uri: 'https://unyzwyw0s5qhtw0cvndwe0j7.blob.core.windows.net/vhds/4c233c1b-2e7c-4995-aae3-71d4b325e99c.vhd'
        }
      }
    }
  }
  tags: {
    correlationId: 'd673976b-f100-47ec-8837-a736d9251bcc'
  }
  dependsOn: [
    testgallery
  ]
}

resource testgallery_testimage_0_25598_13432 'Microsoft.Compute/galleries/images/versions@2025-12-03' = {
  parent: testgallery_testimage
  location: 'eastus'
  name: '0.25598.13432'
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
        source: {
          id: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourcegroups/IT_rwitteman-sandbox_aibtemplate_e571935e-4015-4f11-b319-ec10dded3a3d/providers/Microsoft.Storage/storageAccounts/nd4fa07wjw1mbpg0icaga86h'
          resourceGroup: 'IT_rwitteman-sandbox_aibtemplate_e571935e-4015-4f11-b319-ec10dded3a3d'
          uri: 'https://nd4fa07wjw1mbpg0icaga86h.blob.core.windows.net/vhds/babcd9b3-6e89-41b5-88e3-d7ba3415fbe0.vhd'
        }
      }
    }
  }
  tags: {
    correlationId: '8b119f5f-9c14-4951-8a7f-213d8e7e73b0'
  }
  dependsOn: [
    testgallery
  ]
}

resource testgallery_testimage_0_25598_22986 'Microsoft.Compute/galleries/images/versions@2025-12-03' = {
  parent: testgallery_testimage
  location: 'eastus'
  name: '0.25598.22986'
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
        source: {
          id: '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourcegroups/IT_rwitteman-sandbox_aibtemplate_e571935e-4015-4f11-b319-ec10dded3a3d/providers/Microsoft.Storage/storageAccounts/nd4fa07wjw1mbpg0icaga86h'
          resourceGroup: 'IT_rwitteman-sandbox_aibtemplate_e571935e-4015-4f11-b319-ec10dded3a3d'
          uri: 'https://nd4fa07wjw1mbpg0icaga86h.blob.core.windows.net/vhds/14427388-7999-448b-a724-508a2b0313fa.vhd'
        }
      }
    }
  }
  tags: {
    correlationId: '323c3f06-7ca2-4dc1-a0f6-bb08de9839d0'
  }
  dependsOn: [
    testgallery
  ]
}

resource devbox_test_dev_vm_def_test 'Microsoft.DevCenter/devcenters/devboxdefinitions@2026-01-01-preview' = {
  parent: devbox_test
  location: 'eastus'
  name: 'dev-vm-def-test'
  properties: {
    hibernateSupport: 'Enabled'
    imageReference: {
      id: '${devbox_test_Default.id}/images/microsoftvisualstudio_visualstudioplustools_vs-2022-ent-general-win11-m365-gen2'
    }
    sku: {
      name: 'general_i_8c32gb512ssd_v2'
    }
  }
}

resource cloudshell24bc21b0_default_test 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: cloudshell24bc21b0_default
  name: 'test'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    cloudshell24bc21b0
  ]
}

resource rwittemansandbox9d03_default_azure_webjobs_hosts 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rwittemansandbox9d03_default
  name: 'azure-webjobs-hosts'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rwittemansandbox9d03
  ]
}

resource rwittemansandbox9d03_default_azure_webjobs_secrets 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: rwittemansandbox9d03_default
  name: 'azure-webjobs-secrets'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    rwittemansandbox9d03
  ]
}

resource cloudshell24bc21b0_default_cloudshell 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_cloudshell24bc21b0_default
  name: 'cloudshell'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 6
  }
  dependsOn: [
    cloudshell24bc21b0
  ]
}

resource rwittemansandbox9d03_default_rwtestingcronabba 'Microsoft.Storage/storageAccounts/fileServices/shares@2026-04-01' = {
  parent: Microsoft_Storage_storageAccounts_fileServices_rwittemansandbox9d03_default
  name: 'rwtestingcronabba'
  properties: {
    accessTier: 'TransactionOptimized'
    enabledProtocols: 'SMB'
    shareQuota: 102400
  }
  dependsOn: [
    rwittemansandbox9d03
  ]
}

resource aibtemplate 'Microsoft.VirtualMachineImages/imageTemplates@2025-10-01' = {
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '/subscriptions/2fa45aec-148d-4cf7-b03e-5447c5a84162/resourcegroups/rwitteman-sandbox/providers/Microsoft.ManagedIdentity/userAssignedIdentities/rw-imagebuilder': {}
    }
  }
  location: 'eastus'
  name: 'aibtemplate'
  properties: {
    buildTimeoutInMinutes: 0
    customize: [
      {
        name: 'InstallPreReqs'
        runAsSystem: true
        runElevated: true
        scriptUri: 'https://cloudshell24bc21b0.blob.core.windows.net/test/Install-PreReqs.ps1'
        sha256Checksum: 'abec3b6a986680ef69ca03e927977bfe6272b1841bbb77cda49721a7fef023ef'
        type: 'PowerShell'
      }
      {
        name: 'InstallMecaTools'
        runAsSystem: true
        runElevated: true
        scriptUri: 'https://cloudshell24bc21b0.blob.core.windows.net/test/Install-MecaTools.ps1'
        sha256Checksum: '5f2569a453a88f21aaf3d2e5b0a61f68083bc8bd7d474dc0301d4b7fd0b19772'
        type: 'PowerShell'
      }
      {
        name: 'CitrixWorkspaceInstall'
        runAsSystem: true
        runElevated: true
        scriptUri: 'https://cloudshell24bc21b0.blob.core.windows.net/test/Install-CitrixWorkspaceVDI.ps1'
        sha256Checksum: '4583fc5a2190ef2ae7213ee6d8795bf6abdbd2081d5a0e650b1c49fd0161ee8e'
        type: 'PowerShell'
      }
      {
        name: 'RemoveTeamsAutoLaunch'
        runAsSystem: true
        runElevated: true
        scriptUri: 'https://cloudshell24bc21b0.blob.core.windows.net/test/Remove-TeamsAutoLaunch.ps1'
        sha256Checksum: '62ed96c5d0651df44d4aff8fbaa4611c92a7111aa4e97538d52a1a7295918d7b'
        type: 'PowerShell'
      }
      {
        name: ''
        restartCheckCommand: ''
        restartCommand: ''
        restartTimeout: '5m'
        type: 'WindowsRestart'
      }
    ]
    distribute: [
      {
        artifactTags: {}
        excludeFromLatest: false
        galleryImageId: testgallery_testimage.id
        replicationRegions: [
          'eastus'
        ]
        runOutputName: 'output'
        type: 'SharedImage'
      }
    ]
    source: {
      exactVersion: '19045.2604.230214'
      offer: 'office-365'
      publisher: 'MicrosoftWindowsDesktop'
      sku: 'win10-22h2-avd-m365-g2'
      type: 'PlatformImage'
      version: 'latest'
    }
    vmProfile: {
      osDiskSizeGB: 128
      userAssignedIdentities: [
        rw_imagebuilder.id
      ]
      vmSize: 'Standard_D4ads_v5'
    }
  }
  dependsOn: [
    cloudshell24bc21b0
  ]
}

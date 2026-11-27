// workloads/microsoft-azure-enterprise/prod/rg-sage-snapshots/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-sage-snapshots' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource sageapp_os 'Microsoft.Compute/snapshots@2026-03-02' = {
  location: 'eastus'
  name: 'sageapp_os'
  properties: {
    creationData: {
      createOption: 'Copy'
      sourceResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/disks/DCV-SageApp_833ef6fddbd14263b73268661572842f'
    }
    dataAccessAuthMode: 'None'
    diskSizeGB: 127
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    incremental: true
    networkAccessPolicy: 'AllowAll'
    osType: 'Windows'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource sageapp_data1 'Microsoft.Compute/snapshots@2026-03-02' = {
  location: 'eastus'
  name: 'sageapp-data1'
  properties: {
    creationData: {
      createOption: 'Copy'
      sourceResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/disks/DCV-SageApp-20171213-135232_9864d83c227d410fbd14c49d4596e257'
    }
    dataAccessAuthMode: 'None'
    diskSizeGB: 500
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    incremental: true
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource sageapp_data2 'Microsoft.Compute/snapshots@2026-03-02' = {
  location: 'eastus'
  name: 'sageapp-data2'
  properties: {
    creationData: {
      createOption: 'Copy'
      sourceResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Servers/providers/Microsoft.Compute/disks/DCV-SageApp_DCV-TRACKER-SQL-20180810-215231_41675fb6c19b4d7296eb62b8767a7f7c'
    }
    dataAccessAuthMode: 'None'
    diskSizeGB: 512
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    incremental: true
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

resource sageterm_os 'Microsoft.Compute/snapshots@2026-03-02' = {
  location: 'eastus'
  name: 'sageterm-os'
  properties: {
    creationData: {
      createOption: 'Copy'
      sourceResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-servers/providers/Microsoft.Compute/disks/DCV-SageTerm1_dcvsageterm1-osdisk-20201106-0436_02039f8ec7954926b6351900046eb898'
    }
    dataAccessAuthMode: 'None'
    diskSizeGB: 127
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    incremental: true
    networkAccessPolicy: 'AllowAll'
    osType: 'Windows'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'Standard_ZRS'
    tier: 'Standard'
  }
}

// workloads/business-apps/nonprod/rg-apps/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-apps' (55eb9f42-4a67-4017-a010-8930460a44f8), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource asrseeddisk_DCV_DMZW_DCV_DMZW_7e65f816_1d40_43c7_bb5c_8edc51f28a80 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_DMZW-DCV_DMZW-7e65f816-1d40-43c7-bb5c-8edc51f28a80'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 115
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
    'asrseeddisk-fbc1c457-4456-5d60-b0f0-4fe28c10278e': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_DMZW_DCV_DMZW_ce7fedd2_6389_4e08_a72a_0761f9e215a2 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_DMZW-DCV_DMZW-ce7fedd2-6389-4e08-a72a-0761f9e215a2'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 115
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
    'asrseeddisk-fbc1c457-4456-5d60-b0f0-4fe28c10278e': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_PCGW_DCV_PCGW_054bb6df_c078_4a70_8fb7_7b1c1816c1f7 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PCGW-DCV_PCGW-054bb6df-c078-4a70-8fb7-7b1c1816c1f7'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 80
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
    'asrseeddisk-be6f2295-a559-516d-bf64-b23705efb20c': 'This resource is in use by Server Migration Service.'
  }
}

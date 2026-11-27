// workloads/fleet/nonprod/rg-fleet-qa/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-fleet-qa' (415b82a0-fa70-44b9-855b-2b8478201756), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource asrseeddisk_DCV_DMZF_DCV_DMZF_572c206c_c8b1_4af3_ba94_a0fc5d11542a 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_DMZF-DCV_DMZF-572c206c-c8b1-4af3-ba94-a0fc5d11542a'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 150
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
    'asrseeddisk-a08c6d26-f557-5a3e-8a3c-9966c77e528c': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_DMZF_DCV_DMZF_8038a5e7_0595_40fb_a69b_55ac0d8c2c63 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_DMZF-DCV_DMZF-8038a5e7-0595-40fb-a69b-55ac0d8c2c63'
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
    'asrseeddisk-a08c6d26-f557-5a3e-8a3c-9966c77e528c': 'This resource is in use by Server Migration Service.'
  }
}

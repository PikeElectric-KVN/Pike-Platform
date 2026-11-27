// workloads/fleet/nonprod/rg-fleet-uat/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-fleet-uat' (415b82a0-fa70-44b9-855b-2b8478201756), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource asrseeddisk_DCV_DMZF_DCV_DMZF_45a9aab3_360a_45ca_a004_015ed7d8d8b6 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_DMZF-DCV_DMZF-45a9aab3-360a-45ca-a004-015ed7d8d8b6'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 100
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
    'asrseeddisk-7664f764-b331-5303-aa1c-61a8edb58a53': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_DMZF_DCV_DMZF_96e94681_fd8d_498f_a20b_e40dd11a96e2 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_DMZF-DCV_DMZF-96e94681-fd8d-498f-a20b-e40dd11a96e2'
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
    'asrseeddisk-7664f764-b331-5303-aa1c-61a8edb58a53': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_R_FL_DCV_R_FL_36fc3842_d54c_4de0_80e1_28d9840400a5 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_R_FL-DCV_R_FL-36fc3842-d54c-4de0-80e1-28d9840400a5'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 50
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
    'asrseeddisk-d4feed0c-5409-5fce-8c31-a8e01ed764a9': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_R_FL_DCV_R_FL_3ef676f9_39a8_4141_87c2_2e9bf017fa8c 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_R_FL-DCV_R_FL-3ef676f9-39a8-4141-87c2-2e9bf017fa8c'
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
    'asrseeddisk-d4feed0c-5409-5fce-8c31-a8e01ed764a9': 'This resource is in use by Server Migration Service.'
  }
}

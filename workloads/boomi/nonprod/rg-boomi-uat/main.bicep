// workloads/boomi/nonprod/rg-boomi-uat/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-boomi-uat' (9c51737c-bcce-419c-9ccf-16b638b322d6), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource asrseeddisk_DCV_BOOM_DCV_BOOM_650e3d77_3e15_40ca_b7f2_fa635984d93e 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_BOOM-DCV_BOOM-650e3d77-3e15-40ca-b7f2-fa635984d93e'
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
    'asrseeddisk-bdb1cbe6-693f-58b0-a670-477fd2b673ba': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_BOOM_DCV_BOOM_655b59db_422e_4376_bfaa_9594cd65dd14 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_BOOM-DCV_BOOM-655b59db-422e-4376-bfaa-9594cd65dd14'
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
    'asrseeddisk-bdb1cbe6-693f-58b0-a670-477fd2b673ba': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_BOOM_DCV_BOOM_679d732e_0886_45a3_9d68_84c5ecbc8b8d 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_BOOM-DCV_BOOM-679d732e-0886-45a3-9d68-84c5ecbc8b8d'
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
    'asrseeddisk-98544309-e8fd-55d0-9bf9-ed0830e9adda': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_BOOM_DCV_BOOM_9a28c63f_879d_442b_9d2e_0a67b8412d5c 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_BOOM-DCV_BOOM-9a28c63f-879d-442b-9d2e-0a67b8412d5c'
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
    'asrseeddisk-98544309-e8fd-55d0-9bf9-ed0830e9adda': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_BSHR_DCV_BOOM_873cda9c_545c_4583_920c_ae6be069f321 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_BSHR-DCV_BOOM-873cda9c-545c-4583-920c-ae6be069f321'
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
    'asrseeddisk-0e50c5a4-15ed-535a-a2ab-02504ed09556': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_BSHR_DCV_BOOM_ed9322f9_20e4_4206_a568_9e7ec40561b9 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_BSHR-DCV_BOOM-ed9322f9-20e4-4206-a568-9e7ec40561b9'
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
    'asrseeddisk-0e50c5a4-15ed-535a-a2ab-02504ed09556': 'This resource is in use by Server Migration Service.'
  }
}

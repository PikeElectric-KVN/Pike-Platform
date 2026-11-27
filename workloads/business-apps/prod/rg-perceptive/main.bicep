// workloads/business-apps/prod/rg-perceptive/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-perceptive' (87f4a1d8-571b-4676-b2c8-42b7c0d75cf5), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource asrseeddisk_DCV_PCS_DCV_PCS_12dc1848_4dfd_4a8c_8556_6080b6ce42c0 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PCS_-DCV_PCS_-12dc1848-4dfd-4a8c-8556-6080b6ce42c0'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 16000
    diskMBpsReadWrite: 500
    diskSizeGB: 4400
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P60'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-3d8c94e1-4df3-569e-8315-ba6b8dba0cab': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_PCS_DCV_PCS_1993ef4b_d8d7_413f_9b93_07aff2615e6a 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PCS_-DCV_PCS_-1993ef4b-d8d7-413f-9b93-07aff2615e6a'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 1100
    diskMBpsReadWrite: 125
    diskSizeGB: 200
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P15'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-8edbc5b4-537b-58af-b5b6-2e66c8861c30': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_PCS_DCV_PCS_27c9d664_8602_4d1a_984f_774b78c9763a 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PCS_-DCV_PCS_-27c9d664-8602-4d1a-984f-774b78c9763a'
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
    tier: 'P10'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-58fe32a9-5fbc-5267-944b-3c9bff05e965': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_PCS_DCV_PCS_3aace41e_b0cd_4583_a6c4_f281fee10549 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PCS_-DCV_PCS_-3aace41e-b0cd-4583-a6c4-f281fee10549'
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
    tier: 'P10'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-e2293fb5-7cde-5766-b43c-933e3ec164f2': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_PCS_DCV_PCS_3b5f3c0c_55d1_4806_84c1_903c16d77c05 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PCS_-DCV_PCS_-3b5f3c0c-55d1-4806-84c1-903c16d77c05'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 120
    diskMBpsReadWrite: 25
    diskSizeGB: 25
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P4'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-8edbc5b4-537b-58af-b5b6-2e66c8861c30': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_PCS_DCV_PCS_4f22e8f5_95b0_4c3d_8ac2_b1e3a7ed7f9b 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PCS_-DCV_PCS_-4f22e8f5-95b0-4c3d-8ac2-b1e3a7ed7f9b'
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
    tier: 'P10'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-58fe32a9-5fbc-5267-944b-3c9bff05e965': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_PCS_DCV_PCS_57d319c5_75fb_453c_ada1_68157d891495 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PCS_-DCV_PCS_-57d319c5-75fb-453c-ada1-68157d891495'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 120
    diskMBpsReadWrite: 25
    diskSizeGB: 25
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P4'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-8edbc5b4-537b-58af-b5b6-2e66c8861c30': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_PCS_DCV_PCS_67a8ff07_28e8_4a14_b058_287bc4574875 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PCS_-DCV_PCS_-67a8ff07-28e8-4a14-b058-287bc4574875'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 1100
    diskMBpsReadWrite: 125
    diskSizeGB: 250
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P15'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-8edbc5b4-537b-58af-b5b6-2e66c8861c30': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_PCS_DCV_PCS_6a4f06fe_d358_44e3_9035_095c46272216 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PCS_-DCV_PCS_-6a4f06fe-d358-44e3-9035-095c46272216'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 125
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P10'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-5d0e62a2-45db-5df2-b1fc-40846d86bd91': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_PCS_DCV_PCS_aafd5a7e_6c9b_4029_9a91_2d6c4e823eb2 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PCS_-DCV_PCS_-aafd5a7e-6c9b-4029-9a91-2d6c4e823eb2'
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
    tier: 'P10'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-3d8c94e1-4df3-569e-8315-ba6b8dba0cab': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_PCS_DCV_PCS_bfad31cd_a8c0_4a9d_9a73_f00a0eafbe81 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PCS_-DCV_PCS_-bfad31cd-a8c0-4a9d-9a73-f00a0eafbe81'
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
    tier: 'P10'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-5d0e62a2-45db-5df2-b1fc-40846d86bd91': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_PCS_DCV_PCS_d0ed9605_cdef_4d99_a3cb_82449e75c402 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PCS_-DCV_PCS_-d0ed9605-cdef-4d99-a3cb-82449e75c402'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 110
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P10'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-8edbc5b4-537b-58af-b5b6-2e66c8861c30': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_PCS_DCV_PCS_d1da7a5c_20b5_4b9f_9141_43f84f46d095 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PCS_-DCV_PCS_-d1da7a5c-20b5-4b9f-9141-43f84f46d095'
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
    tier: 'P10'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-e2293fb5-7cde-5766-b43c-933e3ec164f2': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_PCS_DCV_PCS_eadb2f06_9494_454b_bb40_41d61aaffdf8 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PCS_-DCV_PCS_-eadb2f06-9494-454b-bb40-41d61aaffdf8'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 240
    diskMBpsReadWrite: 50
    diskSizeGB: 35
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P6'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-8edbc5b4-537b-58af-b5b6-2e66c8861c30': 'This resource is in use by Server Migration Service.'
  }
}

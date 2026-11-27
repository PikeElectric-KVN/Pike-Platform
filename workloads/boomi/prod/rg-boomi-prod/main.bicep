// workloads/boomi/prod/rg-boomi-prod/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-boomi-prod' (4b0c63e7-71c0-469b-852c-6785c5c7b31e), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource asrseeddisk_DCV_APIG_DCV_APIG_39aa894d_58d0_4d0e_844e_80ff08d8a074 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_APIG-DCV_APIG-39aa894d-58d0-4d0e-844e-80ff08d8a074'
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
    'asrseeddisk-1956851b-b5e0-5b08-8142-04f14ddf7c5f': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_APIG_DCV_APIG_4a98eff5_e6b6_4390_b7ed_7900f710a935 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_APIG-DCV_APIG-4a98eff5-e6b6-4390-b7ed-7900f710a935'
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
    'asrseeddisk-9bd48372-e4b2-5d07-9f28-8170af4623c5': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_APIG_DCV_APIG_7ee32251_8207_4241_aae6_0e71dbb4f596 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_APIG-DCV_APIG-7ee32251-8207-4241-aae6-0e71dbb4f596'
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
    'asrseeddisk-b609f484-a28b-506e-80d7-a2c3e18387a8': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_APIG_DCV_BAPI_37860d47_5be9_446e_81ee_e844c0a6a20a 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_APIG-DCV_BAPI-37860d47-5be9-446e-81ee-e844c0a6a20a'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 81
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
    'asrseeddisk-64ffdc92-299d-5fa9-b1e7-90fd93d9d0c5': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_APIG_DCV_BAPI_e06baaff_5b14_4724_91ce_831b25a1be71 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_APIG-DCV_BAPI-e06baaff-5b14-4724-91ce-831b25a1be71'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 5000
    diskMBpsReadWrite: 200
    diskSizeGB: 1024
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P30'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-64ffdc92-299d-5fa9-b1e7-90fd93d9d0c5': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_BOOM_DCV_BOOM_54285294_cb75_4e51_8748_6a4ff932a054 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_BOOM-DCV_BOOM-54285294-cb75-4e51-8748-6a4ff932a054'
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
    'asrseeddisk-bfb77ad2-cbfe-588d-a5c3-0323349a5855': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_BOOM_DCV_BOOM_59e14829_2e3f_4046_98af_2128a3b9a01d 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_BOOM-DCV_BOOM-59e14829-2e3f-4046-98af-2128a3b9a01d'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 1100
    diskMBpsReadWrite: 125
    diskSizeGB: 150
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
    'asrseeddisk-bfb77ad2-cbfe-588d-a5c3-0323349a5855': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_BOOM_DCV_BOOM_7b795325_b676_49ce_b81f_19fbaec63682 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_BOOM-DCV_BOOM-7b795325-b676-49ce-b81f-19fbaec63682'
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
    'asrseeddisk-6d9aeafe-1423-524b-8fd8-25fadbe489de': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_BOOM_DCV_BOOM_cbea6610_cfb9_4757_8863_f52adc3becc6 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_BOOM-DCV_BOOM-cbea6610-cfb9-4757-8863-f52adc3becc6'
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
    'asrseeddisk-fec11519-0c07-5f83-9f1f-23bb1a3274b3': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_BOOM_DCV_BOOM_d2f73212_c8a7_4ed6_8302_d70160a78069 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_BOOM-DCV_BOOM-d2f73212-c8a7-4ed6-8302-d70160a78069'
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
    'asrseeddisk-6d9aeafe-1423-524b-8fd8-25fadbe489de': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_BOOM_DCV_BOOM_d328c2ce_186d_43b5_a183_dcc3708e031e 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_BOOM-DCV_BOOM-d328c2ce-186d-43b5-a183-dcc3708e031e'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 1100
    diskMBpsReadWrite: 125
    diskSizeGB: 150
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
    'asrseeddisk-fec11519-0c07-5f83-9f1f-23bb1a3274b3': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_BPRD_DCV_BOOM_ce0713e4_44c1_4f00_93f3_c9092f547400 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_BPRD-DCV_BOOM-ce0713e4-44c1-4f00-93f3-c9092f547400'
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
    'asrseeddisk-fad96428-d1ed-596c-986c-f087a69b4591': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_BPRD_DCV_BOOM_f01ce707_7077_4084_9ab7_8181f9918e32 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_BPRD-DCV_BOOM-f01ce707-7077-4084-9ab7-8181f9918e32'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 2300
    diskMBpsReadWrite: 150
    diskSizeGB: 500
    encryption: {
      type: 'EncryptionAtRestWithPlatformKey'
    }
    networkAccessPolicy: 'AllowAll'
    publicNetworkAccess: 'Enabled'
    tier: 'P20'
  }
  sku: {
    name: 'Premium_LRS'
    tier: 'Premium'
  }
  tags: {
    'asrseeddisk-fad96428-d1ed-596c-986c-f087a69b4591': 'This resource is in use by Server Migration Service.'
  }
}

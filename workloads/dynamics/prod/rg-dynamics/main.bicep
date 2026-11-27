// workloads/dynamics/prod/rg-dynamics/main.bicep
// DRAFT scaffolded 2026-09-29 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-dynamics' (adb5ae00-1d28-405c-a89e-118ce5fd5d21), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource asrseeddisk_DCV_DYN3_DCV_DYN3_4df3bb4b_5238_4094_83f4_1df85a2ed8b4 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_DYN3-DCV_DYN3-4df3bb4b-5238-4094-83f4-1df85a2ed8b4'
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
    'asrseeddisk-14699593-bf4f-538c-9e80-e4af1c7a30f4': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_DYNE_DCV_DYNE_0dc4a8b6_a908_4b82_adb1_8b88508489a2 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_DYNE-DCV_DYNE-0dc4a8b6-a908-4b82-adb1-8b88508489a2'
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
    'asrseeddisk-7446c00d-885c-5f43-8977-9e492bd2af4f': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_DYNE_DCV_DYNE_68deb3a4_68f8_4838_af9e_fa1819a9d75c 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_DYNE-DCV_DYNE-68deb3a4-68f8-4838-af9e-fa1819a9d75c'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 400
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
    'asrseeddisk-7446c00d-885c-5f43-8977-9e492bd2af4f': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_DynE_DCV_DynE_bdf13aca_448d_4f6f_bd31_7bc8e595adf4 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_DynE-DCV_DynE-bdf13aca-448d-4f6f-bd31-7bc8e595adf4'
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
    'asrseeddisk-8347a199-8107-5a18-a64c-ff260f8f4b93': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_DynE_DCV_DynE_d99946be_3948_497d_84ec_f8b86ffbb068 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_DynE-DCV_DynE-d99946be-3948-497d-84ec-f8b86ffbb068'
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
    'asrseeddisk-8347a199-8107-5a18-a64c-ff260f8f4b93': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_DYNP_DCV_DYNP_1caafece_7077_4ffc_adeb_902f36543d0b 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_DYNP-DCV_DYNP-1caafece-7077-4ffc-adeb-902f36543d0b'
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
    'asrseeddisk-8e575e17-86c4-5975-b73e-c7f2243c8c80': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_DYNU_DCV_DYNU_8db28552_8da3_449b_b49a_eb3cfd0b8efc 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_DYNU-DCV_DYNU-8db28552-8da3-449b-b49a-eb3cfd0b8efc'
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
    'asrseeddisk-bb526fae-9321-55ee-a580-27faa5f053e3': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_PCGW_DCV_PCGW_e27af4c5_060d_4002_a6db_f9bdf8018eb0 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PCGW-DCV_PCGW-e27af4c5-060d-4002-a6db-f9bdf8018eb0'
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
    'asrseeddisk-07784c79-4593-5778-aa70-cf5b6c276529': 'This resource is in use by Server Migration Service.'
  }
}

// workloads/fleet/nonprod/rg-fleet-dev/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-fleet-dev' (415b82a0-fa70-44b9-855b-2b8478201756), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource asrseeddisk_DCV_FLTW_DCV_FLTW_1989fcf8_118e_489b_9e59_e04543df3969 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_FLTW-DCV_FLTW-1989fcf8-118e-489b-9e59-e04543df3969'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 170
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
    'asrseeddisk-8a0f5a30-e14b-5117-845e-fefb00001409': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_FLTW_DCV_FLTW_6d1b5614_4110_499c_a91d_0704b4f41896 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_FLTW-DCV_FLTW-6d1b5614-4110-499c-a91d-0704b4f41896'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 90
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
    'asrseeddisk-8a0f5a30-e14b-5117-845e-fefb00001409': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_R_Fl_DCV_R_Fl_942e1715_90c6_4bf1_8bb4_9001698ea5f0 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_R_Fl-DCV_R_Fl-942e1715-90c6-4bf1-8bb4-9001698ea5f0'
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
    'asrseeddisk-acec6197-1752-5dca-b36c-d79b43de0d46': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_R_Fl_DCV_R_Fl_d355754e_f1c8_40af_824b_015ae0f440a0 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_R_Fl-DCV_R_Fl-d355754e-f1c8-40af-824b-015ae0f440a0'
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
    'asrseeddisk-acec6197-1752-5dca-b36c-d79b43de0d46': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_Sams_DCV_Sams_5caee819_0bf2_4803_adee_c06005f3c23d 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_Sams-DCV_Sams-5caee819-0bf2-4803-adee-c06005f3c23d'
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
    'asrseeddisk-3d65cfc2-0212-520c-ae49-38b2e0f0edfc': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_Sams_DCV_Sams_df0887f4_d56e_4e0d_8835_b3b6f7a5963c 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_Sams-DCV_Sams-df0887f4-d56e-4e0d-8835-b3b6f7a5963c'
  properties: {
    creationData: {
      createOption: 'Empty'
    }
    diskIOPSReadWrite: 500
    diskMBpsReadWrite: 100
    diskSizeGB: 500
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
    'asrseeddisk-3d65cfc2-0212-520c-ae49-38b2e0f0edfc': 'This resource is in use by Server Migration Service.'
  }
}

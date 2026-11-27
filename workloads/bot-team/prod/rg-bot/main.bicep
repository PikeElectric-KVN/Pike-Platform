// workloads/bot-team/prod/rg-bot/main.bicep
// DRAFT scaffolded 2026-09-29 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-bot' (b8e6a398-8a21-45ae-9737-bb7754600385), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource asrseeddisk_DCV_DT_F_DCV_DT_F_bbbbeb63_5dc5_458d_b987_11194ba3e763 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_DT_F-DCV_DT_F-bbbbeb63-5dc5-458d-b987-11194ba3e763'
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
    'asrseeddisk-024b8287-ddab-590f-9b92-1050eb6c1407': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_PWR_DCV_PWR_09df924c_9099_4e94_b12b_bb69e6a32816 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PWR_-DCV_PWR_-09df924c-9099-4e94-b12b-bb69e6a32816'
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
    'asrseeddisk-f4841a84-1084-5d8e-a4de-2ee09893740a': 'This resource is in use by Server Migration Service.'
  }
}

resource asrseeddisk_DCV_PWR_DCV_PWR_a2371d72_dae0_4980_bd5f_40b46d9302d3 'Microsoft.Compute/disks@2026-03-02' = {
  location: 'eastus'
  name: 'asrseeddisk-DCV_PWR_-DCV_PWR_-a2371d72-dae0-4980-bd5f-40b46d9302d3'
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
    'asrseeddisk-f4841a84-1084-5d8e-a4de-2ee09893740a': 'This resource is in use by Server Migration Service.'
  }
}

// workloads/microsoft-azure-enterprise/prod/rg-dcv-app-snapshot/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-dcv-app-snapshot' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource dcv_app_os_pre2019upgrade 'Microsoft.Compute/snapshots@2026-03-02' = {
  location: 'eastus'
  name: 'dcv-app-os-pre2019upgrade'
  properties: {
    creationData: {
      createOption: 'Copy'
      sourceResourceId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PIKE-SERVERS/providers/Microsoft.Compute/disks/DCV-APP_PHYSICALDRIVE0_f75509ddc8d043669923fd75c8b0338e'
    }
    dataAccessAuthMode: 'None'
    diskSizeGB: 200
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

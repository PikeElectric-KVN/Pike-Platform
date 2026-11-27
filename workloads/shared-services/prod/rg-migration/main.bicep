// workloads/shared-services/prod/rg-migration/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-migration' (dd3b0df5-64b5-4957-91d9-460799751de0), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (1 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  arc-machine: an on-prem server registered by the Connected Machine agent, not created by ARM; its properties (osInstallDate, agent version, status) are agent telemetry, and the agent re-registers them. The prefix match also covers the machine's children: extensions, licenseProfiles and runcommands. runcommands matter most -- each one is an imperative script that already ran on the server (IT Infrastructure has 151, on domain controllers, SQL, file and print servers), so a template that declared them would re-execute them on a later deploy

resource mig_vmwaredba7replicationfabric 'Microsoft.DataReplication/replicationFabrics@2026-05-01' = {
  location: 'westus2'
  name: 'mig-vmwaredba7replicationfabric'
  properties: {
    customProperties: {
      instanceType: 'VMwareMigrate'
      migrationSolutionId: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-migration/providers/Microsoft.Migrate/MigrateProjects/Lift-and-Shift/Solutions/Servers-Migration-ServerMigration_DataReplication'
      vmwareSiteId: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-migration/providers/Microsoft.OffAzure/VMwareSites/mig-vmware0906site'
    }
  }
}

resource Lift_and_Shift1213replicationvault 'Microsoft.DataReplication/replicationVaults@2026-05-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'westus2'
  name: 'Lift-and-Shift1213replicationvault'
  properties: {
    privateEndpointState: 'None'
    publicNetworkAccess: 'Enabled'
    vaultType: 'Migrate'
  }
  tags: {
    'Migrate Project': 'Lift-and-Shift'
  }
}

resource Lift_and_Shift2288depmap 'Microsoft.DependencyMap/maps@2025-07-01-preview' = {
  location: 'westus2'
  name: 'Lift-and-Shift2288depmap'
  properties: {}
}

resource mig_vmwaredba7replicationfabric_mig_vmwaredba7dra 'Microsoft.DataReplication/replicationFabrics/fabricAgents@2026-05-01' = {
  parent: mig_vmwaredba7replicationfabric
  name: 'mig-vmwaredba7dra'
  properties: {
    authenticationIdentity: {
      aadAuthority: 'https://login.microsoftonline.com/9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      applicationId: '5917d7f5-040d-44ba-87df-e131651c8b4d'
      audience: '5917d7f5-040d-44ba-87df-e131651c8b4d'
      objectId: 'cebdd09a-cd00-40b7-a625-f063ea7609a2'
      tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
    customProperties: {
      instanceType: 'VMwareMigrate'
    }
    machineId: '7471a8bd-15a1-4bac-b559-49eefe57b255'
    machineName: 'mig-vmware'
    resourceAccessIdentity: {
      aadAuthority: 'https://login.microsoftonline.com/9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      applicationId: '5917d7f5-040d-44ba-87df-e131651c8b4d'
      audience: '5917d7f5-040d-44ba-87df-e131651c8b4d'
      objectId: 'cebdd09a-cd00-40b7-a625-f063ea7609a2'
      tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
  }
}

resource Lift_and_Shift2288depmap_mig_vmware0906mapsrc 'Microsoft.DependencyMap/maps/discoverySources@2025-07-01-preview' = {
  parent: Lift_and_Shift2288depmap
  location: 'westus2'
  name: 'mig-vmware0906mapsrc'
  properties: {
    provisioningState: 'Succeeded'
    sourceId: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-migration/providers/Microsoft.OffAzure/VMwareSites/mig-vmware0906site'
    sourceType: 'OffAzure'
  }
}

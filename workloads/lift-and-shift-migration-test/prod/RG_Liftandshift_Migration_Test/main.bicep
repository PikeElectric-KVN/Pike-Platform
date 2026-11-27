// workloads/lift-and-shift-migration-test/prod/RG_Liftandshift_Migration_Test/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'RG_Liftandshift_Migration_Test' (0c8fbed1-5596-4c39-a2ad-22051644875d), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (1 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  inline-duplicate: also declared inline in its parent; the inline form is kept

resource Vnet_Liftandshift_Migration_Test 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'Vnet_Liftandshift_Migration_Test'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.0.0/16'
      ]
    }
    enableDdosProtection: false
    encryption: {
      enabled: false
      enforcement: 'AllowUnencrypted'
    }
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'Vnet_Liftandshift_Migration_Test', 'default')
        name: 'default'
        properties: {
          addressPrefixes: [
            '10.0.0.0/24'
          ]
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
    ]
    virtualNetworkPeerings: []
  }
  tags: {
    'Migrate Project': 'proj-lift-and-shift'
  }
}

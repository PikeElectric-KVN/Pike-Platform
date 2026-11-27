// workloads/research-development/prod/skatta-sandbox/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'skatta-sandbox' (2fa45aec-148d-4cf7-b03e-5447c5a84162), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (1); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Network/publicIPAddresses properties.natGateway
//
// Curated out of the export (1 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  inline-duplicate: also declared inline in its parent; the inline form is kept

resource NetworkSecurityGroupSkatta 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'NetworkSecurityGroupSkatta'
  properties: {
    securityRules: []
  }
}

resource NATskatta 'Microsoft.Network/natGateways@2025-07-01' = {
  location: 'eastus'
  name: 'NATskatta'
  properties: {
    idleTimeoutInMinutes: 4
    publicIpAddresses: [
      {
        id: skatta_subnet_publicIpAddress.id
      }
    ]
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource skatta_subnet_publicIpAddress 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'skatta-subnet-publicIpAddress'
  properties: {
    idleTimeoutInMinutes: 4
    ipAddress: '52.149.132.182'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  dependsOn: []
}

resource skatta_vnet 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'skatta-vnet'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.3.0.0/24'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'skatta-vnet', 'skatta-subnet')
        name: 'skatta-subnet'
        properties: {
          addressPrefix: '10.3.0.0/24'
          delegations: []
          natGateway: {
            id: NATskatta.id
          }
          networkSecurityGroup: {
            id: NetworkSecurityGroupSkatta.id
          }
          privateEndpointNetworkPolicies: 'NetworkSecurityGroupEnabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: []
        }
      }
    ]
    virtualNetworkPeerings: []
  }
}

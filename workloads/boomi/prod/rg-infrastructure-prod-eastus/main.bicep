// workloads/boomi/prod/rg-infrastructure-prod-eastus/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-infrastructure-prod-eastus' (4b0c63e7-71c0-469b-852c-6785c5c7b31e), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (4 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   4  inline-duplicate: also declared inline in its parent; the inline form is kept

resource rt_vnet_boomi_prod_eastus 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'eastus'
  name: 'rt-vnet-boomi-prod-eastus'
  properties: {
    disableBgpRoutePropagation: true
    routes: [
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-vnet-boomi-prod-eastus', 'default-to-hub-firewall')
        name: 'default-to-hub-firewall'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
    ]
  }
}

resource vnet_boomi_prod_eastus 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-boomi-prod-eastus'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.75.0/26'
      ]
    }
    dhcpOptions: {
      dnsServers: [
        '10.240.255.4'
      ]
    }
    enableDdosProtection: false
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-boomi-prod-eastus', 'snet-boomi')
        name: 'snet-boomi'
        properties: {
          addressPrefix: '10.240.75.0/27'
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_vnet_boomi_prod_eastus.id
          }
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-boomi-prod-eastus', 'snet-boomi-gw')
        name: 'snet-boomi-gw'
        properties: {
          addressPrefix: '10.240.75.32/27'
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_vnet_boomi_prod_eastus.id
          }
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-boomi-prod-eastus',
          'peer-vnet-hub'
        )
        name: 'peer-vnet-hub'
        properties: {
          allowForwardedTraffic: true
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.254.0/23'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
            resourceGroup: 'rg-hub-network'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.254.0/23'
            ]
          }
          useRemoteGateways: false
        }
      }
    ]
  }
}

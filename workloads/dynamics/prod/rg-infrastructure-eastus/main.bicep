// workloads/dynamics/prod/rg-infrastructure-eastus/main.bicep
// DRAFT scaffolded 2026-09-29 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-infrastructure-eastus' (adb5ae00-1d28-405c-a89e-118ce5fd5d21), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (3 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   3  inline-duplicate: also declared inline in its parent; the inline form is kept

resource rt_vnet_dynamics_eastus 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'eastus'
  name: 'rt-vnet-dynamics-eastus'
  properties: {
    disableBgpRoutePropagation: true
    routes: [
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-vnet-dynamics-eastus', 'default-to-hub-firewall')
        name: 'default-to-hub-firewall'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-vnet-dynamics-eastus', 'vnet-local')
        name: 'vnet-local'
        properties: {
          addressPrefix: '10.240.76.0/26'
          nextHopType: 'VnetLocal'
        }
      }
    ]
  }
}

resource vnet_dynamics_eastus 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-dynamics-eastus'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.76.0/26'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-dynamics-eastus', 'snet-default')
        name: 'snet-default'
        properties: {
          addressPrefix: '10.240.76.0/26'
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_vnet_dynamics_eastus.id
          }
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-dynamics-eastus',
          'peer-vnet-hub'
        )
        name: 'peer-vnet-hub'
        properties: {
          allowForwardedTraffic: true
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          enableOnlyIPv6Peering: false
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
          useRemoteGateways: true
        }
      }
    ]
  }
}

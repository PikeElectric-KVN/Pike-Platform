// workloads/generic-vendor-avd/prod/rg-gvnd-avd-infrastructure-eastus/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-gvnd-avd-infrastructure-eastus' (129b388b-856b-4e49-8ca2-2afe20ffa6bc), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (5 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   5  inline-duplicate: also declared inline in its parent; the inline form is kept

resource rt_gvnd_avd_eastus 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'eastus'
  name: 'rt-gvnd-avd-eastus'
  properties: {
    disableBgpRoutePropagation: false
    routes: [
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-gvnd-avd-eastus', 'azfirewall')
        name: 'azfirewall'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-gvnd-avd-eastus', 'localsubnet')
        name: 'localsubnet'
        properties: {
          addressPrefix: '10.240.103.0/24'
          nextHopType: 'VnetLocal'
        }
      }
    ]
  }
}

resource vnet_gvnd_avd_eastus 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-gvnd-avd-eastus'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.103.0/24'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-gvnd-avd-eastus', 'storage')
        name: 'storage'
        properties: {
          addressPrefix: '10.240.103.248/29'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-gvnd-avd-eastus', 'hosts')
        name: 'hosts'
        properties: {
          addressPrefix: '10.240.103.0/26'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_gvnd_avd_eastus.id
          }
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-gvnd-avd-eastus',
          'vnet-gvnd-avd-eastus-to-hub'
        )
        name: 'vnet-gvnd-avd-eastus-to-hub'
        properties: {
          allowForwardedTraffic: false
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
          useRemoteGateways: true
        }
      }
    ]
  }
}

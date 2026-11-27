// workloads/engineering-uat/nonprod/rg-infrastructure-uat/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-infrastructure-uat' (ab960d36-1dcc-4eb9-89f7-96378ee6c10c), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (4 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   4  inline-duplicate: also declared inline in its parent; the inline form is kept

resource rt_ctt_functions_uat 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'eastus'
  name: 'rt-ctt-functions-uat'
  properties: {
    disableBgpRoutePropagation: true
    routes: [
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-ctt-functions-uat', 'fw-vnet-hub')
        name: 'fw-vnet-hub'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
    ]
  }
}

resource vnet_ctt_quickbase_uat 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-ctt-quickbase-uat'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.211.0/27'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-ctt-quickbase-uat', 'func')
        name: 'func'
        properties: {
          addressPrefix: '10.240.211.0/27'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vnet-ctt-quickbase-uat','func')}/delegations/Microsoft.App/environments'
              name: 'Microsoft.App/environments'
              properties: {
                serviceName: 'Microsoft.App/environments'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_ctt_functions_uat.id
          }
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-ctt-quickbase-uat', 'hub')
        name: 'hub'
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
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-ctt-quickbase-uat',
          'vnet-edw-uat-eastus-001'
        )
        name: 'vnet-edw-uat-eastus-001'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: false
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          enableOnlyIPv6Peering: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.0.40.0/24'
              '10.0.41.64/27'
              '192.168.53.128/28'
              '192.168.53.160/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/Microsoft.Network/virtualNetworks/vNet-edw-uat-eastus-001'
            resourceGroup: 'rg-edw-uat-eastus-001'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.0.40.0/24'
              '10.0.41.64/27'
              '192.168.53.128/28'
              '192.168.53.160/27'
            ]
          }
          useRemoteGateways: false
        }
      }
    ]
  }
}

// workloads/business-apps/nonprod/rg-infrastructure-dev/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-infrastructure-dev' (55eb9f42-4a67-4017-a010-8930460a44f8), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (6 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   6  inline-duplicate: also declared inline in its parent; the inline form is kept

resource azuv_fab_gw_dev_nsg 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'azuv-fab-gw-dev-nsg'
  properties: {
    securityRules: [
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'azuv-fab-gw-dev-nsg', 'RDP')
        name: 'RDP'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 300
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
  tags: {
    'used by': 'edw team'
  }
}

resource rt_businessapps_dev_eastus 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'eastus'
  name: 'rt-businessapps-dev-eastus'
  properties: {
    disableBgpRoutePropagation: false
    routes: [
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-businessapps-dev-eastus', 'fw-vnet-hub')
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

resource vnet_businessapps_dev_eastus 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-businessapps-dev-eastus'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.51.0/24'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-businessapps-dev-eastus', 'app')
        name: 'app'
        properties: {
          addressPrefix: '10.240.51.192/26'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vnet-businessapps-dev-eastus','app')}/delegations/Microsoft.Web/serverfarms'
              name: 'Microsoft.Web/serverfarms'
              properties: {
                serviceName: 'Microsoft.Web/serverfarms'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-businessapps-dev-eastus', 'data')
        name: 'data'
        properties: {
          addressPrefix: '10.240.51.0/26'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-businessapps-dev-eastus', 'hosts')
        name: 'hosts'
        properties: {
          addressPrefix: '10.240.51.64/26'
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_businessapps_dev_eastus.id
          }
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-businessapps-dev-eastus',
          'sharedservices'
        )
        name: 'sharedservices'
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

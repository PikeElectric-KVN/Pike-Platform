// workloads/bot-team/prod/rg-rpa-infrastructure/main.bicep
// DRAFT scaffolded 2026-09-29 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-rpa-infrastructure' (b8e6a398-8a21-45ae-9737-bb7754600385), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (4 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   4  inline-duplicate: also declared inline in its parent; the inline form is kept

resource rt_rpa_bot 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'eastus'
  name: 'rt-rpa-bot'
  properties: {
    disableBgpRoutePropagation: true
    routes: [
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-rpa-bot', 'default')
        name: 'default'
        properties: {
          addressPrefix: '0.0.0.0/0'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-rpa-bot', 'vnet-local')
        name: 'vnet-local'
        properties: {
          addressPrefix: '10.240.221.0/25'
          nextHopType: 'VnetLocal'
        }
      }
    ]
  }
}

resource CPC_svcrp_7J5XC_CPC_ac77b78e_885f_4c61_910b_948cc6c67bd1 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'CPC-svcrp-7J5XC-CPC_ac77b78e-885f-4c61-910b-948cc6c67bd1'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId(
          'Microsoft.Network/networkInterfaces/ipConfigurations',
          'CPC-svcrp-7J5XC-CPC_ac77b78e-885f-4c61-910b-948cc6c67bd1',
          'ipconfig'
        )
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.221.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-rpa', 'bot')
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  dependsOn: []
}

resource CPC_svcrp_91VN8_CPC_937efbb4_20e5_43d2_889c_417a0ba6eefe 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'CPC-svcrp-91VN8-CPC_937efbb4-20e5-43d2-889c-417a0ba6eefe'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId(
          'Microsoft.Network/networkInterfaces/ipConfigurations',
          'CPC-svcrp-91VN8-CPC_937efbb4-20e5-43d2-889c-417a0ba6eefe',
          'ipconfig'
        )
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.221.7'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-rpa', 'bot')
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  dependsOn: []
}

resource CPC_svcrp_R6B6V_CPC_6eb5d035_9154_4fd6_8fbd_c6a7202f2e97 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'CPC-svcrp-R6B6V-CPC_6eb5d035-9154-4fd6-8fbd-c6a7202f2e97'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId(
          'Microsoft.Network/networkInterfaces/ipConfigurations',
          'CPC-svcrp-R6B6V-CPC_6eb5d035-9154-4fd6-8fbd-c6a7202f2e97',
          'ipconfig'
        )
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.221.5'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-rpa', 'bot')
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  dependsOn: []
}

resource CPC_svcrp_RBEYI_CPC_7573bdf2_b31f_4dec_9834_dc3205f30fd1 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'CPC-svcrp-RBEYI-CPC_7573bdf2-b31f-4dec-9834-dc3205f30fd1'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableAcceleratedNetworking: false
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId(
          'Microsoft.Network/networkInterfaces/ipConfigurations',
          'CPC-svcrp-RBEYI-CPC_7573bdf2-b31f-4dec-9834-dc3205f30fd1',
          'ipconfig'
        )
        name: 'ipconfig'
        properties: {
          primary: true
          privateIPAddress: '10.240.221.6'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-rpa', 'bot')
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  dependsOn: []
}

resource vnet_rpa 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-rpa'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.221.0/25'
      ]
    }
    dhcpOptions: {
      dnsServers: [
        '10.240.255.4'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-rpa', 'bot')
        name: 'bot'
        properties: {
          addressPrefixes: [
            '10.240.221.0/25'
          ]
          defaultOutboundAccess: false
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_rpa_bot.id
          }
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-rpa', 'hub')
        name: 'hub'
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
          useRemoteGateways: true
        }
      }
    ]
  }
}

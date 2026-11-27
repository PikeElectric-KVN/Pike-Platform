// workloads/microsoft-azure-enterprise/prod/NSG-PerimeterProd/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'NSG-PerimeterProd' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (18 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   18  inline-duplicate: also declared inline in its parent; the inline form is kept

resource NSG_PerimeterProd 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'NSG-PerimeterProd'
  properties: {
    securityRules: [
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-PerimeterProd', 'DMZ_to_Perimeter')
        name: 'DMZ_to_Perimeter'
        properties: {
          access: 'Allow'
          description: 'SQL Access to the Perimeter'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 150
          protocol: 'TCP'
          sourceAddressPrefix: '10.40.2.0/23'
          sourceAddressPrefixes: []
          sourcePortRange: '1433'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-PerimeterProd', 'AllowAllFromOwf')
        name: 'AllowAllFromOwf'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 115
          protocol: '*'
          sourceAddressPrefix: '10.46.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-PerimeterProd',
          'Port_443_ToPerimeter'
        )
        name: 'Port_443_ToPerimeter'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 500
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-PerimeterProd',
          'Port_80_ToPerimeter'
        )
        name: 'Port_80_ToPerimeter'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '80'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 510
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-PerimeterProd', '1433ToDMZ')
        name: '1433ToDMZ'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.0/23'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 120
          protocol: 'TCP'
          sourceAddressPrefix: '10.40.1.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-PerimeterProd', 'Perimeter443_out')
        name: 'Perimeter443_out'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 105
          protocol: '*'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-PerimeterProd', 'Azure_TeamSQL')
        name: 'Azure_TeamSQL'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '52.167.104.0'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 125
          protocol: '*'
          sourceAddressPrefix: '10.40.1.17'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-PerimeterProd',
          'Uat_to_Sqlcl08_in'
        )
        name: 'Uat_to_Sqlcl08_in'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.19'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 155
          protocol: '*'
          sourceAddressPrefix: '10.50.10.165'
          sourceAddressPrefixes: []
          sourcePortRange: '1433'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-PerimeterProd', 'UAT_TO_SQLCL08')
        name: 'UAT_TO_SQLCL08'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.50.10.165'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 135
          protocol: '*'
          sourceAddressPrefix: '10.40.2.19'
          sourceAddressPrefixes: []
          sourcePortRange: '1433'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-PerimeterProd',
          'AllowImpervaHTTPPikeStorm'
        )
        name: 'AllowImpervaHTTPPikeStorm'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.1.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '80'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 200
          protocol: 'TCP'
          sourceAddressPrefixes: [
            '10.0.0.0/8'
            '199.83.128.0/21'
            '198.143.32.0/19'
            '149.126.72.0/21'
            '103.28.248.0/22'
            '45.64.64.0/22'
            '185.11.124.0/22'
            '192.230.64.0/18'
            '107.154.0.0/16'
            '45.60.0.0/16'
            '45.223.0.0/16'
            '131.125.128.0/17'
          ]
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-PerimeterProd',
          'AllImpervaHTTPSPikeStorm'
        )
        name: 'AllImpervaHTTPSPikeStorm'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.1.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 210
          protocol: 'TCP'
          sourceAddressPrefixes: [
            '10.0.0.0/8'
            '199.83.128.0/21'
            '198.143.32.0/19'
            '149.126.72.0/21'
            '103.28.248.0/22'
            '45.64.64.0/22'
            '185.11.124.0/22'
            '192.230.64.0/18'
            '107.154.0.0/16'
            '45.60.0.0/16'
            '45.223.0.0/16'
            '131.125.128.0/17'
          ]
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-PerimeterProd',
          'BlockHTTPSNonImpervaPikeStorm'
        )
        name: 'BlockHTTPSNonImpervaPikeStorm'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: '10.40.1.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 215
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-PerimeterProd',
          'BlockHTTPNonImpervaPikeStorm'
        )
        name: 'BlockHTTPNonImpervaPikeStorm'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: '10.40.1.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '80'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 205
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-PerimeterProd',
          'AllowHTTPLoadBalancerPikeStorm'
        )
        name: 'AllowHTTPLoadBalancerPikeStorm'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.1.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '80'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 190
          protocol: 'TCP'
          sourceAddressPrefix: 'AzureLoadBalancer'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-PerimeterProd',
          'AllowHTTPSLoadBalancerPikeStorm'
        )
        name: 'AllowHTTPSLoadBalancerPikeStorm'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.1.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 195
          protocol: 'TCP'
          sourceAddressPrefix: 'AzureLoadBalancer'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
}

resource NSG_PikeStorm 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'NSG-PikeStorm'
  properties: {
    securityRules: [
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-PikeStorm', 'Allow_GWM')
        name: 'Allow_GWM'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '65200-65535'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 100
          protocol: '*'
          sourceAddressPrefix: 'GatewayManager'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-PikeStorm',
          'Allow_AzureLoadBalancer'
        )
        name: 'Allow_AzureLoadBalancer'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 110
          protocol: '*'
          sourceAddressPrefix: 'AzureLoadBalancer'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-PikeStorm',
          'DenyAllInbound_Internet'
        )
        name: 'DenyAllInbound_Internet'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4096
          protocol: '*'
          sourceAddressPrefix: 'Internet'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
  tags: {
    application: 'Storm'
  }
}

// workloads/microsoft-azure-enterprise/prod/NSG-Production/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'NSG-Production' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (14 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   14  inline-duplicate: also declared inline in its parent; the inline form is kept

resource NSG_Production 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'NSG-Production'
  properties: {
    securityRules: [
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-Production', 'Rule-HTTP')
        name: 'Rule-HTTP'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '80'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 100
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-Production', 'Rule-HTTPS')
        name: 'Rule-HTTPS'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 110
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-Production', 'RDP3389')
        name: 'RDP3389'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '52.168.49.62'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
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
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-Production', 'Port_5901')
        name: 'Port_5901'
        properties: {
          access: 'Allow'
          description: 'Linux RDP'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '5901'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 110
          protocol: '*'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-Production', 'RDP_5901')
        name: 'RDP_5901'
        properties: {
          access: 'Allow'
          description: 'Linux RDP'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '5901'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 115
          protocol: '*'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-Production', 'DenyPerimeter')
        name: 'DenyPerimeter'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 200
          protocol: '*'
          sourceAddressPrefix: '10.40.1.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-Production', 'Port_8080')
        name: 'Port_8080'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.17'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 125
          protocol: '*'
          sourceAddressPrefix: '10.40.8.67'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-Production', 'SQL_Mariner')
        name: 'SQL_Mariner'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.8.67'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 210
          protocol: '*'
          sourceAddressPrefix: '10.40.2.17'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-Production', 'MarinerSQL_in')
        name: 'MarinerSQL_in'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.17'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 220
          protocol: '*'
          sourceAddressPrefix: '10.40.8.67'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-Production', 'MarinerSQL_out')
        name: 'MarinerSQL_out'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.8.67'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 135
          protocol: '*'
          sourceAddressPrefix: '10.40.2.17'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-Production', 'Mariner_SQL_Out')
        name: 'Mariner_SQL_Out'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.20'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 145
          protocol: '*'
          sourceAddressPrefix: '10.40.8.67'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-Production', 'Team_SQL')
        name: 'Team_SQL'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.8.67'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 230
          protocol: '*'
          sourceAddressPrefix: '10.40.2.20'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-Production', 'TeamWeb_to_teamSQL')
        name: 'TeamWeb_to_teamSQL'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.8.67'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 240
          protocol: 'TCP'
          sourceAddressPrefix: '10.40.2.19'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-Production', 'TeamSQL_to_TeamWeb')
        name: 'TeamSQL_to_TeamWeb'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.8.67'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 140
          protocol: '*'
          sourceAddressPrefix: '10.40.2.20'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
}

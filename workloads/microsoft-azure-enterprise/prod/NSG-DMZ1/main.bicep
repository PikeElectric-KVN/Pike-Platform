// workloads/microsoft-azure-enterprise/prod/NSG-DMZ1/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'NSG-DMZ1' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (75 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   75  inline-duplicate: also declared inline in its parent; the inline form is kept

resource NSG_DMZ1 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'NSG-DMZ1'
  properties: {
    securityRules: [
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'DenyAllOutbound')
        name: 'DenyAllOutbound'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 1000
          protocol: '*'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowRDPFromInternal')
        name: 'AllowRDPFromInternal'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 100
          protocol: 'TCP'
          sourceAddressPrefix: '10.0.0.0/8'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowConnectionToSQL')
        name: 'AllowConnectionToSQL'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.5'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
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
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowDNS')
        name: 'AllowDNS'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.8.10'
          destinationAddressPrefixes: []
          destinationPortRange: '53'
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
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowSQLFromInternal')
        name: 'AllowSQLFromInternal'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 110
          protocol: 'TCP'
          sourceAddressPrefix: '10.0.0.0/8'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowHTTP')
        name: 'AllowHTTP'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '80'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 140
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowHTTPS')
        name: 'AllowHTTPS'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 150
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowRDPToSQL')
        name: 'AllowRDPToSQL'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.5'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 120
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowHTTPFromInternal')
        name: 'AllowHTTPFromInternal'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.4'
          destinationAddressPrefixes: []
          destinationPortRange: '80'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 120
          protocol: 'TCP'
          sourceAddressPrefix: '10.0.0.0/8'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowHTTPSFromInternal')
        name: 'AllowHTTPSFromInternal'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.4'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 130
          protocol: 'TCP'
          sourceAddressPrefix: '10.0.0.0/8'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowSMTPToPikeMailRelay')
        name: 'AllowSMTPToPikeMailRelay'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.1.2.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '25'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 160
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowAllFromOWF')
        name: 'AllowAllFromOWF'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 150
          protocol: '*'
          sourceAddressPrefix: '10.46.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowRDPFromMtAiry')
        name: 'AllowRDPFromMtAiry'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 160
          protocol: 'TCP'
          sourceAddressPrefix: '172.16.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowSQLFromMtAiry')
        name: 'AllowSQLFromMtAiry'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 170
          protocol: 'TCP'
          sourceAddressPrefix: '172.16.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowHTTPFromMtAiry')
        name: 'AllowHTTPFromMtAiry'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '80'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 180
          protocol: 'TCP'
          sourceAddressPrefix: '172.16.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowHTTPSFromMtAiry')
        name: 'AllowHTTPSFromMtAiry'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 190
          protocol: 'TCP'
          sourceAddressPrefix: '172.16.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowHTTPSFromAll')
        name: 'AllowHTTPSFromAll'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 200
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'DenyAllInBound')
        name: 'DenyAllInBound'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1050
          protocol: '*'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowSQLtoDMZ')
        name: 'AllowSQLtoDMZ'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.1.2.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 170
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowAllToDCV-PCSSTG')
        name: 'AllowAllToDCV-PCSSTG'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.50.12.31/32'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 130
          protocol: '*'
          sourceAddressPrefix: '10.40.2.4'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowDCV-SCHDFTP')
        name: 'AllowDCV-SCHDFTP'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.4'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 210
          protocol: '*'
          sourceAddressPrefix: '10.50.10.91'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowAllFromCHTDatacenter')
        name: 'AllowAllFromCHTDatacenter'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 220
          protocol: '*'
          sourceAddressPrefix: '10.50.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowAllFromRALDatacenter')
        name: 'AllowAllFromRALDatacenter'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 230
          protocol: '*'
          sourceAddressPrefix: '10.49.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ1',
          'AllowAllFromSCCMPSSToSCCMDMZ'
        )
        name: 'AllowAllFromSCCMPSSToSCCMDMZ'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.6'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 240
          protocol: '*'
          sourceAddressPrefix: '10.50.10.247'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ1',
          'AllowAllFromSCCMDMZtoDCV-SCCMPSS'
        )
        name: 'AllowAllFromSCCMDMZtoDCV-SCCMPSS'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.50.10.247'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 250
          protocol: '*'
          sourceAddressPrefix: '10.40.2.6'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'PRTGMonitoring')
        name: 'PRTGMonitoring'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.0/23'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 260
          protocol: '*'
          sourceAddressPrefix: '10.40.2.0/23'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'PRTGMonitoringOut')
        name: 'PRTGMonitoringOut'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.0/23'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 260
          protocol: '*'
          sourceAddressPrefix: '10.40.2.0/23'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ1',
          'Blochchain_internalIP_ping'
        )
        name: 'Blochchain_internalIP_ping'
        properties: {
          access: 'Allow'
          description: 'Blochchain_internalIP_ping'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 220
          protocol: '*'
          sourceAddressPrefix: '10.40.2.14'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'Port_3355_Blockchain')
        name: 'Port_3355_Blockchain'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '3355'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 320
          protocol: '*'
          sourceAddressPrefix: '10.40.2.14'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ1',
          'Port_3355_blockchain_Inbound'
        )
        name: 'Port_3355_blockchain_Inbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.14'
          destinationAddressPrefixes: []
          destinationPortRange: '3355'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 310
          protocol: '*'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'Port_3355_dmzwebstage')
        name: 'Port_3355_dmzwebstage'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '3355'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 230
          protocol: '*'
          sourceAddressPrefix: '10.40.2.4'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'Port_3355')
        name: 'Port_3355'
        properties: {
          access: 'Allow'
          description: 'Azuv-dmzwebstg for dcv-blockchain'
          destinationAddressPrefix: '10.40.2.4'
          destinationAddressPrefixes: []
          destinationPortRange: '3355'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 135
          protocol: '*'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'Port_3355_internal')
        name: 'Port_3355_internal'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.4'
          destinationAddressPrefixes: []
          destinationPortRange: '3355'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 125
          protocol: 'TCP'
          sourceAddressPrefix: '10.0.0.0/8'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', '10.40.2.4_8989_out')
        name: '10.40.2.4_8989_out'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 125
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'Port_8989')
        name: 'Port_8989'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '8989'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 115
          protocol: '*'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'Allow8989FromInternal')
        name: 'Allow8989FromInternal'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.4'
          destinationAddressPrefixes: []
          destinationPortRange: '8989'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 191
          protocol: 'TCP'
          sourceAddressPrefix: '172.16.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'Allowed5151FromInternal')
        name: 'Allowed5151FromInternal'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.4'
          destinationAddressPrefixes: []
          destinationPortRange: '5151'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 140
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'Allowed5151Out')
        name: 'Allowed5151Out'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 115
          protocol: 'TCP'
          sourceAddressPrefix: '10.40.2.4'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'Allowed5151')
        name: 'Allowed5151'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 135
          protocol: '*'
          sourceAddressPrefix: '10.40.2.4'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowPort_9273')
        name: 'AllowPort_9273'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.4'
          destinationAddressPrefixes: []
          destinationPortRange: '9273'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 145
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'Perimeter_to_dmz_1433')
        name: 'Perimeter_to_dmz_1433'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 900
          protocol: '*'
          sourceAddressPrefix: '10.40.1.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'DenyPerimeter_all')
        name: 'DenyPerimeter_all'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 905
          protocol: '*'
          sourceAddressPrefix: '10.40.1.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', '1433_DMZtoPerimeter')
        name: '1433_DMZtoPerimeter'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.1.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 500
          protocol: '*'
          sourceAddressPrefix: '10.40.2.0/23'
          sourceAddressPrefixes: []
          sourcePortRange: '1433'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'SQL_Backup_Copy')
        name: 'SQL_Backup_Copy'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1020
          protocol: '*'
          sourceAddressPrefix: '10.40.2.5'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'SQL_COPY')
        name: 'SQL_COPY'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1030
          protocol: '*'
          sourceAddressPrefix: '10.1.2.11'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'Port_8080')
        name: 'Port_8080'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.8.67'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 169
          protocol: 'TCP'
          sourceAddressPrefix: '10.40.2.20'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'MarinertoSQL_in')
        name: 'MarinertoSQL_in'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 805
          protocol: '*'
          sourceAddressPrefix: '10.40.2.20'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'MarinerSQL_Out')
        name: 'MarinerSQL_Out'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.20'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 805
          protocol: '*'
          sourceAddressPrefix: '10.40.8.67'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'SQL_Azure')
        name: 'SQL_Azure'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '191.239.224.107'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 145
          protocol: '*'
          sourceAddressPrefix: '10.40.2.19'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'Azure_SQL')
        name: 'Azure_SQL'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.19'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 155
          protocol: '*'
          sourceAddressPrefix: '191.239.224.107'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AzureSQL_secondary_ip')
        name: 'AzureSQL_secondary_ip'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.19'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 141
          protocol: '*'
          sourceAddressPrefix: '40.79.84.180'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AzureSQL_SecondaryIP')
        name: 'AzureSQL_SecondaryIP'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '40.79.84.180'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 151
          protocol: '*'
          sourceAddressPrefix: '10.40.2.19'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AzureSQL_Out')
        name: 'AzureSQL_Out'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '104.209.141.31'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 165
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AzureSQL_Out2')
        name: 'AzureSQL_Out2'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '104.208.238.177'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 166
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AzureSQL_Out3')
        name: 'AzureSQL_Out3'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '191.237.131.51'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 167
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AzureSQL_Out4')
        name: 'AzureSQL_Out4'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '104.208.235.50'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 168
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'Team_SQL')
        name: 'Team_SQL'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 700
          protocol: '*'
          sourceAddressPrefix: '10.40.2.20'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'TeamSQL_to_TeamWeb')
        name: 'TeamSQL_to_TeamWeb'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.19'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 116
          protocol: 'TCP'
          sourceAddressPrefix: '10.40.8.67'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'TeamWeb_to_TeamSQL')
        name: 'TeamWeb_to_TeamSQL'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.8.67'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 136
          protocol: 'TCP'
          sourceAddressPrefix: '10.40.2.19'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'SQLCL08_to_Team')
        name: 'SQLCL08_to_Team'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.20'
          destinationAddressPrefixes: []
          destinationPortRange: '1443'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 131
          protocol: '*'
          sourceAddressPrefix: '10.50.10.161'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ1',
          'allow_8989_to_52.168.171.117'
        )
        name: 'allow_8989_to_52.168.171.117'
        properties: {
          access: 'Allow'
          description: 'public IP of 10.40.2.4'
          destinationAddressPrefix: '52.168.171.117'
          destinationAddressPrefixes: []
          destinationPortRange: '8989'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 111
          protocol: 'TCP'
          sourceAddressPrefix: '10.0.0.0/8'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'out_for_52.168.171.117')
        name: 'out_for_52.168.171.117'
        properties: {
          access: 'Allow'
          description: '10.40.2.4\'s public IP 52.168.171.117 allowed out.'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 111
          protocol: 'TCP'
          sourceAddressPrefix: '52.168.171.117'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'Team_3389')
        name: 'Team_3389'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.21'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 112
          protocol: '*'
          sourceAddressPrefix: '54.209.204.170'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'Team_3389_2')
        name: 'Team_3389_2'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.22'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 113
          protocol: '*'
          sourceAddressPrefix: '54.209.204.170'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'TeamDashBoard_SQL')
        name: 'TeamDashBoard_SQL'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.22'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 118
          protocol: '*'
          sourceAddressPrefix: '54.209.204.170'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'Team_to_SQL')
        name: 'Team_to_SQL'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '138.91.121.63'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 114
          protocol: '*'
          sourceAddressPrefix: '54.209.204.170'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'TeamDashboard_in')
        name: 'TeamDashboard_in'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.21'
          destinationAddressPrefixes: []
          destinationPortRange: '80'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 119
          protocol: '*'
          sourceAddressPrefix: '10.1.0.0/29'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'Team_Dashboard_web_in')
        name: 'Team_Dashboard_web_in'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.21'
          destinationAddressPrefixes: []
          destinationPortRange: '10933'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 121
          protocol: '*'
          sourceAddressPrefixes: [
            '13.77.183.102/32'
            '13.66.160.61/32'
            '13.66.153.144/32'
            '13.66.133.169/32'
            '13.77.136.61/32'
            '13.66.159.177/32'
            '52.151.6.30/32'
            '51.143.16.233/32'
            '52.250.126.73/32'
          ]
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', '173.239.232.111_block')
        name: '173.239.232.111_block'
        properties: {
          access: 'Deny'
          description: 'TEAM website vulnerability scan '
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 134
          protocol: '*'
          sourceAddressPrefix: '173.239.232.111'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowAllFromFortMill')
        name: 'AllowAllFromFortMill'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 151
          protocol: '*'
          sourceAddressPrefix: '10.51.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'RDP_to_SQKDMZ')
        name: 'RDP_to_SQKDMZ'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.2.5'
          destinationAddressPrefixes: []
          destinationPortRange: '1024-65535'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 806
          protocol: '*'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '3389'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowICMPOutbound')
        name: 'AllowICMPOutbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 950
          protocol: 'ICMP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowICMP')
        name: 'AllowICMP'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 105
          protocol: 'ICMP'
          sourceAddressPrefix: '10.0.0.0/8'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ1',
          'AllowPSRemotingFromInfraAVD'
        )
        name: 'AllowPSRemotingFromInfraAVD'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRanges: [
            '5985'
            '5986'
          ]
          direction: 'Inbound'
          priority: 106
          protocol: 'TCP'
          sourceAddressPrefixes: [
            '10.240.1.0/27'
            '10.151.26.0/24'
          ]
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ1', 'AllowSMBFromThycotic')
        name: 'AllowSMBFromThycotic'
        properties: {
          access: 'Allow'
          destinationAddressPrefixes: [
            '10.40.2.4'
            '10.40.2.5'
          ]
          destinationPortRange: '445'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1000
          protocol: 'TCP'
          sourceAddressPrefix: '10.40.8.29'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
}

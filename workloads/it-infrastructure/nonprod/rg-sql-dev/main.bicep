// workloads/it-infrastructure/nonprod/rg-sql-dev/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-sql-dev' (a3622407-6bc6-44ec-a6b1-5f6dc1100f03), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (1 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  inline-duplicate: also declared inline in its parent; the inline form is kept

resource lb_sqlag_intl_dev_eastus_01 'Microsoft.Network/loadBalancers@2025-07-01' = {
  location: 'eastus'
  name: 'lb-sqlag-intl-dev-eastus-01'
  properties: {
    backendAddressPools: [
      {
        id: resourceId(
          'Microsoft.Network/loadBalancers/backendAddressPools',
          'lb-sqlag-intl-dev-eastus-01',
          'be-sqlag-intl-dev-eastus-01'
        )
        name: 'be-sqlag-intl-dev-eastus-01'
        properties: {
          loadBalancerBackendAddresses: [
            {
              name: 'rg-sql-dev_nic-DCV-IntlSQLDev2-00nic-DCV-IntlSQLDev2-00-ipConfig'
              properties: {}
            }
            {
              name: 'rg-sql-dev_nic-DCV-IntlSQLDev-00nic-DCV-IntlSQLDev-00-ipConfig'
              properties: {}
            }
          ]
        }
      }
    ]
    frontendIPConfigurations: [
      {
        id: resourceId(
          'Microsoft.Network/loadBalancers/frontendIPConfigurations',
          'lb-sqlag-intl-dev-eastus-01',
          'fe-sqlag-intl-dev-eastus-01'
        )
        name: 'fe-sqlag-intl-dev-eastus-01'
        properties: {
          privateIPAddress: '10.240.0.138'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/a3622407-6bc6-44ec-a6b1-5f6dc1100f03/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure-dev/subnets/snet-default'
            resourceGroup: 'rg-infrastructure-shared'
          }
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/loadBalancers/frontendIPConfigurations',
          'lb-sqlag-intl-dev-eastus-01',
          'fe-sqlclu-intl-dev-eastus-01'
        )
        name: 'fe-sqlclu-intl-dev-eastus-01'
        properties: {
          privateIPAddress: '10.240.0.139'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Static'
          subnet: {
            id: '/subscriptions/a3622407-6bc6-44ec-a6b1-5f6dc1100f03/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure-dev/subnets/snet-default'
            resourceGroup: 'rg-infrastructure-shared'
          }
        }
      }
    ]
    inboundNatPools: []
    inboundNatRules: []
    loadBalancingRules: [
      {
        id: resourceId(
          'Microsoft.Network/loadBalancers/loadBalancingRules',
          'lb-sqlag-intl-dev-eastus-01',
          'lbr-sqlag-intl-dev-eastus-01'
        )
        name: 'lbr-sqlag-intl-dev-eastus-01'
        properties: {
          backendAddressPool: {
            id: resourceId(
              'Microsoft.Network/loadBalancers/backendAddressPools',
              'lb-sqlag-intl-dev-eastus-01',
              'be-sqlag-intl-dev-eastus-01'
            )
          }
          backendAddressPools: [
            {
              id: resourceId(
                'Microsoft.Network/loadBalancers/backendAddressPools',
                'lb-sqlag-intl-dev-eastus-01',
                'be-sqlag-intl-dev-eastus-01'
              )
            }
          ]
          backendPort: 1433
          disableOutboundSnat: false
          enableConnectionTracking: false
          enableFloatingIP: true
          enableTcpReset: true
          frontendIPConfiguration: {
            id: resourceId(
              'Microsoft.Network/loadBalancers/frontendIPConfigurations',
              'lb-sqlag-intl-dev-eastus-01',
              'fe-sqlag-intl-dev-eastus-01'
            )
          }
          frontendPort: 1433
          idleTimeoutInMinutes: 4
          loadDistribution: 'Default'
          probe: {
            id: resourceId(
              'Microsoft.Network/loadBalancers/probes',
              'lb-sqlag-intl-dev-eastus-01',
              'hp-sqlag-intl-dev-eastus-01'
            )
          }
          protocol: 'Tcp'
        }
      }
    ]
    outboundRules: []
    probes: [
      {
        id: resourceId(
          'Microsoft.Network/loadBalancers/probes',
          'lb-sqlag-intl-dev-eastus-01',
          'hp-sqlag-intl-dev-eastus-01'
        )
        name: 'hp-sqlag-intl-dev-eastus-01'
        properties: {
          intervalInSeconds: 5
          noHealthyBackendsBehavior: 'AllProbedDown'
          numberOfProbes: 2
          port: 59999
          probeThreshold: 1
          protocol: 'Tcp'
        }
      }
    ]
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

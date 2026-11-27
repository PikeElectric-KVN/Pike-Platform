// workloads/microsoft-azure-enterprise/prod/2021-MSExRt-LumenCloudConnect/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group '2021-MSExRt-LumenCloudConnect' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (1); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  Microsoft.Network/expressRouteCircuits properties.authorizations
//
// Curated out of the export (1 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  inline-duplicate: also declared inline in its parent; the inline form is kept

resource _2021_MSExRt_LumenCloudConnect 'Microsoft.Network/expressRouteCircuits@2025-07-01' = {
  location: 'eastus'
  name: '2021-MSExRt-LumenCloudConnect'
  properties: {
    allowClassicOperations: false
    circuitProvisioningState: 'Enabled'
    enableDirectPortRateLimit: false
    gatewayManagerEtag: '145'
    globalReachEnabled: false
    peerings: [
      {
        id: resourceId(
          'Microsoft.Network/expressRouteCircuits/peerings',
          '2021-MSExRt-LumenCloudConnect',
          'AzurePrivatePeering'
        )
        name: 'AzurePrivatePeering'
        properties: {
          azureASN: 12076
          connections: []
          gatewayManagerEtag: '145'
          microsoftPeeringConfig: {
            advertisedCommunities: []
            advertisedPublicPrefixes: []
            customerASN: 0
            legacyMode: 0
            routingRegistryName: 'NONE'
          }
          peerASN: 3549
          peeringType: 'AzurePrivatePeering'
          primaryPeerAddressPrefix: '100.65.0.68/30'
          secondaryPeerAddressPrefix: '100.65.2.12/30'
          state: 'Enabled'
          vlanId: 100
        }
      }
    ]
    serviceKey: 'd070f00d-51bd-4e4c-b3ed-c12c5a84cc2f'
    serviceProviderProperties: {
      bandwidthInMbps: 1000
      peeringLocation: 'Washington DC'
      serviceProviderName: 'Level 3 Communications - IPVPN'
    }
    serviceProviderProvisioningState: 'Provisioned'
  }
  sku: {
    family: 'MeteredData'
    name: 'Standard_MeteredData'
    tier: 'Standard'
  }
}

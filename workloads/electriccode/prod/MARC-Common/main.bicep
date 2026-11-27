// workloads/electriccode/prod/MARC-Common/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'MARC-Common' (7e8ce1e2-5b16-4b88-b2b4-b81f7712ee5f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource marcevent_com 'Microsoft.Network/dnszones@2023-07-01-preview' = {
  location: 'global'
  name: 'marcevent.com'
  properties: {
    zoneType: 'Public'
  }
  tags: {
    Environment: 'MARC-Prod'
  }
}

resource Microsoft_Network_dnszones_NS_marcevent_com 'Microsoft.Network/dnszones/NS@2023-07-01-preview' = {
  parent: marcevent_com
  name: '@'
  properties: {
    NSRecords: [
      {
        nsdname: 'ns1-06.azure-dns.com.'
      }
      {
        nsdname: 'ns2-06.azure-dns.net.'
      }
      {
        nsdname: 'ns3-06.azure-dns.org.'
      }
      {
        nsdname: 'ns4-06.azure-dns.info.'
      }
    ]
    TTL: 172800
    targetResource: {}
    trafficManagementProfile: {}
  }
}

resource Microsoft_Network_dnszones_SOA_marcevent_com 'Microsoft.Network/dnszones/SOA@2023-07-01-preview' = {
  parent: marcevent_com
  name: '@'
  properties: {
    SOARecord: {
      email: 'azuredns-hostmaster.microsoft.com'
      expireTime: 2419200
      host: 'ns1-06.azure-dns.com.'
      minimumTTL: 300
      refreshTime: 3600
      retryTime: 300
      serialNumber: 1
    }
    TTL: 3600
    targetResource: {}
    trafficManagementProfile: {}
  }
}

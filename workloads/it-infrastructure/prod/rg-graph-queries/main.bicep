// workloads/it-infrastructure/prod/rg-graph-queries/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-graph-queries' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource Arc_Resources_by_IP 'microsoft.resourcegraph/queries@2024-04-01' = {
  location: 'global'
  name: 'Arc Resources by IP'
  properties: {
    description: 'My shared query'
    query: 'resources\r\n| where type =~ \'microsoft.hybridcompute/machines\'\r\n| mv-expand NIC = parse_json(properties.networkProfile.networkInterfaces)\r\n| mv-expand addr = NIC.ipAddresses\r\n| mv-expand IPAddress = addr.address\r\n| project name,IPAddress\r\n| where IPAddress in ( \'10.1.2.11\',\'10.1.2.13\',\'10.1.2.120\', \'10.50.10.253\' )'
  }
}

resource IP_Space 'microsoft.resourcegraph/queries@2024-04-01' = {
  location: 'global'
  name: 'IP Space'
  properties: {
    description: 'My shared query'
    query: 'resources\r\n| where type == \'microsoft.network/virtualnetworks\'\r\n| mv-expand AddressPrefix = properties.addressSpace.addressPrefixes\r\n| project id,subscriptionId,resourceGroup,name,location,tostring(AddressPrefix)\r\n| where AddressPrefix contains "10.240."\r\n| order by parse_ipv4(AddressPrefix) asc'
  }
}

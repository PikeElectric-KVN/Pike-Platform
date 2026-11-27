// workloads/microsoft-azure-enterprise/prod/core-shared/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'core-shared' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (4 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   4  dns-soa: SOA record is created automatically with the zone

resource dns_private_resolver 'Microsoft.Network/dnsResolvers@2025-10-01-preview' = {
  location: 'eastus'
  name: 'dns-private-resolver'
  properties: {
    virtualNetwork: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network'
      resourceGroup: 'Pike-Network-Group'
    }
  }
}

resource privatelink_azurewebsites_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.azurewebsites.net'
  properties: {}
}

resource privatelink_database_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.database.windows.net'
  properties: {}
}

resource privatelink_dev_azuresynapse_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.dev.azuresynapse.net'
  properties: {}
}

resource privatelink_file_core_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.file.core.windows.net'
  properties: {}
}

resource Pike_Internal 'Microsoft.Network/dnsForwardingRulesets@2025-10-01-preview' = {
  location: 'eastus'
  name: 'Pike-Internal'
  properties: {
    dnsResolverOutboundEndpoints: [
      {
        id: dns_private_resolver_dns_core_oe.id
      }
    ]
  }
}

resource Pike_Internal_pike_com 'Microsoft.Network/dnsForwardingRulesets/forwardingRules@2025-10-01-preview' = {
  parent: Pike_Internal
  name: 'pike-com'
  properties: {
    domainName: 'pike.com.'
    forwardingRuleState: 'Enabled'
    targetDnsServers: [
      {
        ipAddress: '10.240.252.4'
        port: 53
      }
      {
        ipAddress: '10.240.252.5'
        port: 53
      }
      {
        ipAddress: '10.50.10.10'
        port: 53
      }
    ]
  }
}

resource Pike_Internal_pikedmz_local 'Microsoft.Network/dnsForwardingRulesets/forwardingRules@2025-10-01-preview' = {
  parent: Pike_Internal
  name: 'pikedmz-local'
  properties: {
    domainName: 'pikedmz.local.'
    forwardingRuleState: 'Enabled'
    targetDnsServers: [
      {
        ipAddress: '10.240.252.4'
        port: 53
      }
      {
        ipAddress: '10.240.252.5'
        port: 53
      }
      {
        ipAddress: '10.50.10.10'
        port: 53
      }
    ]
  }
}

resource Pike_Internal_powerllc_com 'Microsoft.Network/dnsForwardingRulesets/forwardingRules@2025-10-01-preview' = {
  parent: Pike_Internal
  name: 'powerllc-com'
  properties: {
    domainName: 'powerllc.com.'
    forwardingRuleState: 'Enabled'
    targetDnsServers: [
      {
        ipAddress: '10.240.252.4'
        port: 53
      }
      {
        ipAddress: '10.240.252.5'
        port: 53
      }
      {
        ipAddress: '10.50.10.10'
        port: 53
      }
    ]
  }
}

resource Pike_Internal_vnet_hub_link 'Microsoft.Network/dnsForwardingRulesets/virtualNetworkLinks@2025-10-01-preview' = {
  parent: Pike_Internal
  name: 'vnet-hub-link'
  properties: {
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource Pike_Internal_vnet_it_infrastructure_link 'Microsoft.Network/dnsForwardingRulesets/virtualNetworkLinks@2025-10-01-preview' = {
  parent: Pike_Internal
  name: 'vnet-it-infrastructure-link'
  properties: {
    virtualNetwork: {
      id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure'
      resourceGroup: 'rg-infrastructure-shared'
    }
  }
}

resource Pike_Internal_vnet_offshore_avd_link 'Microsoft.Network/dnsForwardingRulesets/virtualNetworkLinks@2025-10-01-preview' = {
  parent: Pike_Internal
  name: 'vnet-offshore-avd-link'
  properties: {
    virtualNetwork: {
      id: '/subscriptions/f504c438-d687-4ff1-9477-20f902726e3a/resourceGroups/rg-offshore-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-offshore-avd'
      resourceGroup: 'rg-offshore-avd-infrastructure'
    }
  }
}

resource dns_private_resolver_dns_private_resolver_ie 'Microsoft.Network/dnsResolvers/inboundEndpoints@2025-10-01-preview' = {
  parent: dns_private_resolver
  location: 'eastus'
  name: 'dns-private-resolver-ie'
  properties: {
    ipConfigurations: [
      {
        privateIpAddress: '10.40.6.36'
        privateIpAllocationMethod: 'Dynamic'
        subnet: {
          id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DNSResolver'
          resourceGroup: 'Pike-Network-Group'
        }
      }
    ]
  }
}

resource dns_private_resolver_dns_core_oe 'Microsoft.Network/dnsResolvers/outboundEndpoints@2025-10-01-preview' = {
  parent: dns_private_resolver
  location: 'eastus'
  name: 'dns-core-oe'
  properties: {
    subnet: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/pike-network-group/providers/Microsoft.Network/virtualNetworks/Pike-Network/subnets/DNSResolverOutbound'
      resourceGroup: 'pike-network-group'
    }
  }
}

resource privatelink_database_windows_net_edw_sql_sl_dev 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_database_windows_net
  name: 'edw-sql-sl-dev'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.32.14'
      }
    ]
    metadata: {
      creator: 'created by private endpoint edw-sql-sl-dev-pe with resource guid 071beb9c-ef6f-49e3-b80b-b3d76b8d9a46'
    }
    ttl: 10
  }
}

resource privatelink_database_windows_net_edw_sql_sl_prod 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_database_windows_net
  name: 'edw-sql-sl-prod'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.42.13'
      }
    ]
    metadata: {
      creator: 'created by private endpoint edw-sql-sl-prod-pe with resource guid 9876a4f7-519d-436e-bdf7-774e139a2f70'
    }
    ttl: 10
  }
}

resource privatelink_database_windows_net_edw_sql_sl_uat 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_database_windows_net
  name: 'edw-sql-sl-uat'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.41.69'
      }
    ]
    metadata: {
      creator: 'created by private endpoint edw-sql-sl-uat-pe with resource guid cd7490a5-41af-402e-a9a6-4bc1cf087c8f'
    }
    ttl: 10
  }
}

resource privatelink_database_windows_net_sql_pike_crew_audit_dev 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_database_windows_net
  name: 'sql-pike-crew-audit-dev'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.51.4'
      }
    ]
    metadata: {
      creator: 'created by private endpoint sql-pike-crew-audit-dev-pe with resource guid b84238b8-fd8a-4d64-a04e-e378135f3ce0'
    }
    ttl: 10
  }
}

resource privatelink_database_windows_net_sql_pike_crew_audit_prod 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_database_windows_net
  name: 'sql-pike-crew-audit-prod'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.54.4'
      }
    ]
    metadata: {
      creator: 'created by private endpoint sql-pike-crew-audit-prod-pe with resource guid d2f5d1b5-6a27-4b4f-a384-808c78100a69'
    }
    ttl: 10
  }
}

resource privatelink_database_windows_net_sql_pike_crew_audit_qa 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_database_windows_net
  name: 'sql-pike-crew-audit-qa'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.52.4'
      }
    ]
    metadata: {
      creator: 'created by private endpoint sql-pike-crew-audit-qa-pe with resource guid 78bf16c3-f5e6-4032-8d39-942ab98760ad'
    }
    ttl: 10
  }
}

resource privatelink_database_windows_net_sql_pike_crew_audit_uat 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_database_windows_net
  name: 'sql-pike-crew-audit-uat'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.53.4'
      }
    ]
    metadata: {
      creator: 'created by private endpoint sql-pike-crew-audit-uat-pe with resource guid b2a203b2-7985-4858-a891-10b77bec38d7'
    }
    ttl: 10
  }
}

resource privatelink_database_windows_net_sql_pikeedwserverprod 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_database_windows_net
  name: 'sql-pikeedwserverprod'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.0.4'
      }
    ]
    ttl: 10
  }
}

resource privatelink_dev_azuresynapse_net_pikeedwqasynapse_ws 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_dev_azuresynapse_net
  name: 'pikeedwqasynapse-ws'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.35.5'
      }
    ]
    ttl: 600
  }
}

resource privatelink_dev_azuresynapse_net_syn_ws_edw_prod_eastus_001 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_dev_azuresynapse_net
  name: 'syn-ws-edw-prod-eastus-001'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.42.8'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_dev_azuresynapse_net_syn_ws_edw_uat_eastus_001 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_dev_azuresynapse_net
  name: 'syn-ws-edw-uat-eastus-001'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.0.40.8'
      }
    ]
    ttl: 3600
  }
}

resource privatelink_file_core_windows_net_engavdb4910eb4 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'engavdb4910eb4'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.40.28.8'
      }
    ]
    metadata: {
      creator: 'created by private endpoint eng-avd-files with resource guid 7290ec1f-cf66-4296-9d72-f97e6f1252b6'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_offshoreavdwh4rkvwmbb42c 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'offshoreavdwh4rkvwmbb42c'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.100.252'
      }
    ]
    metadata: {
      creator: 'created by private endpoint offshoreavdwh4rkvwmbb42c-privateendpoint with resource guid afbc3638-5d95-41c4-9638-6769f6522cb7'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_saalithyaavdcentralindia 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'saalithyaavdcentralindia'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.109.252'
      }
    ]
    metadata: {
      creator: 'created by private endpoint saalithyaavdcentralindia-privateendpoint with resource guid 4efece60-380b-4333-a4de-87c1dcc523a2'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_saboomiavdeastuscp675vpf 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'saboomiavdeastuscp675vpf'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.113.252'
      }
    ]
    metadata: {
      creator: 'created by private endpoint saboomiavdeastuscp675vpf-privateendpoint with resource guid 0fd40c81-752b-4ced-a632-a40466225a26'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_saengfpsb4167fb9c1cf4c36 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'saengfpsb4167fb9c1cf4c36'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.210.4'
      }
    ]
    metadata: {
      creator: 'created by private endpoint saengfpsb4167fb9c1cf4c36-file-pe with resource guid 8dce685a-c34f-457c-92d5-184eae3b8ba7'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_safplavdeastusvvf2gbth2h 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'safplavdeastusvvf2gbth2h'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.112.252'
      }
    ]
    metadata: {
      creator: 'created by private endpoint safplavdeastusvvf2gbth2h-privateendpoint with resource guid 88f0d3c5-fb03-4b97-8f55-f79c2a3119e1'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_sahexawareavdcentralindi 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'sahexawareavdcentralindi'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.105.252'
      }
    ]
    metadata: {
      creator: 'created by private endpoint sahexawareavdcentralindi-privateendpoint with resource guid c8dc731e-4742-47a8-9afc-25a5d615571a'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_sahexawareavdeastusjib7s 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'sahexawareavdeastusjib7s'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.104.252'
      }
    ]
    metadata: {
      creator: 'created by private endpoint sahexawareavdeastusjib7s-privateendpoint with resource guid ffceafa3-aba6-40d7-aaac-add38304fcfa'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_saitfilesharesf613afb63e 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'saitfilesharesf613afb63e'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.0.38'
      }
    ]
    metadata: {
      creator: 'created by private endpoint saitfilesharesf613afb63e-pe with resource guid fcec0a00-3f49-436a-90e0-c4ae490f4839'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_saltiadavdcentralindiauh 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'saltiadavdcentralindiauh'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.111.252'
      }
    ]
    metadata: {
      creator: 'created by private endpoint saltiadavdcentralindiauh-privateendpoint with resource guid 9a1bd004-ee6a-43d9-8a05-f923dce0fc79'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_saltiavdcentralindiau5ug 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'saltiavdcentralindiau5ug'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.107.252'
      }
    ]
    metadata: {
      creator: 'created by private endpoint saltiavdcentralindiau5ug-privateendpoint with resource guid 4bcb3745-b11a-40f1-926a-2b5c41a48ac1'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_saltiavdeastustcajam7g52 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'saltiavdeastustcajam7g52'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.106.252'
      }
    ]
    metadata: {
      creator: 'created by private endpoint saltiavdeastustcajam7g52-privateendpoint with resource guid c2777cf6-236a-4924-a7e7-537d3a8b91ef'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_saoffshoreavdcentralindi 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'saoffshoreavdcentralindi'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.110.252'
      }
    ]
    metadata: {
      creator: 'created by private endpoint saoffshoreavdcentralindi-privateendpoint with resource guid 4163e719-d4f8-480a-8b11-b764f949619b'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_saofsavdeastusa5b3ej5kt7 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'saofsavdeastusa5b3ej5kt7'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.120.252'
      }
    ]
    metadata: {
      creator: 'created by private endpoint saofsavdeastusa5b3ej5kt7-privateendpoint with resource guid bacae888-0ac6-4739-a3a1-4a7d8ebe50fd'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_sapikeelecfiles4c4e73515 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'sapikeelecfiles4c4e73515'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.201.4'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-sapikeelecfiles4c4e73515 with resource guid 20b73b3f-851b-49b7-aeb2-e53361542630'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_sapikeengfiles0737ae46d0 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'sapikeengfiles0737ae46d0'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.210.6'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-sapikeengfiles0737ae46d0 with resource guid 9fd15d98-4ea6-41c1-8561-f2efd4762cb7'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_sapikeengfiles1041735b9a 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'sapikeengfiles1041735b9a'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.209.4'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-sapikeengfiles1041735b9a with resource guid 35d26c1e-1873-4a10-9e24-9bcd8280a37b'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_sapikeengfiles2cc436cd22 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'sapikeengfiles2cc436cd22'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.209.5'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-sapikeengfiles2cc436cd22 with resource guid 2b1bac3b-551e-49de-8d00-af104529a7f8'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_sapikeengfilesd02d9608bc 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'sapikeengfilesd02d9608bc'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.210.5'
      }
    ]
    metadata: {
      creator: 'created by private endpoint sapikeengfilesd02d9608bc-pe with resource guid 3882114f-dda4-40f2-ac88-8faff457bb96'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_sapikeentfiles09ae2da590 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'sapikeentfiles09ae2da590'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.204.4'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-sapikeentfiles09ae2da590 with resource guid d0dfad0d-dc7b-47cf-bb27-4640c6a82d48'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_sapiketelecomfiles9f9918 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'sapiketelecomfiles9f9918'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.202.4'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-sapiketelecomfiles9f9918 with resource guid 527dc647-6cfb-4e59-9dfc-c9a723f7ca7e'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_sapowercontractingb38412 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'sapowercontractingb38412'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.203.4'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-sapowercontractingb38412 with resource guid 2e8f20c1-4bde-4398-94e7-98d0661a3cf0'
    }
    ttl: 10
  }
}

resource privatelink_file_core_windows_net_savigilantavdeastusftblc 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  name: 'savigilantavdeastusftblc'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.108.252'
      }
    ]
    metadata: {
      creator: 'created by private endpoint savigilantavdeastusftblc-privateendpoint with resource guid 28cdfc49-2f88-4873-b32c-ad9c1c699981'
    }
    ttl: 10
  }
}

resource privatelink_azurewebsites_net_hub 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_azurewebsites_net
  location: 'global'
  name: 'hub'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource privatelink_azurewebsites_net_privatelink_azurewebsites_net_pike_network 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_azurewebsites_net
  location: 'global'
  name: 'privatelink.azurewebsites.net-pike-network'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network'
      resourceGroup: 'Pike-Network-Group'
    }
  }
}

resource privatelink_database_windows_net_privatelink_database_windows_net_pike_network 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_database_windows_net
  location: 'global'
  name: 'privatelink.database.windows.net-pike-network'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network'
      resourceGroup: 'Pike-Network-Group'
    }
  }
}

resource privatelink_database_windows_net_sharedservices 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_database_windows_net
  location: 'global'
  name: 'sharedservices'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource privatelink_dev_azuresynapse_net_10_40_8_pike 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_dev_azuresynapse_net
  location: 'global'
  name: '10.40.8-pike'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network'
      resourceGroup: 'Pike-Network-Group'
    }
  }
}

resource privatelink_dev_azuresynapse_net_dve5upigiap7c 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_dev_azuresynapse_net
  location: 'global'
  name: 'dve5upigiap7c'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.Network/virtualNetworks/vNet-DevTest-EDW'
      resourceGroup: 'vNet-DevTest-EDW'
    }
  }
}

resource privatelink_dev_azuresynapse_net_hub 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_dev_azuresynapse_net
  location: 'global'
  name: 'hub'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource privatelink_file_core_windows_net_hub 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  location: 'global'
  name: 'hub'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'Default'
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource privatelink_file_core_windows_net_it_infra 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  location: 'global'
  name: 'it-infra'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure'
      resourceGroup: 'rg-infrastructure-shared'
    }
  }
}

resource privatelink_file_core_windows_net_privatelink_files_dns_link 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_file_core_windows_net
  location: 'global'
  name: 'privatelink-files-dns-link'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network'
      resourceGroup: 'Pike-Network-Group'
    }
  }
}

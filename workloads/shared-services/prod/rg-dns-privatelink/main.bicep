// workloads/shared-services/prod/rg-dns-privatelink/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-dns-privatelink' (dd3b0df5-64b5-4957-91d9-460799751de0), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (11 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   11  dns-soa: SOA record is created automatically with the zone

resource eastus_azurecontainerapps_io 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'eastus.azurecontainerapps.io'
  properties: {}
}

resource privatelink_afs_azure_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.afs.azure.net'
  properties: {}
}

resource privatelink_cognitiveservices_azure_com 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.cognitiveservices.azure.com'
  properties: {}
}

resource privatelink_eastus_azurecontainerapps_io 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.eastus.azurecontainerapps.io'
  properties: {}
}

resource privatelink_eastus2_azurecontainerapps_io 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.eastus2.azurecontainerapps.io'
  properties: {}
}

resource privatelink_openai_azure_com 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.openai.azure.com'
  properties: {}
}

resource privatelink_postgres_database_azure_com 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.postgres.database.azure.com'
  properties: {}
}

resource privatelink_prod_migration_windowsazure_com 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.prod.migration.windowsazure.com'
  properties: {}
}

resource privatelink_search_windows_net 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.search.windows.net'
  properties: {}
}

resource privatelink_services_ai_azure_com 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.services.ai.azure.com'
  properties: {}
}

resource privatelink_siterecovery_windowsazure_com 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  location: 'global'
  name: 'privatelink.siterecovery.windowsazure.com'
  properties: {}
}

resource eastus_azurecontainerapps_io_politegrass_e825cb16 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: eastus_azurecontainerapps_io
  name: '*.politegrass-e825cb16'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.57.5'
      }
    ]
    ttl: 10
  }
}

resource eastus_azurecontainerapps_io_proudbay_4424a6c7 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: eastus_azurecontainerapps_io
  name: '*.proudbay-4424a6c7'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.59.5'
      }
    ]
    ttl: 60
  }
}

resource privatelink_afs_azure_net_afs_electricmanagement_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-electricmanagement.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.201.24'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-afs-electric with resource guid 6b014ac3-8e84-4c1c-b05a-8150c86c8f2f'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_electricmonitoring_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-electricmonitoring.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.201.27'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-afs-electric with resource guid 6b014ac3-8e84-4c1c-b05a-8150c86c8f2f'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_electricsyncp_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-electricsyncp.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.201.25'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-afs-electric with resource guid 6b014ac3-8e84-4c1c-b05a-8150c86c8f2f'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_electricsyncs_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-electricsyncs.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.201.26'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-afs-electric with resource guid 6b014ac3-8e84-4c1c-b05a-8150c86c8f2f'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_engineeringmanagement_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-engineeringmanagement.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.210.24'
      }
    ]
    metadata: {
      creator: 'created by private endpoint afs-engineering-pe with resource guid a78b88ed-ef47-4611-9eae-73f458136e83'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_engineeringmonitoring_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-engineeringmonitoring.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.210.27'
      }
    ]
    metadata: {
      creator: 'created by private endpoint afs-engineering-pe with resource guid a78b88ed-ef47-4611-9eae-73f458136e83'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_engineeringsyncp_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-engineeringsyncp.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.210.25'
      }
    ]
    metadata: {
      creator: 'created by private endpoint afs-engineering-pe with resource guid a78b88ed-ef47-4611-9eae-73f458136e83'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_engineeringsyncs_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-engineeringsyncs.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.210.26'
      }
    ]
    metadata: {
      creator: 'created by private endpoint afs-engineering-pe with resource guid a78b88ed-ef47-4611-9eae-73f458136e83'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_enterprisesmanagement_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-enterprisesmanagement.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.204.20'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-afs-enterprises with resource guid 640b8d95-4663-434a-b738-68c6b0bca0f6'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_enterprisesmonitoring_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-enterprisesmonitoring.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.204.23'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-afs-enterprises with resource guid 640b8d95-4663-434a-b738-68c6b0bca0f6'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_enterprisessyncp_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-enterprisessyncp.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.204.21'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-afs-enterprises with resource guid 640b8d95-4663-434a-b738-68c6b0bca0f6'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_enterprisessyncs_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-enterprisessyncs.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.204.22'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-afs-enterprises with resource guid 640b8d95-4663-434a-b738-68c6b0bca0f6'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_fps_filesharesmanagement_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-fps-filesharesmanagement.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.210.20'
      }
    ]
    metadata: {
      creator: 'created by private endpoint afs-fps-fileshares-pe with resource guid 4f3d01c9-5a1a-4741-8a68-46c76daeeb27'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_fps_filesharesmonitoring_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-fps-filesharesmonitoring.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.210.23'
      }
    ]
    metadata: {
      creator: 'created by private endpoint afs-fps-fileshares-pe with resource guid 4f3d01c9-5a1a-4741-8a68-46c76daeeb27'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_fps_filesharessyncp_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-fps-filesharessyncp.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.210.21'
      }
    ]
    metadata: {
      creator: 'created by private endpoint afs-fps-fileshares-pe with resource guid 4f3d01c9-5a1a-4741-8a68-46c76daeeb27'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_fps_filesharessyncs_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-fps-filesharessyncs.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.210.22'
      }
    ]
    metadata: {
      creator: 'created by private endpoint afs-fps-fileshares-pe with resource guid 4f3d01c9-5a1a-4741-8a68-46c76daeeb27'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_it_filesharesmanagement_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-it-filesharesmanagement.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.0.8'
      }
    ]
    metadata: {
      creator: 'created by private endpoint afs-it-fileshares-pe with resource guid 42a1aa53-cae4-4168-9740-3f3c640c6314'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_it_filesharesmonitoring_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-it-filesharesmonitoring.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.0.12'
      }
    ]
    metadata: {
      creator: 'created by private endpoint afs-it-fileshares-pe with resource guid 42a1aa53-cae4-4168-9740-3f3c640c6314'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_it_filesharessyncp_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-it-filesharessyncp.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.0.10'
      }
    ]
    metadata: {
      creator: 'created by private endpoint afs-it-fileshares-pe with resource guid 42a1aa53-cae4-4168-9740-3f3c640c6314'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_it_filesharessyncs_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-it-filesharessyncs.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.0.11'
      }
    ]
    metadata: {
      creator: 'created by private endpoint afs-it-fileshares-pe with resource guid 42a1aa53-cae4-4168-9740-3f3c640c6314'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_powercontractingmanagement_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-powercontractingmanagement.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.203.20'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-afs-powercontracting with resource guid cf9b40af-3c8d-44db-94aa-b6566cd85963'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_powercontractingmonitoring_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-powercontractingmonitoring.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.203.23'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-afs-powercontracting with resource guid cf9b40af-3c8d-44db-94aa-b6566cd85963'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_powercontractingsyncp_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-powercontractingsyncp.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.203.21'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-afs-powercontracting with resource guid cf9b40af-3c8d-44db-94aa-b6566cd85963'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_powercontractingsyncs_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-powercontractingsyncs.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.203.22'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-afs-powercontracting with resource guid cf9b40af-3c8d-44db-94aa-b6566cd85963'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_telecommanagement_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-telecommanagement.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.202.20'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-afs-telecom with resource guid 2935de56-753c-4eeb-b59d-9fc8053b9ddc'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_telecommonitoring_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-telecommonitoring.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.202.23'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-afs-telecom with resource guid 2935de56-753c-4eeb-b59d-9fc8053b9ddc'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_telecomsyncp_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-telecomsyncp.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.202.21'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-afs-telecom with resource guid 2935de56-753c-4eeb-b59d-9fc8053b9ddc'
    }
    ttl: 10
  }
}

resource privatelink_afs_azure_net_afs_telecomsyncs_eastus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_afs_azure_net
  name: 'afs-telecomsyncs.eastus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.202.22'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-afs-telecom with resource guid 2935de56-753c-4eeb-b59d-9fc8053b9ddc'
    }
    ttl: 10
  }
}

resource privatelink_eastus2_azurecontainerapps_io_ashypebble_e1e5acb9 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_eastus2_azurecontainerapps_io
  name: 'ashypebble-e1e5acb9'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.30.52'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-cae-rmt-prod with resource guid cc29c3a0-9c30-4718-a4ca-0e364e322fd5'
    }
    ttl: 10
  }
}

resource privatelink_eastus2_azurecontainerapps_io_braveforest_941f7199 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_eastus2_azurecontainerapps_io
  name: 'braveforest-941f7199'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.31.116'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-cae-fileauto-dev with resource guid b17ad14c-fc1a-4007-9a08-9a0446433f47'
    }
    ttl: 10
  }
}

resource privatelink_eastus2_azurecontainerapps_io_delightfulbeach_9b928a52 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_eastus2_azurecontainerapps_io
  name: 'delightfulbeach-9b928a52'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.61.4'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pike-jha-assistant-cae-pe-prod with resource guid a8a4c485-bbf2-41d9-896b-9bdd4815e28b'
    }
    ttl: 10
  }
}

resource privatelink_eastus2_azurecontainerapps_io_jollyocean_875c5386 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_eastus2_azurecontainerapps_io
  name: 'jollyocean-875c5386'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.30.116'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-cae-rmt-dev with resource guid e449f7c3-e782-4ee0-9885-5e40ccf2b921'
    }
    ttl: 10
  }
}

resource privatelink_eastus2_azurecontainerapps_io_nicemeadow_fe24b14a 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_eastus2_azurecontainerapps_io
  name: 'nicemeadow-fe24b14a'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.31.164'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-cae-fileauto-qa with resource guid 137f6c7f-de97-43a7-aa1d-4330f20ee35f'
    }
    ttl: 10
  }
}

resource privatelink_eastus2_azurecontainerapps_io_thankfulcoast_27a1199e 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_eastus2_azurecontainerapps_io
  name: 'thankfulcoast-27a1199e'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.31.228'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-cae-fileauto-uat with resource guid ac8d4e12-8d41-4231-8319-0ba56c52ee9a'
    }
    ttl: 10
  }
}

resource privatelink_eastus2_azurecontainerapps_io_victoriouswater_3a5d3ed5 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_eastus2_azurecontainerapps_io
  name: 'victoriouswater-3a5d3ed5'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.31.36'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-cae-fileauto-prod with resource guid 1dd6025e-f22e-4c8c-9189-5214f868b7ab'
    }
    ttl: 10
  }
}

resource privatelink_openai_azure_com_ai_talos 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_openai_azure_com
  name: 'ai-talos'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.54.5'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pe-ai-talos with resource guid 9bfddc95-5595-474c-ba28-fdb686c347be'
    }
    ttl: 10
  }
}

resource privatelink_openai_azure_com_dotkonnekt_pike_openai_dev 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_openai_azure_com
  name: 'dotkonnekt-pike-openai-dev'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.57.4'
      }
    ]
    metadata: {
      creator: 'created by private endpoint dotkonnekt-pike-openai-pe-dev with resource guid 3081b96a-21b1-4e66-9dff-f6993341df89'
    }
    ttl: 10
  }
}

resource privatelink_openai_azure_com_dotkonnekt_pike_openai_uat 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_openai_azure_com
  name: 'dotkonnekt-pike-openai-uat'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.59.4'
      }
    ]
    metadata: {
      creator: 'created by private endpoint dotkonnekt-pike-openai-pe-uat with resource guid 9e607645-db14-4b1c-8e41-806a1b4fdb18'
    }
    ttl: 10
  }
}

resource privatelink_openai_azure_com_pike_jha_assistant_openai_prod 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_openai_azure_com
  name: 'pike-jha-assistant-openai-prod'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.61.5'
      }
    ]
    metadata: {
      creator: 'created by private endpoint pike-jha-assistant-openai-pe-prod with resource guid bd1bf1f0-0b4f-447b-919d-e7c971c29b46'
    }
    ttl: 10
  }
}

resource privatelink_postgres_database_azure_com_ae16953c1620 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_postgres_database_azure_com
  name: 'ae16953c1620'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.30.100'
      }
    ]
    ttl: 30
  }
}

resource privatelink_postgres_database_azure_com_b43fd6705213 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_postgres_database_azure_com
  name: 'b43fd6705213'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.56.133'
      }
    ]
    ttl: 30
  }
}

resource privatelink_postgres_database_azure_com_d3ddd818f388 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_postgres_database_azure_com
  name: 'd3ddd818f388'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.30.37'
      }
    ]
    ttl: 30
  }
}

resource privatelink_postgres_database_azure_com_d3f2e6a81128 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_postgres_database_azure_com
  name: 'd3f2e6a81128'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.58.132'
      }
    ]
    ttl: 30
  }
}

resource privatelink_postgres_database_azure_com_db34b4cad170 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_postgres_database_azure_com
  name: 'db34b4cad170'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.60.133'
      }
    ]
    ttl: 30
  }
}

resource privatelink_prod_migration_windowsazure_com_5a418ff8_1b03_44af_919e_58e34daf73b5_isv_wus2_hub 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_prod_migration_windowsazure_com
  name: '5a418ff8-1b03-44af-919e-58e34daf73b5-isv.wus2.hub'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.253.4'
      }
    ]
    metadata: {
      creator: 'created by private endpoint proj-lift-and-shift1424pe with resource guid b9e565be-a2ac-45aa-8de0-f03999b242a5'
    }
    ttl: 10
  }
}

resource privatelink_prod_migration_windowsazure_com_72da75ad_8dd3_4c33_aeda_c0d7e1536dde_agent_wus2_disc 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_prod_migration_windowsazure_com
  name: '72da75ad-8dd3-4c33-aeda-c0d7e1536dde-agent.wus2.disc'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.253.13'
      }
    ]
    metadata: {
      creator: 'created by private endpoint proj-lift-and-1346masters1178pe with resource guid 26139c17-1468-4cc0-ae0c-fbf56a8c5aad'
    }
    ttl: 10
  }
}

resource privatelink_prod_migration_windowsazure_com_829605506bcf40f9be19cabd98ebc2a7_agent_wus2_asm 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_prod_migration_windowsazure_com
  name: '829605506bcf40f9be19cabd98ebc2a7-agent.wus2.asm'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.253.6'
      }
    ]
    metadata: {
      creator: 'created by private endpoint mig-vmware6156project6926pe with resource guid 7369b14a-387d-451b-8f5c-2efbb9877b7e'
    }
    ttl: 10
  }
}

resource privatelink_siterecovery_windowsazure_com_3001397822520838859_asr_pod01_id1_wus2 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_siterecovery_windowsazure_com
  name: '3001397822520838859-asr-pod01-id1.wus2'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.253.10'
      }
    ]
    metadata: {
      creator: 'created by private endpoint mig-vmware6156vault1992pe with resource guid c3dbd3af-309b-4d81-8732-cb83995b3bd7'
    }
    ttl: 10
  }
}

resource privatelink_siterecovery_windowsazure_com_3001397822520838859_asr_pod01_prot2_eus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_siterecovery_windowsazure_com
  name: '3001397822520838859-asr-pod01-prot2.eus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.253.16'
      }
    ]
    metadata: {
      creator: 'created by private endpoint mig-vmware6156vault1992pe with resource guid c3dbd3af-309b-4d81-8732-cb83995b3bd7'
    }
    ttl: 10
  }
}

resource privatelink_siterecovery_windowsazure_com_3001397822520838859_asr_pod01_prot2_wus2 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_siterecovery_windowsazure_com
  name: '3001397822520838859-asr-pod01-prot2.wus2'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.253.9'
      }
    ]
    metadata: {
      creator: 'created by private endpoint mig-vmware6156vault1992pe with resource guid c3dbd3af-309b-4d81-8732-cb83995b3bd7'
    }
    ttl: 10
  }
}

resource privatelink_siterecovery_windowsazure_com_3001397822520838859_asr_pod01_rcm1_eus 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_siterecovery_windowsazure_com
  name: '3001397822520838859-asr-pod01-rcm1.eus'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.253.15'
      }
    ]
    metadata: {
      creator: 'created by private endpoint mig-vmware6156vault1992pe with resource guid c3dbd3af-309b-4d81-8732-cb83995b3bd7'
    }
    ttl: 10
  }
}

resource privatelink_siterecovery_windowsazure_com_3001397822520838859_asr_pod01_rcm1_wus2 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_siterecovery_windowsazure_com
  name: '3001397822520838859-asr-pod01-rcm1.wus2'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.253.11'
      }
    ]
    metadata: {
      creator: 'created by private endpoint mig-vmware6156vault1992pe with resource guid c3dbd3af-309b-4d81-8732-cb83995b3bd7'
    }
    ttl: 10
  }
}

resource privatelink_siterecovery_windowsazure_com_3001397822520838859_asr_pod01_srs1_wus2 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_siterecovery_windowsazure_com
  name: '3001397822520838859-asr-pod01-srs1.wus2'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.253.12'
      }
    ]
    metadata: {
      creator: 'created by private endpoint mig-vmware6156vault1992pe with resource guid c3dbd3af-309b-4d81-8732-cb83995b3bd7'
    }
    ttl: 10
  }
}

resource privatelink_siterecovery_windowsazure_com_3001397822520838859_asr_pod01_tel1_wus2 'Microsoft.Network/privateDnsZones/A@2024-06-01' = {
  parent: privatelink_siterecovery_windowsazure_com
  name: '3001397822520838859-asr-pod01-tel1.wus2'
  properties: {
    aRecords: [
      {
        ipv4Address: '10.240.253.8'
      }
    ]
    metadata: {
      creator: 'created by private endpoint mig-vmware6156vault1992pe with resource guid c3dbd3af-309b-4d81-8732-cb83995b3bd7'
    }
    ttl: 10
  }
}

resource eastus_azurecontainerapps_io_eastus_azurecontainerapps_io 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: eastus_azurecontainerapps_io
  location: 'global'
  name: 'eastus.azurecontainerapps.io'
  properties: {
    registrationEnabled: false
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource privatelink_afs_azure_net_afs_azure_net_hub 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_afs_azure_net
  location: 'global'
  name: 'afs-azure-net-hub'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'NxDomainRedirect'
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource privatelink_afs_azure_net_afs_azure_net_pike_network 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_afs_azure_net
  location: 'global'
  name: 'afs-azure-net-pike-network'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'NxDomainRedirect'
    virtualNetwork: {
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network'
      resourceGroup: 'Pike-Network-Group'
    }
  }
}

resource privatelink_cognitiveservices_azure_com_privatelink_cognitiveservices_azure_com_link 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_cognitiveservices_azure_com
  location: 'global'
  name: 'privatelink.cognitiveservices.azure.com-link'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'NxDomainRedirect'
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource privatelink_eastus_azurecontainerapps_io_privatelink_eastus_azurecontainerapps_io 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_eastus_azurecontainerapps_io
  location: 'global'
  name: 'privatelink.eastus.azurecontainerapps.io'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'NxDomainRedirect'
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource privatelink_eastus2_azurecontainerapps_io_hub 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_eastus2_azurecontainerapps_io
  location: 'global'
  name: 'hub'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'NxDomainRedirect'
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource privatelink_openai_azure_com_privatelink_openai_azure_com_link 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_openai_azure_com
  location: 'global'
  name: 'privatelink.openai.azure.com-link'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'NxDomainRedirect'
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource privatelink_postgres_database_azure_com_privatelink_postgres_database_azure_com_hub 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_postgres_database_azure_com
  location: 'global'
  name: 'privatelink.postgres.database.azure.com-hub'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'NxDomainRedirect'
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource privatelink_prod_migration_windowsazure_com_vnet_hub 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_prod_migration_windowsazure_com
  location: 'global'
  name: 'vnet-hub'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'NxDomainRedirect'
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource privatelink_search_windows_net_hub_search 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_search_windows_net
  location: 'global'
  name: 'hub-search'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'NxDomainRedirect'
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource privatelink_services_ai_azure_com_privatelink_services_ai_azure_com_link 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_services_ai_azure_com
  location: 'global'
  name: 'privatelink.services.ai.azure.com-link'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'NxDomainRedirect'
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

resource privatelink_siterecovery_windowsazure_com_vnet_hub 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  parent: privatelink_siterecovery_windowsazure_com
  location: 'global'
  name: 'vnet-hub'
  properties: {
    registrationEnabled: false
    resolutionPolicy: 'NxDomainRedirect'
    virtualNetwork: {
      id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-hub-network/providers/Microsoft.Network/virtualNetworks/vnet-hub'
      resourceGroup: 'rg-hub-network'
    }
  }
}

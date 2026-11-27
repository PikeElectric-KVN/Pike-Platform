// workloads/shared-services/prod/rg-hub-network/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-hub-network' (dd3b0df5-64b5-4957-91d9-460799751de0), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (3); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   2  Microsoft.Network/expressRouteCircuits properties.authorizations
//   1  Microsoft.Network/publicIPPrefixes properties.natGateway
//
// Curated out of the export (110 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   110  inline-duplicate: also declared inline in its parent; the inline form is kept

resource er_flex_atl3 'Microsoft.Network/expressRouteCircuits@2025-07-01' = {
  location: 'eastus'
  name: 'er-flex-atl3'
  properties: {
    allowClassicOperations: false
    circuitProvisioningState: 'Enabled'
    enableDirectPortRateLimit: false
    globalReachEnabled: false
    peerings: [
      {
        id: resourceId('Microsoft.Network/expressRouteCircuits/peerings', 'er-flex-atl3', 'AzurePrivatePeering')
        name: 'AzurePrivatePeering'
        properties: {
          azureASN: 12076
          connections: []
          peerASN: 65201
          peeringType: 'AzurePrivatePeering'
          primaryAzurePort: 'EQIX-EXR01-ATL34-PRI-06172024'
          primaryPeerAddressPrefix: '192.168.40.8/30'
          secondaryAzurePort: 'EQIX-EXR02-ATL34-SEC-06172024'
          secondaryPeerAddressPrefix: '192.168.40.12/30'
          state: 'Enabled'
          vlanId: 951
        }
      }
    ]
    serviceKey: 'bc3cd27b-5518-4ef4-8f6e-9d84b23021df'
    serviceProviderProperties: {
      bandwidthInMbps: 1000
      peeringLocation: 'Atlanta'
      serviceProviderName: 'Equinix'
    }
    serviceProviderProvisioningState: 'Provisioned'
  }
  sku: {
    family: 'MeteredData'
    name: 'Standard_MeteredData'
    tier: 'Standard'
  }
}

resource er_flex_clt4 'Microsoft.Network/expressRouteCircuits@2025-07-01' = {
  location: 'eastus'
  name: 'er-flex-clt4'
  properties: {
    allowClassicOperations: false
    circuitProvisioningState: 'Enabled'
    enableDirectPortRateLimit: false
    globalReachEnabled: false
    peerings: [
      {
        id: resourceId('Microsoft.Network/expressRouteCircuits/peerings', 'er-flex-clt4', 'AzurePrivatePeering')
        name: 'AzurePrivatePeering'
        properties: {
          azureASN: 12076
          connections: []
          peerASN: 65101
          peeringType: 'AzurePrivatePeering'
          primaryAzurePort: 'EQIX-EXR07-ASH-PRI-10282022'
          primaryPeerAddressPrefix: '192.168.40.0/30'
          secondaryAzurePort: 'EQIX-EXR08-ASH-SEC-10282022'
          secondaryPeerAddressPrefix: '192.168.40.4/30'
          state: 'Enabled'
          vlanId: 950
        }
      }
    ]
    serviceKey: 'a7f9e992-dc43-49dd-aa67-59b4faf31bf8'
    serviceProviderProperties: {
      bandwidthInMbps: 1000
      peeringLocation: 'Washington DC'
      serviceProviderName: 'Equinix'
    }
    serviceProviderProvisioningState: 'Provisioned'
  }
  sku: {
    family: 'MeteredData'
    name: 'Standard_MeteredData'
    tier: 'Standard'
  }
}

resource pol_fw_hub 'Microsoft.Network/firewallPolicies@2025-07-01' = {
  location: 'eastus'
  name: 'pol-fw-hub'
  properties: {
    dnsSettings: {
      enableProxy: true
      servers: []
    }
    insights: {
      isEnabled: true
      logAnalyticsResources: {
        defaultWorkspaceId: {
          id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-monitoring/providers/Microsoft.OperationalInsights/workspaces/law-sharedservices'
          resourceGroup: 'rg-monitoring'
        }
        workspaces: []
      }
      retentionDays: 30
    }
    sku: {
      tier: 'Standard'
    }
    threatIntelMode: 'Alert'
  }
}

resource ipg_alithya_avd_hosts_subnets 'Microsoft.Network/ipGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ipg-alithya-avd-hosts-subnets'
  properties: {
    ipAddresses: [
      '10.240.109.0/24'
    ]
  }
}

resource ipg_dcs 'Microsoft.Network/ipGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ipg-dcs'
  properties: {
    ipAddresses: [
      '10.40.8.10'
      '10.50.10.10'
      '10.50.10.11'
    ]
  }
}

resource ipg_hexaware_avd_hosts_subnets 'Microsoft.Network/ipGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ipg-hexaware-avd-hosts-subnets'
  properties: {
    ipAddresses: [
      '10.240.104.0/25'
      '10.240.105.0/25'
      '10.240.111.0/25'
    ]
  }
}

resource ipg_infra_avd 'Microsoft.Network/ipGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ipg-infra-avd'
  properties: {
    ipAddresses: [
      '10.240.1.0/27'
    ]
  }
}

resource ipg_lti_ad_avd 'Microsoft.Network/ipGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ipg-lti-ad-avd'
  properties: {
    ipAddresses: [
      '10.240.111.0/24'
    ]
  }
}

resource ipg_lti_avd_hosts_subnets 'Microsoft.Network/ipGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ipg-lti-avd-hosts-subnets'
  properties: {
    ipAddresses: [
      '10.240.106.0/25'
      '10.240.107.0/25'
      '10.240.111.0/25'
    ]
  }
}

resource ipg_site_firewalls 'Microsoft.Network/ipGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ipg-site-firewalls'
  properties: {
    ipAddresses: [
      '12.79.177.218'
      '162.190.145.116'
      '166.145.177.246'
      '162.190.143.181'
      '155.166.42.40'
      '107.85.123.225'
      '162.190.145.155'
      '166.166.156.50'
      '166.149.126.55'
      '63.42.33.23'
      '107.85.123.165'
      '162.190.139.116'
      '162.190.139.117'
      '107.85.123.60'
      '166.166.164.114'
      '162.190.139.118'
      '162.190.145.156'
      '162.190.145.117'
      '162.190.145.118'
      '166.155.62.60'
      '162.190.139.186'
      '162.190.139.231'
      '162.190.139.185'
      '155.166.41.43'
      '166.168.127.202'
      '162.190.145.150'
      '162.190.139.115'
      '155.166.197.191'
      '63.46.85.174'
      '166.166.164.115'
      '162.190.145.152'
      '162.190.140.5'
      '166.247.10.156'
      '162.190.145.151'
      '162.190.145.119'
      '162.190.145.120'
      '166.166.170.73'
      '166.166.164.113'
      '162.190.143.179'
      '162.190.143.180'
      '63.47.71.159'
      '162.190.145.154'
      '63.46.83.159'
      '166.168.255.116'
      '162.190.139.119'
      '162.190.148.174'
      '166.166.164.116'
      '162.190.148.173'
      '166.168.217.116'
      '63.46.21.20'
      '162.190.145.152'
      '166.150.90.63'
      '166.166.157.68'
      '162.190.148.172'
      '162.190.148.169'
      '162.190.148.170'
      '63.46.59.54'
      '166.142.147.138'
      '162.190.148.171'
      '63.46.6.168'
      '63.41.210.247'
      '107.85.123.207'
      '32.142.228.162'
      '50.147.191.250'
      '96.92.16.193'
      '65.217.199.202'
      '71.78.196.150'
      '96.67.126.73'
      '75.112.8.162'
      '12.124.1.82'
      '71.174.98.222'
      '108.60.120.10'
      '4.49.28.154'
      '75.144.124.93'
      '99.39.173.77'
      '24.255.116.14'
      '66.57.134.226'
      '24.255.106.60'
      '4.34.18.82'
      '70.132.132.197'
      '173.212.14.149'
      '65.254.13.42'
      '173.207.201.77'
      '174.108.220.198'
      '71.41.63.234'
      '67.48.49.50'
      '198.0.94.205'
      '50.150.26.206'
      '12.79.177.218'
      '12.119.87.2'
      '104.9.43.181'
      '199.219.218.58'
      '12.76.1.42'
      '216.126.189.86'
      '50.150.159.154'
      '12.79.50.230'
      '66.57.161.50'
      '184.183.150.54'
      '97.68.245.118'
      '63.210.238.234'
      '4.4.174.250'
      '24.178.183.18'
      '96.84.240.105'
      '97.71.253.250'
      '12.245.108.234'
      '97.79.47.234'
      '104.8.217.41'
      '98.101.138.46'
      '104.184.146.249'
      '216.75.236.133'
      '96.85.90.185'
      '199.219.218.190'
      '4.39.145.66'
      '64.239.194.82'
      '99.175.155.157'
      '74.244.44.182'
      '50.79.219.117'
      '66.76.58.17'
      '67.207.122.174'
      '12.79.167.106'
      '70.61.212.242'
      '4.18.158.66'
      '71.25.51.113'
      '50.252.68.121'
      '50.244.65.173'
      '4.16.234.34'
      '12.79.33.74'
      '4.8.12.146'
      '12.86.241.122'
      '24.129.170.210'
      '63.215.172.202'
      '173.95.5.178'
      '45.3.194.230'
      '143.105.20.107'
      '153.66.88.71'
      '97.71.210.42'
      '131.148.119.62'
      '107.144.55.250'
      '96.92.2.185'
      '96.78.116.25'
      '4.59.152.46'
      '50.215.235.137'
      '64.154.99.214'
      '50.146.116.158'
      '108.60.125.6'
      '172.109.221.46'
      '50.252.74.109'
      '12.125.121.138'
      '99.8.146.233'
      '152.193.25.26'
      '24.216.38.10'
      '50.241.243.89'
      '12.76.35.114'
      '143.105.20.236'
      '45.3.217.214'
      '4.34.214.98'
      '70.63.73.50'
      '4.1.130.2'
      '23.31.188.57'
      '96.93.88.185'
      '216.105.176.2'
      '69.218.208.213'
      '50.84.140.194'
      '45.23.73.181'
      '66.76.58.96'
      '70.116.214.150'
      '208.65.50.154'
      '96.91.47.209'
      '108.214.241.157'
      '75.150.49.157'
      '24.214.24.206'
      '66.57.246.166'
      '96.79.135.141'
      '71.43.102.82'
      '107.144.98.170'
      '12.78.207.142'
      '45.3.248.130'
      '12.125.70.222'
      '4.8.253.150'
      '4.15.70.70'
      '50.144.113.66'
      '32.140.40.38'
      '50.240.3.21'
      '173.212.41.31'
      '165.166.102.6'
      '4.34.20.50'
      '4.15.141.38'
      '4.35.197.130'
      '4.71.38.58'
      '4.59.85.110'
      '64.154.144.234'
      '107.221.109.217'
      '4.43.249.42'
      '4.43.108.218'
      '4.43.187.154'
      '4.49.28.50'
      '4.43.187.158'
      '4.43.221.110'
      '4.71.208.10'
      '4.71.215.158'
      '12.79.52.118'
      '4.43.245.66'
      '67.30.142.194'
      '173.197.148.202'
      '12.77.211.94'
      '12.76.253.246'
      '4.1.121.34'
      '99.28.52.141'
      '50.146.29.242'
      '71.26.106.29'
      '4.71.38.202'
      '50.148.152.146'
      '165.166.206.70'
      '4.78.13.86'
      '150.253.64.6'
      '4.43.138.138'
      '174.70.75.126'
      '66.171.95.31'
      '67.79.231.34'
      '4.8.106.210'
      '70.115.28.226'
      '64.158.7.34'
      '23.126.17.161'
      '4.7.252.82'
      '144.129.189.218'
      '68.111.0.2'
      '98.123.200.242'
      '4.43.221.70'
      '4.34.132.218'
      '65.56.197.50'
      '4.8.106.146'
      '12.77.57.238'
      '4.43.221.106'
      '47.207.12.36'
      '4.8.160.50'
      '12.91.242.146'
      '12.125.94.66'
      '4.18.149.42'
      '12.78.189.54'
      '216.75.236.87'
      '207.144.93.186'
      '4.4.103.170'
      '12.91.242.114'
    ]
  }
}

resource pip_bastion_hub 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'pip-bastion-hub'
  properties: {
    ddosSettings: {
      protectionMode: 'VirtualNetworkInherited'
    }
    idleTimeoutInMinutes: 4
    ipAddress: '57.152.64.192'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  zones: [
    '2'
    '1'
    '3'
  ]
}

resource pip_fw_hub 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'pip-fw-hub'
  properties: {
    idleTimeoutInMinutes: 4
    ipAddress: '172.191.233.171'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource pip_vng_hub_expressroute 'Microsoft.Network/publicIPAddresses@2025-07-01' = {
  location: 'eastus'
  name: 'pip-vng-hub-expressroute'
  properties: {
    idleTimeoutInMinutes: 4
    ipAddress: '9.169.65.116'
    ipTags: []
    publicIPAddressVersion: 'IPv4'
    publicIPAllocationMethod: 'Static'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  zones: [
    '2'
    '1'
    '3'
  ]
}

resource rt_hub_gatewaysubnet 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'eastus'
  name: 'rt-hub-gatewaysubnet'
  properties: {
    disableBgpRoutePropagation: false
    routes: [
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'infra-avd-hosts')
        name: 'infra-avd-hosts'
        properties: {
          addressPrefix: '10.240.1.0/27'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'ofs-avd')
        name: 'ofs-avd'
        properties: {
          addressPrefix: '10.240.120.0/24'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'businessapps-prod-hosts')
        name: 'businessapps-prod-hosts'
        properties: {
          addressPrefix: '10.240.54.64/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'dotkonnekt-dev')
        name: 'dotkonnekt-dev'
        properties: {
          addressPrefix: '10.240.56.0/23'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'hex-cin')
        name: 'hex-cin'
        properties: {
          addressPrefix: '10.240.105.0/24'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'hex-eus')
        name: 'hex-eus'
        properties: {
          addressPrefix: '10.240.104.0/24'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'lti-cin')
        name: 'lti-cin'
        properties: {
          addressPrefix: '10.240.107.0/24'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'lti-eus')
        name: 'lti-eus'
        properties: {
          addressPrefix: '10.240.106.0/24'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'vnet-pub-websites')
        name: 'vnet-pub-websites'
        properties: {
          addressPrefix: '10.240.50.0/27'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'rpa-bot')
        name: 'rpa-bot'
        properties: {
          addressPrefix: '10.240.221.0/25'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'dotkonnekt-uat')
        name: 'dotkonnekt-uat'
        properties: {
          addressPrefix: '10.240.58.0/23'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'lti-ad-cin')
        name: 'lti-ad-cin'
        properties: {
          addressPrefix: '10.240.111.0/24'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'engineering-uat-func')
        name: 'engineering-uat-func'
        properties: {
          addressPrefix: '10.240.211.0/27'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'jha-assistant-prod')
        name: 'jha-assistant-prod'
        properties: {
          addressPrefix: '10.240.60.0/23'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'ctt-functions-prod')
        name: 'ctt-functions-prod'
        properties: {
          addressPrefix: '10.240.212.0/27'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'rmt')
        name: 'rmt'
        properties: {
          addressPrefix: '10.240.30.0/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'rmt-dev')
        name: 'rmt-dev'
        properties: {
          addressPrefix: '10.240.30.64/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rt-hub-gatewaysubnet',
          'udr-vnet-it-infrastructure-dev-snet-default'
        )
        name: 'udr-vnet-it-infrastructure-dev-snet-default'
        properties: {
          addressPrefix: '10.240.0.128/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'vnet-fleet-prod-eastus')
        name: 'vnet-fleet-prod-eastus'
        properties: {
          addressPrefix: '10.240.70.0/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'vnet-fleet-dev-eastus')
        name: 'vnet-fleet-dev-eastus'
        properties: {
          addressPrefix: '10.240.70.192/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'vnet-fleet-qa-eastus')
        name: 'vnet-fleet-qa-eastus'
        properties: {
          addressPrefix: '10.240.70.128/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'vnet-fleet-uat-eastus')
        name: 'vnet-fleet-uat-eastus'
        properties: {
          addressPrefix: '10.240.70.64/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'vnet-boomi-prod-eastus')
        name: 'vnet-boomi-prod-eastus'
        properties: {
          addressPrefix: '10.240.75.0/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'vnet-boomi-uat-eastus')
        name: 'vnet-boomi-uat-eastus'
        properties: {
          addressPrefix: '10.240.75.64/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'vnet-dynamics-eastus')
        name: 'vnet-dynamics-eastus'
        properties: {
          addressPrefix: '10.240.76.0/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'vnet-fpl-avd-eastus')
        name: 'vnet-fpl-avd-eastus'
        properties: {
          addressPrefix: '10.240.112.0/24'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'udr-vnet-identity-eus')
        name: 'udr-vnet-identity-eus'
        properties: {
          addressPrefix: '10.240.252.0/27'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'udr-vnet-itsec')
        name: 'udr-vnet-itsec'
        properties: {
          addressPrefix: '10.240.10.0/24'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'vnet-piketrack-dev')
        name: 'vnet-piketrack-dev'
        properties: {
          addressPrefix: '10.240.32.64/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'vnet-piketrack-qa')
        name: 'vnet-piketrack-qa'
        properties: {
          addressPrefix: '10.240.32.128/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'vnet-piketrack-uat')
        name: 'vnet-piketrack-uat'
        properties: {
          addressPrefix: '10.240.32.192/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'vnet-piketrack-prod')
        name: 'vnet-piketrack-prod'
        properties: {
          addressPrefix: '10.240.32.0/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'vnet-piketrack-ext')
        name: 'vnet-piketrack-ext'
        properties: {
          addressPrefix: '10.240.33.0/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'vnet-fieldservices-nonprod')
        name: 'vnet-fieldservices-nonprod'
        properties: {
          addressPrefix: '10.240.40.0/22'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'vnet-fieldservices-prod')
        name: 'vnet-fieldservices-prod'
        properties: {
          addressPrefix: '10.240.64.0/23'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'udr-vnet-amh-dev')
        name: 'udr-vnet-amh-dev'
        properties: {
          addressPrefix: '10.240.34.64/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'udr-hub-app-gateway')
        name: 'udr-hub-app-gateway'
        properties: {
          addressPrefix: '10.240.254.0/24'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'udr-businessapps-uat')
        name: 'udr-businessapps-uat'
        properties: {
          addressPrefix: '10.240.53.64/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'udr-vnet-it-infra')
        name: 'udr-vnet-it-infra'
        properties: {
          addressPrefix: '10.240.0.0/27'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'udr-vnet-it-infra-snet-license')
        name: 'udr-vnet-it-infra-snet-license'
        properties: {
          addressPrefix: '10.240.0.64/27'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'udr-vnet-it-infra-snet-identity')
        name: 'udr-vnet-it-infra-snet-identity'
        properties: {
          addressPrefix: '10.240.0.48/28'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'udr-vnet-it-infra-snet-sql')
        name: 'udr-vnet-it-infra-snet-sql'
        properties: {
          addressPrefix: '10.240.0.96/27'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'udr-vnet-it-infra-snet-file-print')
        name: 'udr-vnet-it-infra-snet-file-print'
        properties: {
          addressPrefix: '10.240.2.0/27'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-hub-gatewaysubnet', 'udr-edw-fab-uat')
        name: 'udr-edw-fab-uat'
        properties: {
          addressPrefix: '10.240.49.0/26'
          nextHopIpAddress: '10.240.255.4'
          nextHopType: 'VirtualAppliance'
        }
      }
    ]
  }
}

resource ertc_flex 'Microsoft.NetworkFunction/azureTrafficCollectors@2022-11-01' = {
  location: 'eastus'
  name: 'ertc-flex'
  properties: {}
}

resource pol_fw_hub_DefaultApplicationRuleCollectionGroup 'Microsoft.Network/firewallPolicies/ruleCollectionGroups@2025-07-01' = {
  parent: pol_fw_hub
  location: 'eastus'
  name: 'DefaultApplicationRuleCollectionGroup'
  properties: {
    priority: 300
    ruleCollections: [
      {
        action: {
          type: 'Allow'
        }
        name: 'allow-avd'
        priority: 200
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: []
            fqdnTags: [
              'WindowsVirtualDesktop'
            ]
            httpHeadersToInsert: []
            name: 'allow-avd'
            protocols: [
              {
                port: 80
                protocolType: 'Http'
              }
              {
                port: 443
                protocolType: 'Https'
              }
            ]
            ruleType: 'ApplicationRule'
            sourceAddresses: [
              '*'
            ]
            sourceIpGroups: []
            targetFqdns: []
            targetUrls: []
            terminateTLS: false
            webCategories: []
          }
          {
            destinationAddresses: []
            fqdnTags: [
              'MicrosoftIntune'
            ]
            httpHeadersToInsert: []
            name: 'allow-intune'
            protocols: [
              {
                port: 80
                protocolType: 'Http'
              }
              {
                port: 443
                protocolType: 'Https'
              }
            ]
            ruleType: 'ApplicationRule'
            sourceAddresses: [
              '*'
            ]
            sourceIpGroups: []
            targetFqdns: []
            targetUrls: []
            terminateTLS: false
            webCategories: []
          }
          {
            destinationAddresses: []
            fqdnTags: [
              'WindowsUpdate'
            ]
            httpHeadersToInsert: []
            name: 'allow-windowsupdate'
            protocols: [
              {
                port: 80
                protocolType: 'Http'
              }
              {
                port: 443
                protocolType: 'Https'
              }
            ]
            ruleType: 'ApplicationRule'
            sourceAddresses: [
              '*'
            ]
            sourceIpGroups: []
            targetFqdns: []
            targetUrls: []
            terminateTLS: false
            webCategories: []
          }
        ]
      }
      {
        action: {
          type: 'Allow'
        }
        name: 'default-web'
        priority: 300
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: []
            fqdnTags: []
            httpHeadersToInsert: []
            name: 'default-web'
            protocols: [
              {
                port: 80
                protocolType: 'Http'
              }
              {
                port: 443
                protocolType: 'Https'
              }
            ]
            ruleType: 'ApplicationRule'
            sourceAddresses: [
              '*'
            ]
            sourceIpGroups: []
            targetFqdns: [
              '*'
            ]
            targetUrls: []
            terminateTLS: false
            webCategories: []
          }
        ]
      }
    ]
  }
}

resource pol_fw_hub_engineering 'Microsoft.Network/firewallPolicies/ruleCollectionGroups@2025-07-01' = {
  parent: pol_fw_hub
  location: 'eastus'
  name: 'engineering'
  properties: {
    priority: 700
    ruleCollections: [
      {
        action: {
          type: 'Allow'
        }
        name: 'engineering-uat'
        priority: 1000
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: []
            destinationFqdns: [
              'edw-sql-sl-uat.database.windows.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'func-to-sql'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.211.0/27'
            ]
            sourceIpGroups: []
          }
        ]
      }
    ]
  }
}

resource pol_fw_hub_Microsoft365 'Microsoft.Network/firewallPolicies/ruleCollectionGroups@2025-07-01' = {
  parent: pol_fw_hub
  location: 'eastus'
  name: 'Microsoft365'
  properties: {
    priority: 250
    ruleCollections: [
      {
        action: {
          type: 'Allow'
        }
        name: 'microsoft365'
        priority: 1000
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: [
              'Office365.Exchange.Optimize'
              'Office365.Exchange.Allow.Required'
              'Office365.Exchange.Allow.NotRequired'
              'Office365.Skype.Optimize'
              'Office365.Skype.Allow.Required'
              'Office365.Skype.Allow.NotRequired'
              'Office365.SharePoint.Optimize'
              'Office365.Common.Allow.Required'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '80'
              '443'
              '3478'
              '3479'
              '3480'
              '3481'
            ]
            ipProtocols: [
              'Any'
            ]
            name: 'allow'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '*'
            ]
            sourceIpGroups: []
          }
        ]
      }
      {
        action: {
          type: 'Allow'
        }
        name: 'microsoft365-https'
        priority: 2000
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: []
            fqdnTags: [
              'Office365.Exchange.Optimize'
              'Office365.Exchange.Default.Required'
              'Office365.Exchange.Allow.Required'
              'Office365.Skype.Allow.Required'
              'Office365.Skype.Default.Required'
              'Office365.Skype.Default.NotRequired'
              'Office365.SharePoint.Optimize'
              'Office365.SharePoint.Default.NotRequired'
              'Office365.SharePoint.Default.Required'
              'Office365.Common.Allow.Required'
              'Office365.Common.Default.Required'
              'Office365.Common.Default.NotRequired'
            ]
            httpHeadersToInsert: []
            name: 'allow-https'
            protocols: [
              {
                port: 443
                protocolType: 'Https'
              }
            ]
            ruleType: 'ApplicationRule'
            sourceAddresses: [
              '*'
            ]
            sourceIpGroups: []
            targetFqdns: []
            targetUrls: []
            terminateTLS: false
            webCategories: []
          }
        ]
      }
    ]
  }
}

resource pol_fw_hub_Office365 'Microsoft.Network/firewallPolicies/ruleCollectionGroups@2025-07-01' = {
  parent: pol_fw_hub
  location: 'eastus'
  name: 'Office365'
  properties: {
    priority: 250
    ruleCollections: [
      {
        action: {
          type: 'Allow'
        }
        name: 'office365'
        priority: 1000
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: [
              'Office365.Exchange.Optimize'
              'Office365.Exchange.Allow.Required'
              'Office365.Exchange.Allow.NotRequired'
              'Office365.Skype.Optimize'
              'Office365.Skype.Allow.Required'
              'Office365.Skype.Allow.NotRequired'
              'Office365.SharePoint.Optimize'
              'Office365.Common.Allow.Required'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '80'
              '443'
              '3478'
              '3479'
              '3480'
              '3481'
            ]
            ipProtocols: [
              'Any'
            ]
            name: 'allow'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '*'
            ]
            sourceIpGroups: []
          }
        ]
      }
      {
        action: {
          type: 'Allow'
        }
        name: 'office365-https'
        priority: 2000
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: []
            fqdnTags: [
              'Office365.Exchange.Optimize'
              'Office365.Exchange.Default.Required'
              'Office365.Exchange.Allow.Required'
              'Office365.Skype.Allow.Required'
              'Office365.Skype.Default.Required'
              'Office365.Skype.Default.NotRequired'
              'Office365.SharePoint.Optimize'
              'Office365.SharePoint.Default.NotRequired'
              'Office365.SharePoint.Default.Required'
              'Office365.Common.Allow.Required'
              'Office365.Common.Default.Required'
              'Office365.Common.Default.NotRequired'
            ]
            httpHeadersToInsert: []
            name: 'allow-https'
            protocols: [
              {
                port: 443
                protocolType: 'Https'
              }
            ]
            ruleType: 'ApplicationRule'
            sourceAddresses: [
              '*'
            ]
            sourceIpGroups: []
            targetFqdns: []
            targetUrls: []
            terminateTLS: false
            webCategories: []
          }
        ]
      }
    ]
  }
}

resource pol_fw_hub_rmt 'Microsoft.Network/firewallPolicies/ruleCollectionGroups@2025-07-01' = {
  parent: pol_fw_hub
  location: 'eastus'
  name: 'rmt'
  properties: {
    priority: 800
    ruleCollections: []
  }
}

resource pol_fw_hub_units_billing_uat 'Microsoft.Network/firewallPolicies/ruleCollectionGroups@2025-07-01' = {
  parent: pol_fw_hub
  location: 'eastus'
  name: 'units-billing-uat'
  properties: {
    priority: 900
    ruleCollections: [
      {
        action: {
          type: 'Allow'
        }
        name: 'unitsbilling-uat-rules'
        priority: 900
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: [
              '100.64.0.41'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '443'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'unitsbilling-uat-oracle-wrapper'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.132.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'smtp.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '25'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'unitsbilling-uat-smtp'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.132.0/26'
            ]
            sourceIpGroups: []
          }
        ]
      }
    ]
  }
}

resource ngw_hub 'Microsoft.Network/natGateways@2025-07-01' = {
  location: 'eastus'
  name: 'ngw-hub'
  properties: {
    idleTimeoutInMinutes: 4
    publicIpPrefixes: [
      {
        id: pip_prefix_hub.id
      }
    ]
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
}

resource pip_prefix_hub 'Microsoft.Network/publicIPPrefixes@2025-07-01' = {
  location: 'eastus'
  name: 'pip-prefix-hub'
  properties: {
    ipTags: []
    prefixLength: 28
    publicIPAddressVersion: 'IPv4'
  }
  sku: {
    name: 'Standard'
    tier: 'Regional'
  }
  zones: [
    '2'
    '1'
    '3'
  ]
  dependsOn: []
}

resource bastion_hub 'Microsoft.Network/bastionHosts@2025-07-01' = {
  location: 'eastus'
  name: 'bastion-hub'
  properties: {
    disableCopyPaste: false
    dnsName: 'bst-244ff9d9-f796-4556-af7a-99982c006519.bastion.azure.com'
    enableIpConnect: true
    enableKerberos: false
    enablePrivateOnlyBastion: false
    enableSessionRecording: false
    enableShareableLink: true
    enableTunneling: true
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/bastionHosts/bastionHostIpConfigurations', 'bastion-hub', 'IpConf')
        name: 'IpConf'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: pip_bastion_hub.id
          }
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-hub', 'AzureBastionSubnet')
          }
        }
      }
    ]
    scaleUnits: 2
  }
  sku: {
    name: 'Standard'
  }
}

resource conn_hub_flex_atl3 'Microsoft.Network/connections@2025-07-01' = {
  location: 'eastus'
  name: 'conn-hub-flex-atl3'
  properties: {
    authenticationType: 'PSK'
    connectionMode: 'Default'
    connectionType: 'ExpressRoute'
    dpdTimeoutSeconds: 0
    enableBgp: false
    enablePrivateLinkFastPath: false
    expressRouteGatewayBypass: false
    gatewayCustomBgpIpAddresses: []
    ipsecPolicies: []
    peer: {
      id: er_flex_atl3.id
    }
    routingConfiguration: {}
    routingWeight: 0
    trafficSelectorPolicies: []
    tunnelProperties: []
    useLocalAzureIpAddress: false
    usePolicyBasedTrafficSelectors: false
    virtualNetworkGateway1: {
      id: vng_hub_expressroute.id
      properties: {}
    }
  }
}

resource conn_hub_flex_clt4 'Microsoft.Network/connections@2025-07-01' = {
  location: 'eastus'
  name: 'conn-hub-flex-clt4'
  properties: {
    authenticationType: 'PSK'
    connectionMode: 'Default'
    connectionType: 'ExpressRoute'
    dpdTimeoutSeconds: 0
    enableBgp: false
    enablePrivateLinkFastPath: false
    expressRouteGatewayBypass: false
    gatewayCustomBgpIpAddresses: []
    ipsecPolicies: []
    peer: {
      id: er_flex_clt4.id
    }
    routingConfiguration: {}
    routingWeight: 0
    trafficSelectorPolicies: []
    tunnelProperties: []
    useLocalAzureIpAddress: false
    usePolicyBasedTrafficSelectors: false
    virtualNetworkGateway1: {
      id: vng_hub_expressroute.id
      properties: {}
    }
  }
}

resource pol_fw_hub_jha 'Microsoft.Network/firewallPolicies/ruleCollectionGroups@2025-07-01' = {
  parent: pol_fw_hub
  location: 'eastus'
  name: 'jha'
  properties: {
    priority: 600
    ruleCollections: [
      {
        action: {
          type: 'Allow'
        }
        name: 'jha-resources'
        priority: 1000
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: []
            destinationFqdns: [
              'ftp.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'dev - sftp - ftp.pike.com'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.56.0/23'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'ftp.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'uat - sftp - ftp.pike.com'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.58.0/23'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.240.56.128/25'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '5432'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ftm-postgres-dev'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.151.0.0/16'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dotkonnekt-pike-postgres-dev.postgres.database.azure.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5432'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'infra-vdi-postgres-dev'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_infra_avd.id
            ]
          }
          {
            destinationAddresses: [
              '10.240.56.128/25'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '5432'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'dc-postgres-dev'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.50.10.0/24'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'ftp.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'prod - sftp - ftp.pike.com'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.60.0/23'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dotkonnekt-pike-postgres-dev.postgres.database.azure.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5432'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'mta-postgres-dev'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.45.0.0/16'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dotkonnekt-pike-postgres-uat.postgres.database.azure.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5432'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ftm-postgres-uat'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.151.0.0/16'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'pike-jha-assistant-postgres-prod.postgres.database.azure.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5432'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ftm-postgres-prod'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.151.0.0/16'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dotkonnekt-pike-postgres-uat.postgres.database.azure.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5432'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'mta-postgres-uat'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.45.0.0/16'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'pike-jha-assistant-postgres-prod.postgres.database.azure.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5432'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'mta-postgres-prod'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.45.0.0/16'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dotkonnekt-pike-postgres-uat.postgres.database.azure.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5432'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'dc-postgres-uat'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.50.10.0/24'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'pike-jha-assistant-postgres-prod.postgres.database.azure.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5432'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'dc-postgres-prod'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.50.10.0/24'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'pike-jha-assistant-postgres-prod.postgres.database.azure.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5432'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'pbigw-postgres-prod'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.40.8.73'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'syn-ws-edw-uat-eastus-001-ondemand.sql.azuresynapse.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'uat-edw-sql'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.58.0/23'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'syn-ws-edw-prod-eastus-001-ondemand.sql.azuresynapse.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'prod-edw-sql'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.60.0/23'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'j7slzh2m2z7e7o7adfdzynrhrm-qtyokdq6e5uerhztgs7rha76ha.datawarehouse.fabric.microsoft.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'fabric-uat-edw-sql'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.58.0/23'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              'PowerBI'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'fabric-uat-sql-servicetag'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.58.0/23'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              'PowerBI'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'fabric-prod-sql-servicetag'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.60.0/23'
            ]
            sourceIpGroups: []
          }
        ]
      }
    ]
  }
}

resource pol_fw_hub_ofs_avd 'Microsoft.Network/firewallPolicies/ruleCollectionGroups@2025-07-01' = {
  parent: pol_fw_hub
  location: 'eastus'
  name: 'ofs-avd'
  properties: {
    priority: 400
    ruleCollections: [
      {
        action: {
          type: 'Allow'
        }
        name: 'ofs-avd'
        priority: 1000
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: []
            destinationFqdns: [
              'azuv-lti-recast.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '3389'
              '3391'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'ofs-recast'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'global.azure-devices-provisioning.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'devbox-global.azure-devices-provisioning.net'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-prod-prna01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'devbox-hm-iot-in-prod-prna01.azure-devices.net'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-2-prod-prna01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'devbox-hm-iot-in-2-prod-prna01.azure-devices.net'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-3-prod-prna01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'devbox-hm-iot-in-3-prod-prna01.azure-devices.net'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-4-prod-prna01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'devbox-hm-iot-in-4-prod-prna01.azure-devices.net'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-prod-prna02.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'devbox-hm-iot-in-prod-prna02.azure-devices.net'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '51.5.0.0/16'
              '20.202.0.0/16'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3478'
            ]
            ipProtocols: [
              'UDP'
            ]
            name: 'devbox-stun.azure.com'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-cst01.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '3389'
              '3391'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'ofs-dcv-cst01-rdp'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '88'
              '389'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'ofs-dcv-cst01-rdp-auth'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-cst01.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '8083'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ofs-dcv-cst01-web'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'ftp.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ftp.pike.com'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '129.153.177.3'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-sandbox-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '132.145.213.25'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-dev-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '132.226.43.165'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-uat-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '129.80.84.12'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-gold-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '129.213.121.82'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-prd-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.50.11.31'
              '10.50.12.71'
              '10.50.11.33'
              '10.50.11.34'
              '10.50.11.141'
              '10.50.11.142'
              '10.50.11.143'
              '10.50.11.144'
              '10.50.11.145'
              '10.50.11.146'
              '10.50.11.147'
              '10.50.11.148'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3389'
              '3391'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'ofs-uip-rdp'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'pikeedwdevtestsynapseaws-ondemand.sql.azuresynapse.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-edw-sql-syn-dev'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'syn-ws-edw-uat-eastus-001-ondemand.sql.azuresynapse.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-edw-sql-syn-uat'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'syn-ws-edw-prod-eastus-001-ondemand.sql.azuresynapse.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-edw-sql-syn-prod'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.50.10.77'
              '10.50.14.77'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3389'
              '3391'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: '1im-rdp'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.50.11.20'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-SQL2k19-intldev'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.240.54.68'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3000'
              '443'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ofs-talos-web'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.240.54.69'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3389'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ofs-elk-rdp'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'azuv-dmzsql.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'AZUV-DMZSQL'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'SQL2k19-intlpro.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'LTI-SQL2K19-INTLPRO'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '192.168.55.0/24'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '5900'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-mac'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'AZUV-DC01.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '88'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-shared-network-kerberos'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'AZUV-DC01.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '389'
              '636'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-shared-network-ldap'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'MTAV-FILE01.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '445'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-shared-network-smb'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'edw-sql-sl-dev.database.windows.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-edw-sql-sl-dev'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'edwsqlmiprod.0114a35c653a.database.windows.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-edw-sql-mi-prd'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'edwsqlmiuat.8d8fcc3cdfe9.database.windows.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-edw-sql-mi-uat'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'edwsqlmidev.0dd63690be26.database.windows.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-edw-sql-mi-dev'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'edw-sql-sl-uat.database.windows.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-edw-sql-sl-uat'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'edw-sql-sl-prod.database.windows.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-edw-sql-sl-prod'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-sqlclstg01.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-dcv-sqlclstg01.pike.com'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.1.2.135'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-dmzsql-patch'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.1.2.17'
              '10.1.2.22'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-dmzsqlcl01-prd'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.40.2.4'
              '10.1.2.136'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3389'
              '3391'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'azuv-dmzwebstg'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'Pikedynamics-dev.crm.dynamics.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'Pikedynamics-dev.crm.dynamics.com'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'Pikedynamics-qa.crm.dynamics.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'Pikedynamics-qa'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'Pikedynamics-uat.crm.dynamics.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'Pikedynamics-uat'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'Pikedynamics.crm.dynamics.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'Pikedynamics.crm.prd'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.120.0/26'
            ]
            sourceIpGroups: []
          }
        ]
      }
    ]
  }
}

resource pol_fw_hub_rpa 'Microsoft.Network/firewallPolicies/ruleCollectionGroups@2025-07-01' = {
  parent: pol_fw_hub
  location: 'eastus'
  name: 'rpa'
  properties: {
    priority: 500
    ruleCollections: [
      {
        action: {
          type: 'Allow'
        }
        name: 'rpa-management'
        priority: 100
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: []
            destinationFqdns: [
              'global.azure-devices-provisioning.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '443'
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'reg-global'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-prod-preu01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '443'
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'reg-1'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-prod-prap01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '443'
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'reg-2'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-prod-prna01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '443'
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'reg-3'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-prod-prau01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '443'
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'reg-4'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-prod-prna02.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '443'
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'reg-5'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-2-prod-prna01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '443'
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'reg-6'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-3-prod-prna01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '443'
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'reg-7'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-2-prod-preu01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '443'
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'reg-8'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-3-prod-preu01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '443'
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'reg-9'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-4-prod-prna01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '443'
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'reg-10'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '51.5.0.0/16'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3478'
            ]
            ipProtocols: [
              'UDP'
            ]
            name: 'turn'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'stun.azure.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '3478'
            ]
            ipProtocols: [
              'UDP'
            ]
            name: 'stun'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
        ]
      }
      {
        action: {
          type: 'Allow'
        }
        name: 'rpa-resources'
        priority: 200
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '88'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'kerberos auth'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'DCV-UIPRDS01-DEV.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '445'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'smb - DCV-UIPRDS01-DEV.pike.com'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '464'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'kpasswd'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '389'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'ldap'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '3268'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ldap gc'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '636'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ldaps'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '3269'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ldap gc ssl'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.110.30.219'
              '10.131.1.221'
              '10.131.32.240/28'
              '10.131.1.0/24'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '*'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'nextera citrix'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-uiporch.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '445'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'smb - dcv-uiporch.pike.com'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'ftp.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'sftp - ftp.pike.com'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.221.0/25'
            ]
            sourceIpGroups: []
          }
        ]
      }
    ]
  }
}

resource vng_hub_expressroute 'Microsoft.Network/virtualNetworkGateways@2025-07-01' = {
  location: 'eastus'
  name: 'vng-hub-expressroute'
  properties: {
    activeActive: false
    adminState: 'Enabled'
    allowRemoteVnetTraffic: true
    allowVirtualWanTraffic: true
    disableIPSecReplayProtection: false
    enableBgp: false
    enableBgpRouteTranslationForNat: false
    enableHighBandwidthVpnGateway: false
    enablePrivateIpAddress: false
    gatewayType: 'ExpressRoute'
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/virtualNetworkGateways/ipConfigurations', 'vng-hub-expressroute', 'default')
        name: 'default'
        properties: {
          privateIPAllocationMethod: 'Dynamic'
          publicIPAddress: {
            id: pip_vng_hub_expressroute.id
          }
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-hub', 'GatewaySubnet')
          }
        }
      }
    ]
    natRules: []
    sku: {
      name: 'ErGw1AZ'
      tier: 'ErGw1AZ'
    }
    virtualNetworkGatewayMigrationStatus: {
      phase: 'None'
      state: 'None'
    }
    virtualNetworkGatewayPolicyGroups: []
    vpnGatewayGeneration: 'None'
    vpnType: 'PolicyBased'
  }
}

resource vnet_hub 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'vnet-hub'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.240.254.0/23'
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
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-hub', 'AzureBastionSubnet')
        name: 'AzureBastionSubnet'
        properties: {
          addressPrefix: '10.240.255.64/26'
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-hub', 'GatewaySubnet')
        name: 'GatewaySubnet'
        properties: {
          addressPrefixes: [
            '10.240.255.192/26'
          ]
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_hub_gatewaysubnet.id
          }
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-hub', 'AzureFirewallSubnet')
        name: 'AzureFirewallSubnet'
        properties: {
          addressPrefixes: [
            '10.240.255.0/26'
          ]
          delegations: []
          natGateway: {
            id: ngw_hub.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          serviceEndpoints: []
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-hub', 'AppGatewaySubnet')
        name: 'AppGatewaySubnet'
        properties: {
          addressPrefixes: [
            '10.240.254.0/24'
          ]
          applicationGatewayIPConfigurations: [
            {
              id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-web-services/providers/Microsoft.Network/applicationGateways/agw-jha/gatewayIPConfigurations/appGatewayIpConfig'
              resourceGroup: 'rg-web-services'
            }
            {
              id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-web-services-nonprod/providers/Microsoft.Network/applicationGateways/agw-webservices-non-prod/gatewayIPConfigurations/appGatewayIpConfig'
              resourceGroup: 'rg-web-services-nonprod'
            }
          ]
          delegations: []
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-web-services/providers/Microsoft.Network/routeTables/rt-hub-appgatewaysubnet'
            resourceGroup: 'rg-web-services'
          }
        }
      }
    ]
    virtualNetworkPeerings: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'dotkonnekt-dev')
        name: 'dotkonnekt-dev'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.56.0/23'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/3b51ec7b-6288-4183-b0a0-fe83812795b6/resourceGroups/dotkonnekt-pike-rg-dev/providers/Microsoft.Network/virtualNetworks/dotkonnekt-pike-vnet-dev'
            resourceGroup: 'dotkonnekt-pike-rg-dev'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.56.0/23'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'dotkonnekt-pike-vnet-uat'
        )
        name: 'dotkonnekt-pike-vnet-uat'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.58.0/23'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/b833e15a-2a8a-4df5-94f0-742be7aa9af8/resourceGroups/dotkonnekt-pike-rg-uat/providers/Microsoft.Network/virtualNetworks/dotkonnekt-pike-vnet-uat'
            resourceGroup: 'dotkonnekt-pike-rg-uat'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.58.0/23'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-transmission-avd'
        )
        name: 'hub-to-transmission-avd'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.101.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/1ef331ed-cebc-450b-8aad-e55361ca022e/resourceGroups/rg-transmission-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-transmission-avd-eastus'
            resourceGroup: 'rg-transmission-avd-infrastructure'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.101.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-alithya-avd-centralindia'
        )
        name: 'hub-to-vnet-alithya-avd-centralindia'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.109.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/89c17354-a47f-4604-a381-42c888e59304/resourceGroups/rg-alithya-avd-infrastructure-centralindia/providers/Microsoft.Network/virtualNetworks/vnet-alithya-avd-centralindia'
            resourceGroup: 'rg-alithya-avd-infrastructure-centralindia'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.109.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'hub-to-vnet-amh-dev')
        name: 'hub-to-vnet-amh-dev'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.34.64/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/58f6c806-1a1f-4de4-ac7c-4f087fdf2163/resourceGroups/rg-assetmgmthub-dev/providers/Microsoft.Network/virtualNetworks/vnet-amh-dev'
            resourceGroup: 'rg-assetmgmthub-dev'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.34.64/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-boomi-avd-eastus'
        )
        name: 'hub-to-vnet-boomi-avd-eastus'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.113.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/98bdf859-bf8c-4d7f-84ca-b55c2f04ea91/resourceGroups/rg-boomi-avd-infrastructure-eastus/providers/Microsoft.Network/virtualNetworks/vnet-boomi-avd-eastus'
            resourceGroup: 'rg-boomi-avd-infrastructure-eastus'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.113.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-fieldservices-nonprod-eastus2-001'
        )
        name: 'hub-to-vnet-fieldservices-nonprod-eastus2-001'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.40.0/22'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/03614ca2-2e7d-4eb7-b2ec-293e243f9dc3/resourceGroups/rg-fieldservices-shared/providers/Microsoft.Network/virtualNetworks/vnet-fieldservices-nonprod-eastus2-001'
            resourceGroup: 'rg-fieldservices-shared'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.40.0/22'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-fieldservices-prod-eastus2-001'
        )
        name: 'hub-to-vnet-fieldservices-prod-eastus2-001'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.64.0/23'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/368a720d-0c06-465b-aefe-9d5645f77283/resourceGroups/rg-fieldservices-prod/providers/Microsoft.Network/virtualNetworks/vnet-fieldservices-prod-eastus2-001'
            resourceGroup: 'rg-fieldservices-prod'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.64.0/23'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-fileauto-dev'
        )
        name: 'hub-to-vnet-fileauto-dev'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.31.64/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/daeadf92-bc16-4200-bd3b-c4f2c10820bf/resourceGroups/rg-fileauto-dev/providers/Microsoft.Network/virtualNetworks/vnet-fileauto-dev'
            resourceGroup: 'rg-fileauto-dev'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.31.64/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-fileauto-prod'
        )
        name: 'hub-to-vnet-fileauto-prod'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.31.0/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/501e294f-6b57-40dd-ba33-c5dc5d30cba0/resourceGroups/rg-fileauto-prod/providers/Microsoft.Network/virtualNetworks/vnet-fileauto-prod'
            resourceGroup: 'rg-fileauto-prod'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.31.0/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-fileauto-qa'
        )
        name: 'hub-to-vnet-fileauto-qa'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.31.128/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/daeadf92-bc16-4200-bd3b-c4f2c10820bf/resourceGroups/rg-fileauto-qa/providers/Microsoft.Network/virtualNetworks/vnet-fileauto-qa'
            resourceGroup: 'rg-fileauto-qa'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.31.128/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-fileauto-uat'
        )
        name: 'hub-to-vnet-fileauto-uat'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.31.192/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/daeadf92-bc16-4200-bd3b-c4f2c10820bf/resourceGroups/rg-fileauto-uat/providers/Microsoft.Network/virtualNetworks/vnet-fileauto-uat'
            resourceGroup: 'rg-fileauto-uat'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.31.192/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-fpl-avd-eastus'
        )
        name: 'hub-to-vnet-fpl-avd-eastus'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.112.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/e1d047b6-f4f1-41a7-bbab-0459a254f7d5/resourceGroups/rg-fpl-avd-infrastructure-eastus/providers/Microsoft.Network/virtualNetworks/vnet-fpl-avd-eastus'
            resourceGroup: 'rg-fpl-avd-infrastructure-eastus'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.112.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-gvnd-avd-eastus'
        )
        name: 'hub-to-vnet-gvnd-avd-eastus'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.103.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/129b388b-856b-4e49-8ca2-2afe20ffa6bc/resourceGroups/rg-gvnd-avd-infrastructure-eastus/providers/Microsoft.Network/virtualNetworks/vnet-gvnd-avd-eastus'
            resourceGroup: 'rg-gvnd-avd-infrastructure-eastus'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.103.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-hexaware-avd-centralindia'
        )
        name: 'hub-to-vnet-hexaware-avd-centralindia'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.105.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/9e9fee84-0d2e-418e-b70d-44b491a4ee7b/resourceGroups/rg-hexaware-avd-infrastructure-centralindia/providers/Microsoft.Network/virtualNetworks/vnet-hexaware-avd-centralindia'
            resourceGroup: 'rg-hexaware-avd-infrastructure-centralindia'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.105.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-hexaware-avd-eastus'
        )
        name: 'hub-to-vnet-hexaware-avd-eastus'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.104.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/9e9fee84-0d2e-418e-b70d-44b491a4ee7b/resourceGroups/rg-hexaware-avd-infrastructure-eastus/providers/Microsoft.Network/virtualNetworks/vnet-hexaware-avd-eastus'
            resourceGroup: 'rg-hexaware-avd-infrastructure-eastus'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.104.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-infra-avd-eastus'
        )
        name: 'hub-to-vnet-infra-avd-eastus'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.1.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infra-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-infra-avd-eastus'
            resourceGroup: 'rg-infra-avd-infrastructure'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.1.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-lti-ad-avd-centralindia'
        )
        name: 'hub-to-vnet-lti-ad-avd-centralindia'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.111.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/1a56be6d-2f4e-4f61-b861-357a63643590/resourceGroups/rg-lti-ad-avd-infrastructure-centralindia/providers/Microsoft.Network/virtualNetworks/vnet-lti-ad-avd-centralindia'
            resourceGroup: 'rg-lti-ad-avd-infrastructure-centralindia'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.111.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-lti-avd-centralindia'
        )
        name: 'hub-to-vnet-lti-avd-centralindia'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.107.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/1a56be6d-2f4e-4f61-b861-357a63643590/resourceGroups/rg-lti-avd-infrastructure-centralindia/providers/Microsoft.Network/virtualNetworks/vnet-lti-avd-centralindia'
            resourceGroup: 'rg-lti-avd-infrastructure-centralindia'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.107.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-lti-avd-eastus'
        )
        name: 'hub-to-vnet-lti-avd-eastus'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.106.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/1a56be6d-2f4e-4f61-b861-357a63643590/resourceGroups/rg-lti-avd-infrastructure-eastus/providers/Microsoft.Network/virtualNetworks/vnet-lti-avd-eastus'
            resourceGroup: 'rg-lti-avd-infrastructure-eastus'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.106.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-offshore-avd-centralindia'
        )
        name: 'hub-to-vnet-offshore-avd-centralindia'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.110.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/f504c438-d687-4ff1-9477-20f902726e3a/resourceGroups/rg-offshore-avd-infrastructure-centralindia/providers/Microsoft.Network/virtualNetworks/vnet-offshore-avd-centralindia'
            resourceGroup: 'rg-offshore-avd-infrastructure-centralindia'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.110.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-ofs-avd-eastus'
        )
        name: 'hub-to-vnet-ofs-avd-eastus'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.120.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/e8537a9a-e27d-4822-a7df-25e29b488d04/resourceGroups/rg-ofs-avd-infrastructure-eastus/providers/Microsoft.Network/virtualNetworks/vnet-ofs-avd-eastus'
            resourceGroup: 'rg-ofs-avd-infrastructure-eastus'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.120.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-piketrack-dev'
        )
        name: 'hub-to-vnet-piketrack-dev'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.32.64/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/ca89986a-54e1-4211-87ef-b36052a1d405/resourceGroups/rg-piketrack-dev/providers/Microsoft.Network/virtualNetworks/vnet-piketrack-dev'
            resourceGroup: 'rg-piketrack-dev'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.32.64/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-piketrack-ext'
        )
        name: 'hub-to-vnet-piketrack-ext'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.33.0/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/03614ca2-2e7d-4eb7-b2ec-293e243f9dc3/resourceGroups/rg-piketrack-ext/providers/Microsoft.Network/virtualNetworks/vnet-piketrack-ext'
            resourceGroup: 'rg-piketrack-ext'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.33.0/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-piketrack-uat'
        )
        name: 'hub-to-vnet-piketrack-uat'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.32.192/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/ca89986a-54e1-4211-87ef-b36052a1d405/resourceGroups/rg-piketrack-uat/providers/Microsoft.Network/virtualNetworks/vnet-piketrack-uat'
            resourceGroup: 'rg-piketrack-uat'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.32.192/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'hub-to-vnet-rmt-dev')
        name: 'hub-to-vnet-rmt-dev'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.30.64/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/8dfda7ed-b89e-4b8d-8f28-bf68c89c90f0/resourceGroups/rg-rmt-dev/providers/Microsoft.Network/virtualNetworks/vnet-rmt-dev'
            resourceGroup: 'rg-rmt-dev'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.30.64/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'hub-to-vnet-rmt-prod')
        name: 'hub-to-vnet-rmt-prod'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.30.0/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/2df6e487-537f-44ff-adb6-cbfce2c70db6/resourceGroups/rg-rmt-prod/providers/Microsoft.Network/virtualNetworks/vnet-rmt-prod'
            resourceGroup: 'rg-rmt-prod'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.30.0/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'hub-to-vnet-rmt-qa')
        name: 'hub-to-vnet-rmt-qa'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.30.128/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/8dfda7ed-b89e-4b8d-8f28-bf68c89c90f0/resourceGroups/rg-rmt-qa/providers/Microsoft.Network/virtualNetworks/vnet-rmt-qa'
            resourceGroup: 'rg-rmt-qa'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.30.128/26'
            ]
          }
          useRemoteGateways: false
        }
      }
{
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'hub-to-vnet-rmt-uat')
        name: 'hub-to-vnet-rmt-uat'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.30.192/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/8dfda7ed-b89e-4b8d-8f28-bf68c89c90f0/resourceGroups/rg-rmt-uat/providers/Microsoft.Network/virtualNetworks/vnet-rmt-uat'
            resourceGroup: 'rg-rmt-uat'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.30.192/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'hub-to-vnet-vigilant-avd-eastus'
        )
        name: 'hub-to-vnet-vigilant-avd-eastus'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.108.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/0ba0a302-a202-40f5-99d6-88c944033141/resourceGroups/rg-vigilant-avd-infrastructure-eastus/providers/Microsoft.Network/virtualNetworks/vnet-vigilant-avd-eastus'
            resourceGroup: 'rg-vigilant-avd-infrastructure-eastus'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.108.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'itinfra')
        name: 'itinfra'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.0.0/27'
              '10.240.0.32/27'
              '10.240.0.64/27'
              '10.240.0.96/27'
              '10.240.2.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure'
            resourceGroup: 'rg-infrastructure-shared'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.0.0/27'
              '10.240.0.32/27'
              '10.240.0.64/27'
              '10.240.0.96/27'
              '10.240.2.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'peer-unitsbilling-uat')
        name: 'peer-unitsbilling-uat'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.132.0/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/7641bcfa-bd27-4b91-a6d5-68df2afc87d0/resourceGroups/rg-units-billing-uat/providers/Microsoft.Network/virtualNetworks/vnet-unitsbilling-uat'
            resourceGroup: 'rg-units-billing-uat'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.132.0/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'peer-vnet-boomi-prod-eastus'
        )
        name: 'peer-vnet-boomi-prod-eastus'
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
              '10.240.75.0/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/4b0c63e7-71c0-469b-852c-6785c5c7b31e/resourceGroups/rg-infrastructure-prod-eastus/providers/Microsoft.Network/virtualNetworks/vnet-boomi-prod-eastus'
            resourceGroup: 'rg-infrastructure-prod-eastus'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.75.0/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'peer-vnet-boomi-uat-eastus'
        )
        name: 'peer-vnet-boomi-uat-eastus'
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
              '10.240.75.64/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/9c51737c-bcce-419c-9ccf-16b638b322d6/resourceGroups/rg-infrastructure-uat-eastus/providers/Microsoft.Network/virtualNetworks/vnet-boomi-uat-eastus'
            resourceGroup: 'rg-infrastructure-uat-eastus'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.75.64/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'peer-vnet-dynamics-eastus'
        )
        name: 'peer-vnet-dynamics-eastus'
        properties: {
          allowForwardedTraffic: true
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          enableOnlyIPv6Peering: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.76.0/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/adb5ae00-1d28-405c-a89e-118ce5fd5d21/resourceGroups/rg-infrastructure-eastus/providers/Microsoft.Network/virtualNetworks/vnet-dynamics-eastus'
            resourceGroup: 'rg-infrastructure-eastus'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.76.0/26'
            ]
          }
          useRemoteGateways: false
        }
      }
{
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'peer-vnet-edw-uat-eastus')
        name: 'peer-vnet-edw-uat-eastus'
        properties: {
          allowForwardedTraffic: true
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          enableOnlyIPv6Peering: false
          peerCompleteVnets: true
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.49.0/26'
            ]
          }
          // Codified live 2026-11-02: vnet-edw-uat-fab now lives in
          // rg-edw-fab-uat-infra (was rg-edw-uat-infra).
          remoteVirtualNetwork: {
            id: '/subscriptions/f8220797-80f4-49f2-8d85-092193eee049/resourceGroups/rg-edw-fab-uat-infra/providers/Microsoft.Network/virtualNetworks/vnet-edw-uat-fab'
            resourceGroup: 'rg-edw-fab-uat-infra'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.49.0/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'peer-vnet-fleet-dev-eastus'
        )
        name: 'peer-vnet-fleet-dev-eastus'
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
              '10.240.70.192/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/415b82a0-fa70-44b9-855b-2b8478201756/resourceGroups/rg-infrastructure-dev-eastus/providers/Microsoft.Network/virtualNetworks/vnet-fleet-dev-eastus'
            resourceGroup: 'rg-infrastructure-dev-eastus'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.70.192/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'peer-vnet-fleet-prod-eastus'
        )
        name: 'peer-vnet-fleet-prod-eastus'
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
              '10.240.70.0/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/2054e7c9-f8c5-4ea8-944b-fb5498c3aff1/resourceGroups/rg-infrastructure-prod-eastus/providers/Microsoft.Network/virtualNetworks/vnet-fleet-prod-eastus'
            resourceGroup: 'rg-infrastructure-prod-eastus'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.70.0/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'peer-vnet-fleet-qa-eastus'
        )
        name: 'peer-vnet-fleet-qa-eastus'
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
              '10.240.70.128/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/415b82a0-fa70-44b9-855b-2b8478201756/resourceGroups/rg-infrastructure-qa-eastus/providers/Microsoft.Network/virtualNetworks/vnet-fleet-qa-eastus'
            resourceGroup: 'rg-infrastructure-qa-eastus'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.70.128/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'peer-vnet-fleet-uat-eastus'
        )
        name: 'peer-vnet-fleet-uat-eastus'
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
              '10.240.70.64/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/415b82a0-fa70-44b9-855b-2b8478201756/resourceGroups/rg-infrastructure-uat-eastus/providers/Microsoft.Network/virtualNetworks/vnet-fleet-uat-eastus'
            resourceGroup: 'rg-infrastructure-uat-eastus'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.70.64/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'peer-vnet-hub-vnet-mdm-dev-eastus2-001'
        )
        name: 'peer-vnet-hub-vnet-mdm-dev-eastus2-001'
        // Hub side of MDM's spoke peering: created by modules/network (AVM,
        // remotePeeringEnabled) when rg-mdm-shared deploys. Declared here only
        // so this inline peerings array matches live (codify-live, 2026-10-29).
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
              '10.240.44.0/22'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/ad482d17-e1b7-496f-9d97-f56b905c6530/resourceGroups/rg-mdm-shared/providers/Microsoft.Network/virtualNetworks/vnet-mdm-dev-eastus2-001'
            resourceGroup: 'rg-mdm-shared'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.44.0/22'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'peer-vnet-identity-eus')
        name: 'peer-vnet-identity-eus'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          enableOnlyIPv6Peering: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.252.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/3b8c423e-b7fe-411a-8b1b-99bb3275219b/resourceGroups/rg-infrastructure-eus/providers/Microsoft.Network/virtualNetworks/vnet-identity-eus'
            resourceGroup: 'rg-infrastructure-eus'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.252.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'peer-vnet-it-infrastructure-dev'
        )
        name: 'peer-vnet-it-infrastructure-dev'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          enableOnlyIPv6Peering: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.0.128/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/a3622407-6bc6-44ec-a6b1-5f6dc1100f03/resourceGroups/rg-infrastructure-shared/providers/Microsoft.Network/virtualNetworks/vnet-it-infrastructure-dev'
            resourceGroup: 'rg-infrastructure-shared'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.0.128/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'peer-vnet-migration-cus'
        )
        name: 'peer-vnet-migration-cus'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          enableOnlyIPv6Peering: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.253.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/84bebef4-e2e3-4326-9391-19dff7a96fe2/resourceGroups/rg-migration/providers/Microsoft.Network/virtualNetworks/vnet-migration-cus'
            resourceGroup: 'rg-migration'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.253.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'pike-network')
        name: 'pike-network'
        properties: {
          allowForwardedTraffic: true
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.40.0.0/16'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/virtualNetworks/Pike-Network'
            resourceGroup: 'Pike-Network-Group'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.40.0.0/16'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'telecom-vnet-att-avd')
        name: 'telecom-vnet-att-avd'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.200.0/26'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/2d029d7a-47af-4a21-a27e-a7d916b17207/resourceGroups/rg-att-avd-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-att-avd'
            resourceGroup: 'rg-att-avd-infrastructure'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.200.0/26'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'vnet-businessapps-dev-eastus'
        )
        name: 'vnet-businessapps-dev-eastus'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.51.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/55eb9f42-4a67-4017-a010-8930460a44f8/resourceGroups/rg-infrastructure-dev/providers/Microsoft.Network/virtualNetworks/vnet-businessapps-dev-eastus'
            resourceGroup: 'rg-infrastructure-dev'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.51.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'vnet-businessapps-prod-eastus'
        )
        name: 'vnet-businessapps-prod-eastus'
        properties: {
          allowForwardedTraffic: true
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          enableOnlyIPv6Peering: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.54.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/87f4a1d8-571b-4676-b2c8-42b7c0d75cf5/resourceGroups/rg-infrastructure-prod/providers/Microsoft.Network/virtualNetworks/vnet-businessapps-prod-eastus'
            resourceGroup: 'rg-infrastructure-prod'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.54.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'vnet-businessapps-qa-eastus'
        )
        name: 'vnet-businessapps-qa-eastus'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.52.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/55eb9f42-4a67-4017-a010-8930460a44f8/resourceGroups/rg-infrastructure-qa/providers/Microsoft.Network/virtualNetworks/vnet-businessapps-qa-eastus'
            resourceGroup: 'rg-infrastructure-qa'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.52.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'vnet-businessapps-uat-eastus'
        )
        name: 'vnet-businessapps-uat-eastus'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.53.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/55eb9f42-4a67-4017-a010-8930460a44f8/resourceGroups/rg-infrastructure-uat/providers/Microsoft.Network/virtualNetworks/vnet-businessapps-uat-eastus'
            resourceGroup: 'rg-infrastructure-uat'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.53.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'vnet-ctt-quickbase-prod'
        )
        name: 'vnet-ctt-quickbase-prod'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.212.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/6608dcae-39ef-4c90-9c34-6673f18bc746/resourceGroups/rg-infrastructure-prod/providers/Microsoft.Network/virtualNetworks/vnet-ctt-quickbase-prod'
            resourceGroup: 'rg-infrastructure-prod'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.212.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'vnet-ctt-quickbase-uat')
        name: 'vnet-ctt-quickbase-uat'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.211.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/ab960d36-1dcc-4eb9-89f7-96378ee6c10c/resourceGroups/rg-infrastructure-uat/providers/Microsoft.Network/virtualNetworks/vnet-ctt-quickbase-uat'
            resourceGroup: 'rg-infrastructure-uat'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.211.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'vnet-edw-uat-eastus-001'
        )
        name: 'vnet-edw-uat-eastus-001'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          enableOnlyIPv6Peering: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.0.40.0/24'
              '10.0.41.64/27'
              '192.168.53.128/28'
              '192.168.53.160/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/rg-edw-uat-eastus-001/providers/Microsoft.Network/virtualNetworks/vNet-edw-uat-eastus-001'
            resourceGroup: 'rg-edw-uat-eastus-001'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.0.40.0/24'
              '10.0.41.64/27'
              '192.168.53.128/28'
              '192.168.53.160/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'vnet-electric-files')
        name: 'vnet-electric-files'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          enableOnlyIPv6Peering: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.201.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/ff0eee08-880a-4093-8bad-8a49846fea02/resourceGroups/rg-electric-files/providers/Microsoft.Network/virtualNetworks/vnet-electric-files'
            resourceGroup: 'rg-electric-files'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.201.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'vnet-engineering')
        name: 'vnet-engineering'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.210.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/6608dcae-39ef-4c90-9c34-6673f18bc746/resourceGroups/rg-engineering-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-engineering'
            resourceGroup: 'rg-engineering-infrastructure'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.210.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'vnet-engineering-files')
        name: 'vnet-engineering-files'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          enableOnlyIPv6Peering: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.209.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/6608dcae-39ef-4c90-9c34-6673f18bc746/resourceGroups/rg-engineering-files/providers/Microsoft.Network/virtualNetworks/vnet-engineering-files'
            resourceGroup: 'rg-engineering-files'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.209.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'vnet-enterprises-files')
        name: 'vnet-enterprises-files'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          enableOnlyIPv6Peering: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.204.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/edf911cc-5f55-424e-8b51-ca648884e6e3/resourceGroups/rg-enterprises-files/providers/Microsoft.Network/virtualNetworks/vnet-enterprises-files'
            resourceGroup: 'rg-enterprises-files'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.204.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'vnet-itsec')
        name: 'vnet-itsec'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.10.0/24'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/d6d77122-e24c-4324-872c-ef9856238764/resourceGroups/rg-itsec-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-itsec'
            resourceGroup: 'rg-itsec-infrastructure'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.10.0/24'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'vnet-jha-assistant-prod'
        )
        name: 'vnet-jha-assistant-prod'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          enableOnlyIPv6Peering: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.60.0/23'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/c298b22f-4930-44d1-8fca-8b5ed74776b8/resourceGroups/pike-jha-assistant-rg-prod/providers/Microsoft.Network/virtualNetworks/pike-jha-assistant-vnet-prod'
            resourceGroup: 'pike-jha-assistant-rg-prod'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.60.0/23'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/virtualNetworks/virtualNetworkPeerings',
          'vnet-hub',
          'vnet-powercontracting-files'
        )
        name: 'vnet-powercontracting-files'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          enableOnlyIPv6Peering: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.203.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/49521f20-7af0-4335-a130-05f0172def8e/resourceGroups/rg-powercontracting-files/providers/Microsoft.Network/virtualNetworks/vnet-powercontracting-files'
            resourceGroup: 'rg-powercontracting-files'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.203.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'vnet-pubweb')
        name: 'vnet-pubweb'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.50.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/87f4a1d8-571b-4676-b2c8-42b7c0d75cf5/resourceGroups/rg-pike-public-websites/providers/Microsoft.Network/virtualNetworks/vnet-pubweb'
            resourceGroup: 'rg-pike-public-websites'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.50.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'vnet-rpa')
        name: 'vnet-rpa'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.221.0/25'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/b8e6a398-8a21-45ae-9737-bb7754600385/resourceGroups/rg-rpa-infrastructure/providers/Microsoft.Network/virtualNetworks/vnet-rpa'
            resourceGroup: 'rg-rpa-infrastructure'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.221.0/25'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'vnet-telecom-files')
        name: 'vnet-telecom-files'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          enableOnlyIPv6Peering: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.202.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/2d029d7a-47af-4a21-a27e-a7d916b17207/resourceGroups/rg-telecom-files/providers/Microsoft.Network/virtualNetworks/vnet-telecom-files'
            resourceGroup: 'rg-telecom-files'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.202.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/virtualNetworkPeerings', 'vnet-hub', 'vnet-test')
        name: 'vnet-test'
        properties: {
          allowForwardedTraffic: false
          allowGatewayTransit: true
          allowVirtualNetworkAccess: true
          doNotVerifyRemoteGateways: false
          peerCompleteVnets: true
          peeringState: 'Connected'
          peeringSyncLevel: 'FullyInSync'
          remoteAddressSpace: {
            addressPrefixes: [
              '10.240.20.0/27'
            ]
          }
          remoteVirtualNetwork: {
            id: '/subscriptions/a3622407-6bc6-44ec-a6b1-5f6dc1100f03/resourceGroups/rg-test-lab/providers/Microsoft.Network/virtualNetworks/vnet-test'
            resourceGroup: 'rg-test-lab'
          }
          remoteVirtualNetworkAddressSpace: {
            addressPrefixes: [
              '10.240.20.0/27'
            ]
          }
          useRemoteGateways: false
        }
      }
    ]
  }
}

resource fw_hub 'Microsoft.Network/azureFirewalls@2025-07-01' = {
  location: 'eastus'
  name: 'fw-hub'
  properties: {
    additionalProperties: {}
    applicationRuleCollections: []
    firewallPolicy: {
      id: pol_fw_hub.id
    }
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/azureFirewalls/azureFirewallIpConfigurations', 'fw-hub', 'pip-fw-hub')
        name: 'pip-fw-hub'
        properties: {
          publicIPAddress: {
            id: pip_fw_hub.id
          }
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-hub', 'AzureFirewallSubnet')
          }
        }
      }
    ]
    natRuleCollections: []
    networkRuleCollections: []
    sku: {
      name: 'AZFW_VNet'
      tier: 'Standard'
    }
    threatIntelMode: 'Alert'
  }
}

resource pol_fw_hub_hexaware_avd 'Microsoft.Network/firewallPolicies/ruleCollectionGroups@2025-07-01' = {
  parent: pol_fw_hub
  location: 'eastus'
  name: 'hexaware-avd'
  properties: {
    priority: 400
    ruleCollections: [
      {
        action: {
          type: 'Allow'
        }
        name: 'hexaware-avd'
        priority: 1000
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: []
            destinationFqdns: [
              'azuv-lti-recast.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '3389'
              '3391'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'ofs-recast'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'global.azure-devices-provisioning.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'devbox-global.azure-devices-provisioning.net'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-prod-prna01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'devbox-hm-iot-in-prod-prna01.azure-devices.net'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-2-prod-prna01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'devbox-hm-iot-in-2-prod-prna01.azure-devices.net'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-3-prod-prna01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'devbox-hm-iot-in-3-prod-prna01.azure-devices.net'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-4-prod-prna01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'devbox-hm-iot-in-4-prod-prna01.azure-devices.net'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-prod-prna02.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'devbox-hm-iot-in-prod-prna02.azure-devices.net'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '51.5.0.0/16'
              '20.202.0.0/16'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3478'
            ]
            ipProtocols: [
              'UDP'
            ]
            name: 'devbox-stun.azure.com'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-cst01.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '3389'
              '3391'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'ofs-dcv-cst01-rdp'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-cst01.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '8083'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ofs-dcv-cst01-web'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'ftp.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ftp.pike.com'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '129.153.177.3'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-sandbox-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '132.145.213.25'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-dev-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '132.226.43.165'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-uat-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '129.80.84.12'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-gold-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '129.213.121.82'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-prd-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.50.11.31'
              '10.50.12.71'
              '10.50.11.33'
              '10.50.11.34'
              '10.50.11.141'
              '10.50.11.142'
              '10.50.11.143'
              '10.50.11.144'
              '10.50.11.145'
              '10.50.11.146'
              '10.50.11.147'
              '10.50.11.148'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3389'
              '3391'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'ofs-uip-rdp'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'pikeedwdevtestsynapseaws-ondemand.sql.azuresynapse.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-edw-sql-syn-dev'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'syn-ws-edw-uat-eastus-001-ondemand.sql.azuresynapse.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-edw-sql-syn-uat'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'syn-ws-edw-prod-eastus-001-ondemand.sql.azuresynapse.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-edw-sql-syn-prod'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.50.11.20'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'hexaware-SQL2k19-intldev'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.240.54.68'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3000'
              '443'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ofs-talos-web'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.240.54.69'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3389'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ofs-elk-rdp'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.240.56.0/23'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '80'
              '443'
              '5432'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'dotkonnekt-dev'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'azuv-dmzsql.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'AZUV-DMZSQL'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'SQL2k19-intlpro.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'hexaware-SQL2K19-INTLPRO'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '88'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'hexaware-ad-kerberos'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '389'
              '636'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'hexaware-ad-ldap'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'MTAV-FILE01.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '445'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'hexaware-mtav-file01-smb'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'edw-sql-sl-dev.database.windows.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-edw-sql-sl-dev'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-sqlclstg01.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'hexaware-dcv-sqlclstg01.pike.com'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '445'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'hexaware-ad-smb'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '135'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'hexaware-ad-rpc'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.240.54.70'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3389'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ofs-elk-prd1-rdp'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.240.54.71'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3389'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ofs-elk-prd2-rdp'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'DCV-PAD07.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '3389'
              '3391'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'DCV-PAD07-RDP'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-it-file01.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '445'
              '139'
              '137'
              '138'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'dcv-it-file01'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'sql2k19-intldev.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'sql2k19-intldev.pike.com'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.240.58.0/23'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '80'
              '443'
              '5432'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'dotkonnekt-uat'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'MANV-FILE19.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '445'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'hexaware-manv-file01-smb'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'SQL2k17-AG1L.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'SQL2k17-AG1L.pike.com'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'api.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '8443'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'api.pike.com'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '49152-65535'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'hex-ad-rpc-dynamic'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '464'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'hex-ad-kerberos-password-change'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.240.60.0/23'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '80'
              '443'
              '5432'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'dotkonnekt-prod'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-sqldev-01a.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'dcv-sqldev-01a'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-sqldev-01b.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'dcv-sqldev-01b'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'ral-sqldev-01c.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'ral-sqldev-01c'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-sqldev-01l.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'dcv-sqldev-01l.pike.com'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-fappsql.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'dcv-fappsql'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-fappsqluat.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'dcv-fappsqluat'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.50.0.0/16'
              '10.1.0.0/16'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3389'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'rdp-to-clt'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.50.0.0/16'
              '10.1.0.0/16'
              '10.49.0.0/16'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '1433'
              '1434'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'sql-to-clt-ral'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'DCV-IntlSQL.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1434'
            ]
            ipProtocols: [
              'UDP'
            ]
            name: 'DCV-IntlSQL\\Finance-SQLBrowser'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'DCV-IntlSQL.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '49152-65535'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'DCV-IntlSQL\\Finance-Dynamic'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'DCV-DMZSQLCL01.pikedmz.local'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'dmz'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'sql-pike-crew-audit-prod.database.windows.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'Any'
            ]
            name: 'crewaudit db'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_hexaware_avd_hosts_subnets.id
            ]
          }
        ]
      }
    ]
  }
}

resource ertc_flex_cp_1 'Microsoft.NetworkFunction/azureTrafficCollectors/collectorPolicies@2022-11-01' = {
  parent: ertc_flex
  location: 'eastus'
  name: 'cp-1'
  properties: {
    emissionPolicies: [
      {
        emissionDestinations: [
          {
            destinationType: 'AzureMonitor'
          }
        ]
        emissionType: 'IPFIX'
      }
    ]
    ingestionPolicy: {
      ingestionSources: [
        {
          resourceId: er_flex_clt4.id
          sourceType: 'Resource'
        }
        {
          resourceId: er_flex_atl3.id
          sourceType: 'Resource'
        }
      ]
      ingestionType: 'IPFIX'
    }
  }
}

resource pol_fw_hub_DefaultNetworkRuleCollectionGroup 'Microsoft.Network/firewallPolicies/ruleCollectionGroups@2025-07-01' = {
  parent: pol_fw_hub
  location: 'eastus'
  name: 'DefaultNetworkRuleCollectionGroup'
  properties: {
    priority: 200
    ruleCollections: [
      {
        action: {
          type: 'Allow'
        }
        name: 'transmission-avd'
        priority: 1000
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: [
              '10.50.10.0/24'
              '10.40.8.0/24'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '*'
            ]
            ipProtocols: [
              'Any'
            ]
            name: 'ts-dcv-dc'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.101.0/24'
            ]
            sourceIpGroups: []
          }
        ]
      }
      {
        action: {
          type: 'Allow'
        }
        name: 'offshore-avd'
        priority: 1100
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: [
              '10.0.0.0/8'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '*'
            ]
            ipProtocols: [
              'Any'
            ]
            name: 'outbound'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.110.0/24'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.240.110.0/24'
              '10.240.1.0/27'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '*'
            ]
            ipProtocols: [
              'Any'
            ]
            name: 'inbound'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.0.0.0/8'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'pikedynamics.crm.dynamics.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '*'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'dynamics'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.110.0/24'
            ]
            sourceIpGroups: []
          }
        ]
      }
      {
        action: {
          type: 'Allow'
        }
        name: 'it-sec-syslog'
        priority: 2000
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: [
              '10.240.10.4'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '514'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'syslog-ng'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.0.0.0/8'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.240.10.4'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '*'
            ]
            ipProtocols: [
              'ICMP'
            ]
            name: 'syslog-icmp'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.0.0.0/8'
            ]
            sourceIpGroups: []
          }
        ]
      }
      {
        action: {
          type: 'Allow'
        }
        name: 'vnet-test'
        priority: 5000
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: [
              '*'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '*'
            ]
            ipProtocols: [
              'Any'
            ]
            name: 'allow'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.20.0/27'
            ]
            sourceIpGroups: []
          }
        ]
      }
      {
        action: {
          type: 'Deny'
        }
        name: 'vnet-test-block'
        priority: 4999
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: []
      }
      {
        action: {
          type: 'Allow'
        }
        name: 'net-baseline'
        priority: 200
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: [
              '10.240.255.4'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '53'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'allow-dns'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '*'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'azkms.core.windows.net'
              'kms.core.windows.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1688'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'allow-kms'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '*'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '*'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '*'
            ]
            ipProtocols: [
              'ICMP'
            ]
            name: 'allow-icmp'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '*'
            ]
            sourceIpGroups: []
          }
        ]
      }
      {
        action: {
          type: 'Allow'
        }
        name: 'default-lan'
        priority: 900
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: [
              '10.0.0.0/8'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '*'
            ]
            ipProtocols: [
              'Any'
            ]
            name: 'azure-to-lan'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.0.0/16'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.240.0.0/16'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '*'
            ]
            ipProtocols: [
              'Any'
            ]
            name: 'lan-to-azure'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.0.0.0/8'
            ]
            sourceIpGroups: []
          }
        ]
      }
      {
        action: {
          type: 'Allow'
        }
        name: 'sec-pp-lnx'
        priority: 220
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: [
              '10.75.10.13'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '445'
              '443'
              '80'
            ]
            ipProtocols: [
              'TCP'
              'Any'
              'UDP'
            ]
            name: 'azuv-sec-pp-lnx'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.10.196'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '*'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '*'
            ]
            ipProtocols: [
              'Any'
              'TCP'
              'UDP'
            ]
            name: 'vnet-itsec-proofpoint'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.245.10.0/24'
            ]
            sourceIpGroups: []
          }
        ]
      }
      {
        action: {
          type: 'Allow'
        }
        name: 'infra-avd'
        priority: 210
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: [
              '10.240.0.0/16'
              '10.40.0.0/16'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '*'
            ]
            ipProtocols: [
              'Any'
            ]
            name: 'infra-to-azure'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.1.0/27'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'github.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'github-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.1.0/27'
              '10.240.110.0/24'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.0.0.0/8'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '*'
            ]
            ipProtocols: [
              'Any'
            ]
            name: 'infra-to-pike-internal'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.1.0/27'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.240.1.0/27'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '*'
            ]
            ipProtocols: [
              'Any'
            ]
            name: 'internal-to-infra'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.0.0.0/8'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '129.153.177.3'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-sandbox-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.1.0/27'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '132.145.213.25'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-dev-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.1.0/27'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '132.226.43.165'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-uat-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.1.0/27'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'ftp.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ftp.pike.com-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.1.0/27'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '129.80.84.12'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-gold-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.1.0/27'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '129.213.121.82'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-prod-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.1.0/27'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '*'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '80'
              '443'
            ]
            ipProtocols: [
              'UDP'
            ]
            name: 'allow-quic'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.1.0/27'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'stun.parsec.app'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '3478'
            ]
            ipProtocols: [
              'UDP'
            ]
            name: 'parsec-stun'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.1.0/27'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '192.168.55.0/24'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '*'
            ]
            ipProtocols: [
              'UDP'
            ]
            name: 'parsec-udp'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.1.0/27'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'sftp2.duke-energy.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'duke-sftp'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.1.0/27'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-admanager.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '8080'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'dcv-admanager'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.1.0/27'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_site_firewalls.id
            ]
            destinationPorts: [
              '443'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'site-firewalls'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.1.0/27'
            ]
            sourceIpGroups: []
          }
        ]
      }
      {
        action: {
          type: 'Allow'
        }
        name: 'businessapps-hosts'
        priority: 3000
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '88'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'kerberos'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.54.64/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '135'
            ]
            ipProtocols: [
              'UDP'
              'TCP'
            ]
            name: 'rpc'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.54.64/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '49152-65535'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'rpc dynamic'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.54.64/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '389'
              '636'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'ldap'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.54.64/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '445'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'smb'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.54.64/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '3268'
              '3269'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'global catalog'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.54.64/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '53'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'dns'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.54.64/26'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'smtp.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '25'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'pubweb-smtp'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.50.4'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'ftp.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'pubweb-ftp'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.50.4'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.240.50.4'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'pubweb-sql-inbound'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.151.4.0/22'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.240.50.4'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3389'
              '3391'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'pubweb-rdp-inbound'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_infra_avd.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'api.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '8443'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'api.pike.com'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.54.68'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.240.54.68'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3000'
              '443'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'pike-network-talos'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.0.0.0/8'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'psql-rmt-prod.postgres.database.azure.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5432'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ugs-rmt-psql'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.0.0.0/8'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.1.2.17'
              '10.1.2.20'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'Any'
            ]
            name: 'az-dmzsql'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.240.33.0/26'
              '10.240.40.0/22'
              '10.240.64.0/22'
            ]
            sourceIpGroups: []
          }
          {
            destinationAddresses: [
              '10.240.33.0/26'
              '10.240.40.0/22'
              '10.240.64.0/22'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'Any'
            ]
            name: 'dmzsql-az'
            ruleType: 'NetworkRule'
            sourceAddresses: [
              '10.1.2.17'
              '10.1.2.20'
            ]
            sourceIpGroups: []
          }
        ]
      }
    ]
  }
}

resource pol_fw_hub_lti_avd 'Microsoft.Network/firewallPolicies/ruleCollectionGroups@2025-07-01' = {
  parent: pol_fw_hub
  location: 'eastus'
  name: 'lti-avd'
  properties: {
    priority: 400
    ruleCollections: [
      {
        action: {
          type: 'Allow'
        }
        name: 'ascend'
        priority: 2000
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: []
            destinationFqdns: [
              'config.telecomsvc.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '443'
              '2443'
              '6716'
              '6718'
              '6719'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'provisioning'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_ad_avd.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'pool.ntp.org'
              'time.accesline.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '123'
            ]
            ipProtocols: [
              'UDP'
            ]
            name: 'ntp'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_ad_avd.id
            ]
          }
          {
            destinationAddresses: [
              '*'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '5060'
              '5061'
              '6061'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'sip'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_ad_avd.id
            ]
          }
          {
            destinationAddresses: [
              '*'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '10000-55000'
            ]
            ipProtocols: [
              'UDP'
            ]
            name: 'sip-audio'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_ad_avd.id
            ]
          }
          {
            destinationAddresses: [
              '*'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '443'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'https-wss'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_ad_avd.id
            ]
          }
          {
            destinationAddresses: [
              '*'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '5222'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'presesence'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_ad_avd.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'directory.serverdata.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '636'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'directory'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_ad_avd.id
            ]
          }
        ]
      }
      {
        action: {
          type: 'Allow'
        }
        name: 'lti-avd'
        priority: 1000
        ruleCollectionType: 'FirewallPolicyFilterRuleCollection'
        rules: [
          {
            destinationAddresses: []
            destinationFqdns: [
              'azuv-lti-recast.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '3389'
              '3391'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'ofs-recast'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'global.azure-devices-provisioning.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'devbox-global.azure-devices-provisioning.net'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-prod-prna01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'devbox-hm-iot-in-prod-prna01.azure-devices.net'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-2-prod-prna01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'devbox-hm-iot-in-2-prod-prna01.azure-devices.net'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-3-prod-prna01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'devbox-hm-iot-in-3-prod-prna01.azure-devices.net'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-4-prod-prna01.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'devbox-hm-iot-in-4-prod-prna01.azure-devices.net'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'hm-iot-in-prod-prna02.azure-devices.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '5671'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'devbox-hm-iot-in-prod-prna02.azure-devices.net'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '51.5.0.0/16'
              '20.202.0.0/16'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3478'
            ]
            ipProtocols: [
              'UDP'
            ]
            name: 'devbox-stun.azure.com'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-cst01.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '3389'
              '3391'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'ofs-dcv-cst01-rdp'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: []
            destinationIpGroups: [
              ipg_dcs.id
            ]
            destinationPorts: [
              '88'
              '389'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'ofs-dcv-cst01-rdp-auth'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-cst01.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '8083'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ofs-dcv-cst01-web'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'ftp.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ftp.pike.com'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '129.153.177.3'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-sandbox-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '132.145.213.25'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-dev-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '132.226.43.165'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-uat-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '129.80.84.12'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-gold-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '129.213.121.82'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '22'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'oci-prd-ssh'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.50.11.31'
              '10.50.12.71'
              '10.50.11.33'
              '10.50.11.34'
              '10.50.11.141'
              '10.50.11.142'
              '10.50.11.143'
              '10.50.11.144'
              '10.50.11.145'
              '10.50.11.146'
              '10.50.11.147'
              '10.50.11.148'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3389'
              '3391'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'ofs-uip-rdp'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'pikeedwdevtestsynapseaws-ondemand.sql.azuresynapse.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-edw-sql-syn-dev'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'syn-ws-edw-uat-eastus-001-ondemand.sql.azuresynapse.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-edw-sql-syn-uat'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'syn-ws-edw-prod-eastus-001-ondemand.sql.azuresynapse.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-edw-sql-syn-prod'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.50.10.77'
              '10.50.14.77'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3389'
              '3391'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: '1im-rdp'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.50.11.20'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-sql'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.240.54.68'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3000'
              '443'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ofs-talos-web'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.240.54.69'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3389'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'ofs-elk-rdp'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'azuv-dmzsql.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'AZUV-DMZSQL'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'SQL2k19-intlpro.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'LTI-SQL2K19-INTLPRO'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '192.168.55.0/24'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '5900'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-mac'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'AZUV-DC01.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '88'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-shared-network-kerberos'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'AZUV-DC01.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '389'
              '636'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-shared-network-ldap'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'MTAV-FILE01.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '445'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-shared-network-smb'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'edw-sql-sl-dev.database.windows.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-edw-sql-sl-dev'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'Pikedynamics.crm.dynamics.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'Pikedynamics.crm.prd'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'Pikedynamics-uat.crm.dynamics.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'Pikedynamics-uat'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'Pikedynamics-qa.crm.dynamics.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'Pikedynamics-qa'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'Pikedynamics-dev.crm.dynamics.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'Pikedynamics-dev.crm.dynamics.com'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.40.2.4'
              '10.1.2.136'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3389'
              '3391'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'azuv-dmzwebstg'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.1.2.17'
              '10.1.2.22'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-dmzsqlcl01-prd'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '10.1.2.135'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-dmzsql-patch'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-sqlclstg01.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-dcv-sqlclstg01.pike.com'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'edw-sql-sl-prod.database.windows.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-edw-sql-sl-prod'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'edw-sql-sl-uat.database.windows.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-edw-sql-sl-uat'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'edwsqlmidev.0dd63690be26.database.windows.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-edw-sql-mi-dev'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'edwsqlmiuat.8d8fcc3cdfe9.database.windows.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-edw-sql-mi-uat'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'edwsqlmiprod.0114a35c653a.database.windows.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-edw-sql-mi-prd'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'fs-oicprd1int1-pikeocipaas-ia.integration.us-ashburn-1.ocp.oraclecloud.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '10173'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'lti-fs-oicprd1int1'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '147.154.55.166'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '10173'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-fs-oicprd1int'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'SQL2K17-AG1L.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-db-safetyforms'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'DCV-FAppSQL.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-db-fappsql'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '89.193.156.104'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '1433'
              '27017'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-db-mongodb'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'safeapp-dev-shard-00-00.6roso.mongodb.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
              '27017'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-db-mongodb1-dev'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'safeapp-dev-shard-00-01.6roso.mongodb.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
              '27017'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-db-mongodb2-dev'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'safeapp-dev-shard-00-02.6roso.mongodb.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
              '27017'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-db-mongodb3-dev'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'safeapp-prod-shard-00-00.6roso.mongodb.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
              '27017'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-db-mongodb1-prd'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'safeapp-prod-shard-00-01.6roso.mongodb.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
              '27017'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-db-mongodb2-prd'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'safeapp-prod-shard-00-02.6roso.mongodb.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
              '27017'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-db-mongodb3-prd'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '20.127.144.141'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3389'
              '3391'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-safeapp-dev'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'pikedevelopmentenvironm-shard-00-01.vpyu4.azure.mongodb.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
              '27017'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-safeapp'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'pikedevelopmentenvironm-shard-00-02.vpyu4.azure.mongodb.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
              '27017'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'lti-safeapp-1'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-dmzsql01.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'dcv-dmzsql01'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'sql-pike-crew-audit-dev.database.windows.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'crew-audit-dev-sql'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '*'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '443'
            ]
            ipProtocols: [
              'UDP'
            ]
            name: 'allow-quic'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'pop1-ccans.mycontactcenter.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '80'
              '443'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'callcenteragent-ccans'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'pop1-ccaws.mycontactcenter.net'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '80'
              '443'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'callcenteragent-ccaws'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'sql2k19-intldev.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'sql2k19-intldev'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: [
              '*'
            ]
            destinationFqdns: []
            destinationIpGroups: []
            destinationPorts: [
              '3377'
            ]
            ipProtocols: [
              'TCP'
            ]
            name: 'take-control'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'DCV-ATPBI-GW-DEV.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '3389'
              '443'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'ATP-BI'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_avd_hosts_subnets.id
              ipg_alithya_avd_hosts_subnets.id
            ]
          }
          {
            destinationAddresses: []
            destinationFqdns: [
              'dcv-intlsql.pike.com'
            ]
            destinationIpGroups: []
            destinationPorts: [
              '1433'
            ]
            ipProtocols: [
              'TCP'
              'UDP'
            ]
            name: 'Ultipro'
            ruleType: 'NetworkRule'
            sourceAddresses: []
            sourceIpGroups: [
              ipg_lti_ad_avd.id
              ipg_lti_avd_hosts_subnets.id
            ]
          }
        ]
      }
    ]
  }
}

// MDM's rule collection group, in its own file so it can be applied alone
// (see fw-rcg-mdm.bicep). After the other groups: a firewall policy takes
// one rule collection group write at a time.
module fwRcgMdm 'fw-rcg-mdm.bicep' = {
  name: 'fw-rcg-mdm'
  params: {
    firewallPolicyName: pol_fw_hub.name
  }
  dependsOn: [
    pol_fw_hub_DefaultApplicationRuleCollectionGroup
    pol_fw_hub_engineering
    pol_fw_hub_Microsoft365
    pol_fw_hub_Office365
    pol_fw_hub_rmt
    pol_fw_hub_units_billing_uat
    pol_fw_hub_jha
    pol_fw_hub_ofs_avd
    pol_fw_hub_rpa
    pol_fw_hub_hexaware_avd
    pol_fw_hub_DefaultNetworkRuleCollectionGroup
    pol_fw_hub_lti_avd
  ]
}

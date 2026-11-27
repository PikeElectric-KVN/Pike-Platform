// workloads/sb-database-team/nonprod/rg-cicd-sql-arc/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-cicd-sql-arc' (b9ac9bb4-1cae-41c6-abff-3429a5b6c563), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (809 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   12  arc-machine: an on-prem server registered by the Connected Machine agent, not created by ARM; its properties (osInstallDate, agent version, status) are agent telemetry, and the agent re-registers them. The prefix match also covers the machine's children: extensions, licenseProfiles and runcommands. runcommands matter most -- each one is an imperative script that already ran on the server (IT Infrastructure has 151, on domain controllers, SQL, file and print servers), so a template that declared them would re-execute them on a later deploy
//   19  arc-sql-instance: a SQL Server instance, database or availability group discovered on an Arc-connected machine by the SQL Server extension, not created by ARM. Its properties are inventory and telemetry (edition, version, patch level, last inventory upload) and the extension re-reports them. Same shape as arc-machine, one layer up: the machine is the projection of the server, this is the projection of what is running on it
//   44  inline-duplicate: also declared inline in its parent; the inline form is kept
//   4  key-vault-key: key material is generated in the vault and can't be expressed in code (the export omits kty and keyOps, so the template wouldn't even round-trip), and declaring a key resource creates a new key version rather than describing the existing one
//   687  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   39  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand
//   4  secret: secrets never belong in code; values are managed outside Git

resource kv_cicd_sql 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'kv-cicd-sql'
  properties: {
    accessPolicies: [
      {
        objectId: '901abee2-fcd4-4bc9-bad5-5eb39cc26ad2'
        permissions: {
          certificates: [
            'Get'
            'List'
          ]
          keys: [
            'Sign'
          ]
          secrets: [
            'Get'
            'List'
          ]
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '856bee01-4898-4917-82f5-543da8485852'
        permissions: {
          certificates: [
            'Get'
            'List'
          ]
          keys: [
            'Sign'
          ]
          secrets: [
            'List'
            'Get'
          ]
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '41568dc1-1082-47f3-a006-d2f59f828283'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '7293d456-b12c-4787-b34a-e85ebe9ba028'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
            'Purge'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
            'Encrypt'
            'Decrypt'
            'UnwrapKey'
            'WrapKey'
            'Verify'
            'Sign'
            'Purge'
            'Release'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'Purge'
          ]
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
    ]
    enableRbacAuthorization: false
    enableSoftDelete: true
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: false
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://kv-cicd-sql.vault.azure.net/'
  }
}

resource nsg_dcv_cisqldev_dr 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'westus2'
  name: 'nsg-dcv-cisqldev-dr'
  properties: {
    securityRules: [
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-dcv-cisqldev-dr',
          'allow_tds_inbound'
        )
        name: 'allow_tds_inbound'
        properties: {
          access: 'Allow'
          description: 'Allow access to data via TDS'
          destinationAddressPrefix: '10.0.0.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1000
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-dcv-cisqldev-dr',
          'allow_redirect_inbound'
        )
        name: 'allow_redirect_inbound'
        properties: {
          access: 'Allow'
          description: 'Allow inbound TDS redirect traffic to Managed Instance inside the virtual network'
          destinationAddressPrefix: '10.0.0.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '11000-11999'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1100
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-dcv-cisqldev-dr',
          'allow_geodr_inbound'
        )
        name: 'allow_geodr_inbound'
        properties: {
          access: 'Allow'
          description: 'Allow inbound GeoDR traffic inside the virtual network'
          destinationAddressPrefix: '10.0.0.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '5022'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1200
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-dcv-cisqldev-dr',
          'deny_all_inbound'
        )
        name: 'deny_all_inbound'
        properties: {
          access: 'Deny'
          description: 'Deny all other inbound traffic'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4096
          protocol: '*'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-dcv-cisqldev-dr',
          'allow_linkedserver_outbound'
        )
        name: 'allow_linkedserver_outbound'
        properties: {
          access: 'Allow'
          description: 'Allow outbound linked server traffic inside the virtual network'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 1000
          protocol: 'Tcp'
          sourceAddressPrefix: '10.0.0.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-dcv-cisqldev-dr',
          'allow_redirect_outbound'
        )
        name: 'allow_redirect_outbound'
        properties: {
          access: 'Allow'
          description: 'Allow outbound TDS redirect traffic from Managed Instance inside the virtual network'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationAddressPrefixes: []
          destinationPortRange: '11000-11999'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 1100
          protocol: 'Tcp'
          sourceAddressPrefix: '10.0.0.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-dcv-cisqldev-dr',
          'allow_geodr_outbound'
        )
        name: 'allow_geodr_outbound'
        properties: {
          access: 'Allow'
          description: 'Allow outbound GeoDR traffic inside the virtual network'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationAddressPrefixes: []
          destinationPortRange: '5022'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 1200
          protocol: 'Tcp'
          sourceAddressPrefix: '10.0.0.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-dcv-cisqldev-dr',
          'allow_privatelink_outbound'
        )
        name: 'allow_privatelink_outbound'
        properties: {
          access: 'Allow'
          description: 'Allow outbound Private Link traffic inside the virtual network'
          destinationAddressPrefix: 'VirtualNetwork'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 1300
          protocol: 'Tcp'
          sourceAddressPrefix: '10.0.0.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-dcv-cisqldev-dr',
          'allow_azurecloud_outbound'
        )
        name: 'allow_azurecloud_outbound'
        properties: {
          access: 'Allow'
          description: 'Allow outbound traffic to Azure Cloud, port 443'
          destinationAddressPrefix: 'AzureCloud'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 1400
          protocol: 'Tcp'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-dcv-cisqldev-dr',
          'deny_all_outbound'
        )
        name: 'deny_all_outbound'
        properties: {
          access: 'Deny'
          description: 'Deny all other outbound traffic'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4096
          protocol: '*'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-dcv-cisqldev-dr',
          'public_endpoint_inbound'
        )
        name: 'public_endpoint_inbound'
        properties: {
          access: 'Allow'
          description: 'Allow inbound traffic to Managed Instance through public endpoint'
          destinationAddressPrefix: '10.0.0.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '3342'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1300
          protocol: 'Tcp'
          sourceAddressPrefix: 'Internet'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-dcv-cisqldev-dr',
          'Microsoft.Sql-managedInstances_UseOnly_mi-healthprobe-in-10-0-0-0-24-v11'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-healthprobe-in-10-0-0-0-24-v11'
        properties: {
          access: 'Allow'
          description: 'Allow Azure Load Balancer inbound traffic'
          destinationAddressPrefix: '10.0.0.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 100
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
          'nsg-dcv-cisqldev-dr',
          'Microsoft.Sql-managedInstances_UseOnly_mi-internal-in-10-0-0-0-24-v11'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-internal-in-10-0-0-0-24-v11'
        properties: {
          access: 'Allow'
          description: 'Allow MI internal inbound traffic'
          destinationAddressPrefix: '10.0.0.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 101
          protocol: '*'
          sourceAddressPrefix: '10.0.0.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-dcv-cisqldev-dr',
          'Microsoft.Sql-managedInstances_UseOnly_mi-aad-out-10-0-0-0-24-v11'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-aad-out-10-0-0-0-24-v11'
        properties: {
          access: 'Allow'
          description: 'Allow communication with Azure Active Directory over https'
          destinationAddressPrefix: 'AzureActiveDirectory'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 101
          protocol: 'Tcp'
          sourceAddressPrefix: '10.0.0.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-dcv-cisqldev-dr',
          'Microsoft.Sql-managedInstances_UseOnly_mi-onedsc-out-10-0-0-0-24-v11'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-onedsc-out-10-0-0-0-24-v11'
        properties: {
          access: 'Allow'
          description: 'Allow communication with the One DS Collector over https'
          destinationAddressPrefix: 'OneDsCollector'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 102
          protocol: 'Tcp'
          sourceAddressPrefix: '10.0.0.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-dcv-cisqldev-dr',
          'Microsoft.Sql-managedInstances_UseOnly_mi-internal-out-10-0-0-0-24-v11'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-internal-out-10-0-0-0-24-v11'
        properties: {
          access: 'Allow'
          description: 'Allow MI internal outbound traffic'
          destinationAddressPrefix: '10.0.0.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 103
          protocol: '*'
          sourceAddressPrefix: '10.0.0.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-dcv-cisqldev-dr',
          'Microsoft.Sql-managedInstances_UseOnly_mi-strg-p-out-10-0-0-0-24-v11'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-strg-p-out-10-0-0-0-24-v11'
        properties: {
          access: 'Allow'
          description: 'Allow outbound communication with storage over HTTPS'
          destinationAddressPrefix: 'Storage.westus2'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 104
          protocol: '*'
          sourceAddressPrefix: '10.0.0.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-dcv-cisqldev-dr',
          'Microsoft.Sql-managedInstances_UseOnly_mi-strg-s-out-10-0-0-0-24-v11'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-strg-s-out-10-0-0-0-24-v11'
        properties: {
          access: 'Allow'
          description: 'Allow outbound communication with storage over HTTPS'
          destinationAddressPrefix: 'Storage.westcentralus'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 105
          protocol: '*'
          sourceAddressPrefix: '10.0.0.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'nsg-dcv-cisqldev-dr',
          'Microsoft.Sql-managedInstances_UseOnly_mi-optional-azure-out-10-0-0-0-24'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-optional-azure-out-10-0-0-0-24'
        properties: {
          access: 'Allow'
          description: 'Allow AzureCloud outbound https traffic'
          destinationAddressPrefix: 'AzureCloud'
          destinationAddressPrefixes: []
          destinationPortRange: '443'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 100
          protocol: 'Tcp'
          sourceAddressPrefix: '10.0.0.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
  tags: {
    'cbfd82a5-d5a8-4db5-8136-931ebd905f95': 'Arc_HybridLinkContextPane'
  }
}

resource rt_dcv_cisqldev_dr 'Microsoft.Network/routeTables@2025-07-01' = {
  location: 'westus2'
  name: 'rt-dcv-cisqldev-dr'
  properties: {
    disableBgpRoutePropagation: false
    routes: [
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-dcv-cisqldev-dr', 'SqlManagement_0')
        name: 'SqlManagement_0'
        properties: {
          addressPrefix: '65.55.188.0/24'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-dcv-cisqldev-dr', 'SqlManagement_1')
        name: 'SqlManagement_1'
        properties: {
          addressPrefix: '207.68.190.32/27'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-dcv-cisqldev-dr', 'SqlManagement_2')
        name: 'SqlManagement_2'
        properties: {
          addressPrefix: '13.106.78.32/27'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-dcv-cisqldev-dr', 'SqlManagement_3')
        name: 'SqlManagement_3'
        properties: {
          addressPrefix: '13.106.174.32/27'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-dcv-cisqldev-dr', 'SqlManagement_4')
        name: 'SqlManagement_4'
        properties: {
          addressPrefix: '13.106.4.96/27'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-dcv-cisqldev-dr', 'SqlManagement_5')
        name: 'SqlManagement_5'
        properties: {
          addressPrefix: '104.214.108.80/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-dcv-cisqldev-dr', 'SqlManagement_6')
        name: 'SqlManagement_6'
        properties: {
          addressPrefix: '52.179.184.76/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-dcv-cisqldev-dr', 'SqlManagement_7')
        name: 'SqlManagement_7'
        properties: {
          addressPrefix: '52.187.116.202/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-dcv-cisqldev-dr', 'SqlManagement_8')
        name: 'SqlManagement_8'
        properties: {
          addressPrefix: '52.177.202.6/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-dcv-cisqldev-dr', 'SqlManagement_9')
        name: 'SqlManagement_9'
        properties: {
          addressPrefix: '13.66.226.202/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-dcv-cisqldev-dr', 'SqlManagement_10')
        name: 'SqlManagement_10'
        properties: {
          addressPrefix: '13.66.140.96/27'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-dcv-cisqldev-dr', 'SqlManagement_11')
        name: 'SqlManagement_11'
        properties: {
          addressPrefix: '40.78.242.192/27'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-dcv-cisqldev-dr', 'SqlManagement_12')
        name: 'SqlManagement_12'
        properties: {
          addressPrefix: '40.78.250.128/27'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-dcv-cisqldev-dr', 'SqlManagement_13')
        name: 'SqlManagement_13'
        properties: {
          addressPrefix: '13.78.181.246/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-dcv-cisqldev-dr', 'SqlManagement_14')
        name: 'SqlManagement_14'
        properties: {
          addressPrefix: '40.65.124.161/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-dcv-cisqldev-dr', 'SqlManagement_15')
        name: 'SqlManagement_15'
        properties: {
          addressPrefix: '13.66.230.240/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId('Microsoft.Network/routeTables/routes', 'rt-dcv-cisqldev-dr', 'SqlManagement_16')
        name: 'SqlManagement_16'
        properties: {
          addressPrefix: '104.40.19.34/32'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rt-dcv-cisqldev-dr',
          'Microsoft.Sql-managedInstances_UseOnly_subnet-10-0-0-0-24-to-vnetlocal'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_subnet-10-0-0-0-24-to-vnetlocal'
        properties: {
          addressPrefix: '10.0.0.0/24'
          nextHopType: 'VnetLocal'
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rt-dcv-cisqldev-dr',
          'Microsoft.Sql-managedInstances_UseOnly_mi-AzureActiveDirectory'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-AzureActiveDirectory'
        properties: {
          addressPrefix: 'AzureActiveDirectory'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rt-dcv-cisqldev-dr',
          'Microsoft.Sql-managedInstances_UseOnly_mi-OneDsCollector'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-OneDsCollector'
        properties: {
          addressPrefix: 'OneDsCollector'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rt-dcv-cisqldev-dr',
          'Microsoft.Sql-managedInstances_UseOnly_mi-Storage.westus2'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-Storage.westus2'
        properties: {
          addressPrefix: 'Storage.westus2'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rt-dcv-cisqldev-dr',
          'Microsoft.Sql-managedInstances_UseOnly_mi-Storage.westcentralus'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_mi-Storage.westcentralus'
        properties: {
          addressPrefix: 'Storage.westcentralus'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rt-dcv-cisqldev-dr',
          'Microsoft.Sql-managedInstances_UseOnly_optional-AzureCloud.westus2'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_optional-AzureCloud.westus2'
        properties: {
          addressPrefix: 'AzureCloud.westus2'
          nextHopType: 'Internet'
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/routeTables/routes',
          'rt-dcv-cisqldev-dr',
          'Microsoft.Sql-managedInstances_UseOnly_optional-AzureCloud.westcentralus'
        )
        name: 'Microsoft.Sql-managedInstances_UseOnly_optional-AzureCloud.westcentralus'
        properties: {
          addressPrefix: 'AzureCloud.westcentralus'
          nextHopType: 'Internet'
        }
      }
    ]
  }
  tags: {
    'cbfd82a5-d5a8-4db5-8136-931ebd905f95': 'Arc_HybridLinkContextPane'
  }
}

resource la_cicd_sql_arc 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'la-cicd-sql-arc'
  properties: {
    features: {
      enableLogAccessUsingOnlyResourcePermissions: true
      legacy: 0
      searchVersion: 1
    }
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
    retentionInDays: 30
    sku: {
      name: 'pergb2018'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource vnet_dcv_cisqldev_dr 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'westus2'
  name: 'vnet-dcv-cisqldev-dr'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '10.0.0.0/16'
      ]
    }
    enableDdosProtection: false
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'vnet-dcv-cisqldev-dr', 'ManagedInstance')
        name: 'ManagedInstance'
        properties: {
          addressPrefix: '10.0.0.0/24'
          delegations: [
            {
              id: '${resourceId('Microsoft.Network/virtualNetworks/subnets','vnet-dcv-cisqldev-dr','ManagedInstance')}/delegations/dlg-dcv-cisqldev-dr'
              name: 'dlg-dcv-cisqldev-dr'
              properties: {
                serviceName: 'Microsoft.Sql/managedInstances'
              }
              type: 'Microsoft.Network/virtualNetworks/subnets/delegations'
            }
          ]
          networkSecurityGroup: {
            id: nsg_dcv_cisqldev_dr.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
          routeTable: {
            id: rt_dcv_cisqldev_dr.id
          }
        }
      }
    ]
    virtualNetworkPeerings: []
  }
  tags: {
    'cbfd82a5-d5a8-4db5-8136-931ebd905f95': 'Arc_HybridLinkContextPane'
  }
}

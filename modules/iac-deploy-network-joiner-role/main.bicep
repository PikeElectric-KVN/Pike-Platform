// pike-platform :: modules/iac-deploy-network-joiner-role
// A custom role that lets a workload deploy identity ATTACH resources to
// network it doesn't own, and nothing else: join a subnet, and point a
// resource at a private DNS zone. No write to any VNet, subnet, peering,
// route, NSG or DNS record.
//
// joinViaServiceEndpoint (added 2026-11-13, #349 SS-5): a storage account
// whose firewall allows a subnet by service endpoint (pdf-extractor's
// non-prod session shares allow snet-cae-<tier>) is a linked access check
// on that subnet on every write of the account, as subnets/join is for a
// resource placed in it.
//
// Why (found 2026-10-30, granting id-iac-deploy-workloads-nonprod on
// rg-mdm-dev): the unit's Container Apps environment and its
// VNet-integrated Postgres sit in subnets of the shared VNet in
// rg-mdm-shared, and Postgres registers in the hub's
// privatelink.postgres.database.azure.com zone (Shared Services). Each
// is a "linked access check" on the OTHER resource:
// virtualNetworks/subnets/join/action on the subnet and
// privateDnsZones/join/action on the zone. Contributor on rg-mdm-dev
// never reaches either, and the built-in roles that do (Network
// Contributor, Private DNS Zone Contributor) also let the holder change
// the VNet or the zone, which the shared network's owners (the cloud
// team, deploying rg-mdm-shared and the hub under their own access)
// didn't agree to.
//
// Assign it at the narrowest scope that works: the one VNet resource,
// the one zone resource. Same pattern as modules/iac-deploy-rbac-grantor-role
// (ADR-0008 decision B): a narrow custom role, not a broad built-in one.
//
// Bootstrap: deployed once per tenant at mg-pikeroot by a cloud team
// lead under their own access (docs/runbooks/pipeline-identities.md),
// never by a pipeline identity.

targetScope = 'managementGroup'

@description('Role display name. Unique in the tenant.')
param roleName string = 'Pike IaC Deploy Network Joiner'

@description('Where the role can be assigned. Defaults to this management group, so it covers every subscription under it.')
param assignableScopes array = [
  managementGroup().id
]

var actions = [
  'Microsoft.Network/virtualNetworks/read'
  'Microsoft.Network/virtualNetworks/subnets/read'
  'Microsoft.Network/virtualNetworks/subnets/join/action'
  'Microsoft.Network/virtualNetworks/subnets/joinViaServiceEndpoint/action'
  'Microsoft.Network/privateDnsZones/read'
  'Microsoft.Network/privateDnsZones/join/action'
]

resource role 'Microsoft.Authorization/roleDefinitions@2022-04-01' = {
  name: guid(managementGroup().id, roleName)
  properties: {
    roleName: roleName
    description: 'Join a subnet and use a private DNS zone (linked access checks) only. No write to any network resource. Assign at the one VNet or zone resource, not its resource group. Managed by pike-platform (ADR-0008 decision B pattern).'
    type: 'CustomRole'
    permissions: [
      {
        actions: actions
        notActions: []
      }
    ]
    assignableScopes: assignableScopes
  }
}

@description('Role definition GUID: the networkJoinerRoleGuid parameter of modules/iac-deploy-workloads-nonprod-rg-grant.')
output roleDefinitionGuid string = role.name

@description('Full resource ID of the role definition.')
output roleDefinitionId string = role.id

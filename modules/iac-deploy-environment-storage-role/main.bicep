// pike-platform :: modules/iac-deploy-environment-storage-role
// A custom role that lets a workload deploy identity register, change and
// remove storage on a Container Apps environment it doesn't own, and
// nothing else: no change to the environment itself, its apps, its
// certificates or its network.
//
// Why (docs/plans/app-session-share.md D3, accepted 2026-11-12): an app's
// NFS session share is mounted through a storage registration on the
// domain's shared environment (Microsoft.App/managedEnvironments/storages).
// The environment's resource group is a cloud-team deploy, so the
// pipeline has no write there. The built-in role that reaches storages,
// Container Apps Contributor, would also let it change the environment
// and every app in it.
//
// Assign it at the narrowest scope that works: the one environment
// resource. Same pattern as modules/iac-deploy-network-joiner-role
// (ADR-0008 decision B): a narrow custom role, not a broad built-in one.
//
// Bootstrap: deployed once per tenant at mg-pikeroot by a cloud team
// lead under their own access (docs/runbooks/pipeline-identities.md),
// never by a pipeline identity.

targetScope = 'managementGroup'

@description('Role display name. Unique in the tenant.')
param roleName string = 'Pike IaC Deploy Environment Storage'

@description('Where the role can be assigned. Defaults to this management group, so it covers every subscription under it.')
param assignableScopes array = [
  managementGroup().id
]

var actions = [
  'Microsoft.App/managedEnvironments/read'
  'Microsoft.App/managedEnvironments/storages/read'
  'Microsoft.App/managedEnvironments/storages/write'
  'Microsoft.App/managedEnvironments/storages/delete'
]

resource role 'Microsoft.Authorization/roleDefinitions@2022-04-01' = {
  name: guid(managementGroup().id, roleName)
  properties: {
    roleName: roleName
    description: 'Read a Container Apps environment and manage its storage registrations only. No write to the environment or its apps. Assign at the one environment resource, not its resource group. Managed by pike-platform (ADR-0008 decision B pattern).'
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

@description('Role definition GUID: the environmentStorageRoleGuid parameter of modules/iac-deploy-workloads-prod-rg-grant.')
output roleDefinitionGuid string = role.name

@description('Full resource ID of the role definition.')
output roleDefinitionId string = role.id

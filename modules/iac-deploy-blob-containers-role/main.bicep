// pike-platform :: modules/iac-deploy-blob-containers-role
// A custom role that lets a workload deploy identity create, read and
// update blob CONTAINERS on a storage account, and nothing else.
//
// Why (plan S-3, 2026-11-10): a request's storage section adds its
// containers to the domain tier's account, which a cloud-team unit owns
// (modules/app-storage, one account per domain and tier). A container is
// a control-plane child of the account, so the deploy identity needs
// blobServices/containers/write there. The plan rules out Contributor on
// the account: it could change the account's network rules, re-enable
// shared keys and list them. Storage Blob Data Contributor carries the
// container write too, but also every blob in every container. This role
// has the container actions only: no data actions, no account settings,
// no keys, and no delete (removing a container is the cloud team's, the
// same rule as a request's detach).
//
// Assign it on the account only, next to the RBAC Grantor conditioned to
// the two blob data roles on the account and Pike IaC Deploy Deployment
// Records on its resource group
// (modules/iac-deploy-workloads-nonprod-rg-grant, storageAccounts).
//
// Bootstrap: deployed once per tenant at mg-pikeroot by a cloud team
// lead under their own access (docs/runbooks/pipeline-identities.md),
// never by a pipeline identity.

targetScope = 'managementGroup'

@description('Role display name. Unique in the tenant. Changing it changes the role GUID (it seeds guid()), so treat it as fixed once deployed.')
param roleName string = 'Pike IaC Deploy Blob Containers'

@description('Where the role can be assigned. Defaults to this management group, so it covers every subscription under it.')
param assignableScopes array = [
  managementGroup().id
]

var actions = [
  'Microsoft.Storage/storageAccounts/read'
  'Microsoft.Storage/storageAccounts/blobServices/read'
  'Microsoft.Storage/storageAccounts/blobServices/containers/read'
  'Microsoft.Storage/storageAccounts/blobServices/containers/write'
]

resource role 'Microsoft.Authorization/roleDefinitions@2022-04-01' = {
  name: guid(managementGroup().id, roleName)
  properties: {
    roleName: roleName
    description: 'Create, read and update blob containers on a storage account only. No blob data, no account settings, no keys, no delete. Assign on the domain tier\'s account a request\'s storage section deploys into. Managed by pike-platform (plan S-3).'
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

@description('Role definition GUID: the blobContainersRoleGuid parameter of modules/iac-deploy-workloads-nonprod-rg-grant.')
output roleDefinitionGuid string = role.name

@description('Full resource ID of the role definition.')
output roleDefinitionId string = role.id

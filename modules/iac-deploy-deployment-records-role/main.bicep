// pike-platform :: modules/iac-deploy-deployment-records-role
// A custom role that lets a workload deploy identity create, read and
// cancel deployment RECORDS in a resource group, and nothing else.
//
// Why (found 2026-11-06, plan A4): a request's messaging section puts its
// queues, topics and data-plane grants on the domain's Service Bus
// namespace, which usually lives in another resource group (G1). Bicep
// runs that cross-RG module as a Microsoft.Resources/deployments resource
// AT THE TARGET RESOURCE GROUP, so the deploy identity needs
// deployments/write there, even though everything the module creates is
// on the namespace. A grant on the namespace alone can't satisfy it
// (same finding as modules/iac-deploy-rbac-grantor-role, 2026-10-02).
//
// Why not the RBAC Grantor at that RG: it also carries
// workspaces/sharedkeys/action, and a domain's Log Analytics workspace
// may sit in the same RG as its namespace. Why not Contributor there:
// that's a pipeline deploy of a shared RG, which the cloud team keeps.
//
// Deployment records are low-risk on their own: a deployment runs with
// the caller's permissions, so this adds no ability to create or change
// any resource. Assign it at the namespace's resource group only, next to
// Contributor and the conditioned Grantor on the namespace itself
// (modules/iac-deploy-workloads-nonprod-rg-grant, serviceBusNamespaces).
//
// Bootstrap: deployed once per tenant at mg-pikeroot by a cloud team
// lead under their own access (docs/runbooks/pipeline-identities.md),
// never by a pipeline identity.

targetScope = 'managementGroup'

@description('Role display name. Unique in the tenant. Changing it changes the role GUID (it seeds guid()), so treat it as fixed once deployed.')
param roleName string = 'Pike IaC Deploy Deployment Records'

@description('Where the role can be assigned. Defaults to this management group, so it covers every subscription under it.')
param assignableScopes array = [
  managementGroup().id
]

var actions = [
  'Microsoft.Resources/deployments/write'
  'Microsoft.Resources/deployments/read'
  'Microsoft.Resources/deployments/cancel/action'
  'Microsoft.Resources/deployments/operationstatuses/read'
]

resource role 'Microsoft.Authorization/roleDefinitions@2022-04-01' = {
  name: guid(managementGroup().id, roleName)
  properties: {
    roleName: roleName
    description: 'Create, read and cancel deployment records in a resource group only. Grants no resource access: a deployment runs with the caller\'s own permissions. Assign at the resource group a cross-RG module deploys into. Managed by pike-platform (plan A4).'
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

@description('Role definition GUID: the deploymentRecordsRoleGuid parameter of modules/iac-deploy-workloads-nonprod-rg-grant.')
output roleDefinitionGuid string = role.name

@description('Full resource ID of the role definition.')
output roleDefinitionId string = role.id

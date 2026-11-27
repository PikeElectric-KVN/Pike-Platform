// pike-platform :: modules/iac-deploy-log-destination-role
// A custom role that lets a workload deploy identity POINT a resource's
// logs at a Log Analytics workspace it doesn't own, and nothing else:
// read the workspace, and the shared-keys action Azure checks when a
// diagnostic setting (or a workspace-based Application Insights) names a
// workspace as its destination. No write to the workspace, its tables,
// saved searches or settings, and no query access to the data in it.
//
// Why (ADR-0014, 2026-11-18): every app unit sends its Key Vault and
// Postgres diagnostics, and its Application Insights, to its band's
// central workspace (law-platform-nonprod / law-platform-prod in Shared
// Services, rg-platform-logs). Contributor on the app's own resource
// group never reaches a workspace in another subscription, and the
// built-in roles that do (Log Analytics Contributor) also let the holder
// change the workspace. The repo already found sharedKeys/action
// necessary for a cross-RG workspace on 2026-10-02
// (modules/iac-deploy-rbac-grantor-role).
//
// sharedKeys/action returns the workspace's keys, which can send data to
// it. That's the access Azure requires for the linked check; assigning it
// at the one workspace resource, to the one deploy identity of that band,
// keeps it as narrow as Azure allows.
//
// Assign it at the narrowest scope that works: the one workspace
// resource (modules/iac-deploy-log-destination-grant). Same pattern as
// modules/iac-deploy-network-joiner-role (ADR-0008 decision B): a narrow
// custom role, not a broad built-in one.
//
// Bootstrap: deployed once per tenant at mg-pikeroot by a cloud team lead
// under their own access (docs/runbooks/pipeline-identities.md), never by
// a pipeline identity.

targetScope = 'managementGroup'

@description('Role display name. Unique in the tenant.')
param roleName string = 'Pike IaC Deploy Log Destination'

@description('Where the role can be assigned. Defaults to this management group, so it covers every subscription under it.')
param assignableScopes array = [
  managementGroup().id
]

var actions = [
  'Microsoft.OperationalInsights/workspaces/read'
  'Microsoft.OperationalInsights/workspaces/sharedKeys/action'
]

resource role 'Microsoft.Authorization/roleDefinitions@2022-04-01' = {
  name: guid(managementGroup().id, roleName)
  properties: {
    roleName: roleName
    description: 'Send diagnostics and workspace-based Application Insights to a Log Analytics workspace (read + shared-keys linked check) only. No write to the workspace, no query of its data. Assign at the one workspace resource. Managed by pike-platform (ADR-0014, ADR-0008 decision B pattern).'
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

@description('Role definition GUID: the logDestinationRoleGuid parameter of modules/iac-deploy-log-destination-grant.')
output roleDefinitionGuid string = role.name

@description('Full resource ID of the role definition.')
output roleDefinitionId string = role.id

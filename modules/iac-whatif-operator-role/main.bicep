// pike-platform :: modules/iac-whatif-operator-role
// ADR-0008 decision A: the custom role that lets plan identities run
// `what-if` without any write access. Paired with the built-in Reader
// role, it's everything a plan identity needs, and nothing more.
//
// Exactly the two actions Microsoft's Azure Landing Zones accelerator
// grants its own What-If role (Azure/accelerator-bootstrap-modules,
// alz/github/variables.tf). Callers must run what-if with
// `--validation-level providerNoRbac`, which ci/what-if-gate/run-gate.sh
// does (#78); default validation would also check that the caller could
// deploy, which this role deliberately can't.
//
// Deployed once at a management group (ADR-0008: eventually Pike Root),
// so the definition can be assigned at any subscription or RG below it.
// A role definition is a tenant-level object, so there's one per tenant,
// not one per subscription. Deploying it is a landing-zone-level change
// (gated, AGENTS.md section 2): a cloud team lead runs it by hand per
// docs/runbooks/pipeline-identities.md until landing-zone/ units deploy.

targetScope = 'managementGroup'

@description('Display name of the custom role. Changing it changes the role GUID (it seeds guid()), so treat it as fixed once deployed.')
param roleName string = 'Pike IaC What-If Operator'

@description('Where the role may be assigned. Default: this management group and everything under it. Azure allows at most one management group here.')
param assignableScopes array = [
  managementGroup().id
]

var actions = [
  'Microsoft.Resources/deployments/whatIf/action'
  'Microsoft.Resources/deployments/validate/action'
]

resource role 'Microsoft.Authorization/roleDefinitions@2022-04-01' = {
  name: guid(managementGroup().id, roleName)
  properties: {
    roleName: roleName
    description: 'Run ARM/Bicep what-if and template validation only; no write access. Pair with Reader. Callers must use --validation-level providerNoRbac. Managed by pike-platform (ADR-0008).'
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

@description('Role definition GUID. Pass this to identity modules (whatIfOperatorRoleDefinitionGuid); role assignments reference it by subscriptionResourceId().')
output roleDefinitionGuid string = role.name

@description('Full resource ID of the role definition.')
output roleDefinitionId string = role.id

// pike-platform :: modules/iac-pim-operator-role
// The custom role id-iac-pim uses to apply ci/pim/ access files: make a
// group eligible for an Azure role (PIM for Azure resources), remove that
// eligibility, and set the role's activation policy. Nothing else: it
// can't create standing role assignments, write any resource, or read
// data.
//
// Why not a built-in role: User Access Administrator and Role Based
// Access Control Administrator both include roleAssignments/write, which
// would let the identity grant standing access too. This role reaches
// only the PIM resource types.
//
// What it can still do, stated plainly: eligibility requests take no ABAC
// condition (unlike the RBAC Grantor's roleAssignments/write), so wherever
// this role is assigned the identity can make any principal eligible for
// any role and change that role's approval rule. Its guardrails are
// outside the role: the identity trusts only the `pim` GitHub environment
// (main only, approval required), and it only applies reviewed
// ci/pim/*.json files.
//
// Deployed once at mg-pikeroot by a cloud team lead, by hand, like the
// other ADR-0008 roles (docs/runbooks/pipeline-identities.md, "PIM
// identity"). A role definition is a tenant-level object.

targetScope = 'managementGroup'

@description('Display name of the custom role. Changing it changes the role GUID (it seeds guid()), so treat it as fixed once deployed.')
param roleName string = 'Pike IaC PIM Operator'

@description('Where the role may be assigned. Default: this management group and everything under it. Azure allows at most one management group here.')
param assignableScopes array = [
  managementGroup().id
]

var actions = [
  'Microsoft.Authorization/roleDefinitions/read'
  'Microsoft.Authorization/roleEligibilityScheduleRequests/read'
  'Microsoft.Authorization/roleEligibilityScheduleRequests/write'
  'Microsoft.Authorization/roleEligibilityScheduleRequests/cancel/action'
  'Microsoft.Authorization/roleEligibilitySchedules/read'
  'Microsoft.Authorization/roleEligibilityScheduleInstances/read'
  'Microsoft.Authorization/roleManagementPolicies/read'
  'Microsoft.Authorization/roleManagementPolicies/write'
  'Microsoft.Authorization/roleManagementPolicies/approvalRule/action'
  'Microsoft.Authorization/roleManagementPolicyAssignments/read'
]

resource role 'Microsoft.Authorization/roleDefinitions@2022-04-01' = {
  name: guid(managementGroup().id, roleName)
  properties: {
    roleName: roleName
    description: 'Manage PIM eligibility and activation policies for Azure roles only; no standing role assignments, no resource writes, no data access. Managed by pike-platform (ci/pim/).'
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

@description('Role definition GUID. Pass this to modules/iac-pim-operator-grant instances (pimOperatorRoleGuid).')
output roleDefinitionGuid string = role.name

@description('Full resource ID of the role definition.')
output roleDefinitionId string = role.id

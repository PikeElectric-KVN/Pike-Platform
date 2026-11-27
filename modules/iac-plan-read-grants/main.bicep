// pike-platform :: modules/iac-plan-read-grants
// Read access for a plan identity (ADR-0008: Reader + Pike IaC What-If
// Operator) on the adopted estate, so what-if can run on every adopted
// unit. Until now these grants were applied by hand per
// docs/runbooks/pipeline-identities.md and recorded in GAPS.md #64; this
// module holds them in code instead.
//
// Read-only: Reader plus the What-If Operator custom role, which allows
// only deployments/whatIf and deployments/validate. Nothing here can
// change a resource.
//
// Scoping rule (runbook, "Grant the plan identity read access on adopted
// subscriptions"): grant at a management group once every subscription
// under it is adopted, otherwise per subscription.
//
// Two What-If Operator definitions exist, with identical actions:
//   - 'Pike IaC What-If Operator', assignable under mg-pikeroot;
//   - 'Pike IaC What-If Operator (Tenant Root)', for scopes outside
//     mg-pikeroot's subtree (directly under the tenant root, mg-disabled,
//     mg-electriccode). Mark those with outsidePikeRoot: true.
//
// Deployed by hand at the tenant root management group, under a role that
// can write role assignments there (instances/*.bicepparam headers carry
// the command). Never a pipeline identity: no pipeline identity can grant
// RBAC outside its own workload RGs.
//
// An identity that already holds a hand-made assignment at one of these
// scopes fails with RoleAssignmentExists (names here are deterministic).
// Remove the hand-made one first, or leave that scope out.

targetScope = 'managementGroup'

@description('Principal (object) ID of the plan identity to grant.')
param principalId string

@description('GUID of \'Pike IaC What-If Operator\' (assignable under mg-pikeroot).')
param whatIfOperatorRoleGuid string

@description('GUID of \'Pike IaC What-If Operator (Tenant Root)\' (assignable anywhere under the tenant root).')
param whatIfOperatorTenantRootRoleGuid string

@description('Management groups to grant: { name: string, outsidePikeRoot: bool? }.')
param managementGroups array = []

@description('Subscriptions to grant, for those whose management group is not fully adopted: { id: string, outsidePikeRoot: bool? }.')
param subscriptions array = []

module mgGrants 'grant-mg.bicep' = [for mg in managementGroups: {
  name: take('plan-read-${mg.name}', 64)
  scope: managementGroup(mg.name)
  params: {
    principalId: principalId
    whatIfRoleGuid: (mg.?outsidePikeRoot ?? false) ? whatIfOperatorTenantRootRoleGuid : whatIfOperatorRoleGuid
  }
}]

module subGrants 'grant-sub.bicep' = [for sub in subscriptions: {
  name: take('plan-read-${sub.id}', 64)
  scope: subscription(sub.id)
  params: {
    principalId: principalId
    whatIfRoleGuid: (sub.?outsidePikeRoot ?? false) ? whatIfOperatorTenantRootRoleGuid : whatIfOperatorRoleGuid
  }
}]

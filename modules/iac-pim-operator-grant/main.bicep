// pike-platform :: modules/iac-pim-operator-grant
// Gives id-iac-pim the Pike IaC PIM Operator role on ONE subscription, so
// ci/pim/reconcile.py can manage PIM eligibility and activation policies
// there. One assignment, at subscription scope, nothing else: no
// Contributor, no Reader, no standing role-assignment rights.
//
// One instance per subscription that has a ci/pim/ access file
// (instances/<domain>-<stage>.bicepparam). modules/pipeline-identity.tests.ps1
// checks each instance against the file's subscription.
//
// Applied by hand: a cloud team lead deploys each reviewed instance at
// subscription scope under their own access, never a pipeline identity and
// never an agent (docs/runbooks/pipeline-identities.md, "PIM identity").
// Prod RBAC stays a human step (ADR-0008 decision C).

targetScope = 'subscription'

@description('Principal ID of id-iac-pim (modules/iac-pim-identity\'s principalId output).')
param pimPrincipalId string

@description('GUID of the Pike IaC PIM Operator role (modules/iac-pim-operator-role).')
param pimOperatorRoleGuid string

@description('Live name of a hand-made assignment to adopt. Empty uses the deterministic name.')
param assignmentName string = ''

var roleDefinitionId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', pimOperatorRoleGuid)

resource grant 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: empty(assignmentName) ? guid(subscription().id, pimPrincipalId, roleDefinitionId) : assignmentName
  properties: {
    principalId: pimPrincipalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: roleDefinitionId
    description: 'id-iac-pim: manage PIM eligibility and activation policy (ci/pim/). Applied by hand, modules/iac-pim-operator-grant.'
  }
}

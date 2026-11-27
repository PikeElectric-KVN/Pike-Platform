// Nested, subscription-scoped submodule — Bicep requires this pattern
// (a module with its own targetScope, invoked with `scope:`) to deploy
// a resource at a different scope than the calling file's own scope.
// Identical to modules/tier0-agent-identity's own copy — not shared
// via a common module, matching this repo's existing precedent of
// each identity module carrying its own copy rather than a shared
// dependency between distinct-identity modules.
targetScope = 'subscription'

param principalId string
param roleDefinitionId string
param roleAssignmentName string

resource roleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: roleAssignmentName
  properties: {
    principalId: principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', roleDefinitionId)
  }
}

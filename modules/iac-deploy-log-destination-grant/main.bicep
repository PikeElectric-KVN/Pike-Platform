// pike-platform :: modules/iac-deploy-log-destination-grant
// Pike IaC Deploy Log Destination (modules/iac-deploy-log-destination-role)
// on ONE central Log Analytics workspace, at the workspace resource (not
// its resource group), for ONE band's workload deploy identity (ADR-0014).
//
// Deployed by hand by a cloud team lead into rg-platform-logs (Shared
// Services), once per band, after the workspaces exist:
// docs/runbooks/pipeline-identities.md, "Let a band's deploy identity log
// to its central workspace". Never by a pipeline identity (ADR-0008
// decision C).

targetScope = 'resourceGroup'

@description('The band\'s central workspace: law-platform-nonprod or law-platform-prod.')
@allowed([
  'law-platform-nonprod'
  'law-platform-prod'
])
param workspaceName string

@description('Principal ID of that band\'s workload deploy identity (id-iac-deploy-workloads-nonprod or -prod).')
param deployPrincipalId string

@description('GUID of the Pike IaC Deploy Log Destination role (modules/iac-deploy-log-destination-role\'s roleDefinitionGuid output).')
param logDestinationRoleGuid string

resource workspace 'Microsoft.OperationalInsights/workspaces@2025-07-01' existing = {
  name: workspaceName
}

resource logDestination 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(workspace.id, deployPrincipalId, 'LogDestination')
  scope: workspace
  properties: {
    principalId: deployPrincipalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', logDestinationRoleGuid)
  }
}

// pike-platform :: modules/iac-deploy-workloads-nonprod-rg-grant/developer-read.bicep
// Standing read for an app team's developers in non-prod (Joel,
// 2026-11-16): a request's `developers` group gets Reader on the app's own
// resource group, or Log Analytics Reader on the domain tier's workspace
// (at the workspace resource, not its resource group). Called by main.bicep
// twice, scoped to the app RG and to the workspace's RG.
//
// The roles are fixed here, never passed in: nothing an instance sets can
// make this assign a write, data-plane, Key Vault or secret role. The
// principal is always an Entra group (principalType Group), which is also
// what id-iac-onboard-nonprod's condition requires for these two roles
// (modules/iac-onboard-nonprod-grant, developerWorkspaces).
// modules/pipeline-identity.tests.ps1 pins all of that.

targetScope = 'resourceGroup'

@description('Object ID of the request\'s developers Entra group.')
param principalId string

@description('Log Analytics workspace in this resource group: Log Analytics Reader on it. Empty: Reader on this resource group instead.')
param workspaceName string = ''

var readerRoleId = 'acdd72a7-3385-48ef-bd42-f606fba81ae7'
var logAnalyticsReaderRoleId = '73c42c96-874c-492b-b04d-ab87d138a893'

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = if (!empty(workspaceName)) {
  name: workspaceName
}

resource resourceGroupReader 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (empty(workspaceName)) {
  name: guid(resourceGroup().id, principalId, readerRoleId)
  properties: {
    principalId: principalId
    principalType: 'Group'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', readerRoleId)
    description: 'Developers: standing read on the app resource group (non-prod). Rendered from the workload request by pike-platform.'
  }
}

resource workspaceReader 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (!empty(workspaceName)) {
  name: guid(workspace.id, principalId, logAnalyticsReaderRoleId)
  scope: workspace
  properties: {
    principalId: principalId
    principalType: 'Group'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', logAnalyticsReaderRoleId)
    description: 'Developers: Log Analytics Reader on the domain tier workspace (non-prod). Rendered from the workload request by pike-platform.'
  }
}

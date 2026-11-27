// pike-platform :: modules/iac-onboard-nonprod-grant/workspace-grantor.bicep
// Pike IaC Onboarding Grantor on ONE Log Analytics workspace, conditioned
// (ABAC): a role assignment write passes only when its role is Log
// Analytics Reader AND its principal is an Entra group. That's the
// developers' read a rendered grant instance makes on its domain tier's
// workspace (iac-deploy-workloads-nonprod-rg-grant/developer-read.bicep;
// Joel, 2026-11-16), which the subscription-wide Grantor doesn't cover.
// Called by main.bicep, once per developerWorkspaces entry.

targetScope = 'resourceGroup'

param workspaceName string
param onboardPrincipalId string
param onboardingGrantorRoleGuid string

var logAnalyticsReaderRoleId = '73c42c96-874c-492b-b04d-ab87d138a893'
var condition = '((!(ActionMatches{\'Microsoft.Authorization/roleAssignments/write\'})) OR (@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${logAnalyticsReaderRoleId}} AND @Request[Microsoft.Authorization/roleAssignments:PrincipalType] ForAnyOfAnyValues:StringEqualsIgnoreCase {\'Group\'}))'

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' existing = {
  name: workspaceName
}

resource grantor 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(workspace.id, onboardPrincipalId, 'OnboardingGrantorDeveloperLogs')
  scope: workspace
  properties: {
    principalId: onboardPrincipalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', onboardingGrantorRoleGuid)
    conditionVersion: '2.0'
    condition: condition
  }
}

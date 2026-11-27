// pike-platform :: modules/iac-deploy-workloads-nonprod-rg-grant/environment-reader.bicep
// Reader on one Container Apps environment, at the environment resource
// (not its resource group), for the deploy identity and, when given, the
// plan identity. A unit whose job alerts are log alerts on the environment
// (modules/alerts-job-runs) needs it: Azure requires read on a log alert's
// scope to create the rule (Joel, 2026-11-20: the resource, not the RG).
// Read only: no write to the environment, its apps or its jobs.
// Called by the prod and non-prod grants' main.bicep, scoped to the
// environment's RG. Assignment names are deterministic per environment and
// principal, so every unit of a tier sharing the deploy identity makes the
// same assignment, and deploying it again changes nothing.

targetScope = 'resourceGroup'

param deployPrincipalId string
param planPrincipalId string = ''
param environmentName string

var readerRoleId = 'acdd72a7-3385-48ef-bd42-f606fba81ae7'

resource environment 'Microsoft.App/managedEnvironments@2024-03-01' existing = {
  name: environmentName
}

resource deployReader 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(environment.id, deployPrincipalId, readerRoleId)
  scope: environment
  properties: {
    principalId: deployPrincipalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', readerRoleId)
  }
}

resource planReader 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (!empty(planPrincipalId)) {
  name: guid(environment.id, planPrincipalId, readerRoleId)
  scope: environment
  properties: {
    principalId: planPrincipalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', readerRoleId)
  }
}

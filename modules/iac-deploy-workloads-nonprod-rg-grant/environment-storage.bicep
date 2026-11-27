// pike-platform :: modules/iac-deploy-workloads-nonprod-rg-grant/environment-storage.bicep
// Pike IaC Deploy Environment Storage on one Container Apps environment,
// at the environment resource (not its resource group), so the unit can
// register its session share there (docs/plans/app-session-share.md D3).
// Called by the prod and non-prod grants' main.bicep, scoped to the
// environment's RG.

targetScope = 'resourceGroup'

param principalId string
param environmentName string
param environmentStorageRoleGuid string

resource environment 'Microsoft.App/managedEnvironments@2024-03-01' existing = {
  name: environmentName
}

resource storage 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(environment.id, principalId, 'EnvironmentStorage')
  scope: environment
  properties: {
    principalId: principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', environmentStorageRoleGuid)
  }
}

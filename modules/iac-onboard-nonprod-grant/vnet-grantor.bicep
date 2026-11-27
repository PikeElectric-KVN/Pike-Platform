// pike-platform :: modules/iac-onboard-nonprod-grant/vnet-grantor.bicep
// Pike IaC Onboarding Grantor on ONE VNet, conditioned (ABAC): a role
// assignment write passes only when its role is Pike IaC Deploy Network
// Joiner AND its principal is the deploy identity. That's the VNet join a
// grant instance's shared group makes (rg-grants.bicep's vnetJoiner),
// which the subscription-wide Grantor's four roles don't cover. Called by
// main.bicep, once per vnetJoins entry.

targetScope = 'resourceGroup'

param vnetName string
param onboardPrincipalId string
param onboardingGrantorRoleGuid string
param networkJoinerRoleGuid string
param deployPrincipalId string

var condition = '((!(ActionMatches{\'Microsoft.Authorization/roleAssignments/write\'})) OR (@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${networkJoinerRoleGuid}} AND @Request[Microsoft.Authorization/roleAssignments:PrincipalId] ForAnyOfAnyValues:GuidEquals {${deployPrincipalId}}))'

resource vnet 'Microsoft.Network/virtualNetworks@2024-01-01' existing = {
  name: vnetName
}

resource grantor 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(vnet.id, onboardPrincipalId, 'OnboardingGrantorNetworkJoiner')
  scope: vnet
  properties: {
    principalId: onboardPrincipalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', onboardingGrantorRoleGuid)
    conditionVersion: '2.0'
    condition: condition
  }
}

// pike-platform :: modules/iac-deploy-workloads-nonprod-rg-grant/rg-grants.bicep
// The grants for one resource group. Called by main.bicep: once for the
// app RG (Contributor + conditioned Grantor), once for the shared RG
// (conditioned Grantor, optional VNet join). See main.bicep's header.

targetScope = 'resourceGroup'

param principalId string

@description('Built-in Contributor GUID to grant on this RG, or empty for none.')
param contributorRoleId string = ''

param grantorRoleGuid string

@description('Role definition GUIDs the condition allows. Empty skips the Grantor assignment.')
param grantableRoleIds string[] = []

@description('VNet in this RG to grant Network Joiner on, or empty.')
param vnetName string = ''
param networkJoinerRoleGuid string = ''

param planPrincipalId string = ''
param whatIfOperatorRoleGuid string = ''

@description('Live names of assignments made by hand before this RG was codified (keys: contributor, grantor, vnetJoiner, planReader, planWhatIf), so the template adopts them. Azure refuses a second assignment of the same role to the same principal at the same scope, so a new name would fail, not duplicate. Missing keys use the deterministic default.')
param assignmentNames object = {}

var readerRoleId = 'acdd72a7-3385-48ef-bd42-f606fba81ae7'

// Same condition shape as docs/runbooks/pipeline-identities.md: any
// action other than roleAssignments/write passes; a roleAssignments/write
// passes only for an allowlisted role definition.
var grantorCondition = '((!(ActionMatches{\'Microsoft.Authorization/roleAssignments/write\'})) OR (@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${join(grantableRoleIds, ', ')}}))'

resource contributor 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (!empty(contributorRoleId)) {
  name: assignmentNames.?contributor ?? guid(resourceGroup().id, principalId, 'Contributor')
  properties: {
    principalId: principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', contributorRoleId)
  }
}

resource grantor 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (!empty(grantableRoleIds)) {
  name: assignmentNames.?grantor ?? guid(resourceGroup().id, principalId, 'RbacGrantor')
  properties: {
    principalId: principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', grantorRoleGuid)
    conditionVersion: '2.0'
    condition: grantorCondition
  }
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-01-01' existing = if (!empty(vnetName)) {
  name: empty(vnetName) ? 'none' : vnetName
}

resource vnetJoiner 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (!empty(vnetName)) {
  name: assignmentNames.?vnetJoiner ?? guid(vnet.id, principalId, 'NetworkJoiner')
  scope: vnet
  properties: {
    principalId: principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', networkJoinerRoleGuid)
  }
}

resource planReader 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (!empty(planPrincipalId)) {
  name: assignmentNames.?planReader ?? guid(resourceGroup().id, planPrincipalId, 'Reader')
  properties: {
    principalId: planPrincipalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', readerRoleId)
  }
}

resource planWhatIf 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (!empty(planPrincipalId)) {
  name: assignmentNames.?planWhatIf ?? guid(resourceGroup().id, planPrincipalId, 'WhatIfOperator')
  properties: {
    principalId: planPrincipalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', whatIfOperatorRoleGuid)
  }
}

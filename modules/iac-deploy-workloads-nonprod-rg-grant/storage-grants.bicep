// pike-platform :: modules/iac-deploy-workloads-nonprod-rg-grant/storage-grants.bicep
// The grants for one domain storage account (plan S-3). Called by
// main.bicep once per storageAccounts entry, deployed into the account's
// resource group:
//
//   account  Pike IaC Deploy Blob Containers, so the unit's storage module
//            can create its containers. Container actions only: never
//            Contributor on the account (its network and key settings
//            stay the cloud team's).
//   account  Pike IaC Deploy RBAC Grantor, conditioned (ABAC) to Storage
//            Blob Data Reader and Contributor, and no other role. Fixed
//            here, not a parameter: no instance can widen it.
//   its RG   Pike IaC Deploy Deployment Records, for the cross-RG
//            module's deployment record. No resource access in the RG.

targetScope = 'resourceGroup'

param principalId string

param accountName string

param grantorRoleGuid string

param blobContainersRoleGuid string

param deploymentRecordsRoleGuid string

@description('Live names of assignments made by hand, so the template adopts them (keys: blobContainers, grantor, deploymentRecords). Missing keys use the deterministic default.')
param assignmentNames object = {}

// The only roles the deploy identity may assign on the account and its
// containers: what modules/storage-account/containers.bicep assigns.
var blobDataRoleIds = [
  '2a2b9908-6ea1-4ae2-8e65-a410df84e7d1' // Storage Blob Data Reader
  'ba92f5b4-2d11-453d-a403-e96b0029c9fe' // Storage Blob Data Contributor
]

// Same condition shape as rg-grants.bicep.
var grantorCondition = '((!(ActionMatches{\'Microsoft.Authorization/roleAssignments/write\'})) OR (@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${join(blobDataRoleIds, ', ')}}))'

resource account 'Microsoft.Storage/storageAccounts@2024-01-01' existing = {
  name: accountName
}

resource blobContainers 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: assignmentNames.?blobContainers ?? guid(account.id, principalId, 'BlobContainers')
  scope: account
  properties: {
    principalId: principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', blobContainersRoleGuid)
  }
}

resource grantor 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: assignmentNames.?grantor ?? guid(account.id, principalId, 'RbacGrantor')
  scope: account
  properties: {
    principalId: principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', grantorRoleGuid)
    conditionVersion: '2.0'
    condition: grantorCondition
  }
}

resource deploymentRecords 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: assignmentNames.?deploymentRecords ?? guid(resourceGroup().id, principalId, 'DeploymentRecords')
  properties: {
    principalId: principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', deploymentRecordsRoleGuid)
  }
}

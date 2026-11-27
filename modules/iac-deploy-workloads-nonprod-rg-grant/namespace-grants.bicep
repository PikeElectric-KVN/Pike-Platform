// pike-platform :: modules/iac-deploy-workloads-nonprod-rg-grant/namespace-grants.bicep
// The grants for one domain Service Bus namespace (plan A4, decided with
// Joel 2026-11-06). Called by main.bicep once per serviceBusNamespaces
// entry, deployed into the namespace's resource group:
//
//   namespace  Contributor, so the unit's messaging module can create
//              queues, topics and subscriptions on it.
//   namespace  Pike IaC Deploy RBAC Grantor, conditioned (ABAC) to Azure
//              Service Bus Data Sender and Data Receiver, and no other
//              role. Fixed here, not a parameter: no instance can widen it.
//   its RG     Pike IaC Deploy Deployment Records, for the cross-RG
//              module's deployment record. No resource access in the RG.

targetScope = 'resourceGroup'

param principalId string

param namespaceName string

param grantorRoleGuid string

param deploymentRecordsRoleGuid string

@description('Live names of assignments made by hand, so the template adopts them (keys: contributor, grantor, deploymentRecords). Missing keys use the deterministic default.')
param assignmentNames object = {}

var contributorRoleId = 'b24988ac-6180-42a0-ab88-20f7382dd24c'

// The only roles the deploy identity may assign on the namespace and its
// entities: what modules/service-bus/entities.bicep assigns.
var serviceBusDataRoleIds = [
  '69a216fc-b8fb-44d8-bc22-1f3c2cd27a39' // Azure Service Bus Data Sender
  '4f6d3b9b-027b-4f4c-9142-0e5a2a2247e0' // Azure Service Bus Data Receiver
]

// Same condition shape as rg-grants.bicep.
var grantorCondition = '((!(ActionMatches{\'Microsoft.Authorization/roleAssignments/write\'})) OR (@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${join(serviceBusDataRoleIds, ', ')}}))'

resource namespace 'Microsoft.ServiceBus/namespaces@2024-01-01' existing = {
  name: namespaceName
}

resource contributor 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: assignmentNames.?contributor ?? guid(namespace.id, principalId, 'Contributor')
  scope: namespace
  properties: {
    principalId: principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', contributorRoleId)
  }
}

resource grantor 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: assignmentNames.?grantor ?? guid(namespace.id, principalId, 'RbacGrantor')
  scope: namespace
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

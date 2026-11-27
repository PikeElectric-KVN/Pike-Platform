// pike-platform :: modules/storage-account/containers.bicep
// Blob containers and container-scoped data-plane grants on an account
// that already exists: the child-only entry point for a request's storage
// section (plan S-3, decision G1). A request's own unit adds its
// containers to its domain tier's account (modules/app-storage, in a
// cloud-team unit) by calling this module with
// scope: resourceGroup(<account's resource group>), from the unit's
// generated main.bicep, never from app-platform-stack (its compiled-size
// cap, 2026-11-10).
//
// Native resources, not AVM: AVM's storage-account module always deploys
// the account itself, so calling it to add one container would rewrite
// the account. To keep a container identical whichever entry point
// declares it, it's created as main.bicep creates it (public access None,
// no encryption scope), and role assignment names use AVM's formula,
// guid(container ID, principal ID, role definition ID).
//
// Fixed, not parameters: roles are on the container, never the account,
// and only Storage Blob Data Reader (read) or Contributor (readwrite).

targetScope = 'resourceGroup'

@description('Name of the existing account, e.g. stfieldservicesdeveastus2001. Deploy this module into its resource group.')
param accountName string

@description('Containers to create: 3-63 lowercase letters, numbers and single dashes.')
param containers string[] = []

@description('Data-plane grants on those containers, one per (container, principal, access).')
param grants grantType[] = []

@export()
@description('One component\'s access to one container, as a request\'s storage section renders it. The principal is added by the caller.')
type containerGrantType = {
  container: string
  access: 'read' | 'readwrite'
}

type grantType = {
  container: string
  access: 'read' | 'readwrite'
  @description('Object ID of the component\'s managed identity.')
  principalId: string
}

var catalog = loadJsonContent('../../capabilities/storage/catalog.json')

func roleDefinitionId(access string, levels object) string =>
  subscriptionResourceId('Microsoft.Authorization/roleDefinitions', levels[access].roleDefinitionId)

resource account 'Microsoft.Storage/storageAccounts@2024-01-01' existing = {
  name: accountName

  resource blobService 'blobServices' existing = {
    name: 'default'
  }
}

resource container 'Microsoft.Storage/storageAccounts/blobServices/containers@2024-01-01' = [for name in containers: {
  parent: account::blobService
  name: name
  properties: {
    publicAccess: 'None'
  }
}]

resource grantContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2024-01-01' existing = [for g in grants: {
  parent: account::blobService
  name: g.container
}]

resource roleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = [for (g, i) in grants: {
  name: guid(grantContainer[i].id, g.principalId, roleDefinitionId(g.access, catalog.access))
  scope: grantContainer[i]
  properties: {
    principalId: g.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: roleDefinitionId(g.access, catalog.access)
  }
  dependsOn: [
    container
  ]
}]

output containerNames string[] = containers
// Built from the name, not read from the account: the what-if identity
// may have no read on the account's resource group.
@description('The blob endpoint apps use, e.g. https://stfieldservicesdeveastus2001.blob.core.windows.net/.')
output blobEndpoint string = 'https://${accountName}.blob.${environment().suffixes.storage}/'

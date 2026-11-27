// pike-platform :: modules/iac-deploy-workloads-nonprod-rg-grant/zone-join.bicep
// Network Joiner on one private DNS zone, at the zone resource (not its
// resource group). Called by main.bicep, scoped to the zone's RG, which
// may be in another subscription (the hub's rg-dns-privatelink).

targetScope = 'resourceGroup'

param principalId string
param zoneName string
param networkJoinerRoleGuid string

resource zone 'Microsoft.Network/privateDnsZones@2020-06-01' existing = {
  name: zoneName
}

resource joiner 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(zone.id, principalId, 'NetworkJoiner')
  scope: zone
  properties: {
    principalId: principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', networkJoinerRoleGuid)
  }
}

// pike-platform :: modules/iac-deploy-workloads-nonprod-rg-grant/zone-joins.bicep
// Only the DNS-zone part of main.bicep: Network Joiner for the deploy
// identity on each private DNS zone, which may be in another subscription
// (the hub's). For a pipeline-applied instance (PIPELINE-APPLIED header),
// whose applier, id-iac-onboard-nonprod, has no rights outside the unit's
// subscription. Instances in zone-instances/ are a cloud team lead's
// deploy at subscription scope, never a pipeline identity's.
//
// Same module, same deployment names and the same assignment names
// (guid(zone, principal, 'NetworkJoiner')) as main.bicep's zoneGrants, so
// moving a zone from main.bicep's instance to here changes nothing.

targetScope = 'subscription'

@description('Principal ID of id-iac-deploy-workloads-nonprod.')
param deployPrincipalId string

@description('GUID of the Pike IaC Deploy Network Joiner role.')
param networkJoinerRoleGuid string

@description('Resource IDs of the private DNS zones the unit\'s resources use (any subscription).')
@minLength(1)
param privateDnsZoneIds string[]

module zoneGrants 'zone-join.bicep' = [for zoneId in privateDnsZoneIds: {
  name: take('grant-zone-join-${last(split(zoneId, '/'))}', 64)
  scope: resourceGroup(split(zoneId, '/')[2], split(zoneId, '/')[4])
  params: {
    principalId: deployPrincipalId
    zoneName: last(split(zoneId, '/'))
    networkJoinerRoleGuid: networkJoinerRoleGuid
  }
}]

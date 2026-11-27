// pike-platform :: modules/domain-platform/band.bicep
// A domain's platform for one band (new-domain plan A-3): the band's
// container registry (ADR-0004: one per domain and band, shared by the
// band's tiers). It sits in the domain's shared resource group beside
// modules/domain-network. The per-tier pieces are tier.bicep and
// tier-services.bicep.
//
// Factored out of workloads/mdm/nonprod/rg-mdm-shared without changing what
// it deploys: the nested deployment keeps the name that unit used
// ('registry'), so the AVM deployment under it is unchanged too.
targetScope = 'resourceGroup'

@description('Domain slug, used in resource names.')
param workloadName string

@description('The band, as modules/container-registry names it.')
@allowed(['non-prod', 'prod'])
param registryEnvironment string

@description('Workspace the registry sends its diagnostics to.')
param logAnalyticsWorkspaceId string

@description('Principal IDs granted AcrPush (CI identities).')
param registryPushPrincipalIds array = []

@description('Principal IDs granted AcrPull (Container Apps environments).')
param registryPullPrincipalIds array = []

param costCenter string
param owner string
param applicationName string

module registry '../container-registry/main.bicep' = {
  name: 'registry'
  params: {
    domainName: workloadName
    environment: registryEnvironment
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    pushPrincipalIds: registryPushPrincipalIds
    pullPrincipalIds: registryPullPrincipalIds
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

output registryId string = registry.outputs.registryId
output registryName string = registry.outputs.registryName
output registryLoginServer string = registry.outputs.loginServer

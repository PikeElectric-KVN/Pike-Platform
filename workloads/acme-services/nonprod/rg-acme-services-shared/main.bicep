// workloads/acme-services/nonprod/rg-acme-services-shared/main.bicep
// Shared resource group for the acme-services Non-Prod subscription
// (capability-test). One unit per resource group (ADR-0007 decision 3), so
// the two shared components that live here are composed in one template:
//   - the shared non-prod VNet, one delegated subnet per tier (ADR-0001
//     Rule 3, ADR-0005), consumed by rg-acme-services-dev and -qa
//   - the domain-scoped container registry (ADR-0004)
// Was two param files (environments/acme-services/network.bicepparam and
// registry.bicepparam) before ADR-0007 Phase 2; values are unchanged and live
// in main.bicepparam.
targetScope = 'resourceGroup'

@description('Domain slug, used in resource names.')
param workloadName string

@description('Network module environment. The module only allows dev/stg/prod, so dev names the shared non-prod VNet (see main.bicepparam).')
param networkEnvironment string

@description('Registry module environment tier.')
@allowed(['non-prod', 'prod'])
param registryEnvironment string

param addressPrefixes array
param subnets array
param logAnalyticsWorkspaceId string

@description('Principal IDs granted AcrPush (CI identities).')
param registryPushPrincipalIds array = []

@description('Principal IDs granted AcrPull (Container Apps environments).')
param registryPullPrincipalIds array = []

param costCenter string
param owner string
param applicationName string

module network '../../../../modules/network/main.bicep' = {
  name: 'network'
  params: {
    workloadName: workloadName
    environment: networkEnvironment
    addressPrefixes: addressPrefixes
    subnets: subnets
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

module registry '../../../../modules/container-registry/main.bicep' = {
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

output vnetId string = network.outputs.vnetId
output subnetIds object = network.outputs.subnetIds
output registryLoginServer string = registry.outputs.loginServer

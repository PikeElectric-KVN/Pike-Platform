// workloads/field-services/prod/rg-pdf-extractor-prod/main.bicep
// pdf-extractor's prod unit: modules/app-platform-stack (Key Vault, deploy
// identity) and modules/app-session-share (the NFS share its replicas keep
// sign-in sessions on, registered on the environment as
// pdf-extractor-prod-sessions) side by side, with both modules' outputs.
// Two modules for the reason in app-session-share's header: the share's AVM
// module is too big to sit inside the stack (docs/plans/app-session-share.md
// SS-2, #349).

param appName string
param tier string
param logAnalyticsWorkspaceId string
param sharedAcrName string
param sharedAcrResourceGroupName string
param containerAppsEnvironmentName string
param containerAppsEnvironmentResourceGroupName string
param githubOrg string
param githubOrgId string
param githubRepo string
param githubRepoId string
param secretsOfficerPrincipalIds array
param keyVaultPrivateEndpointSubnetId string
param keyVaultPrivateDnsZoneId string
param sessionSharePrivateDnsZoneId string
param costCenter string
param owner string
param applicationName string

module stack '../../../../modules/app-platform-stack/main.bicep' = {
  name: take('deploy-app-platform-stack-${appName}-${tier}', 64)
  params: {
    appName: appName
    tier: tier
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    sharedAcrName: sharedAcrName
    sharedAcrResourceGroupName: sharedAcrResourceGroupName
    containerAppsEnvironmentName: containerAppsEnvironmentName
    containerAppsEnvironmentResourceGroupName: containerAppsEnvironmentResourceGroupName
    githubOrg: githubOrg
    githubOrgId: githubOrgId
    githubRepo: githubRepo
    githubRepoId: githubRepoId
    secretsOfficerPrincipalIds: secretsOfficerPrincipalIds
    keyVaultPrivateEndpointSubnetId: keyVaultPrivateEndpointSubnetId
    keyVaultPrivateDnsZoneId: keyVaultPrivateDnsZoneId
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

// Same snet-pe as the vault's endpoint.
module sessionShare '../../../../modules/app-session-share/main.bicep' = {
  name: take('deploy-app-session-share-${appName}-${tier}', 64)
  params: {
    appName: appName
    tier: tier
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    containerAppsEnvironmentName: containerAppsEnvironmentName
    containerAppsEnvironmentResourceGroupName: containerAppsEnvironmentResourceGroupName
    privateEndpointSubnetId: keyVaultPrivateEndpointSubnetId
    privateDnsZoneId: sessionSharePrivateDnsZoneId
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

output keyVaultName string = stack.outputs.keyVaultName
output keyVaultUri string = stack.outputs.keyVaultUri
output keyVaultId string = stack.outputs.keyVaultId
output deployIdentityClientId string = stack.outputs.deployIdentityClientId
output deployIdentityPrincipalId string = stack.outputs.deployIdentityPrincipalId
output deployIdentityId string = stack.outputs.deployIdentityId
output sessionStorageAccountName string = sessionShare.outputs.storageAccountName
output sessionEnvironmentStorageName string = sessionShare.outputs.environmentStorageName

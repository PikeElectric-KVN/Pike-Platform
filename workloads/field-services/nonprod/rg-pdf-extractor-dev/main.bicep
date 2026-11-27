// workloads/field-services/nonprod/rg-pdf-extractor-dev/main.bicep
// pdf-extractor's dev unit: modules/app-platform-stack (Key Vault, deploy
// identity) and modules/app-session-share/nonprod.bicep (the NFS share its
// replicas keep sign-in sessions on, registered on the environment as
// pdf-extractor-dev-sessions) side by side, as the prod unit does. The share
// was made by hand and is codified as live (docs/plans/app-session-share.md
// SS-5, #349).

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
param sessionShareSubnetId string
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
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

module sessionShare '../../../../modules/app-session-share/nonprod.bicep' = {
  name: take('deploy-app-session-share-${appName}-${tier}', 64)
  params: {
    appName: appName
    tier: tier
    containerAppsEnvironmentName: containerAppsEnvironmentName
    containerAppsEnvironmentResourceGroupName: containerAppsEnvironmentResourceGroupName
    environmentSubnetId: sessionShareSubnetId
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

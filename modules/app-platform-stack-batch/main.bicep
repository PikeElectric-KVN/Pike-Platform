// pike-platform :: modules/app-platform-stack-batch
// Up to `batchSize` components' modules/app-platform-stack, as one nested
// deployment, for a unit that hosts many components in one resource group
// (rg-mdm-dev).
//
// Why a batch: ARM's deployment size limit (about 4 MB) counts a template
// after its copy loops are expanded, and a module call in a loop expands to
// one full copy of the module's template per item. rg-mdm-dev looped
// app-platform-stack (about 147 KB minified) over every component, so each
// component cost about 147 KB of that limit, not the few KB it adds to the
// file: the 22nd component failed DeploymentSizeExceeded (#462, deploy-units
// runs 43916154429 and 43917894851, 2026-11-16). A batch is its own
// deployment with its own limit, and the unit holds one copy of this module
// per batch, so the unit's expanded size grows by batch, not by component.
//
// Nothing in Azure changes by moving a stack into a batch: each stack keeps
// its deployment name (app-stack-<appName>), parameters and resources.
//
// Outputs come back as `stacks`, in the order of `components`, so a caller
// reads component i's as batches[i / batchSize].outputs.stacks[i % batchSize].
targetScope = 'resourceGroup'

@description('The components of this batch, in the caller\'s order. Each: appName, secretsOfficerPrincipalIds, and optional keyVaultToken, writesOwnSecrets and github ({repo, repoId, environment}).')
param components array

@description('Tier, as app-platform-stack takes it.')
param tier string

param logAnalyticsWorkspaceId string
param sharedAcrName string
param sharedAcrResourceGroupName string
param containerAppsEnvironmentName string
param containerAppsEnvironmentResourceGroupName string
param githubOrg string
param githubOrgId string

@description('The unit\'s repo, for components with no `github` override.')
param githubRepo string
param githubRepoId string

param costCenter string
param owner string
param applicationName string

module stacks '../app-platform-stack/main.bicep' = [for component in components: {
  name: 'app-stack-${component.appName}'
  params: {
    appName: component.appName
    tier: tier
    keyVaultAppToken: component.?keyVaultToken ?? ''
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    sharedAcrName: sharedAcrName
    sharedAcrResourceGroupName: sharedAcrResourceGroupName
    containerAppsEnvironmentName: containerAppsEnvironmentName
    containerAppsEnvironmentResourceGroupName: containerAppsEnvironmentResourceGroupName
    githubOrg: githubOrg
    githubOrgId: githubOrgId
    githubRepo: component.?github.?repo ?? githubRepo
    githubRepoId: component.?github.?repoId ?? githubRepoId
    githubEnvironment: component.?github.?environment ?? ''
    secretsOfficerPrincipalIds: component.secretsOfficerPrincipalIds
    identityWritesSecrets: component.?writesOwnSecrets ?? false
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}]

@description('One entry per component, in the order of `components`.')
output stacks array = [for (component, i) in components: {
  appName: component.appName
  keyVaultName: stacks[i].outputs.keyVaultName
  keyVaultUri: stacks[i].outputs.keyVaultUri
  deployIdentityClientId: stacks[i].outputs.deployIdentityClientId
  deployIdentityPrincipalId: stacks[i].outputs.deployIdentityPrincipalId
}]

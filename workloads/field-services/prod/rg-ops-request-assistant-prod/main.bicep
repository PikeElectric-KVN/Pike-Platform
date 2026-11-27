// workloads/field-services/prod/rg-ops-request-assistant-prod/main.bicep
// ops-request-assistant's prod unit: modules/app-platform-stack (Key Vault
// with its private endpoint, deploy identity trusted only from the repo's
// `prod` GitHub environment) and modules/app-database (a new Postgres server,
// psql-ops-request-assistant-prod-eastus2-001, at the catalog's prod-standard
// profile, with id-migrate-ops-request-assistant-prod as its Entra admin)
// side by side, with both modules' outputs.
//
// Hand-written, not rendered from a workload request (F4, 2026-11-16). Its
// non-prod units can't come from a request with a zero-change what-if: each
// declares its adopted Postgres server inline (D4, #395) with password auth
// on, a people group as Entra admin and a hand-made database, which
// modules/app-database doesn't build. So only prod is written here, in the
// shape a request renders (the engine's output for the same inputs, with
// this header), so moving it onto a request later changes nothing in Azure.
//
// The prod server is P3's shape, not the non-prod exception: Entra-only
// (password auth off), the migrate identity as admin, no GitHub credential
// for it in prod. The app reads PGUSER/PGPASSWORD today (GAPS #81), so it
// must sign in with an Entra token before it can use this server; that's
// app work in PikeElectric/ops-request-assistant, not a platform setting.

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
param costCenter string
param owner string
param applicationName string
param postgresDelegatedSubnetId string
param postgresPrivateDnsZoneId string
param postgresSkuName string
param postgresTier string
param postgresHighAvailability ('Disabled' | 'SameZone' | 'ZoneRedundant')
param postgresGeoRedundantBackup ('Disabled' | 'Enabled')
param postgresBackupRetentionDays int
param postgresInstance string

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

module database '../../../../modules/app-database/main.bicep' = {
  name: take('deploy-app-database-${appName}-${tier}', 64)
  params: {
    appName: appName
    tier: tier
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    githubOrg: githubOrg
    githubOrgId: githubOrgId
    githubRepo: githubRepo
    githubRepoId: githubRepoId
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
    postgresDelegatedSubnetId: postgresDelegatedSubnetId
    postgresPrivateDnsZoneId: postgresPrivateDnsZoneId
    postgresSkuName: postgresSkuName
    postgresTier: postgresTier
    postgresHighAvailability: postgresHighAvailability
    postgresGeoRedundantBackup: postgresGeoRedundantBackup
    postgresBackupRetentionDays: postgresBackupRetentionDays
    postgresInstance: postgresInstance
  }
}

output keyVaultName string = stack.outputs.keyVaultName
output keyVaultUri string = stack.outputs.keyVaultUri
output keyVaultId string = stack.outputs.keyVaultId
output deployIdentityClientId string = stack.outputs.deployIdentityClientId
output deployIdentityPrincipalId string = stack.outputs.deployIdentityPrincipalId
output deployIdentityId string = stack.outputs.deployIdentityId
output postgresServerName string = database.outputs.postgresServerName
output postgresServerFqdn string = database.outputs.postgresServerFqdn
output postgresDatabaseName string = database.outputs.postgresDatabaseName
output migrateIdentityClientId string = database.outputs.migrateIdentityClientId
output migrateIdentityPrincipalId string = database.outputs.migrateIdentityPrincipalId

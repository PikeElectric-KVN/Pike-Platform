// pike-platform :: modules/app-database
// An app-tier's Postgres database, beside modules/app-platform-stack (plan
// P3, capabilities/postgresql-flexible-server; Joel's D1, 2026-11-10):
//
//   - UAMI:     id-migrate-<app>-<tier>  (the server's Entra admin; OIDC from
//               the repo's `migrate` environment)
//   - Postgres: psql-<app>-<tier>-eastus2-<instance> via
//               modules/postgresql-flexible-server, that identity as its
//               ServicePrincipal Entra admin, password auth off, VNet only
//
// So the deploy identity and the app's runtime never hold server admin, and
// no person does: MDM's db-migrate pattern without a second component. The
// subnet and zone come from the domain topology, the size from the catalog
// profile; the request never supplies them.
//
// Its own module, not a switch in app-platform-stack (it was one, #387):
// Bicep inlines a module's template even when its condition is false, so the
// switch roughly doubled app-platform-stack's compiled size, and rg-mdm-dev,
// which loops the stack over ~20 components, hit ARM's
// DeploymentSizeExceeded (2026-11-10). A request-generated unit with a
// database gets a wrapper main.bicep that deploys both modules.
//
// The `migrate` federated credential is unused since P3-4 (#391): migrations
// run as a Container Apps job inside the VNet, which takes the identity
// directly (GAPS.md #192). Kept as accepted with that design in non-prod.
// Prod has none (F4, 2026-11-16): an app repo's `migrate` environment has no
// reviewers or branch rules (nothing creates it, and GitHub creates it on
// first use), so a credential there would let any workflow run in the repo
// sign in as the prod server's admin.

@description('Short app name (e.g. "piketrack"), as given to app-platform-stack.')
param appName string

@description('Environment tier, as given to app-platform-stack.')
param tier string

param location string = resourceGroup().location

@description('Resource ID of the Log Analytics workspace for the server\'s diagnostics.')
param logAnalyticsWorkspaceId string

@description('GitHub org name for the migrate identity\'s OIDC subject.')
param githubOrg string

@description('Numeric GitHub org ID (GAPS.md #53).')
param githubOrgId string

@description('App repository name.')
param githubRepo string

@description('Numeric GitHub repository ID (GAPS.md #53).')
param githubRepoId string

param costCenter string
param owner string
param applicationName string

@description('Resource ID of the domain tier\'s Postgres-delegated subnet.')
param postgresDelegatedSubnetId string

@description('Resource ID of the privatelink.postgres.database.azure.com zone linked to that subnet\'s VNet.')
param postgresPrivateDnsZoneId string

@description('Compute SKU from the catalog profile. The default is dev-small\'s.')
param postgresSkuName string = 'Standard_B2s'

@description('Compute tier matching postgresSkuName. The default is dev-small\'s.')
param postgresTier string = 'Burstable'

@description('High availability from the catalog profile. Omitted: modules/postgresql-flexible-server\'s tier-based default.')
param postgresHighAvailability ('Disabled' | 'SameZone' | 'ZoneRedundant')?

@description('Geo-redundant backup from the catalog profile (prod-standard: Enabled). Creation-only. The default is modules/postgresql-flexible-server\'s, so units that don\'t set it don\'t change.')
@allowed(['Disabled', 'Enabled'])
param postgresGeoRedundantBackup string = 'Enabled'

@description('Point-in-time restore window in days from the catalog profile (prod-standard: 35). The default is modules/postgresql-flexible-server\'s.')
@minValue(7)
@maxValue(35)
param postgresBackupRetentionDays int = 7

@description('Availability zone to pin the server to (1, 2 or 3), or -1 (default) to let Azure choose. From the domain tier\'s postgres.availabilityZone, Fixed at creation. Not a fix for Burstable\'s SkuNotAvailable in East US 2 (GAPS.md #196).')
@allowed([-1, 1, 2, 3])
param postgresAvailabilityZone int = -1

@description('Instance suffix of the server name (psql-<appName>-<tier>-eastus2-<instance>).')
param postgresInstance string = '001'

@description('Extensions the app\'s migrations create (the request\'s database.extensions), for the server\'s azure.extensions allow-list. Empty sets nothing.')
param postgresExtensions string[] = []

var migrateIdentityName = 'id-migrate-${appName}-${tier}'

var mandatoryTags = {
  CostCenter: costCenter
  Environment: tier
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

// The server's Entra admin. No role assignments: it signs in to Postgres
// with an Entra token, nothing in ARM. Same numeric OIDC subject format as
// the deploy identity (GAPS.md #53), but the `migrate` environment only, and
// none in prod (header).
module migrateIdentity 'br/public:avm/res/managed-identity/user-assigned-identity:0.6.0' = {
  name: take('deploy-${migrateIdentityName}', 64)
  params: {
    name: migrateIdentityName
    location: location
    tags: mandatoryTags
    federatedIdentityCredentials: tier == 'prod' ? [] : [
      {
        name: 'github-oidc-migrate'
        issuer: 'https://token.actions.githubusercontent.com'
        audiences: ['api://AzureADTokenExchange']
        subject: 'repo:${githubOrg}@${githubOrgId}/${githubRepo}@${githubRepoId}:environment:migrate'
      }
    ]
  }
}

module postgres '../postgresql-flexible-server/main.bicep' = {
  name: take('deploy-postgres-${appName}-${tier}', 64)
  params: {
    workloadName: appName
    environment: tier
    instance: postgresInstance
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    skuName: postgresSkuName
    tier: postgresTier
    highAvailability: postgresHighAvailability
    geoRedundantBackup: postgresGeoRedundantBackup
    backupRetentionDays: postgresBackupRetentionDays
    availabilityZone: postgresAvailabilityZone
    delegatedSubnetId: postgresDelegatedSubnetId
    privateDnsZoneId: postgresPrivateDnsZoneId
    entraAdminGroupId: migrateIdentity.outputs.principalId
    entraAdminGroupName: migrateIdentityName
    entraAdminPrincipalType: 'ServicePrincipal'
    passwordAuthEnabled: false
    extensions: postgresExtensions
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

@description('Name of the Postgres server.')
output postgresServerName string = postgres.outputs.serverName

// A VNet-integrated server keeps its public-cloud name; the private zone
// resolves it inside the VNet.
@description('FQDN of the Postgres server.')
output postgresServerFqdn string = '${postgres.outputs.serverName}.postgres.database.azure.com'

@description('Name of the database created on the server.')
output postgresDatabaseName string = postgres.outputs.databaseName

@description('Client ID of the migrate identity, the server\'s Entra admin: the app repo\'s AZURE_MIGRATE_CLIENT_ID (ci/units/onboard-units.sh --outputs).')
output migrateIdentityClientId string = migrateIdentity.outputs.clientId

@description('Principal ID (Entra object ID) of the migrate identity.')
output migrateIdentityPrincipalId string = migrateIdentity.outputs.principalId

// workloads/field-services/nonprod/rg-ops-request-assistant-uat/main.bicep
// ops-request-assistant's uat tier: modules/app-platform-stack (Key Vault +
// deploy identity, unchanged, same params as before) plus the live Postgres
// server psql-ops-request-assistant-uat-eastus2-001, adopted exactly as it
// runs (Joel's D4, docs/plans/p3-databases-in-requests.md, 2026-11-10).
//
// The server was built 2026-10-03 outside this unit (GAPS.md #81: Entra login
// failed, so the app moved to a native role under the nativeCredentialException
// pattern). It differs from what P3 gives a new app, and stays that way here:
// drift is codified, never reverted. Moving it to P3's shape (migrate identity
// as admin, password auth off) is a separate decision.
//   - password auth Enabled alongside Entra (the app's native role uses it)
//   - Entra admin: the group 'Azure - ops-request-assistant DB Admins'
//   - diagnostics go to the dev workspace (log-fieldservices-dev-eastus2-001),
//     not the uat one: that's how it was set up live, kept as live
//
// Why not modules/postgresql-flexible-server: it always sends
// administratorLoginPassword (newGuid() unless given one), which on a server
// with password auth on would reset the native admin's password on every
// deploy, and it forces the mandatory tag set. So the server is declared
// adoption-style, every value literal as read live (2026-11-10, read-only az
// and `az postgres flexible-server microsoft-entra-admin list`).
// administratorLoginPassword is left out on purpose: the PUT then keeps the
// existing password. Never add it here.
//
// Not declared, on purpose:
//   - server parameters: every 'user-override' value live is service-managed
//     (read-only, SKU-derived buffers, or the same value a module-built PG 18
//     server reports as system-default), none was set by a person
//   - databases postgres, azure_maintenance, azure_sys: created by Azure
//   - firewall rules: none (public network access is Disabled)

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
param officerPrincipalType string
param costCenter string
param owner string
param applicationName string

// The adopted server's native admin login, as live. Immutable. A parameter, not
// a literal here, so PSRule's Azure.Deployment.AdminUsername reads it the way it
// reads modules/postgresql-flexible-server's (no default, set by the unit).
@description('Native admin login of psql-ops-request-assistant-uat-eastus2-001, as live.')
param adoptedServerAdminLogin string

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
    officerPrincipalType: officerPrincipalType
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

resource postgres 'Microsoft.DBforPostgreSQL/flexibleServers@2025-08-01' = {
  name: 'psql-ops-request-assistant-uat-eastus2-001'
  location: 'eastus2'
  sku: {
    name: 'Standard_B2s'
    tier: 'Burstable'
  }
  properties: {
    version: '18'
    administratorLogin: adoptedServerAdminLogin
    authConfig: {
      activeDirectoryAuth: 'Enabled'
      passwordAuth: 'Enabled'
      tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
    availabilityZone: '1'
    backup: {
      backupRetentionDays: 7
      geoRedundantBackup: 'Enabled'
    }
    dataEncryption: {
      type: 'SystemManaged'
    }
    highAvailability: {
      mode: 'Disabled'
    }
    maintenanceWindow: {
      customWindow: 'Enabled'
      dayOfWeek: 0
      startHour: 1
      startMinute: 0
    }
    network: {
      delegatedSubnetResourceId: '/subscriptions/03614ca2-2e7d-4eb7-b2ec-293e243f9dc3/resourceGroups/rg-fieldservices-shared/providers/Microsoft.Network/virtualNetworks/vnet-fieldservices-nonprod-eastus2-001/subnets/snet-postgres-uat'
      privateDnsZoneArmResourceId: '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-dns-privatelink/providers/Microsoft.Network/privateDnsZones/privatelink.postgres.database.azure.com'
      publicNetworkAccess: 'Disabled'
    }
    replica: {
      role: 'Primary'
    }
    replicationRole: 'Primary'
    storage: {
      autoGrow: 'Disabled'
      iops: 120
      storageSizeGB: 32
      tier: 'P4'
      type: 'Premium_LRS'
    }
  }
  tags: {
    Application: 'Ops Request Assistant'
    CostCenter: 'CC-FIELDSERVICES'
    Environment: 'uat'
    ManagedBy: 'pike-platform'
    Owner: 'field-services-team'
  }
}

// The server's children run one at a time, in AVM's order (database, admin,
// threat protection), as modules/postgresql-flexible-server's servers do.
// In parallel, the database and threat protection writes leave the server
// briefly updating, and Azure rejects the Entra admin write meanwhile
// (AadAuthOperationCannotBePerformedWhenServerIsNotAccessible: deploy-units
// run 42860749422, 2026-11-10, all three tiers).
resource postgresAdmin 'Microsoft.DBforPostgreSQL/flexibleServers/administrators@2025-08-01' = {
  parent: postgres
  dependsOn: [postgresDatabase]
  name: 'cb0042e5-02b3-46c8-a949-bb15aad54b73'
  properties: {
    principalName: 'Azure - ops-request-assistant DB Admins'
    principalType: 'Group'
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
  }
}

resource postgresDatabase 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2025-08-01' = {
  parent: postgres
  name: 'ops-request-assistant-db'
  properties: {
    charset: 'UTF8'
    collation: 'en_US.utf8'
  }
}

resource postgresThreatProtection 'Microsoft.DBforPostgreSQL/flexibleServers/advancedThreatProtectionSettings@2025-08-01' = {
  parent: postgres
  dependsOn: [postgresAdmin]
  name: 'Default'
  properties: {
    state: 'Enabled'
  }
}

resource postgresDiagnostics 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  scope: postgres
  name: 'psql-ops-request-assistant-uat-eastus2-001-diagnosticSettings'
  properties: {
    workspaceId: '/subscriptions/03614ca2-2e7d-4eb7-b2ec-293e243f9dc3/resourceGroups/rg-fieldservices-dev/providers/Microsoft.OperationalInsights/workspaces/log-fieldservices-dev-eastus2-001'
    logAnalyticsDestinationType: 'AzureDiagnostics'
    logs: [
      { categoryGroup: 'allLogs', enabled: true }
      { categoryGroup: 'audit', enabled: false }
    ]
    metrics: [
      { category: 'AllMetrics', enabled: true }
    ]
  }
}

// app-platform-stack's outputs, unchanged: ci/units/onboard-units.sh and the
// app repo's environment variables read them from the stack. The adopted
// server isn't a modules/app-database database, so no postgres* outputs.
output keyVaultName string = stack.outputs.keyVaultName
output keyVaultUri string = stack.outputs.keyVaultUri
output keyVaultId string = stack.outputs.keyVaultId
output deployIdentityClientId string = stack.outputs.deployIdentityClientId
output deployIdentityPrincipalId string = stack.outputs.deployIdentityPrincipalId
output deployIdentityId string = stack.outputs.deployIdentityId

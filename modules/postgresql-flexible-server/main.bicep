// pike-platform :: modules/postgresql-flexible-server
// Wraps AVM's PostgreSQL Flexible Server module. Microsoft Entra-only
// authentication is this AVM module's own default (activeDirectoryAuth
// Enabled, passwordAuth Disabled) — kept as the default rather than
// overridden, matching the "no long-lived secrets" posture already
// established for modules/sql-database. VNet-integrated via a
// delegated subnet (this engine's own network model), not a private
// endpoint — see golden-paths/database-request/catalog.md for the
// subnet delegation this requires on modules/network.
//
// passwordAuthEnabled (E17, GAPS.md #41) is a real, deliberate
// exception path, not a silent default — golden-paths/database-
// request/resolve-request.sh only sets it true when a request
// explicitly includes a logged nativeCredentialException. Verified
// directly (Microsoft's own docs) that PostgreSQL Flexible Server
// genuinely supports activeDirectoryAuth+passwordAuth simultaneously
// on the same server — unlike Azure SQL Database's exclusive
// azureADOnlyAuthentication, no second server is needed for this.
// This module still can't create the actual native ROLE itself —
// that's not an ARM resource at all, only a SQL-level object — see
// .github/workflows/database-request.yml's post-deployment step for
// the real mechanism (connect via the Entra admin token, run CREATE
// ROLE, store the password in Key Vault).

@description('Workload name, e.g. "checkout".')
param workloadName string

@allowed(['dev', 'qa', 'uat', 'stg', 'prod'])
param environment string

@description('Azure region short code.')
param regionCode string = 'eastus2'

param instance string = '001'

@description('Resource ID of the central Log Analytics workspace.')
param logAnalyticsWorkspaceId string

@description('Compute SKU name, e.g. Standard_B2s (Burstable) or Standard_D2ds_v5 (GeneralPurpose) — must be one of golden-paths/database-request/catalog.md\'s approved tiers.')
param skuName string

@description('Compute tier matching skuName, e.g. Burstable, GeneralPurpose, MemoryOptimized.')
param tier string

@description('Storage size in GiB. Limited to the Premium SSD sizes Azure offers, each with the performance tier and IOPS Azure assigns it by default (storageDefaults below).')
@allowed([32, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32767])
param storageSizeGB int = 32

@description('High availability: Disabled, SameZone or ZoneRedundant. Omitted (default) keeps the tier-based default: Disabled for Burstable (which has no HA), ZoneRedundant otherwise. Set Disabled for a General Purpose server in dev, where a standby only doubles the cost.')
param highAvailability ('Disabled' | 'SameZone' | 'ZoneRedundant')?

@description('Geo-redundant backup. Creation-only: Azure can\'t turn it on or off on an existing server. The default, Enabled, is what AVM 0.16.1 already sends when this is left out, so existing callers don\'t change; it is set here so an AVM bump can\'t change it for new servers. The database catalog\'s prod-standard sets it explicitly (G5).')
@allowed(['Disabled', 'Enabled'])
param geoRedundantBackup string = 'Enabled'

@description('Point-in-time restore window in days, 7 to 35. The default, 7, is AVM\'s and Azure\'s own default. The database catalog\'s prod-standard sets 35 (G5).')
@minValue(7)
@maxValue(35)
param backupRetentionDays int = 7

@description('Availability zone to pin the server to: 1, 2 or 3, or -1 (default) to let Azure choose. Zone numbers are per subscription (check `az rest .../locations` availabilityZoneMappings). Pinning does not help with SkuNotAvailable for Burstable in East US 2: since about 2026-10-03 Azure refuses every new Burstable server there, in every zone and subscription, whatever the configuration (GAPS.md #196; proven 2026-11-12 with a bare B2s). Use a General Purpose profile there.')
@allowed([-1, 1, 2, 3])
param availabilityZone int = -1

@description('Delegated subnet resource ID (from modules/network) — must already have the Microsoft.DBforPostgreSQL/flexibleServers delegation configured.')
param delegatedSubnetId string

@description('Private DNS zone resource ID for the server\'s VNet-integrated DNS.')
param privateDnsZoneId string

@description('Object ID of the server\'s Entra admin: a group, or a managed identity\'s principal ID (entraAdminPrincipalType). Never an individual user, per least-privilege convention.')
param entraAdminGroupId string

@description('Display name of that group, or the managed identity\'s name.')
param entraAdminGroupName string

@description('Group (default), or ServicePrincipal for a managed identity admin: lets a unit make its own user-assigned identity the admin, fully in code, when no admin group exists yet (MDM, 2026-10-29).')
@allowed(['Group', 'ServicePrincipal'])
param entraAdminPrincipalType string = 'Group'

@description('Tenant ID the Entra admin group belongs to.')
param entraTenantId string = subscription().tenantId

@description('Set true only for a logged nativeCredentialException (E17, GAPS.md #41) — enables password auth alongside the default Entra-only auth. Never flip this without a resolved exception; resolve-request.sh is the only caller that should set it true.')
param passwordAuthEnabled bool = false

@secure()
@description('Native admin login password — only meaningful when passwordAuthEnabled is true. Defaults to a throwaway random value when not explicitly supplied (fine in Entra-only mode, where this login is never usable); a real nativeCredentialException deploy must pass a generated secret here so the login is actually usable afterward.')
param administratorLoginPassword string = newGuid()

@allowed(['16', '17', '18'])
@description('PostgreSQL major version. Explicitly pinned here rather than left to the AVM module\'s own default (confirmed directly against the cached AVM module spec, not assumed: 0.16.1\'s own default is "18", which this module previously inherited implicitly) — bumping the AVM module version for an unrelated reason (a new param, a bug fix) must never silently change a live server\'s engine version as a side effect. Allowed range is deliberately narrower than the AVM module\'s own 11-18: this platform\'s N-1 support window (docs/dependency-version-policy.md) supports the current major (18) and the previous one (17) for new servers. 16 is allowed only because a real server is already running it (`psql-pike-photo-dev`, confirmed live via `az postgres flexible-server list`, 2026-10-21) — not a default for anything new; that server is now two majors back and should be migrated or flagged for the AGENTS.md §5 deprecation process, tracked in GAPS.md.')
param postgresVersion string = '18'

// Azure lets a database user CREATE EXTENSION only for extensions on the
// server's azure.extensions allow-list, which starts empty (UnitTrack's
// citext migration failed on it, 2026-11-16). Empty sets no configuration,
// so a server that doesn't ask keeps whatever it has.
@description('Extensions database users may create: the server\'s azure.extensions parameter. Empty leaves it alone.')
param extensions string[] = []

param costCenter string
param owner string
param applicationName string

var location = resourceGroup().location
var serverName = take('psql-${workloadName}-${environment}-${regionCode}-${instance}', 63)
var databaseName = '${workloadName}-db'

// What Azure fills in for a Premium SSD of each size when the template
// leaves storage tier and IOPS out. Set explicitly so what-if compares like
// with like: left out, every deploy after the first reported them as
// removals and the what-if gate blocked it (found 2026-10-31,
// psql-mdm-dev-eastus2-001: 32 GiB, P4, 120 IOPS, auto-grow Disabled).
var storageDefaults = {
  '32': { tier: 'P4', iops: 120 }
  '64': { tier: 'P6', iops: 240 }
  '128': { tier: 'P10', iops: 500 }
  '256': { tier: 'P15', iops: 1100 }
  '512': { tier: 'P20', iops: 2300 }
  '1024': { tier: 'P30', iops: 5000 }
  '2048': { tier: 'P40', iops: 7500 }
  '4096': { tier: 'P50', iops: 7500 }
  '8192': { tier: 'P60', iops: 16000 }
  '16384': { tier: 'P70', iops: 18000 }
  '32767': { tier: 'P80', iops: 20000 }
}

var mandatoryTags = {
  CostCenter: costCenter
  Environment: environment
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

module postgres 'br/public:avm/res/db-for-postgre-sql/flexible-server:0.16.1' = {
  name: take('deploy-${serverName}', 64)
  params: {
    name: serverName
    location: location
    tags: mandatoryTags
    skuName: skuName
    tier: tier
    storageSizeGB: storageSizeGB
    storageType: 'Premium_LRS'
    storageTier: storageDefaults[string(storageSizeGB)].tier
    storageIops: storageDefaults[string(storageSizeGB)].iops
    autoGrow: 'Disabled'
    version: postgresVersion
    availabilityZone: availabilityZone
    // AVM's own default (highAvailability: 'ZoneRedundant') is invalid for
    // Burstable SKUs -- Azure rejects it outright (HANotSupportedForBurstableSkuWithMoreInfo,
    // found via a real --apply run against the dev-small/Standard_B2s tier,
    // GAPS.md #55). Burstable never supports HA at all; GeneralPurpose/
    // MemoryOptimized keep AVM's zone-redundant default.
    // A caller's explicit highAvailability wins; Burstable is always
    // Disabled since it has no HA to offer.
    highAvailability: tier == 'Burstable' ? 'Disabled' : (highAvailability ?? 'ZoneRedundant')
    geoRedundantBackup: geoRedundantBackup
    backupRetentionDays: backupRetentionDays
    // administratorLogin/-Password are required by the resource schema.
    // In the default Entra-only mode (passwordAuthEnabled: false) these
    // are never usable: authConfig's default (passwordAuth: Disabled)
    // means Entra ID is the only real auth path — no secret to store.
    // When passwordAuthEnabled is true, this becomes a real native
    // superuser login — the caller must supply a real
    // administratorLoginPassword for it to be worth anything.
    administratorLogin: 'pgadmin${uniqueString(resourceGroup().id, serverName)}'
    administratorLoginPassword: administratorLoginPassword
    administrators: [
      {
        principalName: entraAdminGroupName
        objectId: entraAdminGroupId
        principalType: entraAdminPrincipalType
        tenantId: entraTenantId
      }
    ]
    authConfig: {
      activeDirectoryAuth: 'Enabled'
      passwordAuth: passwordAuthEnabled ? 'Enabled' : 'Disabled'
      // Azure fills this in when left out; set so what-if doesn't report it removed.
      tenantId: entraTenantId
    }
    delegatedSubnetResourceId: delegatedSubnetId
    privateDnsZoneArmResourceId: privateDnsZoneId
    publicNetworkAccess: 'Disabled'
    enableAdvancedThreatProtection: true
    diagnosticSettings: [
      { workspaceResourceId: logAnalyticsWorkspaceId }
    ]
    configurations: empty(extensions) ? [] : [
      {
        name: 'azure.extensions'
        value: join(extensions, ',')
        source: 'user-override'
      }
    ]
    databases: [
      // Azure's defaults, set so what-if doesn't report them removed.
      { name: databaseName, charset: 'UTF8', collation: 'en_US.utf8' }
    ]
  }
}

output serverId string = postgres.outputs.resourceId
output serverName string = serverName
output databaseName string = databaseName

// pike-platform :: modules/storage-account
// Wraps AVM's storage-account module. Public blob access is denied by
// default and is not a parameter — golden paths that genuinely need public
// blobs (rare — think static site assets) must document the exception per
// golden-paths/new-service/SPEC.md and get a reviewed override, not flip a flag.

@description('Workload name, e.g. "checkout". NOTE: storage account names allow no dashes — this module strips them.')
param workloadName string

@description('Tier. New workloads use dev, qa, uat or prod; stg stays only for existing callers.')
@allowed(['dev', 'qa', 'uat', 'stg', 'prod'])
param environment string

param regionCode string = 'eastus2'
param instance string = '001'

@description('Resource ID of the central Log Analytics workspace.')
param logAnalyticsWorkspaceId string

@allowed(['Standard_LRS', 'Standard_ZRS', 'Standard_GRS', 'Standard_GZRS'])
param skuName string = 'Standard_ZRS'

param costCenter string
param owner string
param applicationName string

@description('Blob soft-delete retention, in days. Defaults match the underlying AVM module\'s own defaults (6 for blobs, 7 for containers) — explicit here rather than left implicit, so a future AVM module bump can\'t silently change retention as a side effect (same reasoning as modules/postgresql-flexible-server\'s explicit postgresVersion pin).')
@minValue(1)
@maxValue(365)
param blobSoftDeleteRetentionDays int = 6

@description('Container soft-delete retention, in days — same reasoning as blobSoftDeleteRetentionDays above.')
@minValue(1)
@maxValue(365)
param containerSoftDeleteRetentionDays int = 7

@description('Keep previous versions of every blob when it is overwritten or deleted (blob versioning). Off by default; modules/app-storage turns it on for prod.')
param blobVersioning bool = false

@description('Also log blob reads (StorageRead) to the workspace. Writes and deletes are always logged. Off by default: reads are most of a busy account\'s traffic, so this is the costly category; modules/app-storage turns it on for prod.')
param blobReadLogs bool = false

@description('Public network access. Empty (default) keeps the original rule: Disabled in prod, Enabled elsewhere. Set Disabled with privateEndpointSubnetId for an account reachable only privately.')
@allowed(['', 'Enabled', 'Disabled'])
param publicNetworkAccess string = ''

@description('Subnet resource ID for a blob private endpoint (an snet-pe-<tier> subnet from modules/network, no delegation). Empty (default) creates none. Needs privateDnsZoneId.')
param privateEndpointSubnetId string = ''

@description('Resource ID of the privatelink.blob.core.windows.net zone the private endpoint registers in. It must be linked to the VNet the callers resolve from, and the deploying identity needs join on it.')
param privateDnsZoneId string = ''

@description('Blob containers to create. blobDataContributorPrincipalIds get Storage Blob Data Contributor and blobDataReaderPrincipalIds get Storage Blob Data Reader, on that container only, not the account: managed identities use Entra ID, since shared-key access is off.')
param containers containerType[] = []

@description('Lifecycle (managementPolicies) rules for the account, e.g. lifecycle.bicep\'s lifecycleRules for a retention profile of capabilities/storage/catalog.json (plan C1). Empty (default) deploys no policy and leaves the account as it was. Azure keeps one policy per account: these rules are all of it.')
param managementPolicyRules array = []

type containerType = {
  @description('Container name: lowercase letters, numbers and dashes.')
  name: string

  @description('Service principal object IDs (managed identities) given Storage Blob Data Contributor on this container.')
  blobDataContributorPrincipalIds: string[]?

  @description('Service principal object IDs (managed identities) given Storage Blob Data Reader on this container.')
  blobDataReaderPrincipalIds: string[]?
}

var location = resourceGroup().location

// Storage account names: lowercase alphanumeric only, <=24 chars.
var rawName = 'st${workloadName}${environment}${regionCode}${instance}'
var storageAccountName = toLower(take(replace(rawName, '-', ''), 24))

var effectivePublicNetworkAccess = empty(publicNetworkAccess) ? (environment == 'prod' ? 'Disabled' : 'Enabled') : publicNetworkAccess

var storageBlobDataContributorRoleId = 'ba92f5b4-2d11-453d-a403-e96b0029c9fe'
var storageBlobDataReaderRoleId = '2a2b9908-6ea1-4ae2-8e65-a410df84e7d1'

var mandatoryTags = {
  CostCenter: costCenter
  Environment: environment
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

module storageAccount 'br/public:avm/res/storage/storage-account:0.14.3' = {
  name: 'deploy-${storageAccountName}'
  params: {
    name: storageAccountName
    location: location
    tags: mandatoryTags
    skuName: skuName
    allowBlobPublicAccess: false // not a param — see header comment
    allowSharedKeyAccess: false // Entra ID / RBAC data access only, no account-key auth
    minimumTlsVersion: 'TLS1_2'
    publicNetworkAccess: effectivePublicNetworkAccess
    supportsHttpsTrafficOnly: true
    // Named, not AllMetrics: for a storage account Azure stores AllMetrics
    // as its two categories, so what-if reported Transaction removed on
    // every run (MDM dev, 2026-11-03).
    diagnosticSettings: [
      {
        workspaceResourceId: logAnalyticsWorkspaceId
        metricCategories: [
          { category: 'Capacity' }
          { category: 'Transaction' }
        ]
      }
    ]
    // Explicit rather than left to the AVM module's own default object
    // (which enables both at 6/7 days when this param is omitted
    // entirely) — soft-delete itself is always on, only the retention
    // period is configurable, so there's no way for a caller to
    // accidentally disable it.
    blobServices: {
      // Blob data-plane audit: who wrote and deleted blobs, for SOC 1/2
      // evidence. Logs live on the blob service, not the account, so
      // this is a second setting beside the account's metrics one.
      // Every category is stated, read included when off, so the setting
      // matches what Azure stores. Metrics stay on the account setting;
      // Azure stores both blob metric categories as disabled, and an
      // empty list read as removing them (MDM dev, 2026-11-04).
      diagnosticSettings: [
        {
          name: '${storageAccountName}-blob-diagnosticSettings'
          workspaceResourceId: logAnalyticsWorkspaceId
          logCategoriesAndGroups: [
            { category: 'StorageWrite' }
            { category: 'StorageDelete' }
            { category: 'StorageRead', enabled: blobReadLogs }
          ]
          metricCategories: [
            { category: 'Capacity', enabled: false }
            { category: 'Transaction', enabled: false }
          ]
        }
      ]
      deleteRetentionPolicyEnabled: true
      deleteRetentionPolicyDays: blobSoftDeleteRetentionDays
      containerDeleteRetentionPolicyEnabled: true
      containerDeleteRetentionPolicyDays: containerSoftDeleteRetentionDays
      isVersioningEnabled: blobVersioning
      containers: [for c in containers: {
        name: c.name
        publicAccess: 'None'
        // No defaultEncryptionScope: Storage requires it together with
        // denyEncryptionScopeOverride, and AVM only sends that when true,
        // so stating the default alone fails the deploy
        // (ContainerOperationFailure, MDM dev, 2026-11-03). Both defaults
        // are in noise.json instead.
        roleAssignments: concat(
          map(c.?blobDataContributorPrincipalIds ?? [], id => {
            principalId: id
            principalType: 'ServicePrincipal'
            roleDefinitionIdOrName: storageBlobDataContributorRoleId
          }),
          map(c.?blobDataReaderPrincipalIds ?? [], id => {
            principalId: id
            principalType: 'ServicePrincipal'
            roleDefinitionIdOrName: storageBlobDataReaderRoleId
          })
        )
      }]
    }
    // AVM deploys the account's one management policy only when there are
    // rules; with none (every account before plan C1) nothing changes.
    managementPolicyRules: managementPolicyRules
    privateEndpoints: empty(privateEndpointSubnetId) ? [] : [
      {
        name: 'pe-${storageAccountName}-blob'
        service: 'blob'
        subnetResourceId: privateEndpointSubnetId
        privateDnsZoneGroup: {
          privateDnsZoneGroupConfigs: [
            { privateDnsZoneResourceId: privateDnsZoneId }
          ]
        }
        tags: mandatoryTags
      }
    ]
  }
}

output storageAccountId string = storageAccount.outputs.resourceId
output storageAccountName string = storageAccountName
output primaryBlobEndpoint string = storageAccount.outputs.primaryBlobEndpoint

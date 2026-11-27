// pike-platform :: modules/app-storage
// Self-service blob storage: one account per domain and tier, shared by
// the domain's components, each with its own containers. The request is
// just which containers a component needs and whether it reads or writes
// them; everything else is fixed here or comes from the tier's profile in
// capabilities/storage/catalog.json (the same file the pike-platform MCP
// answers from): the non-prod default for dev, qa and uat, the prod default
// for prod.
//
// Fixed, not parameters: blob only, a private endpoint and no public
// network access, Entra ID only (no shared key, no SAS, no public
// containers: modules/storage-account), and roles scoped to a container,
// never the account, granted only to the principals named in grants.
// Anything else (file shares, queues, tables, SFTP, cross-domain access)
// is an escalation (docs/capability-intake.md).
//
// Decided with Joel 2026-11-03: one account per domain and tier rather
// than one per app. Container-scoped roles keep one component out of
// another's data, at one private endpoint per tier instead of one per
// app.
//
// The domain must be storage-ready first, which is cloud-team setup: the
// blob zone linked to its VNet, the domain's deploy grant allowing both
// data roles and joining that zone, and Microsoft.Storage registered on
// the subscription. Without them the deploy fails (MDM dev, 2026-11-03).

@description('Domain slug, used in the account name (st<workload><tier>eastus2<instance>).')
param workloadName string

@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string

param instance string = '001'

@description('Resource ID of the domain\'s Log Analytics workspace.')
param logAnalyticsWorkspaceId string

@description('Resource ID of the domain\'s snet-pe-<tier> subnet, for the blob private endpoint.')
param privateEndpointSubnetId string

@description('Resource ID of the privatelink.blob.core.windows.net zone linked to the domain\'s VNet.')
param privateDnsZoneId string

@description('Who gets which containers. One entry per component: its identity\'s principal ID and its containers, each read or readwrite. A container may appear under several components; each gets its own role on it. Empty for a domain tier\'s account that workload requests add their own containers to (modules/storage-account/containers.bicep, plan S-3): Field Services, 2026-11-11.')
param grants grantType[] = []

@description('Lifecycle: a retention profile of capabilities/storage/catalog.json (retention.profiles), for a payload archive account (plan C1, C2): blobs move to cool, then cold, and are deleted by age. Dev and qa always get the catalog\'s forced profile (short), whatever is named here. Empty (default): no lifecycle policy, as every account had before C1. No immutability (WORM) until D-RET is decided.')
@allowed(['', 'short', 'standard'])
param retention string = ''

param costCenter string
param owner string
param applicationName string

import { lifecycleRules } from '../storage-account/lifecycle.bicep'

type grantType = {
  @description('Object ID of the component\'s managed identity (app-platform-stack\'s deployIdentityPrincipalId).')
  principalId: string

  containers: containerRequestType[]
}

type containerRequestType = {
  @description('Container name: 3-63 lowercase letters, numbers and single dashes, starting with a letter or number.')
  @minLength(3)
  @maxLength(63)
  name: string

  @description('read: Storage Blob Data Reader. readwrite: Storage Blob Data Contributor. Both on this container only.')
  access: 'read' | 'readwrite'
}

var catalog = loadJsonContent('../../capabilities/storage/catalog.json')
var tierSettings = catalog.profiles[environment == 'prod' ? catalog.prod.default : catalog.nonprod.default].settings

// The retention profile the account gets: the tier's forced one (dev and
// qa: short) when it names one, else the caller's. None without retention.
var retentionName = empty(retention) ? '' : (catalog.retention.forced[?environment] ?? retention)
var managementPolicyRules = empty(retentionName) ? [] : lifecycleRules(retentionName, catalog.retention.profiles[retentionName])

// Flatten grants to one row per (container, principal, access), then one
// entry per distinct container name with its readers and writers.
var rows = flatten(map(grants, g => map(g.containers, c => {
  name: c.name
  access: c.access
  principalId: g.principalId
})))
var containerNames = union(map(rows, r => r.name), [])
var containers = map(containerNames, n => {
  name: n
  blobDataContributorPrincipalIds: map(filter(rows, r => r.name == n && r.access == 'readwrite'), r => r.principalId)
  blobDataReaderPrincipalIds: map(filter(rows, r => r.name == n && r.access == 'read'), r => r.principalId)
})

module storage '../storage-account/main.bicep' = {
  name: 'app-storage-${workloadName}-${environment}'
  params: {
    workloadName: workloadName
    environment: environment
    instance: instance
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    skuName: tierSettings.skuName
    blobSoftDeleteRetentionDays: tierSettings.blobSoftDeleteRetentionDays
    containerSoftDeleteRetentionDays: tierSettings.containerSoftDeleteRetentionDays
    blobVersioning: tierSettings.versioning
    blobReadLogs: tierSettings.blobReadLogs
    publicNetworkAccess: 'Disabled'
    privateEndpointSubnetId: privateEndpointSubnetId
    privateDnsZoneId: privateDnsZoneId
    containers: containers
    managementPolicyRules: managementPolicyRules
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

output storageAccountId string = storage.outputs.storageAccountId
output storageAccountName string = storage.outputs.storageAccountName
@description('The blob endpoint apps use, e.g. https://stmdmdeveastus2001.blob.core.windows.net/.')
output blobEndpoint string = storage.outputs.primaryBlobEndpoint
output containerNames string[] = containerNames
@description('The retention profile the account\'s lifecycle policy applies, after the tier\'s forced one; empty for none.')
output retention string = retentionName

// pike-platform :: modules/app-session-share
// An app-tier's NFS session share, beside modules/app-platform-stack
// (docs/plans/app-session-share.md, #349; D1-D6 accepted 2026-11-12):
//
//   - Storage account st<app><tier>sess: FileStorage, premium, public
//     network access off, shared key off, via the same AVM storage module
//     and version as modules/storage-account
//   - Share `sessions`: NFS, 100 GiB (the premium minimum), NoRootSquash (D4:
//     the app runs as root until it moves to a set UID)
//   - Private endpoint in the domain's snet-pe, registered in the file zone
//     the hub resolves (core-shared's, D1), as 20 of the tenant's 27 file
//     accounts are
//   - Registration <app>-<tier>-sessions on the domain's Container Apps
//     environment (environment-storage.bicep), which the app mounts by name
//
// Its own module, not a switch in app-platform-stack as plan 3.1 first had
// it: the AVM storage module compiles to about 320 KB on its own, and Bicep
// inlines a module even when its condition is false, so the switch would
// more than double the stack and break rg-mdm-dev's deploy (the same reason
// modules/app-database is separate). A unit with a share gets a main.bicep
// that deploys both.
//
// HTTPS-only is off because NFS doesn't use TLS. The account has no public
// network access, so the traffic stays on private addresses (plan risk 1;
// PSRule's Azure.Storage.SecureTransfer is suppressed for these accounts only,
// docs/psrule-waivers.md).
//
// Prod only for now. The three non-prod shares (service endpoint, LRS) are
// codified in SS-5 with their live settings.

@description('Short app name, as given to app-platform-stack (e.g. "pdf-extractor").')
param appName string

@description('Tier. Prod only until SS-5 codifies the non-prod shares.')
@allowed(['prod'])
param tier string

param location string = resourceGroup().location

@description('Resource ID of the Log Analytics workspace for the account\'s metrics.')
param logAnalyticsWorkspaceId string

@description('Name of the domain\'s Container Apps environment the share is registered on.')
param containerAppsEnvironmentName string

@description('Resource group of that environment.')
param containerAppsEnvironmentResourceGroupName string

// Required: an account with public access off and no endpoint is a share
// nothing can mount, so an empty value fails the build instead.
@description('Resource ID of the domain\'s private endpoint subnet (snet-pe).')
@minLength(1)
param privateEndpointSubnetId string

@description('Resource ID of the privatelink.file.core.windows.net zone the hub resolves from (core-shared\'s), not a domain\'s own copy.')
@minLength(1)
param privateDnsZoneId string

param costCenter string
param owner string
param applicationName string

// Storage account names: lowercase letters and numbers, 24 at most. Matches
// the non-prod accounts (stpdfextractoruatsess).
var storageAccountName = toLower(take('st${replace(appName, '-', '')}${tier}sess', 24))
var shareName = 'sessions'

var mandatoryTags = {
  CostCenter: costCenter
  Environment: tier
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

module storageAccount 'br/public:avm/res/storage/storage-account:0.14.3' = {
  name: take('deploy-${storageAccountName}', 64)
  params: {
    name: storageAccountName
    location: location
    tags: mandatoryTags
    kind: 'FileStorage'
    // ZRS (D5): the prod environment is zone-redundant, and an LRS share in
    // one zone would take every replica's mount down with that zone.
    skuName: 'Premium_ZRS'
    // As live on the non-prod accounts; premium file accounts have it on.
    largeFileSharesState: 'Enabled'
    allowBlobPublicAccess: false
    // Neither NFS nor the environment registration uses the account key.
    allowSharedKeyAccess: false
    minimumTlsVersion: 'TLS1_2'
    publicNetworkAccess: 'Disabled'
    networkAcls: {
      defaultAction: 'Deny'
      bypass: 'AzureServices'
    }
    // NFS can't use secure transfer; see the header.
    supportsHttpsTrafficOnly: false
    // Named, not AllMetrics, as in modules/storage-account.
    diagnosticSettings: [
      {
        workspaceResourceId: logAnalyticsWorkspaceId
        metricCategories: [
          { category: 'Capacity' }
          { category: 'Transaction' }
        ]
      }
    ]
    fileServices: {
      // As live (Azure's premium default, set when the account was made), as
      // in nonprod.bicep; the AVM module would otherwise send none, which
      // what-if reports as a removal. NFS doesn't use it.
      protocolSettings: {
        smb: {
          multichannel: {
            enabled: true
          }
        }
      }
      // Stated rather than left to the AVM default (the same 7 days, as
      // live on the non-prod accounts), so a module bump can't change it.
      shareDeleteRetentionPolicy: {
        enabled: true
        days: 7
      }
      shares: [
        {
          name: shareName
          enabledProtocols: 'NFS'
          rootSquash: 'NoRootSquash'
          shareQuota: 100
        }
      ]
    }
    privateEndpoints: [
      {
        name: 'pe-${storageAccountName}-file'
        service: 'file'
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

module environmentStorage 'environment-storage.bicep' = {
  name: take('deploy-cae-storage-${appName}-${tier}', 64)
  scope: resourceGroup(containerAppsEnvironmentResourceGroupName)
  params: {
    environmentName: containerAppsEnvironmentName
    storageName: '${appName}-${tier}-sessions'
    // From the module's output, so the registration waits for the share.
    storageAccountName: storageAccount.outputs.name
    shareName: shareName
  }
}

@description('Name of the storage account holding the share.')
output storageAccountName string = storageAccount.outputs.name

@description('Registration name on the environment, which the app\'s app.bicep mounts.')
output environmentStorageName string = environmentStorage.outputs.storageName

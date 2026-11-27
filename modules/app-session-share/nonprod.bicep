// pike-platform :: modules/app-session-share/nonprod.bicep
// The non-prod session shares, codified as live (docs/plans/app-session-share.md
// 3.3 and SS-5, #349; drift means codify live). pdf-extractor's dev, qa and
// uat shares were made by hand before the plan, with a different network
// pattern from prod's main.bicep:
//
//   - Storage account st<app><tier>sess: FileStorage, Premium_LRS, reached
//     by a service endpoint on the tier's environment subnet (snet-cae-<tier>),
//     no private endpoint, no diagnostic settings
//   - Share `sessions`: NFS, 100 GiB, NoRootSquash, soft delete 7 days
//   - Registration <app>-<tier>-sessions on the tier's environment
//     (environment-storage.bicep, the same as prod)
//
// Its own entry point rather than a branch in main.bicep, so prod keeps its
// required private endpoint subnet and zone (@minLength(1)): a non-prod branch
// would have to make them optional for every tier.
//
// Two settings differ from live, so the first deploy changes them on each
// account:
//   - minimumTlsVersion TLS1_0 -> TLS1_2: the AVM module only allows TLS1_2
//     or TLS1_3.
//   - allowSharedKeyAccess on -> off, as prod: an NFS share can't be reached
//     with the account key (NFS has no key, and SMB and REST can't open an
//     NFS share), and the registration doesn't use one. Off also clears
//     PSRule's Azure.Storage.LocalAuth without a waiver.
// Neither touches the NFS mount the apps use.

@description('Short app name, as given to app-platform-stack (e.g. "pdf-extractor").')
param appName string

@allowed(['dev', 'qa', 'uat'])
param tier string

param location string = resourceGroup().location

@description('Name of the domain\'s Container Apps environment for this tier.')
param containerAppsEnvironmentName string

@description('Resource group of that environment.')
param containerAppsEnvironmentResourceGroupName string

// Required: with the firewall denying everything else, an account without
// its environment's subnet is a share nothing can mount.
@description('Resource ID of the environment\'s infrastructure subnet (snet-cae-<tier>), allowed by service endpoint.')
@minLength(1)
param environmentSubnetId string

param costCenter string
param owner string
param applicationName string

// Same name rule as main.bicep.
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
    skuName: 'Premium_LRS'
    allowBlobPublicAccess: false
    // Live has it on; see the header.
    allowSharedKeyAccess: false
    // Fixed at creation and off on the live accounts; the AVM default is on.
    requireInfrastructureEncryption: false
    minimumTlsVersion: 'TLS1_2'
    networkAcls: {
      defaultAction: 'Deny'
      bypass: 'None'
      virtualNetworkRules: [
        {
          id: environmentSubnetId
          action: 'Allow'
        }
      ]
    }
    // NFS can't use secure transfer; see main.bicep's header.
    supportsHttpsTrafficOnly: false
    fileServices: {
      // As live (the premium default when the accounts were made); the AVM
      // module would otherwise send none. NFS doesn't use it.
      protocolSettings: {
        smb: {
          multichannel: {
            enabled: true
          }
        }
      }
      shareDeleteRetentionPolicy: {
        enabled: true
        days: 7
      }
      shares: [
        {
          name: shareName
          // What the AVM module picks for FileStorage anyway; stated so
          // what-if compares a value, not an expression.
          accessTier: 'Premium'
          enabledProtocols: 'NFS'
          rootSquash: 'NoRootSquash'
          shareQuota: 100
        }
      ]
    }
  }
}

module environmentStorage 'environment-storage.bicep' = {
  name: take('deploy-cae-storage-${appName}-${tier}', 64)
  scope: resourceGroup(containerAppsEnvironmentResourceGroupName)
  params: {
    environmentName: containerAppsEnvironmentName
    storageName: '${appName}-${tier}-sessions'
    storageAccountName: storageAccount.outputs.name
    shareName: shareName
  }
}

@description('Name of the storage account holding the share.')
output storageAccountName string = storageAccount.outputs.name

@description('Registration name on the environment, which the app\'s app.bicep mounts.')
output environmentStorageName string = environmentStorage.outputs.storageName

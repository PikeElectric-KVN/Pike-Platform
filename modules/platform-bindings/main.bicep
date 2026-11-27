// pike-platform :: modules/platform-bindings
// Writes one component's platform-bindings secret into its own Key Vault
// (plan item B0d, decision D-BIND): the Service Bus namespace and entities
// it was granted, the tier's App Insights connection string and its
// identity's client ID, as one JSON document (bindings.bicep has the shape).
// build-deploy's runtime-config action reads it when the caller sets
// `platform-bindings: true`, so none of these is hand-copied into a
// config-file.
//
// One channel from platform to app: the deploy identity already reads its
// own vault (Key Vault Secrets User, app-platform-stack), so this needs no
// new role assignment. The unit's deploy identity writes the secret
// through ARM (Microsoft.KeyVault/vaults/secrets/write, control plane),
// which its Contributor on the resource group already covers.
//
// Nothing in the document is a credential: App Insights has local auth off
// (modules/app-insights), so its connection string can't send without an
// Entra token. It's a secret because the vault is the channel the app
// already reads, not because the value is sensitive.
//
// Deploy this scoped to the vault's resource group.

import { serviceBusEntityType, platformBindings } from 'bindings.bicep'

@description('Name of the component\'s existing Key Vault (app-platform-stack\'s keyVaultName output).')
param keyVaultName string

@description('Component (app or job) name, as in app-platform-stack\'s appName.')
param component string

@allowed(['dev', 'qa', 'uat', 'prod'])
param tier string

@description('Client ID of the component\'s identity (app-platform-stack\'s deployIdentityClientId output), for DefaultAzureCredential.')
param identityClientId string

@description('Fully qualified Service Bus namespace (<name>.servicebus.windows.net). Empty (default): no serviceBus section.')
param serviceBusNamespace string = ''

@description('Entities the component\'s identity is granted on that namespace.')
param serviceBusEntities serviceBusEntityType[] = []

@description('The tier\'s App Insights connection string. Empty (default): no appInsights section.')
param appInsightsConnectionString string = ''

// Fixed: the action reads this name, so it's part of the contract.
var secretName = 'platform-bindings'

resource vault 'Microsoft.KeyVault/vaults@2023-07-01' existing = {
  name: keyVaultName
}

resource bindings 'Microsoft.KeyVault/vaults/secrets@2023-07-01' = {
  parent: vault
  name: secretName
  properties: {
    contentType: 'application/json'
    #disable-next-line use-secure-value-for-secure-inputs // not a credential; see the header
    value: string(platformBindings(component, tier, identityClientId, serviceBusNamespace, serviceBusEntities, appInsightsConnectionString))
  }
}

@description('Name of the secret written. The value is never an output.')
output secretName string = bindings.name

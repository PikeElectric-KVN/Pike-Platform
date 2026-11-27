// pike-platform :: modules/app-platform-stack
// Platform-owned app Key Vault + deploy identity for one Field Services app-tier.
// Provisions (per S25.4, E25 — Joel's decision 2026-09-25: app repos hold zero
// cloud-resource ownership; pike-platform provisions KV and identity per app-tier
// and publishes names via the platform→app contract):
//
//   - Key Vault:  kv-<app>-<tier>-<uniqueSuffix>  (RBAC-auth, diagnostics wired)
//   - UAMI:       id-deploy-<app>-<tier>            (GitHub Actions OIDC)
//
// Role assignments baked in:
//   - UAMI → Key Vault Secrets User on the vault above (read-only;
//     secret VALUES are seeded separately via seed-secrets.sh)
//   - UAMI → AcrPush (covers pull too) on the shared registry (cross-RG, via
//     modules/container-registry/acr-pull-assignment.bicep)
//   - UAMI → Contributor, scoped to this module's OWN resource group only
//     (found 2026-10-02, first real app deploy attempt: nothing previously
//     granted the UAMI any write access at all, so `az deployment group
//     create` against the app's own app.bicep — the actual Container App —
//     failed AuthorizationFailed in CI even though the module's own
//     resources deployed fine under an admin identity). Built-in
//     Contributor, not a narrower custom role: the UAMI's blast radius is
//     already bounded to exactly this one RG (its federated credential only
//     trusts one repo+environment), matching the same per-RG Contributor
//     pattern already used for id-iac-deploy-workloads-nonprod. Broader
//     write access to OTHER resource types in this RG is an accepted
//     tradeoff of using the built-in role rather than maintaining another
//     custom role definition for this narrow a case.
//   - UAMI → Container Apps Contributor (built-in), scoped to just the one
//     shared Container Apps environment resource the app joins (cross-RG, via
//     modules/container-apps/environment-join-assignment.bicep). Found
//     2026-10-02/03, two rounds: the app repo's own app.bicep joins this
//     environment via an `existing` resource reference, which first needed
//     plain `read` (Contributor on the app's own RG doesn't reach a resource
//     in a different RG), then — confirmed by the app repo's own deploy run
//     after that fix — a separate "linked resource authorization" check,
//     `managedEnvironments/join/action`, which built-in Reader does not cover
//     (distinct action verb from `*/read`). Container Apps Contributor also
//     grants broader containerApps/* actions, but those are inert at this
//     scope — a managedEnvironment is not a parent of containerApps in ARM's
//     resource hierarchy, so nothing is actually reachable through them here.
//
// OIDC federated credential uses the numeric subject format confirmed live
// for PikeElectric (GAPS.md #53): repo:<org>@<orgId>/<repo>@<repoId>:environment:<tier>
// — not the plain org/repo format that produces AADSTS700213 on this tenant.

@description('Short app name (e.g. "piketrack"). Combined with tier for naming.')
param appName string

@description('Tier this app-stack targets.')
@allowed(['dev', 'qa', 'uat', 'prod'])
param tier string

param location string = resourceGroup().location

@description('Resource ID of the shared Log Analytics workspace for KV diagnostics.')
param logAnalyticsWorkspaceId string

@description('Name of the shared container registry (not its resource ID). Must exist in sharedAcrResourceGroupName.')
param sharedAcrName string

@description('Resource group that contains the shared container registry — cross-RG AcrPush grant is deployed there.')
param sharedAcrResourceGroupName string

@description('Name of the shared Container Apps managed environment (modules/container-apps) this app joins — not its resource ID. Must exist in containerAppsEnvironmentResourceGroupName.')
param containerAppsEnvironmentName string

@description('Resource group that contains the shared Container Apps managed environment — cross-RG join-access grant is deployed there. Needed because the app repo\'s own app.bicep joins this environment via an `existing` reference, which requires both a plain read and the separate managedEnvironments/join/action linked-resource-authorization check at deploy time (found 2026-10-02/03, first real app deploy: the UAMI\'s Contributor on its own RG alone does not cover this cross-RG join).')
param containerAppsEnvironmentResourceGroupName string

// Numeric GitHub org/repo IDs are required because PikeElectric's OIDC subject
// claims embed them: repo:<org>@<orgId>/<repo>@<repoId>:environment:<tier>.
// Get via: gh api orgs/<org> --jq .id  /  gh api repos/<org>/<repo> --jq .id
@description('GitHub org name whose workflow runs are trusted (e.g. "PikeElectric").')
param githubOrg string

@description('Numeric GitHub org ID — `gh api orgs/<org> --jq .id`.')
param githubOrgId string

@description('GitHub repo name that will authenticate via OIDC to deploy (e.g. "pike-trac-webservice").')
param githubRepo string

@description('Numeric GitHub repo ID — `gh api repos/<org>/<repo> --jq .id`.')
param githubRepoId string

// A platform canary (ci/b2-canary) deploys from pike-platform into a
// domain tier's resource group. Its identity trusts a GitHub environment of
// its own (main only), not pike-platform's `dev`, which any branch can use.
@description('GitHub environment the deploy identity trusts. Empty (the default) uses the tier name, as every app repo does.')
param githubEnvironment string = ''

@description('Additional principal IDs (e.g. operator Entra group object IDs) granted Key Vault Secrets Officer so they can seed or rotate values. UAMI gets read-only Secrets User — kept separate so the deploy identity cannot write its own secrets.')
param secretsOfficerPrincipalIds array = []

@description('Principal type of every ID in secretsOfficerPrincipalIds — all of them, not per-entry (one invocation is expected to grant one kind of principal, not a mix). Found 2026-10-03, onboarding ops-request-assistant: the entire array was hardcoded to Group, but Azure\'s role-assignment API validates principalType against the actual directory object — a User object ID assigned with principalType: Group fails at deploy time, it does not silently succeed. Default stays Group for every existing caller (pdf-extractor); set User when seeding access to an individual while a team\'s Entra group structure is still being sorted out.')
@allowed(['Group', 'User', 'ServicePrincipal'])
param officerPrincipalType string = 'Group'

param costCenter string
param owner string
param applicationName string

@description('Short, distinct token used in place of the app name in the Key Vault name (kv-<token>-<tier>-<suffix>; only the first few characters fit). Set it when another app in the same resource group starts with the same letters. Empty keeps the default, the start of appName.')
@maxLength(3)
param keyVaultAppToken string = ''

// Prod vaults have public network access off, so a private endpoint is
// their only way in (docs/plans/prod-vault-private-endpoint.md, GAPS #194:
// the first prod release made a vault nothing could reach). Required for
// tier 'prod': left empty, the endpoint's subnet ID is invalid and the
// deploy fails instead of creating an unreachable vault, and
// app-platform-stack.tests.ps1 fails every prod bicepparam that doesn't
// set both. Ignored for other tiers, whose vaults stay public.
@description('Prod only: resource ID of the domain\'s prod private endpoint subnet (e.g. snet-pe in vnet-fieldservices-prod-eastus2-001). Required when tier is prod.')
param keyVaultPrivateEndpointSubnetId string = ''

@description('Prod only: resource ID of the privatelink.vaultcore.azure.net zone the hub resolves from (Microsoft Azure Enterprise\'s, in vNet-DevTest-EDW), not a domain\'s own copy. Required when tier is prod.')
param keyVaultPrivateDnsZoneId string = ''

@description('Also grant this app\'s identity Key Vault Secrets Officer on its own vault, for an app that writes or rotates its own secrets at runtime (MDM\'s concur-connector refreshes its Concur tokens, CTE26-276). Off by default: the identity only reads, and people seed values.')
param identityWritesSecrets bool = false

import { queueType, topicType, componentGrantType } from '../service-bus/types.bicep'

// Messaging (plan A4, capabilities/messaging; G1): the request's queues and
// topics and this component's grants on them, in the domain tier's Service
// Bus namespace, which a cloud-team unit owns in another resource group of
// this subscription. This unit's stack manages them across the resource
// group boundary (actionOnUnmanage applies there too), so removing one
// from the request detaches it: it and its access stay until the cloud
// team removes them. Empty namespace name (the default): nothing.
@description('Name of the domain tier\'s Service Bus namespace. Empty: no messaging.')
param serviceBusNamespaceName string = ''

@description('Resource group of that namespace, in this subscription.')
param serviceBusResourceGroupName string = ''

@description('Queues the request owns, created with modules/service-bus defaults.')
param messagingQueues queueType[] = []

@description('Topics the request owns, with their subscriptions.')
param messagingTopics topicType[] = []

@description('This component\'s send and receive grants on those entities, to its identity.')
param messagingGrants componentGrantType[] = []

// Key Vault name: kv-<app>-<tier>-<uniqueString suffix>, 24 chars max (Key
// Vault's own hard limit). uniqueString is scoped to subscription + resource
// group so the same caller always gets the same name (idempotent), but two
// different app RGs never collide — as long as the suffix actually survives
// truncation, which naively truncating the whole concatenated string from
// the right does NOT guarantee.
//
// Found 2026-10-03, onboarding ops-request-assistant (appName 21 chars):
// 'kv-' + appName alone is already 24 characters, so blindly taking(...,24)
// cut away the ENTIRE tier+suffix portion — all three tiers computed the
// identical name ('kv-ops-request-assistant'), and the second and third
// stack deploys both failed VaultAlreadyExists against the first's vault.
// Fixed by truncating appName specifically (the only part whose exact value
// doesn't matter for uniqueness) so tier and the full uniqueString suffix —
// the only parts that actually provide uniqueness — always survive intact.
// Uniqueness is per resource group, not per app: two apps in one RG whose
// names share their first characters get the SAME vault name and silently
// share one vault (found 2026-11-02 adding MDM's hcm-extractor-full-reread
// beside hcm-extractor). keyVaultAppToken overrides the truncated app name
// for such apps. Empty (the default) keeps every existing name unchanged.
var kvFixedPartLength = 3 + 1 + length(tier) + 1 + length(uniqueString(subscription().id, resourceGroup().id)) // 'kv-' + '-' + tier + '-' + suffix
var kvMaxAppNameLength = max(24 - kvFixedPartLength, 1)
var kvTruncatedAppNameRaw = take(empty(keyVaultAppToken) ? appName : keyVaultAppToken, kvMaxAppNameLength)
// Trailing-hyphen strip (both here and on the final assembled name below)
// matches modules/key-vault's own fix for the edge case where truncation
// lands the cut right after a separator (Key Vault rejects a trailing or
// doubled hyphen).
var kvTruncatedAppName = endsWith(kvTruncatedAppNameRaw, '-') ? take(kvTruncatedAppNameRaw, length(kvTruncatedAppNameRaw) - 1) : kvTruncatedAppNameRaw
var rawKvName = 'kv-${kvTruncatedAppName}-${tier}-${uniqueString(subscription().id, resourceGroup().id)}'
var kvName = endsWith(rawKvName, '-') ? take(rawKvName, length(rawKvName) - 1) : rawKvName

var identityName = 'id-deploy-${appName}-${tier}'

var mandatoryTags = {
  CostCenter: costCenter
  Environment: tier
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

// Role definition IDs verified live against this tenant before use (consistent
// with modules/key-vault and modules/build-deploy-api-service-identity).
var kvSecretsUserRoleId = '4633458b-17de-408a-b874-0445c86b69e6' // Key Vault Secrets User
var kvSecretsOfficerRoleId = 'b86a8fe4-44ce-4948-aee5-eccb2c155cd7' // Key Vault Secrets Officer
var contributorRoleId = 'b24988ac-6180-42a0-ab88-20f7382dd24c' // Contributor (built-in)

// Deploy the UAMI first — its principalId is referenced in the KV role assignments below,
// creating an explicit Bicep dependency so identity is ready before vault is configured.
module identity 'br/public:avm/res/managed-identity/user-assigned-identity:0.6.0' = {
  name: take('deploy-${identityName}', 64)
  params: {
    name: identityName
    location: location
    tags: mandatoryTags
    federatedIdentityCredentials: [
      {
        name: 'github-oidc-${tier}'
        issuer: 'https://token.actions.githubusercontent.com'
        audiences: ['api://AzureADTokenExchange']
        subject: 'repo:${githubOrg}@${githubOrgId}/${githubRepo}@${githubRepoId}:environment:${empty(githubEnvironment) ? tier : githubEnvironment}'
      }
    ]
  }
}

// Contributor on this module's OWN resource group only — see header comment.
// Grants the write access `az deployment group create` against the app's own
// app.bicep (the Container App itself) actually needs; nothing above this
// scope.
resource uamiContributor 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(resourceGroup().id, identityName, contributorRoleId)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', contributorRoleId)
    principalId: identity.outputs.principalId
    principalType: 'ServicePrincipal'
  }
}

// Build the role-assignment list for the vault: UAMI gets Secrets User (read-only);
// any explicitly-listed secretsOfficerPrincipalIds get Secrets Officer (write/seed).
// Both arrays are built as variables first to satisfy Bicep's restriction on
// for-expressions inside function-call arguments (BCP138, same fix as modules/network).
var uamiSecretsUserAssignment = [
  {
    principalId: identity.outputs.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionIdOrName: kvSecretsUserRoleId
  }
]

// Officer is added beside Secrets User, not in place of it, so turning
// identityWritesSecrets on never removes read access mid-deploy.
var uamiSecretsOfficerAssignment = identityWritesSecrets ? [
  {
    principalId: identity.outputs.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionIdOrName: kvSecretsOfficerRoleId
  }
] : []

var officerAssignments = [for pid in secretsOfficerPrincipalIds: {
  principalId: pid
  principalType: officerPrincipalType
  roleDefinitionIdOrName: kvSecretsOfficerRoleId
}]

module vault 'br/public:avm/res/key-vault/vault:0.9.0' = {
  name: take('deploy-${kvName}', 64)
  params: {
    name: kvName
    location: location
    tags: mandatoryTags
    enablePurgeProtection: true // non-negotiable — matches modules/key-vault's own convention
    enableSoftDelete: true
    enableRbacAuthorization: true // access policies are disallowed; RBAC only
    publicNetworkAccess: tier == 'prod' ? 'Disabled' : 'Enabled'
    // Explicit defaultAction: 'Allow' — removed 2026-10-03, first real
    // end-to-end app deploy: Key Vault's `bypass: AzureServices` does not
    // cover a VNet-integrated Container App's own managed-identity secret
    // reference fetch (confirmed via Microsoft's own docs — same known
    // limitation as App Service/Functions Key Vault references), so this
    // broke every app actually deploying through a shared, VNet-integrated
    // Container Apps environment. No other app in this tenant was actually
    // protected by this setting either: pike-trac-webservice's own Key Vault
    // (created before this module existed) has always had networkAcls: null
    // (no restriction at all) and never exercised this combination. Matches
    // the platform's actual current baseline rather than a restriction this
    // module uniquely imposed but never validated end-to-end. Joel's
    // decision 2026-10-03 — revisit via a VNet service-endpoint + Key Vault
    // virtualNetworkRules fix (Microsoft's documented pattern for this gap)
    // if network-level restriction becomes a real requirement later.
    //
    // Must be explicit, not omitted: Key Vault's resource provider preserves
    // an EXISTING vault's prior networkAcls value on update if the property
    // is left out of the template entirely — found 2026-10-03 testing this
    // very change, the first deploy with this property simply omitted left
    // defaultAction: Deny untouched on all three live pdf-extractor vaults.
    networkAcls: {
      defaultAction: 'Allow'
      bypass: 'AzureServices'
    }
    diagnosticSettings: [
      { workspaceResourceId: logAnalyticsWorkspaceId }
    ]
    // The AVM module's own private endpoint (no extra module, so the
    // compiled size stays put). The zone group registers the vault's A
    // record in the hub-resolved zone; the deploy identity can attach it
    // through its Network Joiner grants (plan PV-1).
    privateEndpoints: tier == 'prod' ? [
      {
        subnetResourceId: keyVaultPrivateEndpointSubnetId
        privateDnsZoneGroup: {
          privateDnsZoneGroupConfigs: [
            { privateDnsZoneResourceId: keyVaultPrivateDnsZoneId }
          ]
        }
        tags: mandatoryTags
      }
    ] : []
    roleAssignments: concat(uamiSecretsUserAssignment, uamiSecretsOfficerAssignment, officerAssignments)
  }
}

// AcrPush (superset of AcrPull) for the UAMI on the shared registry — cross-RG
// grant deployed into the registry's own resource group, matching appstack.bicep's
// cross-RG scope pattern. Push, not just pull: found 2026-10-02, first real app
// deploy — the same UAMI both pushes the image it just built (CI, via GitHub
// OIDC) and is what the Container App uses to pull it at runtime. AcrPull alone
// only covered the second half.
module acrPush '../container-registry/acr-pull-assignment.bicep' = {
  name: take('deploy-acrpush-${appName}-${tier}', 64)
  scope: resourceGroup(sharedAcrResourceGroupName)
  params: {
    registryName: sharedAcrName
    principalId: identity.outputs.principalId
    role: 'AcrPush'
  }
}

// Join access to the shared Container Apps environment the app's own app.bicep
// joins (cross-RG, see containerAppsEnvironmentResourceGroupName's param
// description and modules/container-apps/environment-join-assignment.bicep's
// own header comment for why this is Container Apps Contributor, not Reader).
module containerAppsEnvironmentJoin '../container-apps/environment-join-assignment.bicep' = {
  name: take('deploy-cae-join-${appName}-${tier}', 64)
  scope: resourceGroup(containerAppsEnvironmentResourceGroupName)
  params: {
    environmentName: containerAppsEnvironmentName
    principalId: identity.outputs.principalId
  }
}

module messaging '../service-bus/entities.bicep' = if (!empty(serviceBusNamespaceName)) {
  name: take('deploy-messaging-${appName}-${tier}', 64)
  scope: resourceGroup(serviceBusResourceGroupName)
  params: {
    namespaceName: serviceBusNamespaceName
    queues: messagingQueues
    topics: messagingTopics
    grants: [for g in messagingGrants: union(g, { principalId: identity.outputs.principalId })]
  }
}

@description('Name of the created Key Vault — publish this to the app repo as AZURE_KV_NAME in its GitHub Environment.')
output keyVaultName string = kvName

@description('URI of the Key Vault (used by app runtime config, e.g. Azure.Extensions.AspNetCore.Configuration.Secrets).')
output keyVaultUri string = vault.outputs.uri

@description('Resource ID of the Key Vault.')
output keyVaultId string = vault.outputs.resourceId

@description('Client ID of the deploy identity — becomes the app repo\'s AZURE_CLIENT_ID GitHub Environment variable.')
output deployIdentityClientId string = identity.outputs.clientId

@description('Principal ID (Entra object ID) of the deploy identity — useful for further role assignments in downstream modules.')
output deployIdentityPrincipalId string = identity.outputs.principalId

@description('Resource ID of the deploy identity.')
output deployIdentityId string = identity.outputs.resourceId

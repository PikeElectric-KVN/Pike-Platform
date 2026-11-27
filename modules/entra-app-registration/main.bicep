extension microsoftGraphV1

// pike-platform :: modules/entra-app-registration
// Entra ID App Registration (Microsoft.Graph/applications) for an app that needs real user
// sign-in (OIDC Authorization Code + PKCE, confidential web client) — not an app-to-app API
// client like pike-trac-webservice's own Entra app (appstack.bicep), which uses the app-role /
// client-credentials shape instead. One registration per app-tier (no shared registration across
// tiers): each tier's Container App has its own FQDN/redirect URI and its own blast radius if a
// client secret ever leaks.
//
// Also registers native and mobile apps that sign in with MSAL and hold no secret
// (publicClientRedirectUris, added 2026-11-04 for the Pole Audit iPad app), and APIs that need
// user attributes in their access tokens (acceptMappedClaims, with set-claims-mapping.ps1,
// because this Bicep extension has no claims-mapping policy resource).
//
// NEVER deployed through deploy-units.yml / the automated id-iac-deploy-workloads-nonprod
// identity — confirmed live, 2026-10-03: declaring a Microsoft.Graph resource makes that
// identity's `az deployment group create` fail InvalidTemplateDeployment (it can't process Graph
// resources at all, by design — Graph app management needs Entra-level permissions far broader
// than anything this identity should ever hold, see modules/iac-deploy-rbac-grantor-role's own
// header comment on why ADR-0008 keeps CI identities narrowly scoped). Deliberately NOT referenced
// by any workloads/ unit.json, so ci/units/affected-units.sh's dependency walk never picks it up
// and neither the PR what-if gate nor deploy-units.yml's plan/whatif-recheck ever attempt to
// process it under an identity that can't — same precedent as
// modules/iac-deploy-rbac-grantor-role's own "deployed by hand at a management group" note.
// Deploy manually, with a human/privileged session: see docs/runbooks/entra-app-registration.md.
//
// Client secrets are NOT created here, declaratively — Microsoft Graph's own API makes
// passwordCredentials.secretText read-only on the application resource itself; a usable secret
// value only ever exists as the one-time response of the separate `addPassword` action, which
// isn't exposed as a resource or resourceFunction in this Bicep extension. Generate it out-of-band
// (`az ad app credential reset`, see the runbook) and seed it via
// modules/app-platform-stack/seed-secrets.sh — same discipline already used for every other
// secret in this repo: Bicep never holds secret VALUES, only the resources around them.
//
// Also creates the Service Principal (Microsoft.Graph/servicePrincipals), not just the
// Application — found 2026-10-03, first real sign-in attempt after this module's first version
// shipped: an Application Registration alone has no service principal in the tenant, and sign-in,
// consent grants, and app role assignments all operate on the service principal, not the
// application object. pike-trac-webservice's own appstack.bicep doesn't create one either — but
// that app is an app-role/client-credentials API client, consumed via a service principal
// provisioned some other way, not a real interactive user sign-in flow, so it never surfaced this
// gap the same way.
//
// Also declares requiredResourceAccess for Microsoft Graph's openid/profile/email/offline_access
// delegated scopes — found 2026-10-03, second round of the same sign-in attempt: the original
// version requested NO resource access at all, so `az ad app permission admin-consent` had
// nothing to attach a grant to (confirmed live: it returned success but produced no actual
// oauth2PermissionGrant, and the sign-in flow still hit "needs admin approval" afterward). These
// four scope IDs are Microsoft's own well-known, stable GUIDs for Microsoft Graph's delegated
// permissions — confirmed live against this tenant's own Graph service principal
// (`az ad sp show --id 00000003-0000-0000-c000-000000000000`), not trusted from memory.
var graphResourceAppId = '00000003-0000-0000-c000-000000000000' // Microsoft Graph, same in every tenant
var graphDelegatedScopes = [
  '37f7f235-527c-4136-accd-4a02d197296e' // openid
  '14dad69e-099b-42c9-810b-d002981feec1' // profile
  '64a6cdd6-aab1-4aaf-94b8-3cc8405e90d0' // email
  '7427e0e9-2fba-42fe-b0c0-848c9e6a8182' // offline_access — needed for refresh tokens
]

@description('Short app name (e.g. "pdf-extractor"). Combined with tier for naming.')
param appName string

@description('Tier this registration targets.')
@allowed(['dev', 'qa', 'uat', 'prod'])
param tier string

@description('Display name shown in the Entra admin center.')
param displayName string

@description('The app\'s real redirect/callback URL for this tier (e.g. the Container App\'s own FQDN + /auth/callback). Single redirect URI — add more later if the app ever needs them. Empty registers the app with no redirect URI yet, for an app whose hostname isn\'t settled; nobody can sign in until it is set.')
param redirectUri string

@description('Include the `email` optional claim on the ID token. Entra\'s default OIDC config can omit it otherwise; most apps doing user sign-in want it.')
param includeEmailClaim bool = true

@description('App roles the app checks, each { value, displayName, description }. `value` is the exact, case-sensitive string the app compares against the `roles` claim. Entra emits assigned app roles in both the ID token and the access token. Users only, directly or through a group.')
param appRoles array = []

@description('Only users and groups assigned to the app can sign in (the enterprise app\'s "Assignment required"). Leave false only for an app every Pike user may use.')
param appRoleAssignmentRequired bool = false

@description('Security groups this module creates and assigns to the app, each { displayName, mailNickname, description, role }. `role` is an appRoles value. Empty means default access (sign-in with no role), which Entra only accepts when appRoles is empty: on an app that declares roles, give every group a role. Membership is NOT managed here: the owners manage it in Entra, so access changes need no deploy.')
param accessGroups array = []

@description('Object IDs of the people who own every access group and manage its membership. Appended, so owners added later in Entra are kept.')
param groupOwnerIds string[] = []

@description('Groups that already exist (created by another registration\'s accessGroups) to assign to this app, each { groupId, role }. Lets two registrations share one set of groups, so access is managed in one place.')
param existingGroupAssignments array = []

@description('App ID URI, for an app that exposes an API. Use api://<tenant id>/<name>: a registration can\'t reference its own client id while being created, and Entra\'s default URI policy accepts the tenant-id form. Empty exposes no API.')
param identifierUri string = ''

@description('Delegated scopes this app exposes, each { value, adminConsentDisplayName, adminConsentDescription }. Admin-consent type: users never consent to them themselves.')
param exposedScopes array = []

@description('Client ids (appId) allowed to request every exposed scope without a consent prompt, e.g. the web app that calls this API as the signed-in user.')
param preAuthorizedClientAppIds string[] = []

@description('Further delegated permissions this app requests on other APIs, each { resourceAppId, scopeIds }, alongside Microsoft Graph\'s sign-in scopes.')
param apiPermissions array = []

@description('Redirect URIs for a native or mobile app that signs in with MSAL and holds no secret (the portal\'s "iOS / macOS" and "Mobile and desktop applications" platforms), e.g. msauth.<bundle id>://auth. Separate from redirectUri, which is a confidential web client\'s callback.')
param publicClientRedirectUris string[] = []

@description('Lets this API receive claims added by a claims-mapping policy (set-claims-mapping.ps1) in its access tokens. Without it Entra refuses to issue tokens for the API once a policy is attached (AADSTS50146). Safe for a single-tenant app.')
param acceptMappedClaims bool = false

// Deterministic (guid() is a hash, not random) so re-deploying updates the same registration
// instead of creating a duplicate — same technique as pike-trac-webservice's own appstack.bicep.
var uniqueNameSeed = 'sso-${appName}-${tier}'

// Entra's id for "default access": an assignment with no app role.
var defaultAccessRoleId = '00000000-0000-0000-0000-000000000000'
var roleIds = toObject(appRoles, r => r.value, r => guid(uniqueNameSeed, 'role', r.value))
// Like role ids: derived, so a client's pre-authorization survives redeploys
// and another registration can name a scope id before this one exists.
var scopeIds = [for sc in exposedScopes: guid(uniqueNameSeed, 'scope', sc.value)]

var graphSignInAccess = {
  resourceAppId: graphResourceAppId
  resourceAccess: map(graphDelegatedScopes, scopeId => {
    id: scopeId
    type: 'Scope'
  })
}

resource entraApp 'Microsoft.Graph/applications@v1.0' = {
  uniqueName: guid(uniqueNameSeed)
  displayName: displayName
  signInAudience: 'AzureADMyOrg' // single-tenant — no cross-tenant or personal-MSA sign-in
  web: {
    redirectUris: empty(redirectUri) ? [] : [
      redirectUri
    ]
  }
  publicClient: {
    redirectUris: publicClientRedirectUris
  }
  identifierUris: empty(identifierUri) ? [] : [
    identifierUri
  ]
  api: {
    requestedAccessTokenVersion: 2 // v2.0 token format — matches the v2.0 OIDC issuer the app expects
    acceptMappedClaims: acceptMappedClaims
    oauth2PermissionScopes: [for (sc, i) in exposedScopes: {
      id: scopeIds[i]
      value: sc.value
      type: 'Admin'
      adminConsentDisplayName: sc.adminConsentDisplayName
      adminConsentDescription: sc.adminConsentDescription
      isEnabled: true
    }]
    preAuthorizedApplications: [for clientAppId in preAuthorizedClientAppIds: {
      appId: clientAppId
      delegatedPermissionIds: scopeIds
    }]
  }
  // Ids are derived from the value, so a redeploy keeps each role's id and
  // every assignment made against it.
  appRoles: [for r in appRoles: {
    id: roleIds[r.value]
    value: r.value
    displayName: r.displayName
    description: r.description
    allowedMemberTypes: ['User']
    isEnabled: true
  }]
  optionalClaims: includeEmailClaim ? {
    idToken: [
      {
        name: 'email'
        essential: false
      }
    ]
  } : null
  requiredResourceAccess: concat([graphSignInAccess], map(apiPermissions, perm => {
    resourceAppId: perm.resourceAppId
    resourceAccess: map(perm.scopeIds, id => {
      id: id
      type: 'Scope'
    })
  }))
}

resource servicePrincipal 'Microsoft.Graph/servicePrincipals@v1.0' = {
  appId: entraApp.appId
  displayName: displayName
  appRoleAssignmentRequired: appRoleAssignmentRequired
}

// Security groups for access to this app. `members` is deliberately left
// out: the owners manage membership in Entra, and a deploy never adds or
// removes anyone.
resource groups 'Microsoft.Graph/groups@v1.0' = [for g in accessGroups: {
  uniqueName: guid(uniqueNameSeed, 'group', g.mailNickname)
  displayName: g.displayName
  mailNickname: g.mailNickname
  description: g.description
  securityEnabled: true
  mailEnabled: false
  owners: {
    relationshipSemantics: 'append'
    relationships: groupOwnerIds
  }
}]

resource groupAssignments 'Microsoft.Graph/appRoleAssignedTo@v1.0' = [for (g, i) in accessGroups: {
  principalId: groups[i].id
  resourceId: servicePrincipal.id
  appRoleId: empty(g.role) ? defaultAccessRoleId : roleIds[g.role]
}]

resource existingGroupRoleAssignments 'Microsoft.Graph/appRoleAssignedTo@v1.0' = [for a in existingGroupAssignments: {
  principalId: a.groupId
  resourceId: servicePrincipal.id
  appRoleId: empty(a.role) ? defaultAccessRoleId : roleIds[a.role]
}]

@description('The application (client) ID — wire this into the app\'s OIDC_CLIENT_ID.')
output clientId string = entraApp.appId

@description('The Entra application object ID (not the client ID) — needed for `az ad app credential reset --id <objectId>` to generate the client secret out-of-band.')
output objectId string = entraApp.id

@description('The service principal object ID — needed for a per-user oauth2PermissionGrant (narrower than tenant-wide admin consent) or any future app role assignment.')
output servicePrincipalId string = servicePrincipal.id

@description('Each access group\'s display name and object ID.')
output accessGroupIds array = [for (g, i) in accessGroups: {
  displayName: g.displayName
  id: groups[i].id
}]

@description('Full name of each exposed scope (<App ID URI>/<value>), what a client puts in its scope request.')
output scopes array = [for sc in exposedScopes: '${identifierUri}/${sc.value}']

// Pole Audit API registration, prod. The .NET 8 FieldDataCollector.Api
// validates access tokens issued for it: issuer
// https://login.microsoftonline.com/9fbce44f-d64c-4f7e-bbe0-19479c36278b/v2.0, audience = this
// registration's client id or App ID URI, scope access_as_user, role
// PoleAudit.User. No client secret: the API only validates tokens.
// Design: iPadFieldDataCollectorSwift docs/sso/PoleAudit-SSO-Design.md.
// Deploy by hand under a privileged session, never the pipeline
// (docs/runbooks/entra-app-registration.md, "Pole Audit"):
//   az deployment group create --resource-group rg-fieldservices-prod \
//     --name pole-audit-api-prod \
//     --subscription 368a720d-0c06-465b-aefe-9d5645f77283 \
//     --template-file modules/entra-app-registration/main.bicep \
//     --parameters modules/entra-app-registration/instances/pole-audit-api-prod.bicepparam
using '../main.bicep'

param appName = 'pole-audit-api'
param tier = 'prod'
param displayName = 'Pole Audit API (prod)'

// An API is never signed in to directly.
param redirectUri = ''
param includeEmailClaim = false

param identifierUri = 'api://9fbce44f-d64c-4f7e-bbe0-19479c36278b/pole-audit-api'
param exposedScopes = [
  {
    value: 'access_as_user'
    adminConsentDisplayName: 'Access Pole Audit (prod) as the signed-in user'
    adminConsentDescription: 'Lets the Pole Audit iPad app call the Pole Audit prod API for the signed-in user.'
  }
]

// Pole Audit iPad (prod) (pole-audit-ipad-prod.bicepparam) requests the scope
// with no consent prompt. Fill in its client id, read after deploying it,
// before deploying this registration.
param preAuthorizedClientAppIds = [
  // '<Pole Audit iPad (prod) client id>'
]

// Exact, case-sensitive: the API requires this value in the access token's
// roles claim on every request.
param appRoles = [
  {
    value: 'PoleAudit.User'
    displayName: 'Pole Audit User'
    description: 'Can sign in to and use Pole Audit. Which projects a user sees is still decided by project assignment in the database.'
  }
]
// Only members of the assigned group get a token for this API.
param appRoleAssignmentRequired = true

// The production group: everyone who may use Pole Audit. It is also the
// Intune "all users" assignment for the production build
// (com.pike.PikeEngPoleAudit), so one group decides both who gets the app
// and who can sign in. Add or remove people in Entra; no deploy needed.
param accessGroups = [
  {
    displayName: 'GRP_SEC_Pole Audit Users'
    mailNickname: 'grp-sec-pole-audit-users'
    description: 'Pole Audit production: Intune all-users assignment and PoleAudit.User role. Auditors and QC staff. Pike staff only; no guests; direct members only.'
    role: 'PoleAudit.User'
  }
]
param groupOwnerIds = [
  '7174c869-9650-47a4-a605-c16d9c76db72' // Joel Schrock
]

// The Intune rings that get the production build before everyone else
// (read from Intune 2026-11-04), so testers and pilots can sign in without
// also being in the all-users group. Members must be direct: app roles
// ignore nested groups. Service Desk - Owner Team (0fa95049-...) also gets
// the build but is left out: add it here only if support staff need to sign in.
param existingGroupAssignments = [
  { groupId: 'b98faa82-8406-4cff-aa78-fc8f99f7e5eb', role: 'PoleAudit.User' } // V3 App Test Group (Intune ring)
  { groupId: '156fd45b-5bb6-4aa9-91a7-550c39f205aa', role: 'PoleAudit.User' } // App Test Group (Intune ring)
]

// The employee id links a token to the user's existing Personnel row
// (Personnel.UserName). Run set-claims-mapping.ps1 after deploying; this
// must be true first, or Entra stops issuing tokens for the API.
param acceptMappedClaims = true

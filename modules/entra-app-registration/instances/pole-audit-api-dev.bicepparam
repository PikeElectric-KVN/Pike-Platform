// Pole Audit API registration, dev. The .NET 8 FieldDataCollector.Api
// validates access tokens issued for it: issuer
// https://login.microsoftonline.com/9fbce44f-d64c-4f7e-bbe0-19479c36278b/v2.0, audience = this
// registration's client id or App ID URI, scope access_as_user, role
// PoleAudit.User. No client secret: the API only validates tokens.
// Design: iPadFieldDataCollectorSwift docs/sso/PoleAudit-SSO-Design.md.
// Deploy by hand under a privileged session, never the pipeline
// (docs/runbooks/entra-app-registration.md, "Pole Audit"):
//   az deployment group create --resource-group rg-fieldservices-dev \
//     --name pole-audit-api-dev \
//     --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 \
//     --template-file modules/entra-app-registration/main.bicep \
//     --parameters modules/entra-app-registration/instances/pole-audit-api-dev.bicepparam
using '../main.bicep'

param appName = 'pole-audit-api'
param tier = 'dev'
param displayName = 'Pole Audit API (dev)'

// An API is never signed in to directly.
param redirectUri = ''
param includeEmailClaim = false

param identifierUri = 'api://9fbce44f-d64c-4f7e-bbe0-19479c36278b/pole-audit-api-dev'
param exposedScopes = [
  {
    value: 'access_as_user'
    adminConsentDisplayName: 'Access Pole Audit (dev) as the signed-in user'
    adminConsentDescription: 'Lets the Pole Audit iPad app call the Pole Audit dev API for the signed-in user.'
  }
]

// Pole Audit iPad (dev) (pole-audit-ipad-dev.bicepparam) requests the scope
// with no consent prompt. Fill in its client id, read after deploying it,
// before deploying this registration.
param preAuthorizedClientAppIds = [
  '4dc50074-3c27-4da0-a63a-cdec062e025d' // Pole Audit iPad (dev)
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

// Creates the non-prod group. qa and uat reuse it (existingGroupAssignments),
// so one group grants every non-prod tier. Membership is managed in Entra by
// the owners, never by a deploy.
param accessGroups = [
  {
    displayName: 'GRP_SEC_Pole Audit Users (Non-Prod)'
    mailNickname: 'grp-sec-pole-audit-users-nonprod'
    description: 'Pole Audit dev, qa and uat: PoleAudit.User role. Developers, testers and pilot auditors. Pike staff only; no guests.'
    role: 'PoleAudit.User'
  }
]
param groupOwnerIds = [
  '7174c869-9650-47a4-a605-c16d9c76db72' // Joel Schrock
]

// The employee id links a token to the user's existing Personnel row
// (Personnel.UserName). Run set-claims-mapping.ps1 after deploying; this
// must be true first, or Entra stops issuing tokens for the API.
param acceptMappedClaims = true

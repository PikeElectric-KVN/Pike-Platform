// Pole Audit API registration, qa. The .NET 8 FieldDataCollector.Api
// validates access tokens issued for it: issuer
// https://login.microsoftonline.com/9fbce44f-d64c-4f7e-bbe0-19479c36278b/v2.0, audience = this
// registration's client id or App ID URI, scope access_as_user, role
// PoleAudit.User. No client secret: the API only validates tokens.
// Design: iPadFieldDataCollectorSwift docs/sso/PoleAudit-SSO-Design.md.
// Deploy by hand under a privileged session, never the pipeline
// (docs/runbooks/entra-app-registration.md, "Pole Audit"):
//   az deployment group create --resource-group rg-fieldservices-qa \
//     --name pole-audit-api-qa \
//     --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 \
//     --template-file modules/entra-app-registration/main.bicep \
//     --parameters modules/entra-app-registration/instances/pole-audit-api-qa.bicepparam
using '../main.bicep'

param appName = 'pole-audit-api'
param tier = 'qa'
param displayName = 'Pole Audit API (qa)'

// An API is never signed in to directly.
param redirectUri = ''
param includeEmailClaim = false

param identifierUri = 'api://9fbce44f-d64c-4f7e-bbe0-19479c36278b/pole-audit-api-qa'
param exposedScopes = [
  {
    value: 'access_as_user'
    adminConsentDisplayName: 'Access Pole Audit (qa) as the signed-in user'
    adminConsentDescription: 'Lets the Pole Audit iPad app call the Pole Audit qa API for the signed-in user.'
  }
]

// Pole Audit iPad (qa) (pole-audit-ipad-qa.bicepparam) requests the scope
// with no consent prompt. Fill in its client id, read after deploying it,
// before deploying this registration.
param preAuthorizedClientAppIds = [
  '39a99a0a-0d99-4733-aca7-a57c94f05e95' // Pole Audit iPad (qa)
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

// The non-prod group created by pole-audit-api-dev.bicepparam. Fill in its
// object id (the dev deployment's accessGroupIds output) before deploying.
param existingGroupAssignments = [
  { groupId: '50297cb6-a270-4dbd-93e1-0d3153e78de8', role: 'PoleAudit.User' } // GRP_SEC_Pole Audit Users (Non-Prod)
]

// The employee id links a token to the user's existing Personnel row
// (Personnel.UserName). Run set-claims-mapping.ps1 after deploying; this
// must be true first, or Entra stops issuing tokens for the API.
param acceptMappedClaims = true

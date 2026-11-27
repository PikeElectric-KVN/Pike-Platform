// Pike Unit Track (PUT) API registration, uat: the STAGING WCF services
// (oraclewebservicesSTG.pike.com putservice.svc and oAuth.svc) validate
// access tokens issued for it: issuer
// https://login.microsoftonline.com/9fbce44f-d64c-4f7e-bbe0-19479c36278b/v2.0, audience = this
// registration's client id or App ID URI, scope access_as_user, role
// PUT.User. No client secret: the services only validate tokens.
// Contract: PikeElectric/PUTNew docs/sso/PUT-SSO-API-Contract.md.
// Deploy by hand under a privileged session, never the pipeline
// (docs/runbooks/entra-app-registration.md, "Pike Unit Track"):
//   az deployment group create --resource-group rg-fieldservices-uat \
//     --name put-api-uat \
//     --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 \
//     --template-file modules/entra-app-registration/main.bicep \
//     --parameters modules/entra-app-registration/instances/put-api-uat.bicepparam
using '../main.bicep'

param appName = 'put-api'
param tier = 'uat'
param displayName = 'PUT API (uat)'

// An API is never signed in to directly.
param redirectUri = ''
param includeEmailClaim = false

param identifierUri = 'api://9fbce44f-d64c-4f7e-bbe0-19479c36278b/put-api-uat'
param exposedScopes = [
  {
    value: 'access_as_user'
    adminConsentDisplayName: 'Access Pike Unit Track (uat) as the signed-in user'
    adminConsentDescription: 'Lets the PUT iPad app call the PUT staging services for the signed-in user.'
  }
]

// PUT iPad (uat) (put-ipad-uat.bicepparam) requests the scope with no
// consent prompt. Fill in its client id, read after deploying it, before
// deploying this registration.
param preAuthorizedClientAppIds = [
  'bcbef389-cd9a-4c17-bbea-246bd5d8e839' // PUT iPad (uat)
]

// Exact, case-sensitive: the services require this value in the access
// token's roles claim on every request.
param appRoles = [
  {
    value: 'PUT.User'
    displayName: 'Pike Unit Track User'
    description: 'Can sign in to and use Pike Unit Track. Which customers, jobs and work orders a user sees is still decided by the PUT database.'
  }
]
// Only members of the assigned groups get a token for this API.
param appRoleAssignmentRequired = true

// Developers and testers for the STAGING backend. Members must be direct:
// app roles ignore nested groups.
param accessGroups = [
  {
    displayName: 'GRP_SEC_PUT Users (Non-Prod)'
    mailNickname: 'grp-sec-put-users-nonprod'
    description: 'Pike Unit Track staging (uat): PUT.User role. Developers and testers only; direct members only.'
    role: 'PUT.User'
  }
]
param groupOwnerIds = [
  '7174c869-9650-47a4-a605-c16d9c76db72' // Joel Schrock
]

// The Intune groups that receive a STAGING build, once confirmed (design,
// open item 4). Each { groupId, role: 'PUT.User' }.
param existingGroupAssignments = []

// The employee id links a token to the PUT user (LoginValidateEntra). Run
// set-claims-mapping.ps1 after deploying; this must be true first, or Entra
// stops issuing tokens for the API.
param acceptMappedClaims = true

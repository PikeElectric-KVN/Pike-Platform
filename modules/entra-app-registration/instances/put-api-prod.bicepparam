// Pike Unit Track (PUT) API registration, prod: the PRODUCTION WCF services
// (oraclewebservices.pike.com putservice.svc and oAuth.svc) validate access
// tokens issued for it: issuer
// https://login.microsoftonline.com/9fbce44f-d64c-4f7e-bbe0-19479c36278b/v2.0, audience = this
// registration's client id or App ID URI, scope access_as_user, role
// PUT.User. No client secret: the services only validate tokens.
// Contract: PikeElectric/PUTNew docs/sso/PUT-SSO-API-Contract.md.
// Deploy by hand under a privileged session, never the pipeline
// (docs/runbooks/entra-app-registration.md, "Pike Unit Track"), after the
// staging services pass the contract's tests:
//   az deployment group create --resource-group rg-fieldservices-prod \
//     --name put-api-prod \
//     --subscription 368a720d-0c06-465b-aefe-9d5645f77283 \
//     --template-file modules/entra-app-registration/main.bicep \
//     --parameters modules/entra-app-registration/instances/put-api-prod.bicepparam
using '../main.bicep'

param appName = 'put-api'
param tier = 'prod'
param displayName = 'PUT API (prod)'

param redirectUri = ''
param includeEmailClaim = false

param identifierUri = 'api://9fbce44f-d64c-4f7e-bbe0-19479c36278b/put-api'
param exposedScopes = [
  {
    value: 'access_as_user'
    adminConsentDisplayName: 'Access Pike Unit Track (prod) as the signed-in user'
    adminConsentDescription: 'Lets the PUT iPad app call the PUT production services for the signed-in user.'
  }
]

param preAuthorizedClientAppIds = [
  // '<PUT iPad (prod) client id>'
]

param appRoles = [
  {
    value: 'PUT.User'
    displayName: 'Pike Unit Track User'
    description: 'Can sign in to and use Pike Unit Track. Which customers, jobs and work orders a user sees is still decided by the PUT database.'
  }
]
param appRoleAssignmentRequired = true

// Everyone who may use PUT. Members must be direct.
param accessGroups = [
  {
    displayName: 'GRP_SEC_PUT Users'
    mailNickname: 'grp-sec-put-users'
    description: 'Pike Unit Track production: PUT.User role. Pike staff who use the PUT iPad app; direct members only.'
    role: 'PUT.User'
  }
]
param groupOwnerIds = [
  '7174c869-9650-47a4-a605-c16d9c76db72' // Joel Schrock
]

// The Intune groups that receive the PRODUCTION build, once confirmed
// (design, open item 4). Never the non-prod group.
param existingGroupAssignments = []

param acceptMappedClaims = true

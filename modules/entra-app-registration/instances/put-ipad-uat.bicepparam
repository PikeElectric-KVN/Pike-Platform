// Pike Unit Track (PUT) iPad registration, uat: a public client (MSAL for
// iOS, no secret). One registration per tier, so a STAGING build can only get
// uat tokens. PUT's STAGING backend (oraclewebservicesSTG.pike.com) is the uat tier.
// Design: PikeElectric/PUTNew docs/sso/PUT-SSO-Design.md.
// Deploy by hand under a privileged session, never the pipeline
// (docs/runbooks/entra-app-registration.md, "Pike Unit Track"):
//   az deployment group create --resource-group rg-fieldservices-uat \
//     --name put-ipad-uat \
//     --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 \
//     --template-file modules/entra-app-registration/main.bicep \
//     --parameters modules/entra-app-registration/instances/put-ipad-uat.bicepparam
using '../main.bicep'

param appName = 'put-ipad'
param tier = 'uat'
param displayName = 'PUT iPad (uat)'

// Not a web app: no confidential-client callback.
param redirectUri = ''

// One bundle id for both backends (com.pike.PikeUnitTrack): the build's
// PUT_BACKEND picks this registration's client id. MSAL's redirect is
// msauth.<bundle id>://auth.
param publicClientRedirectUris = [
  'msauth.com.pike.PikeUnitTrack://auth'
  // Non-prod only: lets the WCF developers get a test token in Postman
  // (OAuth 2.0, Authorization Code with PKCE). Never in prod.
  'https://oauth.pstmn.io/v1/callback'
]

// PUT API (uat) (put-api-uat.bicepparam), which pre-authorizes this app. Fill
// in after deploying the API: its client id, and the access_as_user scope id
// (the API's oauth2PermissionScopes, read live).
param apiPermissions = [
  {
    resourceAppId: '7fff3a2c-59c9-4a70-a6e9-55a6faaae2fc' // PUT API (uat)
    scopeIds: [
      '00e81d5f-8a19-593a-b79e-dfecc610b500' // access_as_user
    ]
  }
]

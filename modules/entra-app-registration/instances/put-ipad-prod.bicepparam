// Pike Unit Track (PUT) iPad registration, prod: a public client (MSAL for
// iOS, no secret). One registration per tier, so a PRODUCTION build can only get
// prod tokens. PUT's PRODUCTION backend (oraclewebservices.pike.com) is the prod tier.
// Design: PikeElectric/PUTNew docs/sso/PUT-SSO-Design.md.
// Deploy by hand under a privileged session, never the pipeline
// (docs/runbooks/entra-app-registration.md, "Pike Unit Track"):
//   az deployment group create --resource-group rg-fieldservices-prod \
//     --name put-ipad-prod \
//     --subscription 368a720d-0c06-465b-aefe-9d5645f77283 \
//     --template-file modules/entra-app-registration/main.bicep \
//     --parameters modules/entra-app-registration/instances/put-ipad-prod.bicepparam
using '../main.bicep'

param appName = 'put-ipad'
param tier = 'prod'
param displayName = 'PUT iPad (prod)'

// Not a web app: no confidential-client callback.
param redirectUri = ''

// One bundle id for both backends (com.pike.PikeUnitTrack): the build's
// PUT_BACKEND picks this registration's client id. MSAL's redirect is
// msauth.<bundle id>://auth.
param publicClientRedirectUris = [
  'msauth.com.pike.PikeUnitTrack://auth'
]

// PUT API (prod) (put-api-prod.bicepparam), which pre-authorizes this app. Fill
// in after deploying the API: its client id, and the access_as_user scope id
// (the API's oauth2PermissionScopes, read live).
param apiPermissions = [
  // {
  //   resourceAppId: '<PUT API (prod) client id>'
  //   scopeIds: [
  //     '<access_as_user scope id>'
  //   ]
  // }
]

// Pole Audit iPad registration, prod: a public client (MSAL for iOS, no
// secret). One registration per tier, so a prod build can only get prod tokens.
// Deploy by hand under a privileged session, never the pipeline
// (docs/runbooks/entra-app-registration.md, "Pole Audit"):
//   az deployment group create --resource-group rg-fieldservices-prod \
//     --name pole-audit-ipad-prod \
//     --subscription 368a720d-0c06-465b-aefe-9d5645f77283 \
//     --template-file modules/entra-app-registration/main.bicep \
//     --parameters modules/entra-app-registration/instances/pole-audit-ipad-prod.bicepparam
using '../main.bicep'

param appName = 'pole-audit-ipad'
param tier = 'prod'
param displayName = 'Pole Audit iPad (prod)'

// Not a web app: no confidential-client callback.
param redirectUri = ''

// The production build's bundle id, distributed through Intune.
// MSAL's redirect is msauth.<bundle id>://auth.
param publicClientRedirectUris = [
  'msauth.com.pike.PikeEngPoleAudit://auth'
]

// Pole Audit API (prod) (pole-audit-api-prod.bicepparam), which pre-authorizes
// this app. Fill in after deploying the API: its client id, and the
// access_as_user scope id (the API's oauth2PermissionScopes, read live).
param apiPermissions = [
  // {
  //   resourceAppId: '<Pole Audit API (prod) client id>'
  //   scopeIds: [
  //     '<access_as_user scope id>'
  //   ]
  // }
]

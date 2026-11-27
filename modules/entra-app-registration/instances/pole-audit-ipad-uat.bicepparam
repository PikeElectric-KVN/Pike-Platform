// Pole Audit iPad registration, uat: a public client (MSAL for iOS, no
// secret). One registration per tier, so a uat build can only get uat tokens.
// Deploy by hand under a privileged session, never the pipeline
// (docs/runbooks/entra-app-registration.md, "Pole Audit"):
//   az deployment group create --resource-group rg-fieldservices-uat \
//     --name pole-audit-ipad-uat \
//     --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 \
//     --template-file modules/entra-app-registration/main.bicep \
//     --parameters modules/entra-app-registration/instances/pole-audit-ipad-uat.bicepparam
using '../main.bicep'

param appName = 'pole-audit-ipad'
param tier = 'uat'
param displayName = 'Pole Audit iPad (uat)'

// Not a web app: no confidential-client callback.
param redirectUri = ''

// The test build's bundle id. Despite the name, com.pike.PikeEngPoleAuditProd
// is the TEST build in Intune; the production build is com.pike.PikeEngPoleAudit
// (confirmed by Joel 2026-11-04). Separate bundle ids let both sit on one iPad.
// MSAL's redirect is msauth.<bundle id>://auth.
param publicClientRedirectUris = [
  'msauth.com.pike.PikeEngPoleAuditProd://auth'
  // Non-prod only: lets the API developers get a test token in Postman
  // (OAuth 2.0, Authorization Code with PKCE). Never in prod.
  'https://oauth.pstmn.io/v1/callback'
]

// Pole Audit API (uat) (pole-audit-api-uat.bicepparam), which pre-authorizes
// this app. Fill in after deploying the API: its client id, and the
// access_as_user scope id (the API's oauth2PermissionScopes, read live).
param apiPermissions = [
  {
    resourceAppId: '73260650-2b35-49da-876c-3196193c68c1' // Pole Audit API (uat)
    scopeIds: [
      '4fa0a5ea-30c1-52e5-85a0-821cd9672e87' // access_as_user
    ]
  }
]

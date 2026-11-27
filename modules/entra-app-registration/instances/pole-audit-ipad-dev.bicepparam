// Pole Audit iPad registration, dev: a public client (MSAL for iOS, no
// secret). One registration per tier, so a dev build can only get dev tokens.
// Deploy by hand under a privileged session, never the pipeline
// (docs/runbooks/entra-app-registration.md, "Pole Audit"):
//   az deployment group create --resource-group rg-fieldservices-dev \
//     --name pole-audit-ipad-dev \
//     --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 \
//     --template-file modules/entra-app-registration/main.bicep \
//     --parameters modules/entra-app-registration/instances/pole-audit-ipad-dev.bicepparam
using '../main.bicep'

param appName = 'pole-audit-ipad'
param tier = 'dev'
param displayName = 'Pole Audit iPad (dev)'

// Not a web app: no confidential-client callback.
param redirectUri = ''

// The Dev build's bundle id (Endpoint.swift's EndpointTarget.dev).
// MSAL's redirect is msauth.<bundle id>://auth.
param publicClientRedirectUris = [
  'msauth.com.pike.PikeEngPoleAuditDev://auth'
  // Temporary (2026-11-11): the prod bundle id, so the iOS developers can test
  // sign-in before the Dev bundle has an App ID and provisioning profile.
  // Remove once their dev builds use com.pike.PikeEngPoleAuditDev.
  'msauth.com.pike.PikeEngPoleAudit://auth'
  // Non-prod only: lets the API developers get a test token in Postman
  // (OAuth 2.0, Authorization Code with PKCE). Never in prod.
  'https://oauth.pstmn.io/v1/callback'
]

// Pole Audit API (dev) (pole-audit-api-dev.bicepparam), which pre-authorizes
// this app. Fill in after deploying the API: its client id, and the
// access_as_user scope id (the API's oauth2PermissionScopes, read live).
param apiPermissions = [
  {
    resourceAppId: '938a4416-d711-433a-815f-b19953fe972f' // Pole Audit API (dev)
    scopeIds: [
      '25c1d9c7-c9d3-5d94-9121-56c3545884ed' // access_as_user
    ]
  }
]

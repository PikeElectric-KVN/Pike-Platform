// Pole Audit iPad registration, qa: a public client (MSAL for iOS, no
// secret). One registration per tier, so a qa build can only get qa tokens.
// Deploy by hand under a privileged session, never the pipeline
// (docs/runbooks/entra-app-registration.md, "Pole Audit"):
//   az deployment group create --resource-group rg-fieldservices-qa \
//     --name pole-audit-ipad-qa \
//     --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 \
//     --template-file modules/entra-app-registration/main.bicep \
//     --parameters modules/entra-app-registration/instances/pole-audit-ipad-qa.bicepparam
using '../main.bicep'

param appName = 'pole-audit-ipad'
param tier = 'qa'
param displayName = 'Pole Audit iPad (qa)'

// Not a web app: no confidential-client callback.
param redirectUri = ''

// The QA build's bundle id (Endpoint.swift's EndpointTarget.qa).
// MSAL's redirect is msauth.<bundle id>://auth.
param publicClientRedirectUris = [
  'msauth.com.pike.PikeEngPoleAuditQA://auth'
  // Non-prod only: lets the API developers get a test token in Postman
  // (OAuth 2.0, Authorization Code with PKCE). Never in prod.
  'https://oauth.pstmn.io/v1/callback'
]

// Pole Audit API (qa) (pole-audit-api-qa.bicepparam), which pre-authorizes
// this app. Fill in after deploying the API: its client id, and the
// access_as_user scope id (the API's oauth2PermissionScopes, read live).
param apiPermissions = [
  {
    resourceAppId: 'e0b97802-6957-4f2d-8f46-cd46934ad858' // Pole Audit API (qa)
    scopeIds: [
      '6a6230a0-95eb-548e-8e47-932d2918fa78' // access_as_user
    ]
  }
]

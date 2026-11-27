// AEP Oncor PDF Extractor sign-in, prod: a confidential web client (OIDC
// authorization code + PKCE). Same shape as the dev/qa/uat registrations,
// which were deployed with inline parameters before instances existed: no
// app roles, any Pike user may sign in (the app itself checks the email
// domain), email claim on.
// Deploy by hand under a privileged session, never the pipeline, after the
// rg-pdf-extractor-prod unit exists (docs/runbooks/entra-app-registration.md,
// steps 1-4 for the client secret and session secret):
//   az deployment group create --resource-group rg-pdf-extractor-prod \
//     --name entra-app-registration-pdf-extractor-prod \
//     --subscription 368a720d-0c06-465b-aefe-9d5645f77283 \
//     --template-file modules/entra-app-registration/main.bicep \
//     --parameters modules/entra-app-registration/instances/pdf-extractor-prod.bicepparam
using '../main.bicep'

param appName = 'pdf-extractor'
param tier = 'prod'
param displayName = 'AEP Oncor PDF Extractor (prod)'
param redirectUri = 'https://ca-pdf-extractor-prod.salmonbeach-32c4edef.eastus2.azurecontainerapps.io/auth/callback'

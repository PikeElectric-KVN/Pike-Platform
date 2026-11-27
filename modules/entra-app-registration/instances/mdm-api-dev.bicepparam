// One shared Entra registration for MDM dev's backend APIs (mdm-admin,
// integration-monitor, query-api), so admin-ui can call them as the
// signed-in user (Joel approved 2026-11-02). The backends validate the
// access token with pike_core.entra_auth: issuer
// https://login.microsoftonline.com/<tenant>/v2.0, audience = this
// registration's client id. No client secret: the backends only validate.
// Deploy by hand under a privileged session (docs/runbooks/entra-app-registration.md):
//   az deployment group create --resource-group rg-mdm-dev \
//     --subscription ad482d17-e1b7-496f-9d97-f56b905c6530 \
//     --template-file modules/entra-app-registration/main.bicep \
//     --parameters modules/entra-app-registration/instances/mdm-api-dev.bicepparam
using '../main.bicep'

param appName = 'mdm-api'
param tier = 'dev'
param displayName = 'MDM API (dev)'

// An API is never signed in to directly.
param redirectUri = ''
param includeEmailClaim = false

param identifierUri = 'api://9fbce44f-d64c-4f7e-bbe0-19479c36278b/mdm-api-dev'
param exposedScopes = [
  {
    value: 'user_impersonation'
    adminConsentDisplayName: 'Access MDM APIs as the signed-in user'
    adminConsentDescription: 'Lets admin-ui call mdm-admin, integration-monitor and query-api on behalf of the signed-in user.'
  }
]
// admin-ui (mdm-admin-ui-dev.bicepparam): requests the scope with no
// consent prompt.
param preAuthorizedClientAppIds = [
  '10cb5627-80e5-4757-b78d-5acd2939cc69'
]

// The same exact values as admin-ui's: mdm-admin authorizes from the
// ACCESS token's roles, which come from this registration.
param appRoles = [
  {
    value: 'DataSteward'
    displayName: 'Data Steward'
    description: 'Full access: corrections (single and bulk), resend to Concur, initial load, removed-from-Oracle.'
  }
  {
    value: 'Auditor'
    displayName: 'Auditor'
    description: 'Read-only: dashboard and audit lookup.'
  }
  {
    value: 'DocsReader'
    displayName: 'Docs Reader'
    description: 'Sign-in only: grants nothing on the APIs.'
  }
]
param appRoleAssignmentRequired = true

// admin-ui's groups (created by mdm-admin-ui-dev.bicepparam, object ids
// read live 2026-11-02), so Joel manages one set of groups for both.
param existingGroupAssignments = [
  { groupId: '292c5c0f-2cfe-4347-a5d8-a72aadebb1cc', role: 'DataSteward' } // GRP_SEC_MDM Data Stewards
  { groupId: '0e55dd80-799e-4460-a48b-e90c2afcde62', role: 'Auditor' }     // GRP_SEC_MDM Auditors
  { groupId: '78bbf8b6-dc46-4b79-9752-893a628337be', role: 'DocsReader' }  // GRP_SEC_MDM Docs Readers
]

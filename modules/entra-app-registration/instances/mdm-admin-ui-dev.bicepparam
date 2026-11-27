// admin-ui's Entra registration for MDM dev (CTE26-227; Joel approved
// 2026-11-02). Deploy by hand under a privileged session, never the
// pipeline: docs/runbooks/entra-app-registration.md.
//   az deployment group create --resource-group rg-mdm-dev \
//     --subscription ad482d17-e1b7-496f-9d97-f56b905c6530 \
//     --template-file modules/entra-app-registration/main.bicep \
//     --parameters modules/entra-app-registration/instances/mdm-admin-ui-dev.bicepparam
using '../main.bicep'

param appName = 'mdm-admin-ui'
param tier = 'dev'
param displayName = 'MDM Admin UI (dev)'

// admin-ui's own Container Apps address: the environment has public network
// access and Entra sign-in is the gate (#496, #499), so no Front Door or
// Application Gateway hostname. Set by hand in Entra on 2026-11-19 during
// sign-in setup (#413); recorded here so a redeploy keeps it. NextAuth's
// AzureADProvider callback, default id `azure-ad` (admin-ui's auth.ts).
param redirectUri = 'https://admin-ui.redocean-6ba61ffd.eastus2.azurecontainerapps.io/api/auth/callback/azure-ad'

// Exact, case-sensitive: admin-ui (src/lib/auth.ts) and mdm-admin
// (mdm_admin/auth.py) compare these strings against the ID token's roles.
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
  // Entra refuses default access (no role) on an app that declares roles
  // (2026-11-02, first deploy), so Docs Readers get a role the apps don't
  // grant anything for: signed in, /docs only.
  {
    value: 'DocsReader'
    displayName: 'Docs Reader'
    description: 'Sign-in only: the /docs pages, nothing else.'
  }
]

// Pike staff only: single-tenant, and only assigned groups can sign in.
param appRoleAssignmentRequired = true

// Pike's GRP_SEC_ naming. Docs Readers sign in with the DocsReader role
// and see only /docs.
param accessGroups = [
  {
    displayName: 'GRP_SEC_MDM Data Stewards'
    mailNickname: 'grp-sec-mdm-data-stewards'
    description: 'MDM admin-ui: DataSteward role (full access). Pike staff only; no guests.'
    role: 'DataSteward'
  }
  {
    displayName: 'GRP_SEC_MDM Auditors'
    mailNickname: 'grp-sec-mdm-auditors'
    description: 'MDM admin-ui: Auditor role (read-only). Pike staff only; no guests.'
    role: 'Auditor'
  }
  {
    displayName: 'GRP_SEC_MDM Docs Readers'
    mailNickname: 'grp-sec-mdm-docs-readers'
    description: 'MDM admin-ui: DocsReader role, /docs only. Pike staff only; no guests.'
    role: 'DocsReader'
  }
]

// Joel Schrock owns all three for now (2026-11-02) and manages membership.
// Add the business owners here, or in Entra, when they take over.
param groupOwnerIds = [
  '7174c869-9650-47a4-a605-c16d9c76db72'
]

// admin-ui calls MDM's backend APIs as the signed-in user, through MDM API
// (dev) (mdm-api-dev.bicepparam, which pre-authorizes this app). Declared
// here so the pairing is visible on both registrations. Read live
// 2026-11-02 after MDM API (dev) was created.
param apiPermissions = [
  {
    resourceAppId: '7a224bda-e9c7-4251-8431-a59b0b46c8f3' // MDM API (dev)
    scopeIds: [
      '9d6ee9a8-3ce3-5219-910d-91304d12f2c8' // user_impersonation
    ]
  }
]

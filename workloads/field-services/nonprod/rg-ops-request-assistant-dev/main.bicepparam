// workloads/field-services/nonprod/rg-ops-request-assistant-dev/main.bicepparam
// Platform-owned Key Vault + GitHub OIDC deploy identity for
// ops-request-assistant's dev tier (PikeElectric/ops-request-assistant).
// Per modules/app-platform-stack's contract, app repos hold zero
// cloud-resource ownership: this unit provisions the vault and identity,
// the app's own infra/app.bicep (in its own repo) owns the Container App
// definition and reads secrets back out via Key Vault secretRef.
//
// costCenter/owner match pdf-extractor's own convention (same Field Services
// cost center/team), per Joel's explicit confirmation 2026-10-03 — not a
// new one-off for this app.
//
// secretsOfficerPrincipalIds: the obvious candidate group
// (af296139-56ca-47ff-8910-fb5530e7a65d, "Azure - Field Services Non-Prod
// Contributor") turned out to have zero members (confirmed live via Graph,
// same empty group that cost real debugging time onboarding
// aep-oncor-pdf-extractor the same day). Set to Joel Schrock's own object ID
// as sole secrets officer for now instead — confirmed live via `az ad
// signed-in-user show`, not guessed — expand to a real group once Field
// Services' Entra group structure is sorted out.
//
// Deploys into rg-ops-request-assistant-dev, a dedicated RG per ADR-0007
// (own blast radius, independently reviewable/removable), but shares the
// existing cae-fieldservices-dev-eastus2-001 environment and the shared
// nonprod registry in rg-fieldservices-shared.
// Redeployed 2026-11-10 (comment only): deploy-units skipped this unit's
// deploys from O5 (#361) until #398 fixed the deploy condition.
using './main.bicep'

param appName = 'ops-request-assistant'
param tier = 'dev'
param logAnalyticsWorkspaceId = '/subscriptions/03614ca2-2e7d-4eb7-b2ec-293e243f9dc3/resourceGroups/rg-fieldservices-dev/providers/Microsoft.OperationalInsights/workspaces/log-fieldservices-dev-eastus2-001'
param sharedAcrName = 'crfieldservicesnonprodeastus2001'
param sharedAcrResourceGroupName = 'rg-fieldservices-shared'
param containerAppsEnvironmentName = 'cae-fieldservices-dev-eastus2-001'
param containerAppsEnvironmentResourceGroupName = 'rg-fieldservices-dev'
param githubOrg = 'PikeElectric'
param githubOrgId = '2332488'
param githubRepo = 'ops-request-assistant'
param githubRepoId = '1402444300'
// Entra group/principal object ID(s) for whoever seeds/rotates secrets via
// modules/app-platform-stack/seed-secrets.sh (Key Vault Secrets Officer).
// The deploy identity itself only gets read-only Secrets User.
param secretsOfficerPrincipalIds = ['a690387c-c696-4f01-876b-4424d7edc38b'] // JSchrock-adm (sole secrets officer for now — confirmed via az ad signed-in-user show, expand to a real group once Field Services' Entra group structure is sorted out)
param officerPrincipalType = 'User'
// NOTE (2026-10-03): the dev deploy identity (id-deploy-ops-request-assistant-dev)
// also holds a live, out-of-band "Key Vault Secrets Officer" RBAC grant scoped to
// just the jira-oauth-refresh-token secret in this vault — not modeled by this
// module's params, granted imperatively via `az role assignment create` the same
// way golden-paths/database-request's nativeCredentialException workflow step
// grants scoped secret access (established platform precedent for this exact
// exception shape, not a one-off). Needed so the app's own token-refresh
// orchestrator can persist its rotated Jira OAuth refresh token back to Key
// Vault — read-only Secrets User (above) isn't enough for that. If this pattern
// recurs for other apps, worth promoting to a real param on app-platform-stack.
param costCenter = 'CC-FIELDSERVICES'
param owner = 'field-services-team'
param applicationName = 'Ops Request Assistant'

// The adopted Postgres server's native admin login, as live (D4, 2026-11-10;
// see main.bicep). Immutable: changing it fails the deploy.
param adoptedServerAdminLogin = 'pgadminbfmduvmyyiv4k'

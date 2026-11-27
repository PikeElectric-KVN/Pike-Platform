// pike-platform :: modules/tier1-agent-identity
// Provisions the Tier 1 (diagnose & propose, non-production) AI agent
// identity per docs/ai-agent-access-model.md — a distinct identity
// from modules/tier0-agent-identity, never an upgrade of it in place
// (each tier gets its own credential and its own audit trail, per
// that doc's "no single identity accumulates privilege" rule).
//
// Read access mirrors Tier 0 exactly (Reader, Monitoring Reader, Log
// Analytics Reader) at the same subscription scope. The one addition
// is Contributor, scoped ONLY to subscriptions explicitly listed in
// nonProdWriteSubscriptionIds — this module has no way to verify a
// subscription is genuinely non-production; that responsibility
// belongs entirely to whoever calls it. Never pass a production
// subscription ID here. Prefer resource-group-scoped assignments over
// subscription-wide where the target is known narrowly enough --
// this module takes subscription IDs for now (matching Tier 0's
// pattern); tightening to resource-group scope is a real future
// improvement, not done here to avoid gold-plating a module that has
// no real non-prod target to deploy against yet (BACKLOG.md E11/S11.1).
//
// What this module deliberately does NOT do: grant any GitHub
// merge/write permission. "Can merge its own PR only in non-
// production" (docs/ai-agent-access-model.md Tier 1) is a separate,
// GitHub-side permission and gate (BACKLOG.md S11.3), not an Azure
// RBAC concern, and isn't modeled here.

@description('Workload name for this identity, e.g. "ai-agent-tier1".')
param workloadName string = 'ai-agent-tier1'

@allowed(['dev', 'qa', 'uat', 'stg', 'prod'])
param environment string

param regionCode string = 'eastus2'
param instance string = '001'

@description('GitHub org/repo whose workflow is trusted via OIDC — the agent tooling repo, not an application repo.')
param githubOrg string
param githubRepo string

@description('Real numeric GitHub org/repo IDs — confirmed live 2026-09-25 that this org PikeElectric emits OIDC subject claims as org@orgId/repo@repoId, not plain org/repo (a real failed workflow run, modules/ai-agent-factory-identity, first surfaced this: AADSTS700213, subject mismatch). Get these via `gh api orgs/<org> --jq .id` and `gh api repos/<org>/<repo> --jq .id` before deploying this identity for real.')
param githubOrgId string
param githubRepoId string

@description('Git ref subject to trust — scope this narrowly (a specific branch or GitHub Environment), never a wildcard.')
param githubRef string = 'refs/heads/main'

@description('Subscription IDs to grant Tier 1 read access to — same scope and roles as Tier 0.')
param targetSubscriptionIds array

@description('Subscription IDs to grant Tier 1 WRITE (Contributor) access to. Every entry here MUST be genuinely non-production, verified by the caller before this module is ever invoked — this module cannot check that for you. Start empty until a real non-prod target exists.')
param nonProdWriteSubscriptionIds array = []

param costCenter string
param owner string
param applicationName string

var location = resourceGroup().location
var identityName = take('id-${workloadName}-${environment}-${regionCode}-${instance}', 128)

var mandatoryTags = {
  CostCenter: costCenter
  Environment: environment
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

// Verified against this tenant's real role definitions
// (az role definition list) before use — not guessed.
var readerRoleId = 'acdd72a7-3385-48ef-bd42-f606fba81ae7'
var monitoringReaderRoleId = '43d0d8ad-25c7-4714-9337-8ba259a9fe05'
var logAnalyticsReaderRoleId = '73c42c96-874c-492b-b04d-ab87d138a893'
var contributorRoleId = 'b24988ac-6180-42a0-ab88-20f7382dd24c'

module identity 'br/public:avm/res/managed-identity/user-assigned-identity:0.6.0' = {
  name: take('deploy-${identityName}', 64)
  params: {
    name: identityName
    location: location
    tags: mandatoryTags
    federatedIdentityCredentials: [
      {
        name: 'github-oidc'
        issuer: 'https://token.actions.githubusercontent.com'
        audiences: ['api://AzureADTokenExchange']
        subject: 'repo:${githubOrg}@${githubOrgId}/${githubRepo}@${githubRepoId}:ref:${githubRef}'
      }
    ]
  }
}

module readerAssignments 'subscription-role-assignment.bicep' = [for subId in targetSubscriptionIds: {
  name: take('deploy-reader-${identityName}-${subId}', 64)
  scope: subscription(subId)
  params: {
    principalId: identity.outputs.principalId
    roleDefinitionId: readerRoleId
    roleAssignmentName: guid(subId, identityName, 'Reader')
  }
}]

module monitoringReaderAssignments 'subscription-role-assignment.bicep' = [for subId in targetSubscriptionIds: {
  name: take('deploy-monreader-${identityName}-${subId}', 64)
  scope: subscription(subId)
  params: {
    principalId: identity.outputs.principalId
    roleDefinitionId: monitoringReaderRoleId
    roleAssignmentName: guid(subId, identityName, 'MonitoringReader')
  }
}]

module logAnalyticsReaderAssignments 'subscription-role-assignment.bicep' = [for subId in targetSubscriptionIds: {
  name: take('deploy-lareader-${identityName}-${subId}', 64)
  scope: subscription(subId)
  params: {
    principalId: identity.outputs.principalId
    roleDefinitionId: logAnalyticsReaderRoleId
    roleAssignmentName: guid(subId, identityName, 'LogAnalyticsReader')
  }
}]

module nonProdContributorAssignments 'subscription-role-assignment.bicep' = [for subId in nonProdWriteSubscriptionIds: {
  name: take('deploy-contrib-${identityName}-${subId}', 64)
  scope: subscription(subId)
  params: {
    principalId: identity.outputs.principalId
    roleDefinitionId: contributorRoleId
    roleAssignmentName: guid(subId, identityName, 'Contributor')
  }
}]

output identityId string = identity.outputs.resourceId
output principalId string = identity.outputs.principalId
output clientId string = identity.outputs.clientId

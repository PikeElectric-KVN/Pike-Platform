// pike-platform :: modules/tier0-agent-identity
// Provisions the Tier 0 (observe-only) AI agent identity per
// docs/ai-agent-access-model.md — a distinct, narrowly-scoped
// identity, never a shared/human credential and never upgraded in
// place to a wider tier (each tier gets its own module/identity).
//
// Read-only, full stop: Reader (ARM resource metadata + deployment
// state), Monitoring Reader (Azure Monitor control-plane), and Log
// Analytics Reader (actual KQL query execution against workspace
// data — a separate data-plane permission Reader alone doesn't grant).
// All three role IDs verified against this tenant's real role
// definitions before use, not guessed. No write role, anywhere, ever,
// on this identity — that is the entire point of Tier 0.
//
// GitHub Actions run history read access (also named in S10.1) is
// NOT an Azure RBAC concern — it needs a separate, narrowly-scoped
// GitHub credential (a fine-grained PAT or GitHub App with `actions:
// read` only), documented in this golden path's README rather than
// modeled here.

@description('Workload name for this identity, e.g. "ai-agent-tier0".')
param workloadName string = 'ai-agent-tier0'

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

@description('Subscription IDs to grant Tier 0 read access to. Start narrow (see docs/ai-agent-access-model.md) — widening scope is a deliberate platform-team decision, not a default to reach for.')
param targetSubscriptionIds array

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

output identityId string = identity.outputs.resourceId
output principalId string = identity.outputs.principalId
output clientId string = identity.outputs.clientId

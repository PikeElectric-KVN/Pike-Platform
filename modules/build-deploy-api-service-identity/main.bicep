// pike-platform :: modules/build-deploy-api-service-identity
// GAPS.md #44 — the real build/deploy automation identity, built the
// same low-privilege way as modules/tier0-agent-identity/
// modules/tier1-agent-identity: a User-Assigned Managed Identity (UAMI)
// with a federated credential, NOT an Entra App Registration. Creating
// this needs only ordinary Azure RBAC (ManagedIdentityContributor/
// Contributor on the resource group it lives in) — it does not need
// Microsoft Graph Application.ReadWrite.All or Global Administrator.
// That elevated-permission requirement (GAPS.md #40) is specific to
// E8's app-identity-request golden path, whose actual job is creating
// Entra applications for other teams — a different problem from this
// one, which just needs to authenticate to Azure and deploy.
//
// Distinct per golden-path workflow/purpose, not shared across
// build-deploy-*/iac-ci/iac-deploy/database-request/vend-subscription/
// sandbox-decommission — matches docs/ai-agent-access-model.md's own
// stated principle ("no single identity accumulates privilege") and
// GAPS.md #44's own recommendation to stop sharing vars.AZURE_CLIENT_ID
// across workflows with genuinely different privilege needs. This one
// is scoped to exactly one golden path (build-deploy-api-service.yml)
// and one subscription (Field Services - Non-Prod), decided 2026-09-24
// as the concrete first instance rather than building all 8 at once.
//
// Federated credential subject uses GitHub's environment-based claim
// format (repo:<org>/<repo>:environment:<name>), not the ref-based
// format modules/tier0-agent-identity uses — pike-trac-webservice's
// api-deploy.yml sets `environment: dev` on its job, and GitHub's OIDC
// token subject claim reflects that when present, taking precedence
// over the branch ref. Getting this format wrong fails OIDC login the
// same way GAPS.md #44 already documented once (empty/mismatched
// vars.AZURE_CLIENT_ID) — a different-looking failure, same root
// cause: the subject claim this module trusts must exactly match what
// the real workflow run actually presents.
//
// Real caller today is pike-trac-webservice's own api-deploy.yml, not
// pike-platform's build-deploy-api-service.yml directly — S16.6 needs
// pike-trac-webservice's pipeline migrated to call this repo's reusable
// workflow before this identity is actually exercised by a real
// deploy, per the 2026-09-24 decision. Until that migration happens,
// this identity is real and correctly scoped but idle, same
// "code/identity real, live proof needs a caller that doesn't exist
// yet" pattern as E10/E15.

@description('Workload name for this identity.')
param workloadName string = 'build-deploy-api-service'

@allowed(['dev', 'qa', 'uat', 'stg', 'prod'])
@description('Environment tier this identity is scoped to — one identity per tier, not shared across dev/qa/uat, since each is a distinct GitHub Environment with its own federated-credential subject.')
param environment string

param regionCode string = 'eastus2'
param instance string = '001'

@description('GitHub org/repo whose workflow run is trusted via OIDC — the app repo that actually calls the deploy (e.g. pike-trac-webservice), never pike-platform itself, since pike-platform only defines the reusable workflow, it does not run it.')
param githubOrg string
param githubRepo string

@description('Real numeric GitHub org/repo IDs — confirmed live 2026-09-25 that this org PikeElectric emits OIDC subject claims as org@orgId/repo@repoId, not plain org/repo (a real failed workflow run first surfaced this: AADSTS700213, subject mismatch). Get these via `gh api orgs/<org> --jq .id` and `gh api repos/<org>/<repo> --jq .id`.')
param githubOrgId string
param githubRepoId string

@description('GitHub Environment name this identity trusts (e.g. "dev") — must exactly match the `environment:` key the caller workflow\'s job sets, since that determines the real subject claim GitHub issues.')
param githubEnvironment string

@description('Subscription ID this identity gets Contributor on — Field Services - Non-Prod today. Scoped to the whole subscription rather than a single resource group because a real deploy touches both the app\'s own resource group and the shared registry\'s resource group, which are distinct RGs in the same subscription.')
param targetSubscriptionId string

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
// (az role definition list) before use — not guessed. Same ID
// modules/tier1-agent-identity already uses and validated live
// (S11.4): notActions exclude Authorization write/delete,
// elevateAccess, and Subscription cancel/enable — cannot grant/modify
// RBAC, cannot self-elevate, cannot cancel the subscription it runs in.
var contributorRoleId = 'b24988ac-6180-42a0-ab88-20f7382dd24c'

module identity 'br/public:avm/res/managed-identity/user-assigned-identity:0.6.0' = {
  name: take('deploy-${identityName}', 64)
  params: {
    name: identityName
    location: location
    tags: mandatoryTags
    federatedIdentityCredentials: [
      {
        name: 'github-oidc-${githubEnvironment}'
        issuer: 'https://token.actions.githubusercontent.com'
        audiences: ['api://AzureADTokenExchange']
        subject: 'repo:${githubOrg}@${githubOrgId}/${githubRepo}@${githubRepoId}:environment:${githubEnvironment}'
      }
    ]
  }
}

module contributorAssignment 'subscription-role-assignment.bicep' = {
  name: take('deploy-contributor-${identityName}', 64)
  scope: subscription(targetSubscriptionId)
  params: {
    principalId: identity.outputs.principalId
    roleDefinitionId: contributorRoleId
    roleAssignmentName: guid(targetSubscriptionId, identityName, 'Contributor')
  }
}

@description('Resource ID of the created identity.')
output identityId string = identity.outputs.resourceId

@description('Principal ID (Entra object ID) — used for role assignments elsewhere (e.g. AcrPush, if the registry\'s own RBAC needs a narrower grant than subscription Contributor already provides).')
output principalId string = identity.outputs.principalId

@description('Client ID — this becomes the caller workflow\'s vars.AZURE_CLIENT_ID (or a dedicated, non-shared variable name per GAPS.md #44\'s own recommendation), never a name shared with any other workflow\'s identity.')
output clientId string = identity.outputs.clientId

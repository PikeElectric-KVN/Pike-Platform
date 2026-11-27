// pike-platform :: modules/ai-agent-factory-identity
// BACKLOG.md E22 (S22.5's real-apply prerequisite) — the identity
// implement-request.sh actually runs under, replacing this session's
// own standing credentials for real --apply runs. Same low-privilege
// UAMI + federated credential pattern as modules/tier0-agent-identity/
// modules/build-deploy-api-service-identity, not an Entra App
// Registration.
//
// Scoped tighter than build-deploy-api-service-identity on purpose:
// this only ever needs Contributor on the ONE resource group
// implement-request.sh targets (rg-fieldservices-dev), not the whole
// subscription — E22's own database-provisioning scope never touches
// anything else in Field Services - Non-Prod. Deployed directly AT
// that resource group's scope, so no cross-scope nested submodule is
// needed (unlike tier0/build-deploy's subscription-scoped role
// assignments) — this module's own scope already matches its role
// assignment's target.
//
// A UAMI can only authenticate via GitHub Actions OIDC exchange (or
// from an Azure resource it's attached to) — it cannot be assumed from
// an arbitrary local shell session the way a human's own az login can.
// This is why S22.5's real --apply run needs a real GitHub Actions
// workflow (.github/workflows/ai-agent-factory-implement.yml) to
// actually exercise this identity, not just deploying it and calling
// it done.

targetScope = 'resourceGroup'

@description('Workload name for this identity.')
param workloadName string = 'ai-agent-factory'

@allowed(['dev', 'qa', 'uat', 'stg', 'prod'])
param environment string

param regionCode string = 'eastus2'
param instance string = '001'

@description('GitHub org/repo whose workflow run is trusted via OIDC.')
param githubOrg string = 'PikeElectric'
param githubRepo string = 'pike-platform'

@description('Real numeric GitHub org/repo IDs — confirmed live 2026-09-25 that this org PikeElectric emits OIDC subject claims as org@orgId/repo@repoId, not plain org/repo (an actual failed workflow run first surfaced this: AADSTS700213, subject mismatch, on a federated credential built with the plain-name assumption). Get these via `gh api orgs/<org> --jq .id` and `gh api repos/<org>/<repo> --jq .id` — not guessable, not documented anywhere obvious.')
param githubOrgId string
param githubRepoId string

@description('Git ref subject to trust — narrow, never a wildcard. This workflow runs from main only, matching how implement-request.sh hardcodes its own real infra values to one subscription/resource group rather than parameterizing them broadly.')
param githubRef string = 'refs/heads/main'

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
// (az role definition list) before use — same ID every other identity
// module in this repo already uses and validated live.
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

// Deployed directly at this resource group's scope -- no nested
// submodule needed, unlike the subscription-scoped identities
// elsewhere in this repo.
resource roleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(resourceGroup().id, identityName, 'Contributor')
  properties: {
    principalId: identity.outputs.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', contributorRoleId)
  }
}

@description('Resource ID of the created identity.')
output identityId string = identity.outputs.resourceId

@description('Principal ID (Entra object ID).')
output principalId string = identity.outputs.principalId

@description('Client ID — becomes vars.AI_AGENT_FACTORY_CLIENT_ID on this repo, a distinct name so it never collides with any other workflow identity (GAPS.md #44).')
output clientId string = identity.outputs.clientId

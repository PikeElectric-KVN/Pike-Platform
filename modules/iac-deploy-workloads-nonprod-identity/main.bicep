// pike-platform :: modules/iac-deploy-workloads-nonprod-identity
// ADR-0008 identity matrix: id-iac-deploy-workloads-nonprod. The first
// write-capable pipeline identity in this tenant (every other identity in
// this repo is either a golden-path app identity or read-only). Used by
// deploy-units.yml's stage-2 deploy job (ADR-0007 Phase 3 stage 2).
//
// Scope, deliberately minimal (ADR-0008 §6 "rollout: smallest grant
// first", decided 2026-09-30): Contributor on rg-pike-dev-sandbox ONLY,
// not any real workload RG — not even the rg-pdf-extractor-{dev,qa,uat}
// units in the very same subscription. This identity's only real job
// right now is proving the whole stage-2 mechanism (environment-scoped
// OIDC, the pre-deploy what-if re-check, `az stack group create`) against
// one inert RG, exactly as ADR-0008 §6 designed, before this identity (or
// a sibling one) is ever granted a real workload's RG.
//
// Widening this identity's scope to a real unit is a separate, reviewed
// change per ADR-0008 principle 5 ("grants are codified where the scope
// is created"): the RG's own subscription unit grants Contributor to this
// identity's principalId, not this module. This module only ever defines
// the identity and its rg-pike-dev-sandbox grant — nothing else.
//
// deploy-units.yml's deploy job also gates on an explicit allowlist
// (ci/units/granted-nonprod-units.txt) so it only ATTEMPTS units this
// identity actually has Contributor on — it does not rely on Azure
// AuthorizationFailed as the gate, which would just be a noisy failure
// for every other managed unit in the affected set.
//
// Federated credential subject uses `environment:nonprod` (ADR-0008
// principle 4): only a job GitHub has let into the `nonprod` environment
// can get a token for this identity.
//
// Bootstrap: this identity cannot create itself. A cloud team lead
// deploys it by hand, under their own PIM-activated access, per
// docs/runbooks/pipeline-identities.md — never a pipeline identity, never
// an agent (AGENTS.md §2, "everything else is gated").

targetScope = 'resourceGroup'

@description('Workload name for this identity.')
param workloadName string = 'iac-deploy-workloads-nonprod'

@allowed(['dev', 'qa', 'uat', 'stg', 'prod'])
param environment string = 'dev'

param regionCode string = 'eastus2'
param instance string = '001'

@description('GitHub org/repo whose workflow run is trusted via OIDC.')
param githubOrg string = 'PikeElectric'
param githubRepo string = 'pike-platform'

@description('Real numeric GitHub org/repo IDs (GAPS.md #53) — get via `gh api orgs/<org> --jq .id` and `gh api repos/<org>/<repo> --jq .id`, not guessable.')
param githubOrgId string
param githubRepoId string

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

// Built-in Contributor (same GUID in every tenant).
var contributorRoleId = 'b24988ac-6180-42a0-ab88-20f7382dd24c'

module identity 'br/public:avm/res/managed-identity/user-assigned-identity:0.6.0' = {
  name: take('deploy-${identityName}', 64)
  params: {
    name: identityName
    location: location
    tags: mandatoryTags
    federatedIdentityCredentials: [
      {
        name: 'github-oidc-environment-nonprod'
        issuer: 'https://token.actions.githubusercontent.com'
        audiences: ['api://AzureADTokenExchange']
        subject: 'repo:${githubOrg}@${githubOrgId}/${githubRepo}@${githubRepoId}:environment:nonprod'
      }
    ]
  }
}

resource contributorAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(resourceGroup().id, identityName, 'Contributor')
  properties: {
    principalId: identity.outputs.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', contributorRoleId)
  }
}

@description('Resource ID of the created identity.')
output identityId string = identity.outputs.resourceId

@description('Principal ID (Entra object ID) — needed by any future unit that grants this identity Contributor on a real workload RG (ADR-0008 principle 5).')
output principalId string = identity.outputs.principalId

@description('Client ID — becomes vars.AZURE_DEPLOY_CLIENT_ID for deploy-units.yml. A dedicated name, not shared with any plan or golden-path identity (GAPS.md #44).')
output clientId string = identity.outputs.clientId

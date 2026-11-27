// pike-platform :: modules/iac-plan-main-identity
// ADR-0008 identity matrix: id-iac-plan-main. Read-only counterpart of
// modules/iac-ci-whatif-identity (id-iac-plan-pr) for the push-to-main
// path: deploy-units.yml's pre-deploy what-if re-check (ADR-0007 §5 step
// 4) and, later, nightly drift detection. Same Reader + Pike IaC What-If
// Operator permissions, same inert rg-pike-dev-sandbox scope — ADR-0008
// §6 rollout step 1 deliberately keeps both plan identities and the one
// deploy identity (modules/iac-deploy-workloads-nonprod-identity) scoped
// to this one sandbox RG before any real workload RG is granted access.
//
// Federated credential subject uses the `environment:plan` claim
// (ADR-0008 principle 4), not `pull_request`: this identity is used by a
// job that runs on push to main, which GitHub Environments can gate
// (required reviewers, branch restrictions) in a way a pull_request
// trigger cannot. The `plan` GitHub Environment has no required
// reviewers (ADR-0008 §3) — it exists so this identity is
// environment-bound, not to add an approval gate to a read-only check.
//
// Bootstrap: this identity cannot create itself. A cloud team lead
// deploys it by hand, under their own PIM-activated access, per
// docs/runbooks/pipeline-identities.md — never a pipeline identity, never
// an agent (AGENTS.md §2, "everything else is gated").

targetScope = 'resourceGroup'

@description('Workload name for this identity.')
param workloadName string = 'iac-plan-main'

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

@description('GUID of the Pike IaC What-If Operator custom role (output roleDefinitionGuid of modules/iac-whatif-operator-role). The role must already exist, defined at a management group above this RG.')
param whatIfOperatorRoleDefinitionGuid string

var location = resourceGroup().location
var identityName = take('id-${workloadName}-${environment}-${regionCode}-${instance}', 128)

var mandatoryTags = {
  CostCenter: costCenter
  Environment: environment
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

// Built-in Reader (same GUID in every tenant).
var readerRoleId = 'acdd72a7-3385-48ef-bd42-f606fba81ae7'

module identity 'br/public:avm/res/managed-identity/user-assigned-identity:0.6.0' = {
  name: take('deploy-${identityName}', 64)
  params: {
    name: identityName
    location: location
    tags: mandatoryTags
    federatedIdentityCredentials: [
      {
        name: 'github-oidc-environment-plan'
        issuer: 'https://token.actions.githubusercontent.com'
        audiences: ['api://AzureADTokenExchange']
        subject: 'repo:${githubOrg}@${githubOrgId}/${githubRepo}@${githubRepoId}:environment:plan'
      }
    ]
  }
}

resource readerAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(resourceGroup().id, identityName, 'Reader')
  properties: {
    principalId: identity.outputs.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', readerRoleId)
  }
}

resource whatIfOperatorAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(resourceGroup().id, identityName, 'IaCWhatIfOperator')
  properties: {
    principalId: identity.outputs.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', whatIfOperatorRoleDefinitionGuid)
  }
}

@description('Resource ID of the created identity.')
output identityId string = identity.outputs.resourceId

@description('Principal ID (Entra object ID).')
output principalId string = identity.outputs.principalId

@description('Client ID — becomes vars.AZURE_CLIENT_ID for deploy-units.yml\'s whatif-recheck job specifically. A dedicated name, not shared with the PR identity or any golden-path identity (GAPS.md #44).')
output clientId string = identity.outputs.clientId

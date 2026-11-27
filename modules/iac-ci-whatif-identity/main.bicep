// pike-platform :: modules/iac-ci-whatif-identity
// GAPS.md #44's what-if-specific slice — the identity iac-ci.yml's
// `what-if` job actually logs in as, replacing the empty
// vars.AZURE_CLIENT_ID/AZURE_TENANT_ID/AZURE_SUBSCRIPTION_ID_DEV that
// made every PR's what-if check fail at the Azure login step (found
// live reviewing PR #65/#63, both merged with this same failure —
// confirmed pre-existing, not caused by either PR). Same low-privilege
// UAMI + federated credential pattern as modules/tier0-agent-identity/
// modules/ai-agent-factory-identity/modules/build-deploy-api-service-
// identity, not an Entra App Registration.
//
// Federated credential subject uses the `pull_request` claim format,
// NOT a ref- or environment-based one: iac-ci.yml triggers on
// `pull_request` (every PR, any branch), and GitHub's OIDC token issues
// a FIXED subject (`repo:<org>@<orgId>/<repo>@<repoId>:pull_request`)
// for that trigger type regardless of which branch/PR — there is no
// per-branch subject to scope tighter than that for a repo-wide PR
// check. Confirmed live 2026-09-25 (GAPS.md #53) that this tenant
// requires the numeric org@orgId/repo@repoId form, not plain org/repo.
//
// Scoped to exactly one, brand-new, dedicated resource group
// (rg-pike-dev-sandbox) — not the whole subscription, and not an
// existing shared one (rg-fieldservices-dev/-shared) — since this
// identity's only real job is letting `what-if` simulate a deploy of
// modules/network/main.bicep + the rg-pike-dev-sandbox unit's params
// (workloads/field-services/nonprod/rg-pike-dev-sandbox/, formerly
// environments/dev/network.bicepparam)
// against something, and that something should be inert, empty, and
// unable to affect any real domain's resources if this identity or the
// what-if job's inputs are ever misconfigured.

// ADR-0008 decision A (2026-09-26): READ-ONLY. This identity used to hold
// Contributor on its RG. A `pull_request` workflow runs the PR branch's
// own code, so anyone with write access to the repo can edit iac-ci.yml
// in a PR and use this identity's token; that token must not be able to
// write. It now gets Reader + the custom What-If Operator role
// (modules/iac-whatif-operator-role), and ci/what-if-gate/run-gate.sh runs
// what-if with --validation-level providerNoRbac (#78).
//
// Changing an EXISTING deployment of this module: incremental deploys never
// delete, so redeploying does NOT remove the old Contributor assignment.
// Remove it explicitly, then verify, per docs/runbooks/pipeline-identities.md.

targetScope = 'resourceGroup'

@description('Workload name for this identity.')
param workloadName string = 'iac-ci-whatif'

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
        name: 'github-oidc-pull-request'
        issuer: 'https://token.actions.githubusercontent.com'
        audiences: ['api://AzureADTokenExchange']
        subject: 'repo:${githubOrg}@${githubOrgId}/${githubRepo}@${githubRepoId}:pull_request'
      }
    ]
  }
}

// Both assigned at this resource group's scope. The identity previews
// deployments into this one sandbox RG and nothing else. Widening its scope
// (ADR-0008: eventually Pike Root, for tenant-wide plan and drift checks)
// is a separate, reviewed change.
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

@description('Client ID — becomes vars.AZURE_CLIENT_ID for iac-ci.yml specifically. A dedicated name, not shared with any other workflow\'s identity (GAPS.md #44).')
output clientId string = identity.outputs.clientId

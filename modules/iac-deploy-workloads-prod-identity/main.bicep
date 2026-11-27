// pike-platform :: modules/iac-deploy-workloads-prod-identity
// ADR-0008 identity matrix: id-iac-deploy-workloads-prod. Used by
// deploy-prod.yml (docs/plans/prod-stage.md PS-3), which runs only for a
// `prod/` tag on a main commit, after the `prod` environment's approval.
//
// The identity and its one federated credential, nothing else: it assigns
// itself NO roles, not even on the resource group it lives in (unlike
// id-iac-deploy-workloads-nonprod, which proved the mechanism on
// rg-pike-dev-sandbox). Every grant comes from
// modules/iac-deploy-workloads-prod-rg-grant, one reviewed instance per
// prod app resource group, applied by a cloud team lead (plan PS-2, D2:
// prod RBAC stays a human step, ADR-0008 decision C).
//
// Federated credential subject `environment:prod` (ADR-0008 principle 4):
// only a job GitHub has let into the `prod` environment can get a token
// for this identity. That environment accepts only `prod/*` tags and needs
// an approval (plan PS-4), so those rules are enforced before Azure issues
// a token. Same numeric-ID subject format as the non-prod identity
// (GAPS.md #53), so a renamed org or repo can't inherit the trust.
//
// Location (plan D1, decided 2026-11-11): next to the non-prod pipeline
// identities in rg-pike-dev-sandbox (Field Services - Non-Prod), moving to
// the platform management subscription with its siblings later (ADR-0008
// decision D). A prod identity in a non-prod subscription is weaker
// isolation: whoever can write role assignments or federated credentials
// on rg-pike-dev-sandbox can reach this identity. Recorded in the plan.
//
// Bootstrap: this identity cannot create itself. A cloud team lead
// deploys it by hand, under their own PIM-activated access, per
// docs/runbooks/pipeline-identities.md ("Bootstrap the prod deploy
// identity") — never a pipeline identity, never an agent.

targetScope = 'resourceGroup'

@description('Workload name for this identity.')
param workloadName string = 'iac-deploy-workloads-prod'

@description('Environment tag and name segment. prod: the identity deploys prod, although it lives in a non-prod resource group (plan D1).')
@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string = 'prod'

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

module identity 'br/public:avm/res/managed-identity/user-assigned-identity:0.6.0' = {
  name: take('deploy-${identityName}', 64)
  params: {
    name: identityName
    location: location
    tags: mandatoryTags
    federatedIdentityCredentials: [
      {
        name: 'github-oidc-environment-prod'
        issuer: 'https://token.actions.githubusercontent.com'
        audiences: ['api://AzureADTokenExchange']
        subject: 'repo:${githubOrg}@${githubOrgId}/${githubRepo}@${githubRepoId}:environment:prod'
      }
    ]
  }
}

@description('Resource ID of the created identity.')
output identityId string = identity.outputs.resourceId

@description('Principal ID (Entra object ID): deployPrincipalId in every modules/iac-deploy-workloads-prod-rg-grant instance.')
output principalId string = identity.outputs.principalId

@description('Client ID: becomes AZURE_DEPLOY_PROD_CLIENT_ID on the `prod` GitHub environment (plan PS-4). Not shared with any other identity (GAPS.md #44).')
output clientId string = identity.outputs.clientId

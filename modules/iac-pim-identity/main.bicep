// pike-platform :: modules/iac-pim-identity
// id-iac-pim: the identity ci/pim/reconcile.py applies access files as
// (PIM eligibility for groups, and each role's activation policy). Only
// pim-apply.yml uses it.
//
// Why a reconciler and not Bicep (confirmed live, 2026-11-20, MDM
// Non-Prod): Azure rejects a second PUT of an existing
// roleEligibilityScheduleRequests name, even after its scope is deleted,
// so an eligibility in a unit breaks every redeploy after the first; and
// roleManagementPolicies can't be deployed at all ("Not implemented",
// and current Bicep types mark it existing-only). The reconciler reads
// live state and only sends the change that's missing.
//
// The identity and its one federated credential, nothing else: it assigns
// itself no roles. Its only grant is modules/iac-pim-operator-grant, one
// reviewed instance per subscription, applied by a cloud team lead by
// hand (prod RBAC stays a human step, ADR-0008 decision C).
//
// Federated credential subject `environment:pim`: only a job GitHub has
// let into the `pim` environment can get a token. That environment
// accepts only `main` and needs an approval, so both are enforced before
// Azure issues a token. Its own environment, not `prod`, so an access
// change doesn't wait for (or ride along with) an app release tag. Same
// numeric-ID subject format as the other identities (GAPS.md #53).
//
// Location: next to the other pipeline identities in rg-pike-dev-sandbox,
// with the same weaker-isolation caveat recorded for
// id-iac-deploy-workloads-prod (docs/plans/prod-stage.md D1).
//
// Bootstrap: a cloud team lead deploys it by hand (docs/runbooks/
// pipeline-identities.md, "PIM identity") — never a pipeline identity,
// never an agent.

targetScope = 'resourceGroup'

@description('Workload name for this identity.')
param workloadName string = 'iac-pim'

@description('Environment tag and name segment. prod: the identity changes prod access, although it lives in a non-prod resource group.')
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
        name: 'github-oidc-environment-pim'
        issuer: 'https://token.actions.githubusercontent.com'
        audiences: ['api://AzureADTokenExchange']
        subject: 'repo:${githubOrg}@${githubOrgId}/${githubRepo}@${githubRepoId}:environment:pim'
      }
    ]
  }
}

@description('Resource ID of the created identity.')
output identityId string = identity.outputs.resourceId

@description('Principal ID (Entra object ID): pimPrincipalId in every modules/iac-pim-operator-grant instance.')
output principalId string = identity.outputs.principalId

@description('Client ID: becomes AZURE_PIM_CLIENT_ID on the `pim` GitHub environment. Not shared with any other identity (GAPS.md #44).')
output clientId string = identity.outputs.clientId

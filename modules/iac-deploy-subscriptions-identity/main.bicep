// pike-platform :: modules/iac-deploy-subscriptions-identity
// ADR-0008 identity matrix: id-iac-deploy-subscriptions. The platform-
// layer identity for subscription-vending.yml — vends new subscriptions,
// places them under the right management group, assigns the domain/
// sandbox baseline policy, and tags them.
//
// Narrower than ADR-0008 decision B's original design (confirmed with
// Joel, 2026-10-12): this identity does NOT get RBAC Administrator with
// an ABAC condition. That capability exists to hand off Contributor on
// newly-created resource groups to the workload deploy identities
// (ADR-0008 principle 5) — a real need, but not one anything currently
// vended by this identity exercises yet (new subscriptions get their
// first resource-group units adopted/deployed separately, by whichever
// identity owns that unit, same as every other workloads/ unit). Add
// RBAC-grantor rights (modules/iac-deploy-rbac-grantor-role, the already-
// generalized version of decision B's pattern — narrower than RBAC
// Administrator, ABAC-conditioned to an explicit role allowlist) only
// when a real case needs it, per ADR-0008 §6 "smallest grant first."
//
// Scope, deliberately minimal for the same reason as id-iac-plan-main/
// id-iac-deploy-workloads-nonprod (ADR-0008 §6, GAPS.md #102): this
// module only creates the identity itself, in the same bootstrap RG
// (rg-pike-dev-sandbox) those two already live in — not yet the
// dedicated platform management subscription ADR-0008 decision D
// describes (that hasn't been vended either; moving pipeline identities
// there is a separate, later migration, matching how those two
// identities haven't moved yet). The identity's actual working
// permissions (Management Group Contributor + Resource Policy
// Contributor + Tag Contributor, scoped to mg-itinnovations only, not
// every management group) are granted by a separate, management-group-
// scoped deployment -- modules/iac-deploy-subscriptions-mg-grant --
// since a resourceGroup-scoped template cannot declare a role
// assignment at a management-group scope. Grow to more management
// groups the same way workload grants grow: one more scope, one more
// reviewed change, when a real subscription-vending request needs it.
//
// Federated credential subject uses `environment:platform` (ADR-0008
// principle 4), matching the identity matrix's own row for this
// identity -- a distinct GitHub Environment from plan/nonprod/prod,
// gated by its own required reviewers once those are set up (ADR-0008
// §3: 1 approver, from the cloud team leads team).
//
// Bootstrap: this identity cannot create itself. A cloud team lead
// deploys it by hand, under their own PIM-activated access, per
// docs/runbooks/pipeline-identities.md -- never a pipeline identity,
// never an agent (AGENTS.md §2, "everything else is gated").

targetScope = 'resourceGroup'

@description('Workload name for this identity.')
param workloadName string = 'iac-deploy-subscriptions'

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

module identity 'br/public:avm/res/managed-identity/user-assigned-identity:0.6.0' = {
  name: take('deploy-${identityName}', 64)
  params: {
    name: identityName
    location: location
    tags: mandatoryTags
    federatedIdentityCredentials: [
      {
        name: 'github-oidc-environment-platform'
        issuer: 'https://token.actions.githubusercontent.com'
        audiences: ['api://AzureADTokenExchange']
        subject: 'repo:${githubOrg}@${githubOrgId}/${githubRepo}@${githubRepoId}:environment:platform'
      }
    ]
  }
}

@description('Resource ID of the created identity.')
output identityId string = identity.outputs.resourceId

@description('Principal ID (Entra object ID) — input to modules/iac-deploy-subscriptions-mg-grant.')
output principalId string = identity.outputs.principalId

@description('Client ID — becomes a dedicated repo variable for vend-subscription.yml specifically (GAPS.md #44: never shared with iac-ci.yml/iac-deploy.yml\'s identities).')
output clientId string = identity.outputs.clientId

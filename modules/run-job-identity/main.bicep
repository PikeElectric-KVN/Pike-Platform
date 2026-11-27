// pike-platform :: modules/run-job-identity
// ADR-0013 Phase 2: the identity .github/workflows/run-job.yml signs in as
// to start one registered Container Apps Job, so people re-run jobs
// without portal or az access, and every run is recorded (who, which job,
// which execution) in the Actions log and the ARM Activity Log.
//
// This module makes the UAMI and its federated credential, and grants
// NOTHING. Each job's own unit grants it Pike Container Apps Job Starter
// on that job only (modules/job-start-grants, D5), so it can start
// registered jobs and nothing else, and removing a job removes the grant
// with it (ADR-0009). Start rights amount to the job's own identity (the
// start API accepts a template override), so the workflow never sends a
// body, and this identity is treated like the jobs it can start.
//
// The federated credential trusts one GitHub environment of
// PikeElectric/pike-platform (run-job-nonprod by default): main only, with a
// required reviewer. One identity per band; prod gets its own when a prod
// job is registered.
//
// Bootstrap: an identity can't create itself. A cloud team lead deploys it
// by hand under their own access (ADR-0008, docs/runbooks/jobs.md), into
// rg-pike-dev-sandbox beside the other pipeline identities.

targetScope = 'resourceGroup'

@description('Band the identity starts jobs in. Only nonprod has registered jobs today.')
@allowed(['nonprod', 'prod'])
param band string = 'nonprod'

param regionCode string = 'eastus2'
param instance string = '001'

@description('GitHub org/repo whose workflow run is trusted via OIDC.')
param githubOrg string = 'PikeElectric'
param githubRepo string = 'pike-platform'

@description('Real numeric GitHub org/repo IDs (GAPS.md #53).')
param githubOrgId string
param githubRepoId string

@description('GitHub environment run-job.yml runs in for this band: main only, with a required reviewer.')
param githubEnvironment string = 'run-job-${band}'

param costCenter string
param owner string
param applicationName string

var location = resourceGroup().location
var identityName = 'id-run-job-${band}-${regionCode}-${instance}'

var mandatoryTags = {
  CostCenter: costCenter
  Environment: band == 'prod' ? 'prod' : 'dev'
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
        name: 'github-oidc-environment-${githubEnvironment}'
        issuer: 'https://token.actions.githubusercontent.com'
        audiences: ['api://AzureADTokenExchange']
        subject: 'repo:${githubOrg}@${githubOrgId}/${githubRepo}@${githubRepoId}:environment:${githubEnvironment}'
      }
    ]
  }
}

@description('Principal ID: goes in each unit\'s jobStarterPrincipalIds (modules/job-start-grants).')
output principalId string = identity.outputs.principalId

@description('Client ID: the RUN_JOB_CLIENT_ID variable on the run-job GitHub environment.')
output clientId string = identity.outputs.clientId

output identityId string = identity.outputs.resourceId

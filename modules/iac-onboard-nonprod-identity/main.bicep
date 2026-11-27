// pike-platform :: modules/iac-onboard-nonprod-identity
// id-iac-onboard-nonprod: applies the cloud-team-approved, engine-rendered
// grant instance for a new non-prod unit (its resource group and the
// pipeline's grants on it) in deploy-units.yml's onboard job, before the
// unit itself deploys (new-app onboarding, D1-D7, 2026-11-06).
//
// This module only defines the identity. Its roles come from
// modules/iac-onboard-nonprod-grant, one instance per domain non-prod
// subscription (D2), and are defined by modules/iac-onboard-nonprod-roles.
// It lives with the other IaC identities in rg-pike-dev-sandbox (D7: not
// waiting for GAPS #181's identity resource group) and has no access there.
//
// Federated credential subject `environment:nonprod-onboarding`: only a job
// GitHub lets into that environment (deployment branch main only) can get
// a token for it, so only code on main drives it.
//
// Bootstrap: a cloud team lead deploys it by hand
// (docs/runbooks/pipeline-identities.md, "Onboarding identity"), never a
// pipeline identity and never an agent.

targetScope = 'resourceGroup'

param workloadName string = 'iac-onboard-nonprod'

@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string = 'dev'

param regionCode string = 'eastus2'
param instance string = '001'

param githubOrg string = 'PikeElectric'
param githubRepo string = 'pike-platform'

@description('Real numeric GitHub org/repo IDs (GAPS.md #53).')
param githubOrgId string
param githubRepoId string

param costCenter string
param owner string
param applicationName string

var identityName = take('id-${workloadName}-${environment}-${regionCode}-${instance}', 128)

module identity 'br/public:avm/res/managed-identity/user-assigned-identity:0.6.0' = {
  name: take('deploy-${identityName}', 64)
  params: {
    name: identityName
    location: resourceGroup().location
    tags: {
      CostCenter: costCenter
      Environment: environment
      Owner: owner
      Application: applicationName
      ManagedBy: 'pike-platform'
    }
    federatedIdentityCredentials: [
      {
        name: 'github-oidc-environment-nonprod-onboarding'
        issuer: 'https://token.actions.githubusercontent.com'
        audiences: ['api://AzureADTokenExchange']
        subject: 'repo:${githubOrg}@${githubOrgId}/${githubRepo}@${githubRepoId}:environment:nonprod-onboarding'
      }
    ]
  }
}

@description('Resource ID of the identity.')
output identityId string = identity.outputs.resourceId

@description('Principal ID (Entra object ID); modules/iac-onboard-nonprod-grant looks it up by name.')
output principalId string = identity.outputs.principalId

@description('Client ID: becomes vars.AZURE_ONBOARD_CLIENT_ID for deploy-units.yml.')
output clientId string = identity.outputs.clientId

extension microsoftGraphV1

// pike-platform :: modules/iac-request-resolve-identity
// The identity workload-request-pr.yml's open-pr job signs in as (G8, the
// requests GitHub App, 2026-11-09). It runs
// `generate-from-request.sh --resolve`, which looks up a request's
// secretsOfficers in Entra: `az ad group show` for groups, `az ad user show`
// for users.
//
// Two permissions: Microsoft Graph Group.Read.All and User.Read.All
// (application). Both are read-only, tenant-wide, Tier 3 in
// docs/entra-permission-catalog.md. No Azure RBAC at all: the workflow
// signs in with allow-no-subscriptions.
//
// Same UAMI + federated credential pattern as the other pipeline
// identities, trusting environment:platform-requests only. That GitHub
// Environment's deployment branch is main only, and repository_dispatch
// always runs from main (workload-requests/requests-app.md).
//
// Deployed by hand (it holds Graph app roles, so no pipeline identity can
// deploy it): a person with Privileged Role Administrator (to assign the
// Graph app roles; that assignment is the admin consent) and write on
// rg-pike-dev-sandbox. Steps: docs/runbooks/pipeline-identities.md,
// "Request resolve identity".

targetScope = 'resourceGroup'

param workloadName string = 'iac-request-resolve'

@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string = 'dev'

param regionCode string = 'eastus2'
param instance string = '001'

@description('GitHub org/repo whose workflow run is trusted via OIDC.')
param githubOrg string = 'PikeElectric'
param githubRepo string = 'pike-platform'

@description('Real numeric GitHub org/repo IDs (GAPS.md #53).')
param githubOrgId string
param githubRepoId string

param costCenter string
param owner string
param applicationName string

var identityName = take('id-${workloadName}-${environment}-${regionCode}-${instance}', 128)

// Microsoft Graph's well-known appId and its Group.Read.All and
// User.Read.All app roles (same in every tenant; read live 2026-11-09).
var graphAppId = '00000003-0000-0000-c000-000000000000'
var groupReadAllRoleId = '5b567255-7703-4780-807c-7be8301ae99b'
var userReadAllRoleId = 'df021288-bdef-4463-88db-98f22de89214'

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
        name: 'github-oidc-environment-platform-requests'
        issuer: 'https://token.actions.githubusercontent.com'
        audiences: ['api://AzureADTokenExchange']
        subject: 'repo:${githubOrg}@${githubOrgId}/${githubRepo}@${githubRepoId}:environment:platform-requests'
      }
    ]
  }
}

resource graph 'Microsoft.Graph/servicePrincipals@v1.0' existing = {
  appId: graphAppId
}

resource groupReadAll 'Microsoft.Graph/appRoleAssignedTo@v1.0' = {
  principalId: identity.outputs.principalId
  resourceId: graph.id
  appRoleId: groupReadAllRoleId
}

resource userReadAll 'Microsoft.Graph/appRoleAssignedTo@v1.0' = {
  principalId: identity.outputs.principalId
  resourceId: graph.id
  appRoleId: userReadAllRoleId
}

@description('Client ID: set as variable AZURE_REQUEST_RESOLVE_CLIENT_ID in the platform-requests environment.')
output clientId string = identity.outputs.clientId

@description('Principal ID (Entra object ID).')
output principalId string = identity.outputs.principalId

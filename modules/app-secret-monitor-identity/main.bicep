extension microsoftGraphV1

// pike-platform :: modules/app-secret-monitor-identity
// The identity check-expiring-app-secrets.yml signs in as (BACKLOG.md E9).
// That workflow has failed every day since it was added, because
// vars.APP_SECRET_MONITOR_CLIENT_ID was never set: the identity it names
// was never created. This creates it.
//
// One permission: Microsoft Graph Application.Read.All (application), to
// list app registrations and their passwordCredentials' expiry dates.
// Read-only, tenant-wide, Tier 3 in docs/entra-permission-catalog.md. No
// Azure RBAC at all: the workflow signs in with allow-no-subscriptions.
//
// Same UAMI + federated credential pattern as the other pipeline
// identities, trusting environment:plan (ADR-0008 principle 4). The plan
// GitHub Environment only runs from main.
//
// Deployed by hand (it holds a Graph app role, so no pipeline identity can
// deploy it): a person with Privileged Role Administrator (to assign the
// Graph app role) and write on rg-pike-dev-sandbox. Command in
// main.bicepparam. Then set repo variable APP_SECRET_MONITOR_CLIENT_ID to
// the clientId output.

targetScope = 'resourceGroup'

param workloadName string = 'app-secret-monitor'

@allowed(['dev', 'qa', 'uat', 'prod'])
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

// Microsoft Graph's well-known appId, and its Application.Read.All app
// role (same in every tenant; read live 2026-11-05).
var graphAppId = '00000003-0000-0000-c000-000000000000'
var applicationReadAllRoleId = '9a5d68dd-52b0-4cc2-bd40-abcf44ac3a30'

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

resource graph 'Microsoft.Graph/servicePrincipals@v1.0' existing = {
  appId: graphAppId
}

resource applicationReadAll 'Microsoft.Graph/appRoleAssignedTo@v1.0' = {
  principalId: identity.outputs.principalId
  resourceId: graph.id
  appRoleId: applicationReadAllRoleId
}

@description('Client ID: set as repo variable APP_SECRET_MONITOR_CLIENT_ID.')
output clientId string = identity.outputs.clientId

@description('Principal ID (Entra object ID).')
output principalId string = identity.outputs.principalId

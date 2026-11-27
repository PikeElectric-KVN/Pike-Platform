// pike-platform :: modules/alert-fire-test-identity
// The identity .github/workflows/alert-fire-test.yml signs in as for one
// domain tier: it raises a real fault, proves the tier's alert fired and
// reached its action group, then cleans up (AGENTS.md §4: an alert is
// tested against a real fault, not assumed). Joel, 2026-11-08: codified and
// repeatable, never a hand-made grant.
//
// This module makes the UAMI, its federated credential and one read grant:
//   - Monitoring Reader on this resource group, so the workflow can read the
//     fired alert and its history (the "action group executed" event).
//     Alerts are visible to whoever can read the alert's target resource, so
//     the grant has to cover the targets: the resource group covers every
//     alert target a scenario may use (Service Bus, App Insights, apps,
//     jobs), and a new scenario needs no new grant. Read only: no
//     listKeys, no secrets, no data plane.
// The data-plane grants a scenario needs (e.g. Service Bus Data Sender on a
// topic, Data Receiver on one subscription for its dead-letter queue) are
// declared by the caller against the entity (modules/service-bus or its
// entities.bicep), at entity scope, never the namespace.
//
// The federated credential trusts one GitHub environment
// (alert-fire-test by default), which runs from main only and needs a
// reviewer's approval; the client ID goes in that environment's variables.
// Dev tiers only: a fault test never runs against prod.

targetScope = 'resourceGroup'

@description('Domain slug, e.g. "mdm".')
param workloadName string


param regionCode string = 'eastus2'
param instance string = '001'

param location string = resourceGroup().location

@description('GitHub org/repo whose workflow run is trusted via OIDC.')
param githubOrg string = 'PikeElectric'
param githubRepo string = 'pike-platform'

@description('Real numeric GitHub org/repo IDs (GAPS.md #53).')
param githubOrgId string
param githubRepoId string

@description('GitHub environment the workflow job runs in. Main only, with a required reviewer.')
param githubEnvironment string = 'alert-fire-test'

param costCenter string
param owner string
param applicationName string

// Dev only, fixed rather than a parameter: a fault test never runs against
// qa, uat or prod data.
var environment = 'dev'

var identityName = 'id-alert-fire-test-${workloadName}-${environment}-${regionCode}-${instance}'

var mandatoryTags = {
  CostCenter: costCenter
  Environment: environment
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

var monitoringReaderRoleId = '43d0d8ad-25c7-4714-9337-8ba259a9fe05' // Monitoring Reader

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

resource alertReader 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(resourceGroup().id, identityName, monitoringReaderRoleId)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', monitoringReaderRoleId)
    principalId: identity.outputs.principalId
    principalType: 'ServicePrincipal'
  }
}

@description('Client ID: set as the alert-fire-test environment variable the scenario names (ci/alert-fire-test/scenarios.json).')
output clientId string = identity.outputs.clientId

@description('Principal ID (Entra object ID), for the caller\'s entity-scoped data-plane grants.')
output principalId string = identity.outputs.principalId

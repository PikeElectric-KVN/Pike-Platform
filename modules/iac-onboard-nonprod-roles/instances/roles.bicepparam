// The two onboarding roles, deployed once at mg-pikeroot and assignable only
// in the non-prod subscriptions whose apps are onboarded by deploy-units'
// onboard job (Joel, 2026-11-09). Each gets a grant instance under
// modules/iac-onboard-nonprod-grant/instances/.
//
// The list is data, assignable-subscriptions.json (new-domain plan A-4): a
// domain request adds its subscription there. Widening is still an RBAC change,
// reviewed like any other; modules/pipeline-identity.tests.ps1 pins the list.
using '../main.bicep'

param assignableScopes = map(loadJsonContent('assignable-subscriptions.json').subscriptions, s => '/subscriptions/${s.subscriptionId}')

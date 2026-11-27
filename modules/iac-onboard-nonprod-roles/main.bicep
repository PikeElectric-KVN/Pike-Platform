// pike-platform :: modules/iac-onboard-nonprod-roles
// The two custom roles id-iac-onboard-nonprod gets (new-app onboarding,
// decisions D1-D7, 2026-11-06). That identity applies a rendered grant
// instance (modules/iac-deploy-workloads-nonprod-rg-grant/instances/
// <unit>.bicepparam, rendered by the request engine and approved by the
// cloud team, D1) in deploy-units' onboard job: it creates a new unit's
// resource group and grants the pipeline's deploy and plan identities on it.
//
//   Pike IaC Resource Group Creator  create and read resource groups, and
//       run the subscription- and RG-scope deployment records the grant
//       instance is applied through. No delete: a resource group it made
//       is removed by the cloud team, never by the pipeline.
//   Pike IaC Onboarding Grantor  write and read role assignments. No
//       delete. Every assignment of it MUST carry the ABAC condition in
//       modules/iac-onboard-nonprod-grant (roles: Contributor, RBAC Grantor,
//       Reader, What-If Operator; principals: the deploy and plan identities
//       only; and, with developerWorkspaces, Reader and Log Analytics Reader
//       to an Entra group only); modules/pipeline-identity.tests.ps1 pins that.
//
// Custom roles without delete, not the built-in RBAC Administrator, by
// decision D3: RBAC Administrator also deletes assignments and carries
// every other Microsoft.Authorization action.
//
// The GUIDs are guid(mg-pikeroot id, roleName), the same derivation as
// modules/iac-deploy-rbac-grantor-role, so the grant instances' values hold:
//   Pike IaC Resource Group Creator  df859566-852b-5783-911a-d531c68c10c5
//   Pike IaC Onboarding Grantor      e5a21f7f-07ac-5739-a7fb-8d1e2f1c37cf
// A role definition is a tenant-level object: a cloud team lead deploys it
// by hand (docs/runbooks/pipeline-identities.md, "Onboarding identity"),
// never a pipeline identity and never an agent.
//
// Assignable only in the non-prod subscriptions that onboard apps
// (Joel, 2026-11-09), listed in instances/roles.bicepparam: Field
// Services Non-Prod and Master Data Platform - Non-Prod. No default, so
// the roles can't be deployed assignable tenant-wide by leaving the param
// off. A new domain's subscription is a deliberate one-line addition there.
//
// Deployed at subscription scope (Field Services Non-Prod), not at
// mg-pikeroot: ARM requires at least one assignable scope to sit under the
// deployment's own scope by resource ID, and a /subscriptions/... ID is
// never under /providers/Microsoft.Management/managementGroups/..., even
// when the subscription is below that group (AssignableScopeMismatch,
// 2026-11-10). The definition is still a tenant-level object.

targetScope = 'subscription'

@description('Where the roles may be assigned: the onboarding domains\' non-prod subscription IDs (instances/roles.bicepparam). Must include the subscription this is deployed to.')
@minLength(1)
param assignableScopes array

// The name seed stays mg-pikeroot's ID so the GUIDs don't change.
var guidSeed = '/providers/Microsoft.Management/managementGroups/mg-pikeroot'
var creatorName = 'Pike IaC Resource Group Creator'
var grantorName = 'Pike IaC Onboarding Grantor'

var creatorActions = [
  'Microsoft.Resources/subscriptions/resourceGroups/read'
  'Microsoft.Resources/subscriptions/resourceGroups/write'
  'Microsoft.Resources/deployments/read'
  'Microsoft.Resources/deployments/write'
  // ARM polls nested deployments' status (see iac-deploy-rbac-grantor-role).
  'Microsoft.Resources/deployments/operationstatuses/read'
  // The onboard job previews the instance before applying it.
  'Microsoft.Resources/deployments/whatIf/action'
  'Microsoft.Resources/deployments/validate/action'
]

var grantorActions = [
  'Microsoft.Authorization/roleAssignments/read'
  'Microsoft.Authorization/roleAssignments/write'
]

resource creator 'Microsoft.Authorization/roleDefinitions@2022-04-01' = {
  name: guid(guidSeed, creatorName)
  properties: {
    roleName: creatorName
    description: 'Create and read resource groups and run deployments into them; never delete. For id-iac-onboard-nonprod (new-app onboarding). Managed by pike-platform.'
    type: 'CustomRole'
    permissions: [
      {
        actions: creatorActions
        notActions: []
      }
    ]
    assignableScopes: assignableScopes
  }
}

resource grantor 'Microsoft.Authorization/roleDefinitions@2022-04-01' = {
  name: guid(guidSeed, grantorName)
  properties: {
    roleName: grantorName
    description: 'Create and read role assignments; never delete. Every assignment MUST carry the ABAC condition in modules/iac-onboard-nonprod-grant (allowlisted roles and principals only). For id-iac-onboard-nonprod. Managed by pike-platform.'
    type: 'CustomRole'
    permissions: [
      {
        actions: grantorActions
        notActions: []
      }
    ]
    assignableScopes: assignableScopes
  }
}

@description('Pike IaC Resource Group Creator GUID.')
output creatorRoleGuid string = creator.name

@description('Pike IaC Onboarding Grantor GUID.')
output grantorRoleGuid string = grantor.name

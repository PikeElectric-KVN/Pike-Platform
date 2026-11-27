// pike-platform :: modules/iac-deploy-subscriptions-mg-grant
// Grants modules/iac-deploy-subscriptions-identity its working
// permissions at a management group scope -- a separate deployment
// because a resourceGroup-scoped template (where the identity itself
// lives, rg-pike-dev-sandbox) cannot declare a role assignment at a
// management-group scope.
//
// Three built-in roles, all read via `az role definition list` against
// this tenant before use (same discipline every other identity module in
// this repo already follows), nothing broader:
//   - Management Group Contributor: move a newly-vended subscription
//     under this management group (`az account management-group
//     subscription add`).
//   - Resource Policy Contributor: assign the domain/sandbox baseline
//     policy initiative to a subscription under this management group.
//   - Tag Contributor: tag the subscription (ManagedBy, ExpiryDate for
//     sandbox types).
//
// Deliberately NOT included here (confirmed with Joel, 2026-10-12, see
// modules/iac-deploy-subscriptions-identity's header and GAPS.md #102):
// RBAC Administrator, a custom Resource Group Creator role, or anything
// else that would let this identity grant access to other principals or
// create resources inside a vended subscription. Add those later, as
// their own reviewed change, only when a real case needs them -- ADR-0008
// §6 "smallest grant first."
//
// Scoped to ONE management group per deployment, not every management
// group this identity might eventually vend into -- grow by adding
// another instance of this module at another scope, in its own reviewed
// change, the same way workload Contributor grants grow one unit at a
// time (ADR-0008 principle 5).

targetScope = 'managementGroup'

@description('Principal ID (Entra object ID) of modules/iac-deploy-subscriptions-identity — its `principalId` output.')
param principalId string

// Verified against this tenant's real role definitions
// (az role definition list) before use, 2026-10-12.
var managementGroupContributorRoleId = '5d58bcaf-24a5-4b20-bdb6-eed9f69fbe4c'
var resourcePolicyContributorRoleId = '36243c78-bf99-498c-9df9-86d9f8d28608'
var tagContributorRoleId = '4a9ae827-6dc8-4573-8ac7-8239d42aa03f'

resource managementGroupContributorAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(managementGroup().id, principalId, 'ManagementGroupContributor')
  properties: {
    principalId: principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: tenantResourceId('Microsoft.Authorization/roleDefinitions', managementGroupContributorRoleId)
  }
}

resource resourcePolicyContributorAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(managementGroup().id, principalId, 'ResourcePolicyContributor')
  properties: {
    principalId: principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: tenantResourceId('Microsoft.Authorization/roleDefinitions', resourcePolicyContributorRoleId)
  }
}

resource tagContributorAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(managementGroup().id, principalId, 'TagContributor')
  properties: {
    principalId: principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: tenantResourceId('Microsoft.Authorization/roleDefinitions', tagContributorRoleId)
  }
}

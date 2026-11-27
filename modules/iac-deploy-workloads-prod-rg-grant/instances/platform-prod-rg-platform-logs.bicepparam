// Grants for deploy-prod.yml to deploy platform-prod-rg-platform-logs
// (workloads/platform/prod/rg-platform-logs, ADR-0014): the central Log
// Analytics workspaces per band. Deploy at subscription scope in Shared
// Services (dd3b0df5-64b5-4957-91d9-460799751de0):
// docs/runbooks/pipeline-identities.md, "Grant a prod workload RG".
// APPLIED BY HAND, before the first prod/ tag that includes the unit.
//
// rg-platform-logs is new (nothing creates it but this instance), so every
// assignment is new. No shared groups, VNets or zones: the unit holds only
// the two workspaces.
using '../main.bicep'

// id-iac-deploy-workloads-prod-prod-eastus2-001: its principalId output.
param deployPrincipalId = '62e0b60d-3c59-4dbb-a13e-2bd0fe73a1d2'
// id-iac-plan-main-dev-eastus2-001, as in the other instances.
param planPrincipalId = '90656269-0397-4a88-96a2-84d8db15fe8c'

param grantorRoleGuid = '1511c028-8911-562d-b6cd-cf3249619afe'
param whatIfOperatorRoleGuid = 'bd618c3b-cec0-59dc-949d-0f4f5eb32452'

param appResourceGroupName = 'rg-platform-logs'

// Nothing else creates the group. Tags as the unit's.
param createAppResourceGroup = true
param appResourceGroupLocation = 'eastus2'
param appResourceGroupTags = {
  CostCenter: 'CC-PLATFORM'
  Environment: 'prod'
  Owner: 'team-platform'
  Application: 'Pike Platform Central Logging'
  ManagedBy: 'pike-platform'
}

// The unit assigns no roles today. Log Analytics Reader is the one role it
// will assign in this group: production support's read across the prod
// workspace (ADR-0014), added in its own PR once the group is named.
param appGrantableRoleIds = [
  '73c42c96-874c-492b-b04d-ab87d138a893' // Log Analytics Reader
]

// No shared groups, VNets or zones.
param sharedResourceGroups = []
param privateDnsZoneIds = []

// id-iac-onboard-nonprod's roles in Field Services - Non-Prod
// (03614ca2-2e7d-4eb7-b2ec-293e243f9dc3), and its alert. Deploy at
// subscription scope there: docs/runbooks/pipeline-identities.md,
// "Onboarding identity". Deployed 2026-11-10; vnetJoins added after (P3-1).
using '../main.bicep'

param onboardIdentitySubscriptionId = '03614ca2-2e7d-4eb7-b2ec-293e243f9dc3'
param onboardIdentityResourceGroupName = 'rg-pike-dev-sandbox'
param onboardIdentityName = 'id-iac-onboard-nonprod-dev-eastus2-001'

// guid(mg-pikeroot, roleName), as modules/iac-onboard-nonprod-roles deploys them.
param creatorRoleGuid = 'df859566-852b-5783-911a-d531c68c10c5' // Pike IaC Resource Group Creator
param onboardingGrantorRoleGuid = 'e5a21f7f-07ac-5739-a7fb-8d1e2f1c37cf' // Pike IaC Onboarding Grantor

param deployGrantorRoleGuid = '1511c028-8911-562d-b6cd-cf3249619afe' // Pike IaC Deploy RBAC Grantor
param whatIfOperatorRoleGuid = 'bd618c3b-cec0-59dc-949d-0f4f5eb32452' // Pike IaC What-If Operator

// The same principals as domains/field-services.json "onboarding".
param assignablePrincipalIds = [
  'ad0f642c-9314-4de3-a409-c43085552016' // id-iac-deploy-workloads-nonprod-dev-eastus2-001
  '90656269-0397-4a88-96a2-84d8db15fe8c' // id-iac-plan-main-dev-eastus2-001
]

// P3-1 (Joel's D2, 2026-11-10): a request's database joins
// snet-postgres-<tier> in the Field Services non-prod VNet, so a database
// unit's rendered grant gives the deploy identity Network Joiner on that VNet.
// This lets the onboarding identity make that one assignment: Network Joiner
// only, to the deploy identity only, on this VNet only. Same shape as MDM's.
param vnetJoins = [
  {
    resourceGroupName: 'rg-fieldservices-shared'
    vnetName: 'vnet-fieldservices-nonprod-eastus2-001'
  }
]
param networkJoinerRoleGuid = 'c633f96c-2bfc-5e9d-b624-624da7fa3026' // Pike IaC Deploy Network Joiner
param networkJoinPrincipalId = 'ad0f642c-9314-4de3-a409-c43085552016' // id-iac-deploy-workloads-nonprod-dev-eastus2-001

// Plan S-2 (Joel, 2026-11-10): a rendered storage grant gives the deploy
// identity, and only it, Pike IaC Deploy Deployment Records on the
// account's group and Pike IaC Deploy Blob Containers on the account.
// guid(mg-pikeroot, roleName), as their modules deploy them.
param deployOnlyRoleGuids = [
  '8d34d6d8-46d2-5144-b576-37e7194756e3' // Pike IaC Deploy Deployment Records
  'cbc35794-581f-5391-9f5d-7a1341b5c1e8' // Pike IaC Deploy Blob Containers
]
param deployOnlyPrincipalId = 'ad0f642c-9314-4de3-a409-c43085552016' // id-iac-deploy-workloads-nonprod-dev-eastus2-001

// Developer read (Joel, 2026-11-16): a request's `developers` group gets
// Reader on its app resource groups and Log Analytics Reader on the tier's
// workspace, non-prod only. This lets the onboarding identity assign Reader
// to a group in this subscription, and Log Analytics Reader to a group on
// these three workspaces (domains/field-services.json tiers.*.logAnalyticsWorkspaceId).
param developerWorkspaces = [
  {
    resourceGroupName: 'rg-fieldservices-dev'
    workspaceName: 'log-fieldservices-dev-eastus2-001'
  }
  {
    resourceGroupName: 'rg-fieldservices-qa'
    workspaceName: 'log-fieldservices-qa-eastus2-001'
  }
  {
    resourceGroupName: 'rg-fieldservices-uat'
    workspaceName: 'log-fieldservices-uat-eastus2-001'
  }
]

param alertResourceGroupName = 'rg-pike-dev-sandbox'
// The tenant's email action group (workloads/pike-electric/prod/rg-monitoring).
param actionGroupId = '/subscriptions/C034023E-30F9-4CC2-BB48-3E2DD650E85F/resourceGroups/rg-monitoring/providers/microsoft.insights/actionGroups/ag-email'

// The same tags as the other IaC identities in rg-pike-dev-sandbox (live).
param costCenter = 'eng-platform'
param owner = 'team-platform'
param applicationName = 'pike-platform-ci'

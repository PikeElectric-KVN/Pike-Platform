// id-iac-onboard-nonprod's roles in Master Data Platform - Non-Prod
// (ad482d17-e1b7-496f-9d97-f56b905c6530), and its alert. Deploy at
// subscription scope there: docs/runbooks/pipeline-identities.md,
// "Onboarding identity". Not deployed yet (2026-11-09).
//
// For rg-mdm-dev's pipeline-applied grant instance (Joel, 2026-11-09,
// option A): the same four roles as Field Services, plus Network Joiner on
// vnet-mdm-dev-eastus2-001 only, to the deploy identity only. The hub
// DNS-zone joins stay a cloud team lead's deploy
// (modules/iac-deploy-workloads-nonprod-rg-grant/zone-instances/).
using '../main.bicep'

param onboardIdentitySubscriptionId = '03614ca2-2e7d-4eb7-b2ec-293e243f9dc3'
param onboardIdentityResourceGroupName = 'rg-pike-dev-sandbox'
param onboardIdentityName = 'id-iac-onboard-nonprod-dev-eastus2-001'

// guid(mg-pikeroot, roleName), as modules/iac-onboard-nonprod-roles deploys them.
param creatorRoleGuid = 'df859566-852b-5783-911a-d531c68c10c5' // Pike IaC Resource Group Creator
param onboardingGrantorRoleGuid = 'e5a21f7f-07ac-5739-a7fb-8d1e2f1c37cf' // Pike IaC Onboarding Grantor

param deployGrantorRoleGuid = '1511c028-8911-562d-b6cd-cf3249619afe' // Pike IaC Deploy RBAC Grantor
param whatIfOperatorRoleGuid = 'bd618c3b-cec0-59dc-949d-0f4f5eb32452' // Pike IaC What-If Operator

// The principals rg-mdm-dev's instance grants (the same as Field Services').
param assignablePrincipalIds = [
  'ad0f642c-9314-4de3-a409-c43085552016' // id-iac-deploy-workloads-nonprod-dev-eastus2-001
  '90656269-0397-4a88-96a2-84d8db15fe8c' // id-iac-plan-main-dev-eastus2-001
]

// rg-mdm-dev's instance joins the deploy identity to the MDM dev VNet
// (its rg-mdm-shared entry's vnetName).
param vnetJoins = [
  {
    resourceGroupName: 'rg-mdm-shared'
    vnetName: 'vnet-mdm-dev-eastus2-001'
  }
]
param networkJoinerRoleGuid = 'c633f96c-2bfc-5e9d-b624-624da7fa3026' // Pike IaC Deploy Network Joiner
param networkJoinPrincipalId = 'ad0f642c-9314-4de3-a409-c43085552016' // id-iac-deploy-workloads-nonprod-dev-eastus2-001

// rg-mdm-shared: the subscription's only platform group (the cloud team's
// unit, a stack with actionOnUnmanage detachAll, so it leaves this alone).
param alertResourceGroupName = 'rg-mdm-shared'
// The tenant's email action group (workloads/pike-electric/prod/rg-monitoring).
param actionGroupId = '/subscriptions/C034023E-30F9-4CC2-BB48-3E2DD650E85F/resourceGroups/rg-monitoring/providers/microsoft.insights/actionGroups/ag-email'

// The same tags as the Field Services instance's alert.
param costCenter = 'eng-platform'
param owner = 'team-platform'
param applicationName = 'pike-platform-ci'

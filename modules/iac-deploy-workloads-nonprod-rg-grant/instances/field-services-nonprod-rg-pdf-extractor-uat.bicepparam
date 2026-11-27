// Grants for deploy-units.yml to deploy field-services-nonprod-rg-pdf-extractor-uat
// (workloads/field-services/nonprod/rg-pdf-extractor-uat). Deploy at subscription
// scope in Field Services - Non-Prod (03614ca2-2e7d-4eb7-b2ec-293e243f9dc3):
// docs/runbooks/pipeline-identities.md, "Grant a workload RG from code".
//
// Codified as live 2026-11-03: every assignment below already exists
// and keeps its live name, so deploying this changes nothing.
// All granted by hand in October.
// 2026-11-13 (#349 SS-5): adds Environment Storage on the environment, the
// one new assignment; the VNet's Network Joiner already exists (unittrack).
using '../main.bicep'

// id-iac-deploy-workloads-nonprod-dev-eastus2-001 and
// id-iac-plan-main-dev-eastus2-001, as in the MDM instance.
param deployPrincipalId = 'ad0f642c-9314-4de3-a409-c43085552016'
param planPrincipalId = '90656269-0397-4a88-96a2-84d8db15fe8c'

param grantorRoleGuid = '1511c028-8911-562d-b6cd-cf3249619afe'
param whatIfOperatorRoleGuid = 'bd618c3b-cec0-59dc-949d-0f4f5eb32452'
// Session share (docs/plans/app-session-share.md SS-5, #349): Network Joiner
// on the VNet, for the account's service endpoint rule on snet-cae-uat (the
// same assignment unittrack's instance already declares), and Environment
// Storage on the uat environment, to register the share.
param networkJoinerRoleGuid = 'c633f96c-2bfc-5e9d-b624-624da7fa3026'
param environmentStorageRoleGuid = '93ca469d-0dec-553a-9d4b-e185fefef202'

param appResourceGroupName = 'rg-pdf-extractor-uat'

// Live allowlist, in live order: app-platform-stack's Key Vault roles and
// its deploy identity's Contributor on this RG.
param appGrantableRoleIds = [
  '4633458b-17de-408a-b874-0445c86b69e6' // Key Vault Secrets User
  'b86a8fe4-44ce-4948-aee5-eccb2c155cd7' // Key Vault Secrets Officer
  'b24988ac-6180-42a0-ab88-20f7382dd24c' // Contributor
]

param appAssignmentNames = {
  contributor: 'db4e7604-9bf8-4568-ad12-9e344fd58768'
  grantor: 'a9d2231d-4531-495a-9140-259e0509f057'
  planReader: 'b02dbf04-897a-4907-a1d5-37dc63ad3b7f'
  planWhatIf: '46b107b8-e3af-4bc6-8825-39e1270a81bf'
}

// AcrPush/AcrPull on the domain registry, and Container Apps Contributor
// to join the uat environment. The plan identity was never granted on
// either (live), so plan: false. Both grantor assignments are shared by
// every Field Services unit of this tier; every instance names the same one.
param sharedResourceGroups = [
  {
    name: 'rg-fieldservices-shared'
    vnetName: 'vnet-fieldservices-nonprod-eastus2-001'
    grantableRoleIds: [
      '7f951dda-4ed3-4680-a7ca-43fe172d538d' // AcrPull
      '8311e382-0749-4cb8-b61a-304f252e45ec' // AcrPush
    ]
    plan: false
    assignmentNames: {
      grantor: 'b78291b4-21e7-43a4-9c7d-8d4280f8b147'
    }
  }
  {
    name: 'rg-fieldservices-uat'
    managedEnvironmentName: 'cae-fieldservices-uat-eastus2-001'
    grantableRoleIds: [
      '358470bc-b998-42bd-ab17-a7e34c199c0f' // Container Apps Contributor
    ]
    plan: false
    assignmentNames: {
      grantor: '311df455-c96c-4100-9202-f567be8cfd7b'
    }
  }
]

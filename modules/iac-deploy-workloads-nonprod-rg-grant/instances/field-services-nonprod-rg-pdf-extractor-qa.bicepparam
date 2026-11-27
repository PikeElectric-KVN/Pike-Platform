// Grants for deploy-units.yml to deploy field-services-nonprod-rg-pdf-extractor-qa
// (workloads/field-services/nonprod/rg-pdf-extractor-qa). Deploy at subscription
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
// on the VNet, for the account's service endpoint rule on snet-cae-qa (the
// same assignment unittrack's instance already declares), and Environment
// Storage on the qa environment, to register the share.
param networkJoinerRoleGuid = 'c633f96c-2bfc-5e9d-b624-624da7fa3026'
param environmentStorageRoleGuid = '93ca469d-0dec-553a-9d4b-e185fefef202'

param appResourceGroupName = 'rg-pdf-extractor-qa'

// Live allowlist, in live order: app-platform-stack's Key Vault roles and
// its deploy identity's Contributor on this RG.
param appGrantableRoleIds = [
  '4633458b-17de-408a-b874-0445c86b69e6' // Key Vault Secrets User
  'b86a8fe4-44ce-4948-aee5-eccb2c155cd7' // Key Vault Secrets Officer
  'b24988ac-6180-42a0-ab88-20f7382dd24c' // Contributor
]

param appAssignmentNames = {
  contributor: '020c6370-117d-4e71-af20-29b34870f834'
  grantor: 'f676735a-9187-4547-a8bd-26f7407ce79f'
  planReader: '9d6f6e03-f133-47a5-8d14-ff158b8de3d5'
  planWhatIf: 'b836c9a3-9c34-4a0c-a2db-d389504c7fb3'
}

// AcrPush/AcrPull on the domain registry, and Container Apps Contributor
// to join the qa environment. The plan identity was never granted on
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
    name: 'rg-fieldservices-qa'
    managedEnvironmentName: 'cae-fieldservices-qa-eastus2-001'
    grantableRoleIds: [
      '358470bc-b998-42bd-ab17-a7e34c199c0f' // Container Apps Contributor
    ]
    plan: false
    assignmentNames: {
      grantor: '36c002b1-8cb6-433f-b226-9b87d6a041a6'
    }
  }
]

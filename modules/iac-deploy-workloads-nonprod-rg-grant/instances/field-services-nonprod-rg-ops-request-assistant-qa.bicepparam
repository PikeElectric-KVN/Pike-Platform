// PIPELINE-APPLIED by deploy-units' onboard job (ci/units/onboard-units.sh)
// Grants for deploy-units.yml to deploy field-services-nonprod-rg-ops-request-assistant-qa
// (workloads/field-services/nonprod/rg-ops-request-assistant-qa). Deploy at subscription
// scope in Field Services - Non-Prod (03614ca2-2e7d-4eb7-b2ec-293e243f9dc3):
// docs/runbooks/pipeline-identities.md, "Grant a workload RG from code".
//
// Codified as live 2026-11-03: every assignment below already exists
// and keeps its live name, so deploying this changes nothing.
// Reader and What-If Operator for the plan identity were
// granted by hand 2026-11-03, with Joel's OK, when #293's deploy was blocked;
// the rest by hand in October.
//
// Pipeline-applied since 2026-11-10 (D4, adopting the unit's live Postgres
// server): the server's PUT carries its delegated subnet, so the deploy
// identity needs Network Joiner on vnet-fieldservices-nonprod-eastus2-001
// (linked access check, on update too). A merged change to this file is
// applied by id-iac-onboard-nonprod before the unit deploys, as for
// rg-mdm-dev (O8). The hub zone join already exists (zone-instances/
// mdm-nonprod-rg-mdm-dev.bicepparam, principal-wide). The VNet join is the
// one assignment here that isn't live yet; the rest stay as codified.
using '../main.bicep'

// The deployment's location (the group exists; nothing is created).
param appResourceGroupLocation = 'eastus2'

// id-iac-deploy-workloads-nonprod-dev-eastus2-001 and
// id-iac-plan-main-dev-eastus2-001, as in the MDM instance.
param deployPrincipalId = 'ad0f642c-9314-4de3-a409-c43085552016'
param planPrincipalId = '90656269-0397-4a88-96a2-84d8db15fe8c'

param grantorRoleGuid = '1511c028-8911-562d-b6cd-cf3249619afe'
param whatIfOperatorRoleGuid = 'bd618c3b-cec0-59dc-949d-0f4f5eb32452'
param networkJoinerRoleGuid = 'c633f96c-2bfc-5e9d-b624-624da7fa3026' // Pike IaC Deploy Network Joiner

param appResourceGroupName = 'rg-ops-request-assistant-qa'

// Live allowlist, in live order: app-platform-stack's Key Vault roles and
// its deploy identity's Contributor on this RG.
param appGrantableRoleIds = [
  '4633458b-17de-408a-b874-0445c86b69e6' // Key Vault Secrets User
  'b86a8fe4-44ce-4948-aee5-eccb2c155cd7' // Key Vault Secrets Officer
  'b24988ac-6180-42a0-ab88-20f7382dd24c' // Contributor
]

param appAssignmentNames = {
  contributor: '602561c1-51a0-4935-8958-201c34c3180e'
  grantor: '93dfae57-20c0-45e7-98fc-aa3098794155'
  planReader: '4b51bd74-e618-44a2-948d-16acab0b52b2'
  planWhatIf: 'b1fe4032-aaf8-466c-88e2-eafc0cc5523d'
}

// AcrPush/AcrPull on the domain registry, and Container Apps Contributor
// to join the qa environment. The plan identity was never granted on
// either (live), so plan: false. Both grantor assignments are shared by
// every Field Services unit of this tier; every instance names the same one.
param sharedResourceGroups = [
  {
    name: 'rg-fieldservices-shared'
    grantableRoleIds: [
      '7f951dda-4ed3-4680-a7ca-43fe172d538d' // AcrPull
      '8311e382-0749-4cb8-b61a-304f252e45ec' // AcrPush
    ]
    // snet-postgres-qa: the adopted server's delegated subnet. guid(vnet,
    // principal) names it, so every tier's instance names the same assignment.
    vnetName: 'vnet-fieldservices-nonprod-eastus2-001'
    plan: false
    assignmentNames: {
      grantor: 'b78291b4-21e7-43a4-9c7d-8d4280f8b147'
    }
  }
  {
    name: 'rg-fieldservices-qa'
    grantableRoleIds: [
      '358470bc-b998-42bd-ab17-a7e34c199c0f' // Container Apps Contributor
    ]
    plan: false
    assignmentNames: {
      grantor: '36c002b1-8cb6-433f-b226-9b87d6a041a6'
    }
  }
]

// Grants for deploy-prod.yml to deploy field-services-prod-rg-pdf-extractor-prod
// (workloads/field-services/prod/rg-pdf-extractor-prod, #351). Deploy at
// subscription scope in Field Services - Prod (368a720d-0c06-465b-aefe-9d5645f77283):
// docs/runbooks/pipeline-identities.md, "Grant a prod workload RG".
//
// Ready since 2026-11-11: id-iac-deploy-workloads-prod-prod-eastus2-001 was
// deployed from main (0582bda) and its principalId is below.
//
// Read live 2026-11-11: rg-pdf-extractor-prod doesn't exist, and nothing is
// assigned directly on rg-fieldservices-shared-prod or rg-fieldservices-prod,
// so every assignment is new (no names to adopt). The network joins (PV-1)
// were read live the same day: the identity has nothing on the VNet or the
// zone yet. The session share's grants (SS-1, #349) were added 2026-11-12:
// the identity has nothing on the environment or the file zone yet.
using '../main.bicep'

// id-iac-deploy-workloads-prod-prod-eastus2-001: its principalId output.
param deployPrincipalId = '62e0b60d-3c59-4dbb-a13e-2bd0fe73a1d2'
// id-iac-plan-main-dev-eastus2-001, as in the non-prod instances.
param planPrincipalId = '90656269-0397-4a88-96a2-84d8db15fe8c'

param grantorRoleGuid = '1511c028-8911-562d-b6cd-cf3249619afe'
param whatIfOperatorRoleGuid = 'bd618c3b-cec0-59dc-949d-0f4f5eb32452'
param networkJoinerRoleGuid = 'c633f96c-2bfc-5e9d-b624-624da7fa3026' // Pike IaC Deploy Network Joiner
param environmentStorageRoleGuid = '93ca469d-0dec-553a-9d4b-e185fefef202' // Pike IaC Deploy Environment Storage

param appResourceGroupName = 'rg-pdf-extractor-prod'

// Nothing else creates the group (D2). Tags as in #351's unit.
param createAppResourceGroup = true
param appResourceGroupLocation = 'eastus2'
param appResourceGroupTags = {
  CostCenter: 'CC-FIELDSERVICES'
  Environment: 'prod'
  Owner: 'field-services-team'
  Application: 'AEP Oncor PDF Extractor'
  ManagedBy: 'pike-platform'
}

// What app-platform-stack assigns in its own group: Key Vault roles for its
// identity and the Secrets Officers group, and that identity's Contributor.
param appGrantableRoleIds = [
  '4633458b-17de-408a-b874-0445c86b69e6' // Key Vault Secrets User
  'b86a8fe4-44ce-4948-aee5-eccb2c155cd7' // Key Vault Secrets Officer
  'b24988ac-6180-42a0-ab88-20f7382dd24c' // Contributor
]

// AcrPush/AcrPull on crfieldservicesprodeastus2001, and Container Apps
// Contributor to join cae-fieldservices-prod-eastus2-001 (whose group also
// holds log-fieldservices-prod-eastus2-001). Each Grantor assignment has
// one deterministic name per group, shared by every Field Services prod
// unit, so every instance must give the same allowlist. The plan identity
// already reads both through mg-businessapps, so plan: false, as non-prod.
param sharedResourceGroups = [
  {
    name: 'rg-fieldservices-shared-prod'
    grantableRoleIds: [
      '7f951dda-4ed3-4680-a7ca-43fe172d538d' // AcrPull
      '8311e382-0749-4cb8-b61a-304f252e45ec' // AcrPush
    ]
    plan: false
  }
  {
    name: 'rg-fieldservices-prod'
    grantableRoleIds: [
      '358470bc-b998-42bd-ab17-a7e34c199c0f' // Container Apps Contributor
    ]
    // The vault's private endpoint joins snet-pe (PV-1, 2026-11-11).
    vnetName: 'vnet-fieldservices-prod-eastus2-001'
    // The session share registers on the environment (#349 D3, 2026-11-12).
    managedEnvironmentName: 'cae-fieldservices-prod-eastus2-001'
    plan: false
  }
]

// The vault's private endpoint registers its A record in the zone the hub
// resolves from (Microsoft Azure Enterprise), not Field Services' own
// duplicate zone (docs/plans/prod-vault-private-endpoint.md D1, D3).
// Network Joiner on the zone lets the identity attach its own endpoints'
// zone groups; it can't edit or delete other records. The session share's
// endpoint registers in core-shared's file zone, the one 23 of the
// tenant's 25 file endpoints use (#349 D1, 2026-11-12).
param privateDnsZoneIds = [
  '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.Network/privateDnsZones/privatelink.vaultcore.azure.net'
  '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/core-shared/providers/Microsoft.Network/privateDnsZones/privatelink.file.core.windows.net'
]

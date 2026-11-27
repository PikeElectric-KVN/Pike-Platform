// Hand-written, like its unit (workloads/field-services/prod/rg-ops-request-assistant-prod,
// whose main.bicep says why), in the shape the request engine renders for prod.
// Read live 2026-11-16: rg-ops-request-assistant-prod doesn't exist, so every
// assignment on it is new; the shared RGs' Grantor, VNet and vault-zone joins
// are pdf-extractor's, with the same deterministic names, so they don't change.
// The Postgres zone join is new.
//
// APPLIED BY HAND, NEVER BY A PIPELINE:
// a cloud team lead deploys it at subscription scope in
// 368a720d-0c06-465b-aefe-9d5645f77283 under their own access, before the first prod/
// tag that includes the unit (ADR-0008 decision C; docs/runbooks/pipeline-identities.md,
// "Grant a prod workload RG"). ci/units/onboard-units.sh never applies prod instances.
//
// Grants for deploy-prod.yml to deploy field-services-prod-rg-ops-request-assistant-prod
// (workloads/field-services/prod/rg-ops-request-assistant-prod).
// Identities and roles from domains/field-services.json "onboarding" and
// tiers.prod.prodGrant; the allowlists are the roles modules/app-platform-stack
// assigns, the same as every Field Services prod instance (the shared RGs'
// Grantor assignments have one deterministic name each). No developer read: prod
// has no standing access for app teams.
using '../main.bicep'

param deployPrincipalId = '62e0b60d-3c59-4dbb-a13e-2bd0fe73a1d2'
param planPrincipalId = '90656269-0397-4a88-96a2-84d8db15fe8c'

param grantorRoleGuid = '1511c028-8911-562d-b6cd-cf3249619afe'
param whatIfOperatorRoleGuid = 'bd618c3b-cec0-59dc-949d-0f4f5eb32452'
param networkJoinerRoleGuid = 'c633f96c-2bfc-5e9d-b624-624da7fa3026'

param appResourceGroupName = 'rg-ops-request-assistant-prod'
param createAppResourceGroup = true
param appResourceGroupLocation = 'eastus2'
param appResourceGroupTags = {
  CostCenter: 'CC-FIELDSERVICES'
  Environment: 'prod'
  Owner: 'field-services-team'
  Application: 'Ops Request Assistant'
  ManagedBy: 'pike-platform'
}

param appGrantableRoleIds = [
  '4633458b-17de-408a-b874-0445c86b69e6' // Key Vault Secrets User
  'b86a8fe4-44ce-4948-aee5-eccb2c155cd7' // Key Vault Secrets Officer
  'b24988ac-6180-42a0-ab88-20f7382dd24c' // Contributor
]

param sharedResourceGroups = [
  {
    name: 'rg-fieldservices-shared-prod'
    grantableRoleIds: [
      '7f951dda-4ed3-4680-a7ca-43fe172d538d' // AcrPull
      '8311e382-0749-4cb8-b61a-304f252e45ec' // AcrPush
    ]
    plan: false
  }
// The vault's private endpoint and the database join vnet-fieldservices-prod-eastus2-001: Network Joiner on it.
  {
    name: 'rg-fieldservices-prod'
    grantableRoleIds: [
      '358470bc-b998-42bd-ab17-a7e34c199c0f' // Container Apps Contributor
    ]
    vnetName: 'vnet-fieldservices-prod-eastus2-001'
    plan: false
  }
]

// The vault's endpoint registers in the hub-resolved vault zone, the server in the Postgres zone.
param privateDnsZoneIds = [
  '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/vNet-DevTest-EDW/providers/Microsoft.Network/privateDnsZones/privatelink.vaultcore.azure.net'
  '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-dns-privatelink/providers/Microsoft.Network/privateDnsZones/privatelink.postgres.database.azure.com'
]

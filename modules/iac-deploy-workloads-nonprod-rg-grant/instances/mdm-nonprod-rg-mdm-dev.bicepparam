// PIPELINE-APPLIED by deploy-units' onboard job (ci/units/onboard-units.sh)
// Grants for deploy-units.yml to deploy mdm-nonprod-rg-mdm-dev
// (workloads/mdm/nonprod/rg-mdm-dev), at subscription scope in Master
// Data Platform - Non-Prod (ad482d17-e1b7-496f-9d97-f56b905c6530).
// Decided 2026-10-30 with Joel: rg-mdm-dev only; rg-mdm-shared stays a
// cloud-team deploy.
//
// Pipeline-applied since 2026-11-09 (Joel, option A): a merged change to
// this file is applied by id-iac-onboard-nonprod, under the cloud team's
// review of the PR, the same as a rendered grant (O7). Its hub DNS-zone
// joins are in ../zone-instances/mdm-nonprod-rg-mdm-dev.bicepparam, a
// cloud team lead's deploy: the onboarding identity has no rights in the
// hub's subscriptions.
using '../main.bicep'

// The deployment's location (the group exists; nothing is created).
param appResourceGroupLocation = 'eastus2'

// id-iac-deploy-workloads-nonprod-dev-eastus2-001 and
// id-iac-plan-main-dev-eastus2-001 (rg-pike-dev-sandbox), read live
// 2026-10-30.
param deployPrincipalId = 'ad0f642c-9314-4de3-a409-c43085552016'
param planPrincipalId = '90656269-0397-4a88-96a2-84d8db15fe8c'

// Custom roles at mg-pikeroot. Grantor and What-If Operator read live
// 2026-10-30. Network Joiner is guid(mg-pikeroot, its roleName), the
// same derivation that reproduces the other two; deploy
// modules/iac-deploy-network-joiner-role first.
param grantorRoleGuid = '1511c028-8911-562d-b6cd-cf3249619afe'
param whatIfOperatorRoleGuid = 'bd618c3b-cec0-59dc-949d-0f4f5eb32452'
param networkJoinerRoleGuid = 'c633f96c-2bfc-5e9d-b624-624da7fa3026'

param appResourceGroupName = 'rg-mdm-dev'

// Every role rg-mdm-dev's templates assign (verified against the
// compiled template and these GUIDs read live, 2026-10-30):
//   Contributor                     each component's deploy identity on rg-mdm-dev (app-platform-stack)
//   Key Vault Secrets User/Officer  per-component Key Vault (app-platform-stack)
//   Container Apps Contributor      CAE join (app-platform-stack)
//   Azure Service Bus Data Sender/Receiver  per-component, on the namespace
//   Storage Blob Data Contributor   full-export-job on its export container (2026-11-03)
//   Monitoring Metrics Publisher    every component on the tier's App Insights (A7, 2026-11-07)
//   Monitoring Reader               the alert fire test identity on rg-mdm-dev (2026-11-08)
param appGrantableRoleIds = [
  'b24988ac-6180-42a0-ab88-20f7382dd24c' // Contributor
  '4633458b-17de-408a-b874-0445c86b69e6' // Key Vault Secrets User
  'b86a8fe4-44ce-4948-aee5-eccb2c155cd7' // Key Vault Secrets Officer
  '358470bc-b998-42bd-ab17-a7e34c199c0f' // Container Apps Contributor
  '69a216fc-b8fb-44d8-bc22-1f3c2cd27a39' // Azure Service Bus Data Sender
  '4f6d3b9b-027b-4f4c-9142-0e5a2a2247e0' // Azure Service Bus Data Receiver
  'ba92f5b4-2d11-453d-a403-e96b0029c9fe' // Storage Blob Data Contributor
  '3913510d-42f4-4e42-8a64-420c390055eb' // Monitoring Metrics Publisher
  '43d0d8ad-25c7-4714-9337-8ba259a9fe05' // Monitoring Reader
  '620058a8-7ec4-5a17-a934-4c18c3713864' // Pike Container Apps Job Starter (modules/job-starter-role, ADR-0013 D5): run-job and the alert drill, per job
]

// rg-mdm-dev assigns each component AcrPush on the shared registry,
// cross-RG (app-platform-stack's deploy-acrpush-*).
// The VNet: snet-cae-dev (Container Apps environment), snet-pe-dev (its
// private endpoint) and snet-postgres-dev (VNet-integrated Postgres).
param sharedResourceGroups = [
  {
    name: 'rg-mdm-shared'
    grantableRoleIds: [
      '8311e382-0749-4cb8-b61a-304f252e45ec' // AcrPush
      '7f951dda-4ed3-4680-a7ca-43fe172d538d' // AcrPull
    ]
    vnetName: 'vnet-mdm-dev-eastus2-001'
  }
]

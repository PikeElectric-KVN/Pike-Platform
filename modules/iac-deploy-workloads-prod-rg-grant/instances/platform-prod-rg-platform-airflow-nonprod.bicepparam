// Grants for deploy-prod.yml to deploy platform-prod-rg-platform-airflow-nonprod
// (workloads/platform/prod/rg-platform-airflow-nonprod, ADR-0013 Phase 3):
// the non-prod Airflow, in Shared Services beside the central logs (Joel,
// 2026-11-19). Deploy at subscription scope in Shared Services
// (dd3b0df5-64b5-4957-91d9-460799751de0): docs/runbooks/pipeline-identities.md,
// "Grant a prod workload RG", and docs/runbooks/airflow.md step 3.
// APPLIED BY HAND, before the first prod/ tag that includes the unit.
//
// rg-platform-airflow-nonprod is new (nothing creates it but this instance),
// so every assignment is new. No shared groups, VNets or zones: the unit has
// no VNet, and its logs go to law-platform-nonprod through the deploy
// identity's Log Destination there
// (modules/iac-deploy-log-destination-grant/instances/law-platform-nonprod-prod-deploy.bicepparam).
using '../main.bicep'

// id-iac-deploy-workloads-prod-prod-eastus2-001: its principalId output.
param deployPrincipalId = '62e0b60d-3c59-4dbb-a13e-2bd0fe73a1d2'
// id-iac-plan-main-dev-eastus2-001, as in the other instances.
param planPrincipalId = '90656269-0397-4a88-96a2-84d8db15fe8c'

param grantorRoleGuid = '1511c028-8911-562d-b6cd-cf3249619afe'
param whatIfOperatorRoleGuid = 'bd618c3b-cec0-59dc-949d-0f4f5eb32452'

param appResourceGroupName = 'rg-platform-airflow-nonprod'

// Nothing else creates the group. Tags as the unit's.
param createAppResourceGroup = true
param appResourceGroupLocation = 'eastus2'
param appResourceGroupTags = {
  CostCenter: 'CC-PLATFORM'
  Environment: 'non-prod'
  Owner: 'team-platform'
  Application: 'Pike Platform Airflow'
  ManagedBy: 'pike-platform'
}

// The roles the unit assigns: on its own vault, Airflow's identity reads
// its secrets and GRP_SEC_Platform Airflow Admins seeds the sign-in secret;
// on its task-log container, Airflow's identity writes and reads task logs
// (2026-11-24). Never Job Starter: that's granted by each job's own unit, on
// the job. RE-APPLY BY HAND before the prod/ tag that ships the task logs.
param appGrantableRoleIds = [
  '4633458b-17de-408a-b874-0445c86b69e6' // Key Vault Secrets User
  'b86a8fe4-44ce-4948-aee5-eccb2c155cd7' // Key Vault Secrets Officer
  'ba92f5b4-2d11-453d-a403-e96b0029c9fe' // Storage Blob Data Contributor
]

// No shared groups, VNets or zones.
param sharedResourceGroups = []
param privateDnsZoneIds = []

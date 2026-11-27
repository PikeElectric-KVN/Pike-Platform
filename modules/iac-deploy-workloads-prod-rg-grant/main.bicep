// pike-platform :: modules/iac-deploy-workloads-prod-rg-grant
// Everything id-iac-deploy-workloads-prod needs to deploy ONE prod
// workload resource group through deploy-prod.yml (docs/plans/prod-stage.md
// PS-2), as one reviewed template. Derived from
// modules/iac-deploy-workloads-nonprod-rg-grant, and it reuses that
// module's rg-grants.bicep, so both stages make the same assignments under
// the same pinned conditions (modules/pipeline-identity.tests.ps1).
//
//   app RG      created with the unit's tags (createAppResourceGroup;
//               create or update, never delete), then Contributor plus Pike
//               IaC Deploy RBAC Grantor conditioned to appGrantableRoleIds
//               (ABAC): the roles the unit's own templates assign, and no
//               others.
//   shared RGs  RBAC Grantor conditioned to each one's grantableRoleIds,
//               for the unit's cross-RG role assignments there (AcrPush/
//               AcrPull on the domain's prod registry, Container Apps
//               Contributor on its prod environment). No Contributor:
//               shared prod RGs stay a cloud-team deploy. The Grantor's
//               unconditioned actions also cover the Log Analytics
//               shared-keys read app-platform-stack needs when the
//               workspace is in that RG (Field Services: rg-fieldservices-prod).
//   network     Pike IaC Deploy Network Joiner (subnet join and private DNS
//               zone join, no write) on a shared RG's VNet (vnetName) and on
//               each of privateDnsZoneIds, for the unit's private endpoints
//               (docs/plans/prod-vault-private-endpoint.md PV-1). Same
//               assignments as the non-prod module's.
//   environment Pike IaC Deploy Environment Storage (storage registrations
//               only, no write to the environment or its apps) on a shared
//               RG's Container Apps environment (managedEnvironmentName),
//               for the unit's session share
//               (docs/plans/app-session-share.md D3, SS-1).
//   env reader  (optional, per shared RG) Reader for the deploy identity
//               and the plan identity on that RG's Container Apps
//               environment resource (readEnvironmentName), so the unit
//               can create its job run alerts, log alerts scoped to the
//               environment (modules/alerts-job-runs; Joel, 2026-11-20).
//               Read only (environment-reader.bicep).
//   plan        Reader + Pike IaC What-If Operator for id-iac-plan-main on
//               the app RG (and each shared RG unless it sets plan: false),
//               for deploy-prod.yml's pre-deploy what-if re-check.
//
// Deliberately narrower than the non-prod module: no Service Bus
// namespaces and no storage accounts. A prod unit that needs one adds it
// here in its own reviewed PR.
//
// It never grants Owner, User Access Administrator or an unconditioned
// RBAC Grantor, and never write access outside the app RG
// (modules/pipeline-identity.tests.ps1 pins this).
//
// One instance per prod deployment unit (instances/<unit name>.bicepparam);
// modules/pipeline-identity.tests.ps1 fails if a unit in
// ci/units/granted-prod-units.txt has none, or the other way round.
//
// Applied by hand (plan D2): a cloud team lead deploys each reviewed
// instance at subscription scope under their own access, never a pipeline
// identity and never an agent (docs/runbooks/pipeline-identities.md,
// "Grant a prod workload RG"). Prod RBAC stays a human step (ADR-0008
// decision C).

targetScope = 'subscription'

@description('Principal ID of id-iac-deploy-workloads-prod (modules/iac-deploy-workloads-prod-identity\'s principalId output).')
param deployPrincipalId string

@description('Principal ID of id-iac-plan-main, for the pre-deploy what-if re-check. Empty skips the plan grants.')
param planPrincipalId string = ''

@description('GUID of the Pike IaC Deploy RBAC Grantor role (modules/iac-deploy-rbac-grantor-role).')
param grantorRoleGuid string

@description('GUID of the Pike IaC What-If Operator role (modules/iac-whatif-operator-role). Required when planPrincipalId is set.')
param whatIfOperatorRoleGuid string = ''

@description('GUID of the Pike IaC Deploy Network Joiner role (modules/iac-deploy-network-joiner-role). Required when a shared RG sets vnetName or privateDnsZoneIds is set.')
param networkJoinerRoleGuid string = ''

@description('GUID of the Pike IaC Deploy Environment Storage role (modules/iac-deploy-environment-storage-role). Required when a shared RG sets managedEnvironmentName.')
param environmentStorageRoleGuid string = ''

@description('The prod workload resource group the pipeline deploys (in this subscription).')
param appResourceGroupName string

@description('Create the app resource group (create or update, never delete) before granting on it. Prod groups are new, so instances set it; leave it false for a group that already exists, or its live tags are replaced.')
param createAppResourceGroup bool = false

@description('Location of the app resource group. Required when createAppResourceGroup is true.')
param appResourceGroupLocation string = ''

@description('Tags of the app resource group when createAppResourceGroup is true: the unit\'s mandatory tags.')
param appResourceGroupTags object = {}

@description('Role definition GUIDs the deploy identity may assign inside the app RG. The ABAC condition allows these and nothing else.')
@minLength(1)
param appGrantableRoleIds string[]

@description('Live names of hand-made assignments on the app RG to adopt (keys: contributor, grantor, planReader, planWhatIf). Empty uses deterministic names.')
param appAssignmentNames object = {}

type sharedResourceGroupType = {
  @description('Shared prod resource group (in this subscription) the unit makes cross-RG role assignments in.')
  name: string
  @description('Role definition GUIDs the deploy identity may assign inside it. Never Contributor.')
  @minLength(1)
  grantableRoleIds: string[]
  @description('VNet in this RG whose subnets the unit joins (its private endpoints). Omitted: no network join.')
  vnetName: string?
  @description('Container Apps environment in this RG the unit registers storage on (its session share). Omitted: none.')
  managedEnvironmentName: string?
  @description('Container Apps environment in this RG the deploy (and plan) identity gets Reader on, at the environment resource, so the unit can create log alerts scoped to it (modules/alerts-job-runs). Omitted: none.')
  readEnvironmentName: string?
  @description('Reader + What-If Operator for the plan identity here. Omitted: true.')
  plan: bool?
  @description('Live names of hand-made assignments here to adopt (keys: grantor, vnetJoiner, planReader, planWhatIf).')
  assignmentNames: object?
}

@description('Shared prod resource groups the unit makes cross-RG role assignments in. Empty skips them.')
param sharedResourceGroups sharedResourceGroupType[] = []

@description('Resource IDs of private DNS zones the unit\'s private endpoints register in (any subscription), e.g. the hub-resolved privatelink.vaultcore.azure.net.')
param privateDnsZoneIds string[] = []

var contributorRoleId = 'b24988ac-6180-42a0-ab88-20f7382dd24c'

resource appResourceGroup 'Microsoft.Resources/resourceGroups@2024-03-01' = if (createAppResourceGroup) {
  name: appResourceGroupName
  location: appResourceGroupLocation
  tags: appResourceGroupTags
}

// Contributor on the app RG lets the identity do anything there EXCEPT
// role assignments; the Grantor's condition is the only thing between it
// and assigning any role to anyone.
module appGrants '../iac-deploy-workloads-nonprod-rg-grant/rg-grants.bicep' = {
  name: take('grant-deploy-${appResourceGroupName}', 64)
  scope: resourceGroup(appResourceGroupName)
  dependsOn: [appResourceGroup]
  params: {
    principalId: deployPrincipalId
    contributorRoleId: contributorRoleId
    grantorRoleGuid: grantorRoleGuid
    grantableRoleIds: appGrantableRoleIds
    planPrincipalId: planPrincipalId
    whatIfOperatorRoleGuid: whatIfOperatorRoleGuid
    assignmentNames: appAssignmentNames
  }
}

module sharedGrants '../iac-deploy-workloads-nonprod-rg-grant/rg-grants.bicep' = [for shared in sharedResourceGroups: {
  name: take('grant-deploy-${shared.name}', 64)
  scope: resourceGroup(shared.name)
  params: {
    principalId: deployPrincipalId
    contributorRoleId: ''
    grantorRoleGuid: grantorRoleGuid
    grantableRoleIds: shared.grantableRoleIds
    vnetName: shared.?vnetName ?? ''
    networkJoinerRoleGuid: networkJoinerRoleGuid
    planPrincipalId: (shared.?plan ?? true) ? planPrincipalId : ''
    whatIfOperatorRoleGuid: whatIfOperatorRoleGuid
    assignmentNames: shared.?assignmentNames ?? {}
  }
}]

module zoneGrants '../iac-deploy-workloads-nonprod-rg-grant/zone-join.bicep' = [for zoneId in privateDnsZoneIds: {
  name: take('grant-zone-join-${last(split(zoneId, '/'))}', 64)
  scope: resourceGroup(split(zoneId, '/')[2], split(zoneId, '/')[4])
  params: {
    principalId: deployPrincipalId
    zoneName: last(split(zoneId, '/'))
    networkJoinerRoleGuid: networkJoinerRoleGuid
  }
}]

module environmentStorageGrants '../iac-deploy-workloads-nonprod-rg-grant/environment-storage.bicep' = [for shared in sharedResourceGroups: if (!empty(shared.?managedEnvironmentName ?? '')) {
  name: take('grant-env-storage-${shared.name}', 64)
  scope: resourceGroup(shared.name)
  params: {
    principalId: deployPrincipalId
    environmentName: shared.?managedEnvironmentName ?? ''
    environmentStorageRoleGuid: environmentStorageRoleGuid
  }
}]

module environmentReaders '../iac-deploy-workloads-nonprod-rg-grant/environment-reader.bicep' = [for shared in sharedResourceGroups: if (!empty(shared.?readEnvironmentName ?? '')) {
  name: take('grant-env-reader-${shared.name}', 64)
  scope: resourceGroup(shared.name)
  params: {
    deployPrincipalId: deployPrincipalId
    planPrincipalId: planPrincipalId
    environmentName: shared.?readEnvironmentName ?? ''
  }
}]

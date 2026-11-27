// pike-platform :: modules/iac-deploy-workloads-nonprod-rg-grant
// Everything id-iac-deploy-workloads-nonprod needs to deploy ONE
// workload resource group through deploy-units.yml, as one reviewed
// template instead of a runbook of hand-typed az commands
// (docs/runbooks/pipeline-identities.md, "Granting a real workload RG").
//
//   app RG      Contributor, plus Pike IaC Deploy RBAC Grantor
//               conditioned to appGrantableRoleIds (ABAC): the roles the
//               unit's own templates assign, and no others.
//   shared RGs  (optional, any number) RBAC Grantor conditioned to each
//               one's grantableRoleIds, for the unit's cross-RG role
//               assignments there (AcrPush/AcrPull on a shared registry,
//               Container Apps Contributor on a domain's environment RG).
//               No Contributor: shared RGs stay a cloud-team deploy.
//   VNet        (optional, per shared RG) Pike IaC Deploy Network Joiner
//               on that RG's VNet, so the unit's resources can join its
//               subnets.
//   environment (optional, per shared RG) Pike IaC Deploy Environment
//               Storage (storage registrations only, no write to the
//               environment or its apps) on that RG's Container Apps
//               environment (managedEnvironmentName), for the unit's
//               session share (docs/plans/app-session-share.md D3, SS-5).
//   env reader  (optional, per shared RG) Reader for the deploy identity
//               and the plan identity on that RG's Container Apps
//               environment resource (readEnvironmentName), so the unit
//               can create its job run alerts, log alerts scoped to the
//               environment (modules/alerts-job-runs; Joel, 2026-11-20).
//               Read only (environment-reader.bicep).
//   DNS zones   (optional) Network Joiner on each private DNS zone the
//               unit points a resource at. Zones may be in another
//               subscription (the hub's).
//   Service Bus (optional, per domain namespace; plan A4) Contributor and
//               an RBAC Grantor conditioned to Service Bus Data
//               Sender/Receiver on the namespace, plus Pike IaC Deploy
//               Deployment Records on its RG, so a request's messaging
//               section can add entities and grants there
//               (namespace-grants.bicep). Never the RG itself.
//   Storage     (optional, per domain storage account; plan S-3) Pike IaC
//               Deploy Blob Containers and an RBAC Grantor conditioned to
//               Storage Blob Data Reader/Contributor on the account, plus
//               Pike IaC Deploy Deployment Records on its RG, so a
//               request's storage section can add containers and
//               container-scoped grants there (storage-grants.bicep).
//               Never Contributor on the account or the RG.
//   developers  (optional; non-prod only, Joel 2026-11-16) a workload
//               request's `developers` Entra group: Reader on the app RG
//               and Log Analytics Reader on the domain tier's workspace
//               (the workspace resource, not its RG), so the app team can
//               debug its own failed jobs without a hand-made grant
//               (developer-read.bicep). Group only, fixed roles: no write,
//               data-plane, Key Vault or secret role. id-iac-onboard-nonprod
//               may make them only where its instance's developerWorkspaces
//               allows (modules/iac-onboard-nonprod-grant).
//   plan        (optional) Reader + Pike IaC What-If Operator for
//               id-iac-plan-main on the app RG and (unless a shared RG
//               sets plan: false) each shared RG, so deploy-units'
//               pre-deploy what-if re-check can read them.
//
//   app RG itself  (optional, createAppResourceGroup) created with its tags
//               first, for a unit rendered from a workload request: no
//               other unit creates it. Create or update only; this module
//               never deletes a resource group.
//
// Brownfield adoption: grants made by hand before an RG was codified
// (Field Services, 2026-10) have random names. appAssignmentNames and
// each shared RG's assignmentNames carry the live names, so deploying an
// instance adopts them instead of failing RoleAssignmentExists.
//
// One instance per deployment unit (instances/<unit name>.bicepparam);
// modules/pipeline-identity.tests.ps1 fails if a unit in
// ci/units/granted-nonprod-units.txt has none. A unit generated from a
// workload request gets its instance and its list line rendered by
// ci/units/generate-from-request.sh (GENERATED header; values from the
// domain file's "onboarding" block). Adding a hand-written unit: copy the
// closest instance, set its RGs and allowlists, preview, deploy, then add
// the unit to that list in the same PR.
//
// It never grants Owner, User Access Administrator or an unconditioned
// RBAC Grantor, and never write access to the shared RG, the VNet or the
// zones; the writes outside the app RG are Contributor on a listed
// Service Bus namespace, container write on a listed storage account and
// storage registrations on a listed environment
// (modules/pipeline-identity.tests.ps1 pins this). Decided
// 2026-10-30 with Joel for MDM: the pipeline deploys rg-mdm-dev only;
// rg-mdm-shared (VNet, hub peering, DNS links, registry) stays a
// cloud-team deploy, the same split as Field Services.
//
// Bootstrap: these grants can't come from the identity they grant.
// Hand-written instances: a cloud team lead deploys them at subscription
// scope under their own access (docs/runbooks/pipeline-identities.md),
// never a pipeline identity and never an agent unasked; add the unit to
// ci/units/granted-nonprod-units.txt only once the grant is live. One
// whose first line is the PIPELINE-APPLIED marker is applied by the
// onboard job when a merge changes it (rg-mdm-dev's, 2026-11-09). It joins
// no DNS zone, because the onboarding identity has no rights in the hub.
// Its zone joins go in zone-instances/ (zone-joins.bicep), still a cloud
// team lead's deploy.
// Rendered instances (GENERATED header, createAppResourceGroup = true):
// approved on the request PR by the cloud team (merge-policy verdict
// nonprod-onboarding), then applied by deploy-units' onboard job as
// id-iac-onboard-nonprod (ci/units/onboard-units.sh) before the unit's
// what-if re-check and deploy.

targetScope = 'subscription'

@description('Principal ID of id-iac-deploy-workloads-nonprod (its principalId output).')
param deployPrincipalId string

@description('Principal ID of id-iac-plan-main, for the pre-deploy what-if re-check. Empty skips the plan grants.')
param planPrincipalId string = ''

@description('GUID of the Pike IaC Deploy RBAC Grantor role (modules/iac-deploy-rbac-grantor-role).')
param grantorRoleGuid string

@description('GUID of the Pike IaC Deploy Network Joiner role (modules/iac-deploy-network-joiner-role). Required when vnetName or privateDnsZoneIds is set.')
param networkJoinerRoleGuid string = ''

@description('GUID of the Pike IaC What-If Operator role (modules/iac-whatif-operator-role). Required when planPrincipalId is set.')
param whatIfOperatorRoleGuid string = ''

@description('GUID of the Pike IaC Deploy Deployment Records role (modules/iac-deploy-deployment-records-role). Required when serviceBusNamespaces or storageAccounts is set.')
param deploymentRecordsRoleGuid string = ''

@description('GUID of the Pike IaC Deploy Blob Containers role (modules/iac-deploy-blob-containers-role). Required when storageAccounts is set.')
param blobContainersRoleGuid string = ''

@description('GUID of the Pike IaC Deploy Environment Storage role (modules/iac-deploy-environment-storage-role). Required when a shared RG sets managedEnvironmentName.')
param environmentStorageRoleGuid string = ''

@description('The workload resource group the pipeline deploys (in this subscription).')
param appResourceGroupName string

@description('Create the app resource group (create or update, never delete) before granting on it. Set by instances the request engine renders, whose resource group nothing else creates; hand-written instances leave it false because their groups already exist.')
param createAppResourceGroup bool = false

@description('Location of the app resource group. Required when createAppResourceGroup is true.')
param appResourceGroupLocation string = ''

@description('Tags of the app resource group when createAppResourceGroup is true: the same mandatory tags app-platform-stack puts on its resources.')
param appResourceGroupTags object = {}

@description('Role definition GUIDs the deploy identity may assign inside the app RG. The ABAC condition allows these and nothing else.')
@minLength(1)
param appGrantableRoleIds string[]

@description('Live names of hand-made assignments on the app RG to adopt (keys: contributor, grantor, planReader, planWhatIf). Empty uses deterministic names.')
param appAssignmentNames object = {}

type sharedResourceGroupType = {
  @description('Shared resource group (in this subscription) the unit makes cross-RG role assignments in.')
  name: string
  @description('Role definition GUIDs the deploy identity may assign inside it. Never Contributor.')
  @minLength(1)
  grantableRoleIds: string[]
  @description('VNet in this RG whose subnets the unit joins. Omitted: no network join.')
  vnetName: string?
  @description('Container Apps environment in this RG the unit registers its session share on. Omitted: none.')
  managedEnvironmentName: string?
  @description('Container Apps environment in this RG the deploy (and plan) identity gets Reader on, at the environment resource, so the unit can create log alerts scoped to it (modules/alerts-job-runs). Omitted: none.')
  readEnvironmentName: string?
  @description('Reader + What-If Operator for the plan identity here. Omitted: true.')
  plan: bool?
  @description('Live names of hand-made assignments here to adopt (keys: grantor, vnetJoiner, planReader, planWhatIf).')
  assignmentNames: object?
}

@description('Shared resource groups the unit makes cross-RG role assignments in. Empty skips them.')
param sharedResourceGroups sharedResourceGroupType[] = []

@description('Resource IDs of private DNS zones the unit\'s resources use (any subscription).')
param privateDnsZoneIds string[] = []

type serviceBusNamespaceType = {
  @description('Resource group (in this subscription) holding the domain namespace: domains/<domain>.json tiers.<tier>.serviceBus.resourceGroupName.')
  resourceGroupName: string
  @description('The namespace: tiers.<tier>.serviceBus.namespaceName.')
  namespaceName: string
  @description('Live names of hand-made assignments to adopt (keys: contributor, grantor, deploymentRecords).')
  assignmentNames: object?
}

@description('Domain Service Bus namespaces the unit\'s messaging section deploys onto. Empty skips them.')
param serviceBusNamespaces serviceBusNamespaceType[] = []

type storageAccountType = {
  @description('Resource group (in this subscription) holding the domain account: domains/<domain>.json tiers.<tier>.storage.resourceGroupName.')
  resourceGroupName: string
  @description('The account: tiers.<tier>.storage.accountName.')
  accountName: string
  @description('Live names of hand-made assignments to adopt (keys: blobContainers, grantor, deploymentRecords).')
  assignmentNames: object?
}

@description('Domain storage accounts the unit\'s storage section deploys onto. Empty skips them.')
param storageAccounts storageAccountType[] = []

@description('Object ID of the workload request\'s developers Entra group: Reader on the app RG and Log Analytics Reader on developerWorkspaceId. Empty: no developer read.')
param developerGroupPrincipalId string = ''

@description('Resource ID of the domain tier\'s Log Analytics workspace (domains/<domain>.json tiers.<tier>.logAnalyticsWorkspaceId), in this subscription. Required when developerGroupPrincipalId is set.')
param developerWorkspaceId string = ''

var contributorRoleId = 'b24988ac-6180-42a0-ab88-20f7382dd24c'

resource appResourceGroup 'Microsoft.Resources/resourceGroups@2024-03-01' = if (createAppResourceGroup) {
  name: appResourceGroupName
  location: appResourceGroupLocation
  tags: appResourceGroupTags
}

// The deploy identity gets Contributor on the app RG, so it can already
// do anything there EXCEPT role assignments; the condition is the only
// thing between it and assigning any role to anyone.
module appGrants 'rg-grants.bicep' = {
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

module sharedGrants 'rg-grants.bicep' = [for shared in sharedResourceGroups: {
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

module environmentStorageGrants 'environment-storage.bicep' = [for shared in sharedResourceGroups: if (!empty(shared.?managedEnvironmentName ?? '')) {
  name: take('grant-env-storage-${shared.name}', 64)
  scope: resourceGroup(shared.name)
  params: {
    principalId: deployPrincipalId
    environmentName: shared.?managedEnvironmentName ?? ''
    environmentStorageRoleGuid: environmentStorageRoleGuid
  }
}]

module environmentReaders 'environment-reader.bicep' = [for shared in sharedResourceGroups: if (!empty(shared.?readEnvironmentName ?? '')) {
  name: take('grant-env-reader-${shared.name}', 64)
  scope: resourceGroup(shared.name)
  params: {
    deployPrincipalId: deployPrincipalId
    planPrincipalId: planPrincipalId
    environmentName: shared.?readEnvironmentName ?? ''
  }
}]

module namespaceGrants 'namespace-grants.bicep' = [for ns in serviceBusNamespaces: {
  name: take('grant-deploy-${ns.namespaceName}', 64)
  scope: resourceGroup(ns.resourceGroupName)
  params: {
    principalId: deployPrincipalId
    namespaceName: ns.namespaceName
    grantorRoleGuid: grantorRoleGuid
    deploymentRecordsRoleGuid: deploymentRecordsRoleGuid
    assignmentNames: ns.?assignmentNames ?? {}
  }
}]

// One at a time: a storage account and an archive account (plan C2) can
// share a resource group, and each entry declares that group's Deployment
// Records assignment; writing it twice at once can conflict.
@batchSize(1)
module storageGrants 'storage-grants.bicep' = [for st in storageAccounts: {
  name: take('grant-deploy-${st.accountName}', 64)
  scope: resourceGroup(st.resourceGroupName)
  params: {
    principalId: deployPrincipalId
    accountName: st.accountName
    grantorRoleGuid: grantorRoleGuid
    blobContainersRoleGuid: blobContainersRoleGuid
    deploymentRecordsRoleGuid: deploymentRecordsRoleGuid
    assignmentNames: st.?assignmentNames ?? {}
  }
}]

module zoneGrants 'zone-join.bicep' = [for zoneId in privateDnsZoneIds: {
  name: take('grant-zone-join-${last(split(zoneId, '/'))}', 64)
  scope: resourceGroup(split(zoneId, '/')[2], split(zoneId, '/')[4])
  params: {
    principalId: deployPrincipalId
    zoneName: last(split(zoneId, '/'))
    networkJoinerRoleGuid: networkJoinerRoleGuid
  }
}]

// Developer read (non-prod only): the request's developers group reads the
// app RG and queries the tier's workspace. Roles fixed in developer-read.bicep.
// ARM can evaluate a skipped module's scope, so without a group the
// workspace parts fall back to the app RG (nothing is deployed there).
var developerWorkspaceParts = split(empty(developerWorkspaceId) ? '/subscriptions/${subscription().subscriptionId}/resourceGroups/${appResourceGroupName}' : developerWorkspaceId, '/')

module developerResourceGroupRead 'developer-read.bicep' = if (!empty(developerGroupPrincipalId)) {
  name: take('grant-dev-read-${appResourceGroupName}', 64)
  scope: resourceGroup(appResourceGroupName)
  dependsOn: [appResourceGroup]
  params: {
    principalId: developerGroupPrincipalId
  }
}

module developerWorkspaceRead 'developer-read.bicep' = if (!empty(developerGroupPrincipalId)) {
  name: take('grant-dev-logs-${appResourceGroupName}', 64)
  scope: resourceGroup(developerWorkspaceParts[2], developerWorkspaceParts[4])
  params: {
    principalId: developerGroupPrincipalId
    workspaceName: last(developerWorkspaceParts)
  }
}

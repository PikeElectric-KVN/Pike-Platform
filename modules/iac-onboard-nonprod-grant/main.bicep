// pike-platform :: modules/iac-onboard-nonprod-grant
// What id-iac-onboard-nonprod may do in one domain's non-prod subscription,
// and the alert that watches it (new-app onboarding, D1-D7, 2026-11-06).
// One instance per domain non-prod subscription (D2): instances/<domain>-nonprod.bicepparam.
//
//   Pike IaC Resource Group Creator  at the subscription: create a new
//       unit's resource group (no delete).
//   Pike IaC Onboarding Grantor  at the subscription, conditioned (ABAC):
//       a role assignment write passes only when its role is one of
//       Contributor, Pike IaC Deploy RBAC Grantor, Reader or Pike IaC
//       What-If Operator AND its principal is the deploy identity or the
//       plan identity. Those are exactly the assignments a rendered grant
//       instance makes. It can't assign Owner, User Access Administrator or
//       RBAC Administrator, can't grant itself or anyone else (beyond the
//       developer-read clause below: Reader, to a group), and can't delete
//       an assignment.
//       Optionally (deployOnlyRoleGuids) a second clause: these roles,
//       to the deploy identity only, never the plan identity. For a rendered
//       storage grant (plan S-2): Pike IaC Deploy Deployment Records and
//       Pike IaC Deploy Blob Containers.
//   Pike IaC Onboarding Grantor  (optional, per vnetJoins entry) on that
//       one VNet, conditioned: only Pike IaC Deploy Network Joiner, only to
//       the deploy identity (vnet-grantor.bicep). For a hand-written,
//       pipeline-applied grant instance whose shared group joins a VNet
//       (rg-mdm-dev's, 2026-11-09). Never a DNS zone or the hub.
//   Developer read  (optional, developerWorkspaces; Joel, 2026-11-16) a
//       third clause on the subscription-wide Grantor: Reader, to an Entra
//       GROUP only (principal type Group). That's a rendered grant
//       instance's Reader for the request's `developers` group on the app
//       resource group, which doesn't exist until the instance creates it.
//       Plus Pike IaC Onboarding Grantor on each listed Log Analytics
//       workspace, conditioned: only Log Analytics Reader, only to a group
//       (workspace-grantor.bicep). No write, data-plane, Key Vault or
//       secret role, and no user or service principal.
//   Activity Log alert  every role assignment this identity writes in the
//       subscription notifies the action group.
//
// Residual risk (design, 2026-11-06): ABAC can limit the role and the
// principal but can't require the new assignment to carry a condition. So
// this identity could, in principle, give the deploy identity an
// unconditioned Grantor on any resource group here. Mitigations: only code
// on main drives it (GitHub environment nonprod-onboarding); deploy-units'
// onboard job applies only cloud-team-approved rendered instances (D1);
// modules/pipeline-identity.tests.ps1 pins every rendered Grantor to its
// allowlist condition; and the alert below reports every assignment it
// makes. Not done: an Azure Policy audit of Grantor assignments without a
// condition, pending a check that a policy alias exposes the condition.
//
// Bootstrap: a cloud team lead deploys this at subscription scope by hand
// (docs/runbooks/pipeline-identities.md, "Onboarding identity"), never a
// pipeline identity and never an agent.

targetScope = 'subscription'

@description('Subscription, resource group and name of id-iac-onboard-nonprod (modules/iac-onboard-nonprod-identity). Its principal ID is looked up, never typed.')
param onboardIdentitySubscriptionId string
param onboardIdentityResourceGroupName string
param onboardIdentityName string

@description('Pike IaC Resource Group Creator and Pike IaC Onboarding Grantor GUIDs (modules/iac-onboard-nonprod-roles).')
param creatorRoleGuid string
param onboardingGrantorRoleGuid string

@description('Roles the identity may assign: Pike IaC Deploy RBAC Grantor and Pike IaC What-If Operator GUIDs (Contributor and Reader are built in).')
param deployGrantorRoleGuid string
param whatIfOperatorRoleGuid string

@description('Principals the identity may assign them to: id-iac-deploy-workloads-nonprod and id-iac-plan-main.')
@minLength(1)
param assignablePrincipalIds string[]

@description('Roles the identity may assign to deployOnlyPrincipalId alone (plan S-2: Pike IaC Deploy Deployment Records and Pike IaC Deploy Blob Containers GUIDs). Empty: the condition is the four-role clause only.')
param deployOnlyRoleGuids string[] = []

@description('Principal ID of id-iac-deploy-workloads-nonprod, the only principal deployOnlyRoleGuids may go to. Required when deployOnlyRoleGuids is set.')
param deployOnlyPrincipalId string = ''

type vnetJoinType = {
  @description('Resource group (in this subscription) holding the VNet.')
  resourceGroupName: string
  @description('The VNet whose subnets a pipeline-applied grant instance lets the deploy identity join.')
  vnetName: string
}

@description('VNets on which the identity may assign Network Joiner to the deploy identity, and nothing else. Empty: none.')
param vnetJoins vnetJoinType[] = []

@description('GUID of the Pike IaC Deploy Network Joiner role. Required when vnetJoins is set.')
param networkJoinerRoleGuid string = ''

@description('Principal ID of id-iac-deploy-workloads-nonprod, the only principal Network Joiner may go to. Required when vnetJoins is set.')
param networkJoinPrincipalId string = ''

type developerWorkspaceType = {
  @description('Resource group (in this subscription) holding the workspace.')
  resourceGroupName: string
  @description('A domain tier\'s Log Analytics workspace (domains/<domain>.json tiers.<tier>.logAnalyticsWorkspaceId).')
  workspaceName: string
}

@description('Non-prod developer read (Joel, 2026-11-16): the domain tiers\' workspaces, on which the identity may assign Log Analytics Reader to a group, and nothing else. Non-empty also lets it assign Reader to a group anywhere here (the app resource groups its rendered instances create). Empty: neither.')
param developerWorkspaces developerWorkspaceType[] = []

@description('Resource group in this subscription that holds the Activity Log alert.')
param alertResourceGroupName string

@description('Action group the alert notifies.')
param actionGroupId string

param costCenter string
param owner string
param applicationName string

var contributorRoleId = 'b24988ac-6180-42a0-ab88-20f7382dd24c'
var readerRoleId = 'acdd72a7-3385-48ef-bd42-f606fba81ae7'
var assignableRoleIds = [
  contributorRoleId
  deployGrantorRoleGuid
  readerRoleId
  whatIfOperatorRoleGuid
]

// Any action other than roleAssignments/write passes; a roleAssignments/write
// passes only for an allowlisted role AND an allowlisted principal, or (when
// deployOnlyRoleGuids is set) one of those roles AND the deploy identity.
var sharedClause = '(@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${join(assignableRoleIds, ', ')}} AND @Request[Microsoft.Authorization/roleAssignments:PrincipalId] ForAnyOfAnyValues:GuidEquals {${join(assignablePrincipalIds, ', ')}})'
var deployOnlyClause = empty(deployOnlyRoleGuids) ? '' : ' OR (@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${join(deployOnlyRoleGuids, ', ')}} AND @Request[Microsoft.Authorization/roleAssignments:PrincipalId] ForAnyOfAnyValues:GuidEquals {${deployOnlyPrincipalId}})'
// Developer read: Reader to a group, never a user or service principal.
var developerReadClause = empty(developerWorkspaces) ? '' : ' OR (@Request[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {${readerRoleId}} AND @Request[Microsoft.Authorization/roleAssignments:PrincipalType] ForAnyOfAnyValues:StringEqualsIgnoreCase {\'Group\'})'
var grantorCondition = '((!(ActionMatches{\'Microsoft.Authorization/roleAssignments/write\'})) OR ${sharedClause}${deployOnlyClause}${developerReadClause})'

resource onboardIdentity 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' existing = {
  name: onboardIdentityName
  scope: resourceGroup(onboardIdentitySubscriptionId, onboardIdentityResourceGroupName)
}

resource creator 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(subscription().id, onboardIdentity.id, 'ResourceGroupCreator')
  properties: {
    principalId: onboardIdentity.properties.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', creatorRoleGuid)
  }
}

resource grantor 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(subscription().id, onboardIdentity.id, 'OnboardingGrantor')
  properties: {
    principalId: onboardIdentity.properties.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', onboardingGrantorRoleGuid)
    conditionVersion: '2.0'
    condition: grantorCondition
  }
}

module vnetGrantors 'vnet-grantor.bicep' = [for join in vnetJoins: {
  name: take('onboard-vnet-join-${join.vnetName}', 64)
  scope: resourceGroup(join.resourceGroupName)
  params: {
    vnetName: join.vnetName
    onboardPrincipalId: onboardIdentity.properties.principalId
    onboardingGrantorRoleGuid: onboardingGrantorRoleGuid
    networkJoinerRoleGuid: networkJoinerRoleGuid
    deployPrincipalId: networkJoinPrincipalId
  }
}]

module workspaceGrantors 'workspace-grantor.bicep' = [for ws in developerWorkspaces: {
  name: take('onboard-dev-logs-${ws.workspaceName}', 64)
  scope: resourceGroup(ws.resourceGroupName)
  params: {
    workspaceName: ws.workspaceName
    onboardPrincipalId: onboardIdentity.properties.principalId
    onboardingGrantorRoleGuid: onboardingGrantorRoleGuid
  }
}]

module alert 'alert.bicep' = {
  name: take('alert-onboard-${onboardIdentityName}', 64)
  scope: resourceGroup(alertResourceGroupName)
  params: {
    subscriptionId: subscription().subscriptionId
    callerPrincipalId: onboardIdentity.properties.principalId
    actionGroupId: actionGroupId
    tags: {
      CostCenter: costCenter
      Environment: 'dev'
      Owner: owner
      Application: applicationName
      ManagedBy: 'pike-platform'
    }
  }
}

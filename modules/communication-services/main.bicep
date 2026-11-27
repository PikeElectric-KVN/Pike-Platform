// pike-platform :: modules/communication-services
// Email for a band (plan D1, Container-Apps-Implementation-Strategy.md
// §3.8): an Azure Communication Services resource linked to an Email
// Communication Service, data held in the United States.
//
// - Non-prod sends from the Azure-managed domain (DoNotReply@<guid>.
//   azurecomm.net). Prod's custom domain (notify.pike.com) waits on D-MAIL
//   and the pike.com DNS owner (D5), so customDomain isn't offered yet.
// - Local (key) auth is off: senders use Entra ID as their managed
//   identity. Only senderPrincipalIds get a role, Communication and Email
//   Service Owner on this one Communication Services resource (strategy:
//   the Notification Service's identity). The role also carries ListKeys,
//   which local auth off makes useless; a narrower custom role (send only)
//   is the strategy's open check.
// - There's no private endpoint for sending: the sender reaches
//   *.communication.azure.com over HTTPS, so its subnet needs that egress
//   (D-EGRESS, hub firewall).
//
// Not deployed yet: where it lives (D-HOME, the platform-services unit)
// and the egress (D-EGRESS) are still open. Built so D2 can call it.

targetScope = 'resourceGroup'

@description('Domain or platform slug, e.g. "platform".')
param workloadName string

@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string

param regionCode string = 'eastus2'
param instance string = '001'

@description('Where the data is held (ACS data location, not an Azure region).')
@allowed(['United States'])
param dataLocation string = 'United States'

@description('Object IDs of the managed identities that send email (e.g. the Notification Service). Each gets Communication and Email Service Owner on this resource only.')
param senderPrincipalIds string[] = []

@description('Resource ID of the Log Analytics workspace for email and API diagnostics.')
param logAnalyticsWorkspaceId string

param costCenter string
param owner string
param applicationName string

var namePrefix = '${workloadName}-${environment}-${regionCode}-${instance}'

// Built-in Communication and Email Service Owner (verified in the tenant,
// 2026-11-16).
var senderRoleId = '09976791-48a7-449e-bb21-39d1a415f350'

var mandatoryTags = {
  CostCenter: costCenter
  Environment: environment
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

module emailService 'br/public:avm/res/communication/email-service:0.4.5' = {
  name: take('deploy-ecs-${namePrefix}', 64)
  params: {
    name: 'ecs-${namePrefix}'
    location: 'global'
    dataLocation: dataLocation
    domains: [
      {
        name: 'AzureManagedDomain'
        domainManagement: 'AzureManaged'
        userEngagementTracking: 'Disabled'
      }
    ]
    tags: mandatoryTags
  }
}

module communicationService 'br/public:avm/res/communication/communication-service:0.6.0' = {
  name: take('deploy-acs-${namePrefix}', 64)
  params: {
    name: 'acs-${namePrefix}'
    location: 'global'
    dataLocation: dataLocation
    disableLocalAuth: true
    linkedDomains: emailService.outputs.domainResourceIds
    diagnosticSettings: [
      { workspaceResourceId: logAnalyticsWorkspaceId }
    ]
    roleAssignments: [for p in senderPrincipalIds: {
      principalId: p
      principalType: 'ServicePrincipal'
      roleDefinitionIdOrName: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', senderRoleId)
    }]
    tags: mandatoryTags
  }
}

@description('The endpoint senders use (https://<name>.<geo>.communication.azure.com).')
output endpoint string = communicationService.outputs.endpoint

@description('The Azure-managed sender domain (e.g. <guid>.azurecomm.net); send from DoNotReply@ it.')
output senderDomain string = emailService.outputs.domainFromSenderDomains[0]

output communicationServiceId string = communicationService.outputs.resourceId

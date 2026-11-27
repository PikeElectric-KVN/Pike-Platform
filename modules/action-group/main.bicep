// pike-platform :: modules/action-group
// Wraps AVM's action-group module. Defaults to email notification —
// wiring a real on-call rotation tool (PagerDuty, Opsgenie, Teams) is
// an open decision (see BACKLOG.md E9), not something to assume;
// webhookUrl is exposed so that can be added later without changing
// this module's shape.

@description('Workload name, e.g. "checkout".')
param workloadName string

@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string

param regionCode string = 'eastus2'
param instance string = '001'

@description('Email addresses to notify — a team distribution list, not individuals, per least-privilege/no-single-point-of-failure convention.')
param emailAddresses array

@description('Optional webhook URL (e.g. a PagerDuty/Opsgenie integration endpoint), once one is chosen — see BACKLOG.md E9 for that open decision.')
param webhookUrl string = ''

param costCenter string
param owner string
param applicationName string

var groupName = take('ag-${workloadName}-${environment}-${regionCode}-${instance}', 63)

var mandatoryTags = {
  CostCenter: costCenter
  Environment: environment
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

var emailReceivers = [for (email, i) in emailAddresses: {
  name: 'email-${i}'
  emailAddress: email
  useCommonAlertSchema: true
}]

var webhookReceivers = empty(webhookUrl) ? [] : [
  {
    name: 'webhook'
    serviceUri: webhookUrl
    useCommonAlertSchema: true
  }
]

module actionGroup 'br/public:avm/res/insights/action-group:0.8.0' = {
  name: take('deploy-${groupName}', 64)
  params: {
    name: groupName
    location: 'global'
    tags: mandatoryTags
    groupShortName: take(groupName, 12)
    emailReceivers: emailReceivers
    webhookReceivers: webhookReceivers
  }
}

output actionGroupId string = actionGroup.outputs.resourceId

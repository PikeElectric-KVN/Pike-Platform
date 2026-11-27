// pike-platform :: modules/alerts-integration
// The domain tier's integration alerts (plan item A7), beside the per-app
// ones in modules/alerts-container-apps and modules/alerts-container-apps-job:
// - a message dead-lettered on any queue or topic subscription;
// - a backlog building on any queue or topic;
// - failed requests in any app reporting to the tier's App Insights.
// They go to the tier's action group (modules/action-group), so they reach
// people without depending on the Notification Service.
//
// Metric names, aggregations and dimensions verified against live resources
// (2026-11-06), not guessed: sb-mdm-dev-eastus2-001 reports
// DeadletteredMessages and ActiveMessages (Average/Minimum/Maximum, dimension
// EntityName); an App Insights component reports requests/failed (Count,
// dimension cloud/roleName). Each rule splits by that dimension, so one rule
// fires separately per entity or app and the alert names which one.

@description('Domain slug, e.g. "mdm".')
param workloadName string

@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string

param regionCode string = 'eastus2'
param instance string = '001'

@description('Region of the Service Bus namespace and App Insights (metric alerts must match the target\'s region).')
param location string = resourceGroup().location

@description('Resource ID of the tier\'s Service Bus namespace. It must exist: a metric alert can\'t target a missing resource.')
param serviceBusNamespaceId string

@description('Resource ID of the tier\'s Application Insights (modules/app-insights).')
param appInsightsResourceId string

@description('Resource ID of the action group (modules/action-group) to notify.')
param actionGroupId string

@description('Active messages on one queue or topic above which the backlog alert fires.')
param activeMessagesThreshold int = 1000

@description('Failed requests from one app in 15 minutes above which the failed-requests alert fires.')
param failedRequestsThreshold int = 5

param costCenter string
param owner string
param applicationName string

var namePrefix = '${workloadName}-${environment}-${regionCode}-${instance}'

var mandatoryTags = {
  CostCenter: costCenter
  Environment: environment
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

// The namespace's dead-letter and backlog rules (plan A6's
// modules/alerts-service-bus), with the names and settings this module
// declared before, so moving them there changed nothing in Azure.
module serviceBusAlerts '../alerts-service-bus/main.bicep' = {
  name: take('deploy-alerts-sb-${namePrefix}', 64)
  params: {
    namePrefix: namePrefix
    location: location
    serviceBusNamespaceId: serviceBusNamespaceId
    actionGroupId: actionGroupId
    activeMessagesThreshold: activeMessagesThreshold
    tags: mandatoryTags
  }
}

module failedRequestsAlert 'br/public:avm/res/insights/metric-alert:0.4.1' = {
  name: take('deploy-alert-failedreq-${namePrefix}', 64)
  params: {
    name: take('alert-failedreq-${namePrefix}', 63)
    alertDescription: 'An app reported more than ${failedRequestsThreshold} failed requests in 15 minutes. The integration workbook\'s Requests & failures tab shows which operations.'
    tags: mandatoryTags
    severity: 2
    scopes: [appInsightsResourceId]
    targetResourceType: 'Microsoft.Insights/components'
    targetResourceRegion: location
    evaluationFrequency: 'PT5M'
    windowSize: 'PT15M'
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
      allof: [
        {
          criterionType: 'StaticThresholdCriterion'
          name: 'FailedRequestsCriterion'
          metricName: 'requests/failed'
          metricNamespace: 'microsoft.insights/components'
          dimensions: [
            { name: 'cloud/roleName', operator: 'Include', values: ['*'] }
          ]
          operator: 'GreaterThan'
          threshold: failedRequestsThreshold
          timeAggregation: 'Count'
        }
      ]
    }
    actions: [
      { actionGroupId: actionGroupId }
    ]
  }
}

output deadLetterAlertId string = serviceBusAlerts.outputs.deadLetterAlertId
output backlogAlertId string = serviceBusAlerts.outputs.backlogAlertId
output failedRequestsAlertId string = failedRequestsAlert.outputs.resourceId

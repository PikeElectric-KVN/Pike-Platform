// pike-platform :: modules/alerts-service-bus
// A Service Bus namespace's alerts (plan A6), split by EntityName so each
// queue, topic or subscription fires on its own and the alert names it:
// - a message dead-lettered (always on);
// - a backlog building past a threshold (always on), with per-entity
//   thresholds where one entity's normal backlog differs: each override
//   gets its own rule, and the default rule leaves those entities out;
// - throttled requests and server errors (opt-in, serviceAlerts): the
//   namespace refusing or failing work, which consumers see only as slow or
//   failed calls.
//
// The strategy's "message age" alert can't be built: Azure Monitor has no
// oldest-message-age metric for Service Bus. A backlog that stays above its
// threshold for the window is the signal that remains.
//
// modules/alerts-integration calls this for a domain tier's namespace with
// serviceAlerts off, so the dead-letter and backlog rules it declared before
// keep their names and settings exactly.
//
// Metric names, aggregations and dimensions: DeadletteredMessages and
// ActiveMessages verified live on sb-mdm-dev-eastus2-001 (2026-11-06,
// Average/Minimum/Maximum, dimension EntityName); ThrottledRequests and
// ServerErrors are Total counts with the same EntityName dimension.

@description('Name suffix for the rules, e.g. mdm-dev-eastus2-001 (alert-deadletter-<suffix>).')
param namePrefix string

@description('Region of the namespace (metric alerts must match the target\'s region).')
param location string = resourceGroup().location

@description('Resource ID of the namespace. It must exist: a metric alert can\'t target a missing resource.')
param serviceBusNamespaceId string

@description('Resource ID of the action group (modules/action-group) to notify.')
param actionGroupId string

@description('Active messages on one entity above which the backlog alert fires.')
param activeMessagesThreshold int = 1000

@description('Entities whose backlog alert uses its own threshold, e.g. a batch queue that normally holds thousands.')
param backlogOverrides {
  entity: string
  threshold: int
}[] = []

@description('Also alert on throttled requests and server errors. Off keeps a caller to the dead-letter and backlog rules.')
param serviceAlerts bool = false

param tags object

var overridden = map(backlogOverrides, o => o.entity)

var sbCriteria = 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'

// Any dead-lettered message needs a person: it won't be retried on its own.
// Service Bus reports DeadletteredMessages only while the entity has
// traffic, so a quiet spell reads as no data, and a short window resolved
// the alert and fired it again for the same messages (MDM dev, every hour
// 2026-11-13/14). A six-hour Maximum spans those spells: one alert while
// anything is dead-lettered, resolved up to six hours after it's cleared.
module deadLetterAlert 'br/public:avm/res/insights/metric-alert:0.4.1' = {
  name: take('deploy-alert-deadletter-${namePrefix}', 64)
  params: {
    name: take('alert-deadletter-${namePrefix}', 63)
    alertDescription: 'A message was dead-lettered on a Service Bus queue or topic subscription. Inspect it in the dead-letter queue, fix the cause, then resubmit or discard it.'
    tags: tags
    severity: 2
    scopes: [serviceBusNamespaceId]
    targetResourceType: 'Microsoft.ServiceBus/namespaces'
    targetResourceRegion: location
    evaluationFrequency: 'PT15M'
    windowSize: 'PT6H'
    criteria: {
      'odata.type': sbCriteria
      allof: [
        {
          criterionType: 'StaticThresholdCriterion'
          name: 'DeadletteredMessagesCriterion'
          metricName: 'DeadletteredMessages'
          metricNamespace: 'Microsoft.ServiceBus/namespaces'
          dimensions: [
            { name: 'EntityName', operator: 'Include', values: ['*'] }
          ]
          operator: 'GreaterThan'
          threshold: 0
          timeAggregation: 'Maximum'
        }
      ]
    }
    actions: [
      { actionGroupId: actionGroupId }
    ]
  }
}

// Consumers falling behind (or stopped): the backlog keeps growing.
module backlogAlert 'br/public:avm/res/insights/metric-alert:0.4.1' = {
  name: take('deploy-alert-backlog-${namePrefix}', 64)
  params: {
    name: take('alert-backlog-${namePrefix}', 63)
    alertDescription: 'Active messages on a Service Bus queue or topic are above ${activeMessagesThreshold}: its consumer is behind or stopped.'
    tags: tags
    severity: 3
    scopes: [serviceBusNamespaceId]
    targetResourceType: 'Microsoft.ServiceBus/namespaces'
    targetResourceRegion: location
    evaluationFrequency: 'PT5M'
    windowSize: 'PT15M'
    criteria: {
      'odata.type': sbCriteria
      allof: [
        {
          criterionType: 'StaticThresholdCriterion'
          name: 'ActiveMessagesCriterion'
          metricName: 'ActiveMessages'
          metricNamespace: 'Microsoft.ServiceBus/namespaces'
          dimensions: [
            {
              name: 'EntityName'
              operator: empty(overridden) ? 'Include' : 'Exclude'
              values: empty(overridden) ? ['*'] : overridden
            }
          ]
          operator: 'GreaterThan'
          threshold: activeMessagesThreshold
          timeAggregation: 'Minimum'
        }
      ]
    }
    actions: [
      { actionGroupId: actionGroupId }
    ]
  }
}

module backlogOverrideAlerts 'br/public:avm/res/insights/metric-alert:0.4.1' = [for o in backlogOverrides: {
  name: take('deploy-alert-backlog-${o.entity}-${namePrefix}', 64)
  params: {
    name: take('alert-backlog-${o.entity}-${namePrefix}', 63)
    alertDescription: 'Active messages on ${o.entity} are above ${o.threshold}: its consumer is behind or stopped.'
    tags: tags
    severity: 3
    scopes: [serviceBusNamespaceId]
    targetResourceType: 'Microsoft.ServiceBus/namespaces'
    targetResourceRegion: location
    evaluationFrequency: 'PT5M'
    windowSize: 'PT15M'
    criteria: {
      'odata.type': sbCriteria
      allof: [
        {
          criterionType: 'StaticThresholdCriterion'
          name: 'ActiveMessagesCriterion'
          metricName: 'ActiveMessages'
          metricNamespace: 'Microsoft.ServiceBus/namespaces'
          dimensions: [
            { name: 'EntityName', operator: 'Include', values: [o.entity] }
          ]
          operator: 'GreaterThan'
          threshold: o.threshold
          timeAggregation: 'Minimum'
        }
      ]
    }
    actions: [
      { actionGroupId: actionGroupId }
    ]
  }
}]

// The namespace refusing work (quota or Standard's throughput limits) or
// failing it. Either shows up in an app only as slow or failed calls.
module throttledAlert 'br/public:avm/res/insights/metric-alert:0.4.1' = if (serviceAlerts) {
  name: take('deploy-alert-sbthrottled-${namePrefix}', 64)
  params: {
    name: take('alert-sbthrottled-${namePrefix}', 63)
    alertDescription: 'Service Bus throttled requests on an entity: the namespace is at its limits. Check the namespace\'s quotas and the senders\' rate.'
    tags: tags
    severity: 2
    scopes: [serviceBusNamespaceId]
    targetResourceType: 'Microsoft.ServiceBus/namespaces'
    targetResourceRegion: location
    evaluationFrequency: 'PT5M'
    windowSize: 'PT15M'
    criteria: {
      'odata.type': sbCriteria
      allof: [
        {
          criterionType: 'StaticThresholdCriterion'
          name: 'ThrottledRequestsCriterion'
          metricName: 'ThrottledRequests'
          metricNamespace: 'Microsoft.ServiceBus/namespaces'
          dimensions: [
            { name: 'EntityName', operator: 'Include', values: ['*'] }
          ]
          operator: 'GreaterThan'
          threshold: 0
          timeAggregation: 'Total'
        }
      ]
    }
    actions: [
      { actionGroupId: actionGroupId }
    ]
  }
}

module serverErrorsAlert 'br/public:avm/res/insights/metric-alert:0.4.1' = if (serviceAlerts) {
  name: take('deploy-alert-sberrors-${namePrefix}', 64)
  params: {
    name: take('alert-sberrors-${namePrefix}', 63)
    alertDescription: 'Service Bus returned server errors on an entity. Usually transient; if it persists, check Azure Service Health for the region.'
    tags: tags
    severity: 3
    scopes: [serviceBusNamespaceId]
    targetResourceType: 'Microsoft.ServiceBus/namespaces'
    targetResourceRegion: location
    evaluationFrequency: 'PT5M'
    windowSize: 'PT15M'
    criteria: {
      'odata.type': sbCriteria
      allof: [
        {
          criterionType: 'StaticThresholdCriterion'
          name: 'ServerErrorsCriterion'
          metricName: 'ServerErrors'
          metricNamespace: 'Microsoft.ServiceBus/namespaces'
          dimensions: [
            { name: 'EntityName', operator: 'Include', values: ['*'] }
          ]
          operator: 'GreaterThan'
          threshold: 0
          timeAggregation: 'Total'
        }
      ]
    }
    actions: [
      { actionGroupId: actionGroupId }
    ]
  }
}

output deadLetterAlertId string = deadLetterAlert.outputs.resourceId
output backlogAlertId string = backlogAlert.outputs.resourceId

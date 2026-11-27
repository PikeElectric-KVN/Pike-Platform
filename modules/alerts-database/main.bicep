// pike-platform :: modules/alerts-database
// Wraps AVM's metric-alert module for the database failure modes
// docs/launch-readiness-checklist.md calls out by name: storage
// nearing capacity and connection exhaustion, plus CPU saturation.
// Metric names verified against Microsoft Learn's monitoring-data-
// reference pages for each engine, not guessed — and they genuinely
// differ (SQL: connection_failed, singular; PostgreSQL:
// connections_failed, plural), which is why this module branches on
// engine rather than assuming one metric set fits both.

@description('Workload name, e.g. "checkout".')
param workloadName string

@allowed(['dev', 'qa', 'uat', 'stg', 'prod'])
param environment string

param regionCode string = 'eastus2'
param instance string = '001'

@allowed(['sql-database', 'postgresql-flexible-server'])
param engine string

@description('Resource ID of the database to alert on (the database child resource for sql-database, the server resource for postgresql-flexible-server).')
param targetResourceId string

@description('Location of the target resource.')
param targetLocation string

@description('Resource ID of the action group (modules/action-group) to notify.')
param actionGroupId string

param storagePercentThreshold int = 85
param cpuPercentThreshold int = 90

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

var engineConfig = {
  'sql-database': {
    targetResourceType: 'Microsoft.Sql/servers/databases'
    connectionFailedMetric: 'connection_failed'
  }
  'postgresql-flexible-server': {
    targetResourceType: 'Microsoft.DBforPostgreSQL/flexibleServers'
    connectionFailedMetric: 'connections_failed'
  }
}
var config = engineConfig[engine]

module storageAlert 'br/public:avm/res/insights/metric-alert:0.4.1' = {
  name: take('deploy-alert-storage-${namePrefix}', 64)
  params: {
    name: take('alert-storage-${namePrefix}', 63)
    tags: mandatoryTags
    severity: 2
    scopes: [targetResourceId]
    targetResourceType: config.targetResourceType
    targetResourceRegion: targetLocation
    evaluationFrequency: 'PT15M'
    windowSize: 'PT15M'
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
      allof: [
        {
          criterionType: 'StaticThresholdCriterion'
          name: 'StoragePercentCriterion'
          metricName: 'storage_percent'
          metricNamespace: config.targetResourceType
          operator: 'GreaterThan'
          threshold: storagePercentThreshold
          timeAggregation: 'Average'
        }
      ]
    }
    actions: [
      { actionGroupId: actionGroupId }
    ]
  }
}

module cpuAlert 'br/public:avm/res/insights/metric-alert:0.4.1' = {
  name: take('deploy-alert-cpu-${namePrefix}', 64)
  params: {
    name: take('alert-cpu-${namePrefix}', 63)
    tags: mandatoryTags
    severity: 2
    scopes: [targetResourceId]
    targetResourceType: config.targetResourceType
    targetResourceRegion: targetLocation
    evaluationFrequency: 'PT15M'
    windowSize: 'PT15M'
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
      allof: [
        {
          criterionType: 'StaticThresholdCriterion'
          name: 'CpuPercentCriterion'
          metricName: 'cpu_percent'
          metricNamespace: config.targetResourceType
          operator: 'GreaterThan'
          threshold: cpuPercentThreshold
          timeAggregation: 'Average'
        }
      ]
    }
    actions: [
      { actionGroupId: actionGroupId }
    ]
  }
}

module connectionFailureAlert 'br/public:avm/res/insights/metric-alert:0.4.1' = {
  name: take('deploy-alert-connfail-${namePrefix}', 64)
  params: {
    name: take('alert-connfail-${namePrefix}', 63)
    tags: mandatoryTags
    severity: 2
    scopes: [targetResourceId]
    targetResourceType: config.targetResourceType
    targetResourceRegion: targetLocation
    evaluationFrequency: 'PT15M'
    windowSize: 'PT15M'
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
      allof: [
        {
          criterionType: 'StaticThresholdCriterion'
          name: 'ConnectionFailedCriterion'
          metricName: config.connectionFailedMetric
          metricNamespace: config.targetResourceType
          operator: 'GreaterThan'
          threshold: 5
          timeAggregation: 'Total'
        }
      ]
    }
    actions: [
      { actionGroupId: actionGroupId }
    ]
  }
}

output storageAlertId string = storageAlert.outputs.resourceId
output cpuAlertId string = cpuAlert.outputs.resourceId
output connectionFailureAlertId string = connectionFailureAlert.outputs.resourceId

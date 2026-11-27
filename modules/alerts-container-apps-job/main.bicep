// pike-platform :: modules/alerts-container-apps-job
// Failure alert for a Container Apps Job, the counterpart to
// modules/alerts-container-apps (which watches replicas and restarts,
// neither of which a Job has between runs). A Job fails one execution at
// a time, so the alert is: any execution ended Failed in the window.
//
// Metric and dimension verified against Microsoft Learn's supported
// metrics for Microsoft.App/jobs (`Executions`, dimension `state`), and
// against a live Job (rg-mdm-dev's hcm-extractor reports state values
// "Failed" and "Running", 2026-10-29), not guessed.

@description('Job name, e.g. "hcm-extractor".')
param workloadName string

@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string

param regionCode string = 'eastus2'
param instance string = '001'

@description('Resource ID of the Container Apps Job to alert on. The Job must exist: a metric alert can\'t target a missing resource.')
param jobResourceId string

@description('Location of the Job (metric alerts must match the target\'s region).')
param jobLocation string

@description('Resource ID of the action group (modules/action-group) to notify.')
param actionGroupId string

@description('Whether the alert rule fires. Off keeps the rule (and its history) but stops notifications, e.g. while a dependency the job needs doesn\'t exist yet.')
param enabled bool = true

@description('How many failed executions within failureWindow raise the alert. 1 (the default) alerts on any failure. A job that runs often can ask for 2, so one transient failure, such as a source system\'s short maintenance window, doesn\'t page anyone while a repeated one still does.')
@minValue(1)
param failuresToAlert int = 1

@description('The window failed executions are counted over. Metric alerts allow only certain sizes; 15 minutes is the default.')
@allowed(['PT15M', 'PT30M', 'PT1H'])
param failureWindow string = 'PT15M'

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

// failuresToAlert executions that ended Failed within failureWindow (by
// default any one in 15 minutes). A scheduled Job runs rarely, so one
// failure is worth a notification unless the caller says otherwise; the
// alert auto-resolves once a window passes without that many.
module executionFailedAlert 'br/public:avm/res/insights/metric-alert:0.4.1' = {
  name: take('deploy-alert-jobfail-${namePrefix}', 64)
  params: {
    name: take('alert-jobfail-${namePrefix}', 63)
    tags: mandatoryTags
    severity: 2
    enabled: enabled
    scopes: [jobResourceId]
    targetResourceType: 'Microsoft.App/jobs'
    targetResourceRegion: jobLocation
    evaluationFrequency: 'PT5M'
    windowSize: failureWindow
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
      allof: [
        {
          criterionType: 'StaticThresholdCriterion'
          name: 'FailedExecutionsCriterion'
          metricName: 'Executions'
          metricNamespace: 'Microsoft.App/jobs'
          dimensions: [
            {
              name: 'state'
              operator: 'Include'
              values: ['Failed']
            }
          ]
          operator: 'GreaterThan'
          threshold: failuresToAlert - 1
          timeAggregation: 'Total'
        }
      ]
    }
    actions: [
      { actionGroupId: actionGroupId }
    ]
  }
}

output executionFailedAlertId string = executionFailedAlert.outputs.resourceId

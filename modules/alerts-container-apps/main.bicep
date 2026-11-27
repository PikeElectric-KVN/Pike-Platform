// pike-platform :: modules/alerts-container-apps
// Wraps AVM's metric-alert and scheduled-query-rule modules for the
// Container Apps failure modes docs/launch-readiness-checklist.md
// calls out by name for this golden path: image pull failure,
// crash-loop, and scale-ceiling saturation. Metric names verified
// against Microsoft Learn (container-apps/metrics), not guessed;
// the log table/column names for the image-pull-failure query were
// verified the same way (container-apps/log-monitoring).

@description('Workload name, e.g. "checkout".')
param workloadName string

@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string

param regionCode string = 'eastus2'
param instance string = '001'

@description('Resource ID of the Container App to alert on.')
param containerAppResourceId string

@description('Location of the target Container App (metric alerts must match the target\'s region).')
param containerAppLocation string

@description('The maxReplicas value configured on the Container App — used as the scale-ceiling-saturation threshold.')
param maxReplicas int

@description('Resource ID of the Log Analytics workspace the Container Apps environment ships logs to (for the image-pull-failure log alert).')
param logAnalyticsWorkspaceId string

@description('Resource ID of the action group (modules/action-group) to notify.')
param actionGroupId string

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

// Crash-loop proxy: more than 3 container restarts in a 15-minute window.
module restartCountAlert 'br/public:avm/res/insights/metric-alert:0.4.1' = {
  name: take('deploy-alert-restarts-${namePrefix}', 64)
  params: {
    name: take('alert-restarts-${namePrefix}', 63)
    tags: mandatoryTags
    severity: 2
    scopes: [containerAppResourceId]
    targetResourceType: 'Microsoft.App/containerApps'
    targetResourceRegion: containerAppLocation
    evaluationFrequency: 'PT5M'
    windowSize: 'PT15M'
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
      allof: [
        {
          criterionType: 'StaticThresholdCriterion'
          name: 'RestartCountCriterion'
          metricName: 'RestartCount'
          metricNamespace: 'Microsoft.App/containerApps'
          operator: 'GreaterThan'
          threshold: 3
          timeAggregation: 'Total'
        }
      ]
    }
    actions: [
      { actionGroupId: actionGroupId }
    ]
  }
}

// Scale-ceiling saturation: replica count has hit the configured max —
// the app may be unable to absorb more load.
module replicaSaturationAlert 'br/public:avm/res/insights/metric-alert:0.4.1' = {
  name: take('deploy-alert-replicas-${namePrefix}', 64)
  params: {
    name: take('alert-replicas-${namePrefix}', 63)
    tags: mandatoryTags
    severity: 2
    scopes: [containerAppResourceId]
    targetResourceType: 'Microsoft.App/containerApps'
    targetResourceRegion: containerAppLocation
    evaluationFrequency: 'PT5M'
    windowSize: 'PT15M'
    criteria: {
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
      allof: [
        {
          criterionType: 'StaticThresholdCriterion'
          name: 'ReplicaSaturationCriterion'
          metricName: 'Replicas'
          metricNamespace: 'Microsoft.App/containerApps'
          operator: 'GreaterThanOrEqual'
          threshold: maxReplicas
          timeAggregation: 'Maximum'
        }
      ]
    }
    actions: [
      { actionGroupId: actionGroupId }
    ]
  }
}

// Image pull / revision provisioning failure: no metric exists for
// this (verified against Microsoft Learn) — it only appears in
// ContainerAppSystemLogs_CL's Log_s column, e.g. "Error provisioning
// revision <name>. ErrorCode: [ErrImagePull]".
module imagePullFailureAlert 'br/public:avm/res/insights/scheduled-query-rule:0.6.0' = {
  name: take('deploy-alert-imagepull-${namePrefix}', 64)
  params: {
    name: take('alert-imagepull-${namePrefix}', 63)
    alertDisplayName: take('alert-imagepull-${namePrefix}', 63)
    tags: mandatoryTags
    severity: 1
    scopes: [logAnalyticsWorkspaceId]
    targetResourceTypes: ['Microsoft.OperationalInsights/workspaces']
    evaluationFrequency: 'PT5M'
    windowSize: 'PT15M'
    queryTimeRange: 'PT15M'
    muteActionsDuration: 'PT30M'
    ruleResolveConfiguration: {
      autoResolved: true
      timeToResolve: 'PT30M'
    }
    criterias: {
      allOf: [
        {
          query: 'ContainerAppSystemLogs_CL | where ContainerAppName_s == "${workloadName}" | where Log_s has "ErrImagePull" or Log_s has "Error provisioning revision"'
          timeAggregation: 'Count'
          operator: 'GreaterThan'
          threshold: 0
        }
      ]
    }
    actions: {
      actionGroupResourceIds: [actionGroupId]
    }
    // ContainerAppSystemLogs_CL only exists once the environment has sent
    // logs to the workspace, so against a new workspace Azure rejects the
    // query ("Failed to resolve table ... ContainerAppSystemLogs_CL") and
    // the whole unit's deploy fails. Found 2026-10-30, rg-mdm-dev's first
    // deploy with its own workspace. The rule evaluates normally once the
    // table appears.
    skipQueryValidation: true
  }
}

output restartCountAlertId string = restartCountAlert.outputs.resourceId
output replicaSaturationAlertId string = replicaSaturationAlert.outputs.resourceId
output imagePullFailureAlertId string = imagePullFailureAlert.outputs.resourceId

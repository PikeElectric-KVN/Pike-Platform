// pike-platform :: modules/alerts-job-runs
// A Container Apps Job's run alerts, as log alerts on its environment:
//
//   failed      an execution ended failed: it exhausted its retries on a
//               non-zero exit (BackoffLimitExceeded) or ran past its
//               timeout (DeadlineExceeded).
//   missed run  (optional, missedRunHours > 0) no execution completed
//               successfully in that many hours. A job that silently
//               stops running (a trigger turned off, an orchestrator down,
//               a schedule typo) raises nothing else.
//
// Why log alerts on the environment and not metric alerts on the job
// (modules/alerts-container-apps-job): a metric alert can't target a job
// that doesn't exist yet, so a unit couldn't deploy its alerts before the
// app's first deploy to that tier; and a metric alert never fires on
// missing data, so it can't catch a run that never happened. The events
// below carry the job's name and are attributed to the environment
// (_ResourceId), so the rule scopes to the environment and filters by job.
// That keeps working when the environment's diagnostics move to another
// workspace (ADR-0014): a resource-scoped rule queries wherever its
// resource's logs are.
//
// Event names verified live, not guessed (2026-11-20):
//   Completed            "Execution '<name>' for Job '<job>' has successfully
//                        completed" (rg-ofs-spl-dev's ofs-spl, ContainerAppSystemLogs)
//   BackoffLimitExceeded "Job has reached the specified backoff limit"
//   DeadlineExceeded     "Job '<job>' was active longer than specified deadline"
//                        (rg-mdm-dev's jobs, ContainerAppSystemLogs_CL, the same
//                        events under the legacy table's column names)
// The query reads ContainerAppSystemLogs, the resource-specific table a
// diagnostic setting writes (modules/container-apps-env-diagnostics), not
// the legacy _CL table an environment's built-in Log Analytics destination
// writes.
//
// Permission: creating a log alert needs read on its scope, so the unit's
// deploy identity needs Reader on the environment resource (the deploy
// grant's readEnvironmentName; Joel, 2026-11-20).

@description('The Container Apps Job\'s name, e.g. "ofs-spl".')
param jobName string

@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string

param regionCode string = 'eastus2'
param instance string = '001'

@description('Resource ID of the Container Apps environment the job runs in.')
param containerAppsEnvironmentId string

@description('Region of the alert rules (the environment\'s).')
param location string = resourceGroup().location

@description('Resource ID of the action group (modules/action-group) to notify.')
param actionGroupId string

@description('Hours without a successful execution that raise the missed-run alert. 0 (the default) deploys no missed-run alert: right for a job with no schedule. Set it longer than the gap between runs plus the longest run, so one slow run doesn\'t page anyone.')
@minValue(0)
@maxValue(48)
param missedRunHours int = 0

param costCenter string
param owner string
param applicationName string

var namePrefix = '${jobName}-${environment}-${regionCode}-${instance}'

var mandatoryTags = {
  CostCenter: costCenter
  Environment: environment
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

// A fresh environment's workspace has no ContainerAppSystemLogs table until
// the environment has sent logs, and Azure rejects a query naming a missing
// table, failing the unit's deploy (the same as modules/alerts-container-apps'
// image-pull alert, 2026-10-30). The rules evaluate normally once it exists.
module failedRunAlert 'br/public:avm/res/insights/scheduled-query-rule:0.6.0' = {
  name: take('deploy-alert-jobrunfail-${namePrefix}', 64)
  params: {
    name: take('alert-jobrunfail-${namePrefix}', 63)
    alertDisplayName: take('alert-jobrunfail-${namePrefix}', 63)
    alertDescription: 'An execution of ${jobName} (${environment}) failed: it exhausted its retries on a non-zero exit, or ran past its timeout.'
    tags: mandatoryTags
    location: location
    severity: 2
    scopes: [containerAppsEnvironmentId]
    targetResourceTypes: ['Microsoft.App/managedEnvironments']
    evaluationFrequency: 'PT5M'
    windowSize: 'PT15M'
    queryTimeRange: 'PT15M'
    ruleResolveConfiguration: {
      autoResolved: true
      timeToResolve: 'PT30M'
    }
    criterias: {
      allOf: [
        {
          query: 'ContainerAppSystemLogs | where JobName == "${jobName}" | where Reason in ("BackoffLimitExceeded", "DeadlineExceeded")'
          timeAggregation: 'Count'
          operator: 'GreaterThan'
          threshold: 0
        }
      ]
    }
    actions: {
      actionGroupResourceIds: [actionGroupId]
    }
    skipQueryValidation: true
  }
}

// Count of successful completions in the window, alerting below one. A log
// alert counts no rows as 0, so this fires when nothing ran at all, which a
// metric alert can't do.
module missedRunAlert 'br/public:avm/res/insights/scheduled-query-rule:0.6.0' = if (missedRunHours > 0) {
  name: take('deploy-alert-jobmissed-${namePrefix}', 64)
  params: {
    name: take('alert-jobmissed-${namePrefix}', 63)
    alertDisplayName: take('alert-jobmissed-${namePrefix}', 63)
    alertDescription: 'No execution of ${jobName} (${environment}) completed successfully in the last ${missedRunHours} hours.'
    tags: mandatoryTags
    location: location
    severity: 2
    scopes: [containerAppsEnvironmentId]
    targetResourceTypes: ['Microsoft.App/managedEnvironments']
    evaluationFrequency: 'PT15M'
    windowSize: 'PT${missedRunHours}H'
    queryTimeRange: 'PT${missedRunHours}H'
    ruleResolveConfiguration: {
      autoResolved: true
      timeToResolve: 'PT30M'
    }
    criterias: {
      allOf: [
        {
          query: 'ContainerAppSystemLogs | where JobName == "${jobName}" | where Reason == "Completed"'
          timeAggregation: 'Count'
          operator: 'LessThan'
          threshold: 1
        }
      ]
    }
    actions: {
      actionGroupResourceIds: [actionGroupId]
    }
    skipQueryValidation: true
  }
}

output failedRunAlertId string = failedRunAlert.outputs.resourceId
output missedRunAlertId string = missedRunHours > 0 ? missedRunAlert!.outputs.resourceId : ''

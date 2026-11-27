// pike-platform :: modules/jobs-workbook
// ADR-0013 Phase 2: one Jobs view per domain tier, following
// modules/integration-workbook (hand-rolled: AVM has no workbooks module).
// It joins what's registered (each job's trigger, schedule, timeout and
// after, from the unit's jobs.json, ADR-0013 Phase 1) with every execution
// in the Container Apps environment's Log Analytics workspace: the last
// run, runs and failures per job, each execution's start, end, duration and
// result, and an execution's console logs. A job that runs but isn't
// registered shows as "not registered".
//
// Container Apps keeps the last 100 executions per job; this keeps what the
// workspace keeps. Re-running a job is the run-job workflow, not this view.
//
// workbook.json is the portal's own format. Tokens filled in here:
// - __WORKSPACE_ID__: the tier's Log Analytics workspace;
// - __REGISTERED_JOBS__: the rows of a KQL datatable, one per registered job.

@description('Domain slug, e.g. "mdm".')
param workloadName string

@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string

param location string = resourceGroup().location

@description('Resource ID of the tier\'s Log Analytics workspace (the Container Apps environment\'s log destination).')
param logAnalyticsWorkspaceId string

@description('The unit\'s registered jobs: its jobs.json "jobs" array (loadJsonContent in the unit\'s main.bicepparam).')
param registeredJobs array

@description('The unit folder that owns the jobs, shown beside each one.')
param unit string

param costCenter string
param owner string
param applicationName string

var mandatoryTags = {
  CostCenter: costCenter
  Environment: environment
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

// Job names, crons and unit paths hold no quote (the request schema's
// patterns), so single-quoted KQL strings need no escaping. jobs.json
// always carries after (empty for none).
var rows = join(map(registeredJobs, j => '\'${j.name}\', \'${j.triggerType}\', \'${j.?cronExpression ?? ''}\', ${j.replicaTimeout}, \'${join(j.after, ' ')}\', \'${unit}\''), ', ')

var content = replace(replace(loadTextContent('workbook.json'),
  '__WORKSPACE_ID__', logAnalyticsWorkspaceId),
  '__REGISTERED_JOBS__', rows)

resource workbook 'Microsoft.Insights/workbooks@2022-04-01' = {
  name: guid(resourceGroup().id, 'jobs-workbook', workloadName, environment)
  location: location
  tags: mandatoryTags
  kind: 'shared'
  properties: {
    displayName: '${toUpper(workloadName)} ${environment}: jobs'
    serializedData: content
    category: 'workbook'
    // Azure stores the source ID lowercased; matching it keeps what-if quiet.
    sourceId: toLower(logAnalyticsWorkspaceId)
  }
}

output workbookId string = workbook.id

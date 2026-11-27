// pike-platform :: modules/integration-workbook
// One parameterized integration-operations workbook per domain tier (plan
// item A7, Container-Apps-Implementation-Strategy.md §3.1), not one per
// integration: new apps and jobs show up in it by themselves. Hand-rolled
// like modules/platform-workbook, since AVM has no workbooks module.
//
// The content is workbook.json, the portal's own format, so it can be edited
// in the portal's Advanced Editor and pasted back. The resources it reads are
// tokens there, filled in below:
// - __APP_INSIGHTS_ID__: requests, failures and the record trace;
// - __WORKSPACE_ID__: Container Apps console and system logs (restarts, job
//   runs, error lines), Service Bus metrics from its diagnostic setting,
//   ingestion volume;
// - __SERVICE_BUS_ID__: per-queue and per-topic active and dead-lettered
//   message counts (Azure Monitor metrics, split by entity).
//
// It's saved against the App Insights resource, so it's listed in that
// resource's Workbooks blade.

@description('Domain slug, e.g. "mdm".')
param workloadName string

@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string

param location string = resourceGroup().location

@description('Resource ID of the tier\'s Application Insights (modules/app-insights).')
param appInsightsResourceId string

@description('Resource ID of the tier\'s Log Analytics workspace (the Container Apps environment\'s log destination).')
param logAnalyticsWorkspaceId string

@description('Resource ID of the tier\'s Service Bus namespace.')
param serviceBusNamespaceId string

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

var content = replace(replace(replace(loadTextContent('workbook.json'),
  '__APP_INSIGHTS_ID__', appInsightsResourceId),
  '__WORKSPACE_ID__', logAnalyticsWorkspaceId),
  '__SERVICE_BUS_ID__', serviceBusNamespaceId)

resource workbook 'Microsoft.Insights/workbooks@2022-04-01' = {
  name: guid(resourceGroup().id, 'integration-workbook', workloadName, environment)
  location: location
  tags: mandatoryTags
  kind: 'shared'
  properties: {
    displayName: '${toUpper(workloadName)} ${environment}: integration operations'
    serializedData: content
    category: 'workbook'
    // Azure stores the source ID lowercased; matching it keeps what-if quiet.
    sourceId: toLower(appInsightsResourceId)
  }
}

output workbookId string = workbook.id

// pike-platform :: modules/app-insights
// Wraps AVM's insights/component: one workspace-based Application Insights
// per domain tier (plan item A7, Container-Apps-Implementation-Strategy.md
// §3.1), on the tier's existing Log Analytics workspace. Every app and job in
// the tier sends to it, so one query follows a record across the inbound
// adapter, Service Bus and the outbound adapter. Its tables (AppRequests,
// AppDependencies, AppTraces, AppExceptions) land in that workspace.
//
// Apps send with the Azure Monitor OpenTelemetry Distro and their managed
// identity (Monitoring Metrics Publisher on this resource). Local auth is
// off, so the instrumentation key alone can't ingest anything. That's why
// the Container Apps managed OTel agent isn't used: it needs local auth
// (strategy §3.1). The connection string is not a secret once local auth
// is off.
//
// Ingestion and query stay on the public endpoint. MDM's apps reach it
// through fw-hub's default-web HTTPS rule (any source, any FQDN, 443);
// private ingestion (AMPLS) would be a network change of its own.

@description('Domain slug, e.g. "mdm".')
param workloadName string

@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string

param regionCode string = 'eastus2'
param instance string = '001'

@description('Resource ID of the tier\'s Log Analytics workspace. Telemetry is stored there; the workspace\'s retention applies.')
param logAnalyticsWorkspaceId string

@description('Percentage of telemetry the resource keeps (ingestion sampling). The Distro\'s own sampling, set per app, is the main control; leave this at 100 unless a tier is over its cap.')
@minValue(1)
@maxValue(100)
param samplingPercentage int = 100

@description('Object IDs of the managed identities that send telemetry here (each app\'s and job\'s runtime identity). Each gets Monitoring Metrics Publisher on this resource only, the least role the Distro\'s Entra auth accepts.')
param metricsPublisherPrincipalIds string[] = []

param costCenter string
param owner string
param applicationName string

var name = 'appi-${workloadName}-${environment}-${regionCode}-${instance}'

var mandatoryTags = {
  CostCenter: costCenter
  Environment: environment
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

module component 'br/public:avm/res/insights/component:0.8.0' = {
  name: take('deploy-${name}', 64)
  params: {
    name: name
    tags: mandatoryTags
    kind: 'web'
    applicationType: 'web'
    workspaceResourceId: logAnalyticsWorkspaceId
    // Entra-only ingestion (PSRule Azure.AppInsights.LocalAuth).
    disableLocalAuth: true
    // AVM's default keeps client IPs; Pike doesn't need them in telemetry.
    disableIpMasking: false
    samplingPercentage: samplingPercentage
    // Assignment names are guid(component, principal, role), so re-deploys
    // and reordering the list don't churn them.
    roleAssignments: [for principalId in metricsPublisherPrincipalIds: {
      principalId: principalId
      principalType: 'ServicePrincipal'
      roleDefinitionIdOrName: 'Monitoring Metrics Publisher'
    }]
  }
}

output resourceId string = component.outputs.resourceId
output name string = component.outputs.name
@description('Not a secret: local auth is off, so ingesting needs an Entra token as well.')
output connectionString string = component.outputs.connectionString

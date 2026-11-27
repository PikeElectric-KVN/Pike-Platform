// pike-platform :: modules/domain-platform/tier.bicep
// A domain's platform for one tier, part 1 (new-domain plan A-3): what a
// tier's components are built on. The tier's Container Apps environment, in
// its subnet of the domain's band VNet (modules/domain-network), and the
// workspace its logs go to.
//
// Why two parts: a component's stack (modules/app-platform-stack) needs this
// tier's environment, and tier-services.bicep needs each component's
// identity for its grants (Monitoring Metrics Publisher, Service Bus, blob).
// One module holding both would depend on itself. So a tier unit runs
// tier.bicep, then its components, then tier-services.bicep.
//
// The workspace (ADR-0014): a new domain passes its band's central
// workspace (law-platform-<band>, landing-zone/exports.bicep), and no
// workspace is created here. Left empty, this creates the tier's own
// log-<domain>-<tier>-eastus2-001, the shape MDM ran on before ADR-0014;
// existing workspaces stay as they run.
//
// Factored out of workloads/mdm/nonprod/rg-mdm-dev without changing what it
// deploys: nested deployments keep the names that unit used
// ('log-analytics', 'container-apps-environment').
targetScope = 'resourceGroup'

@description('Domain slug, used in resource names.')
param workloadName string

@description('The tier.')
@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string

@description('Resource ID of the tier\'s snet-cae-<tier> subnet in the domain\'s band VNet.')
param subnetId string

@description('The band\'s central workspace (ADR-0014). Empty: create the tier\'s own workspace (pre-ADR-0014 domains only).')
param logAnalyticsWorkspaceId string = ''

@description('Retention of the tier\'s own workspace, when one is created.')
param logAnalyticsRetentionDays int = 30

@description('The environment\'s public network access. Disabled unless a decision says otherwise (MDM dev: Joel, 2026-11-18, CTE26-227).')
@allowed(['Enabled', 'Disabled'])
param publicNetworkAccess string = 'Disabled'

param costCenter string
param owner string
param applicationName string

var regionCode = 'eastus2'
var tags = {
  CostCenter: costCenter
  Environment: environment
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}
var ownWorkspace = empty(logAnalyticsWorkspaceId)

module logAnalytics 'br/public:avm/res/operational-insights/workspace:0.16.1' = if (ownWorkspace) {
  name: 'log-analytics'
  params: {
    name: 'log-${workloadName}-${environment}-${regionCode}-001'
    skuName: 'PerGB2018'
    dataRetention: logAnalyticsRetentionDays
    // Local auth on (found 2026-10-31): the Container Apps environment's
    // 'log-analytics' log destination sends with the workspace shared key.
    // The AVM default (true) made the workspace reject it, so no
    // ContainerApp*_CL rows ever arrived.
    features: {
      disableLocalAuth: false
    }
    tags: tags
  }
}

var workspaceId = ownWorkspace ? logAnalytics!.outputs.resourceId : logAnalyticsWorkspaceId

module containerAppsEnvironment '../container-apps/main.bicep' = {
  name: 'container-apps-environment'
  params: {
    workloadName: workloadName
    environment: environment
    subnetId: subnetId
    logAnalyticsWorkspaceId: workspaceId
    publicNetworkAccess: publicNetworkAccess
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

output logAnalyticsWorkspaceId string = workspaceId
output environmentId string = containerAppsEnvironment.outputs.environmentId
output environmentName string = containerAppsEnvironment.outputs.environmentName

// workloads/platform/prod/rg-platform-logs/main.bicep
// The two central Log Analytics workspaces, one per band (ADR-0014):
// every app, job, database and Key Vault in a band sends its logs to that
// band's workspace, and each domain's Application Insights stores its data
// there. App teams read only their own resources' logs (resource-context
// access); production support reads across the prod workspace.
//
// Both live in Shared Services, beside the hub, not in any one domain's
// subscription. law-sharedservices (rg-monitoring, adopted) stays the
// hub's own workspace.

targetScope = 'resourceGroup'

@description('Region of both workspaces. East US 2, where the apps run, so ingestion stays in-region.')
param location string = 'eastus2'

@description('Days the non-prod workspace keeps logs (ADR-0014: 30).')
@minValue(30)
@maxValue(730)
param nonprodRetentionDays int = 30

@description('Days the prod workspace keeps logs searchable (ADR-0014: 90).')
@minValue(30)
@maxValue(730)
param prodRetentionDays int = 90

@description('Region the prod workspace replicates to, so prod logs survive a regional outage (Azure.Log.Replication). East US 2\'s pair.')
param prodReplicationLocation string = 'centralus'

@description('Mandatory tags (AGENTS.md §3), shared by both workspaces; Environment is set per workspace.')
param costCenter string
param owner string
param applicationName string

var baseTags = {
  CostCenter: costCenter
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

// Resource-context access (enableLogAccessUsingOnlyResourcePermissions):
// someone with read on an app's resource group sees that app's logs here
// without any role on the workspace itself.
var accessFeatures = {
  enableLogAccessUsingOnlyResourcePermissions: true
}

resource nonprod 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  name: 'law-platform-nonprod'
  location: location
  tags: union(baseTags, { Environment: 'non-prod' })
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: nonprodRetentionDays
    features: accessFeatures
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource prod 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  name: 'law-platform-prod'
  location: location
  tags: union(baseTags, { Environment: 'prod' })
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: prodRetentionDays
    features: accessFeatures
    replication: {
      enabled: true
      location: prodReplicationLocation
    }
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

@description('Resource ID of the non-prod central workspace, for non-prod units\' diagnostics and Application Insights.')
output nonprodWorkspaceId string = nonprod.id

@description('Resource ID of the prod central workspace, for prod units\' diagnostics and Application Insights.')
output prodWorkspaceId string = prod.id

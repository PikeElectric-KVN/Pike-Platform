// pike-platform :: modules/domain-platform/tier-services.bicep
// A domain's platform for one tier, part 2 (new-domain plan A-3): the
// tier's shared services, which grant each component's identity access.
//   - Application Insights, one per domain tier (ADR-0014: workspace-based
//     on the tier's workspace); each listed identity gets Monitoring Metrics
//     Publisher on it only.
//   - Optional: the tier's Service Bus namespace (modules/service-bus), its
//     queues and topics, and entity-scoped grants.
//   - Optional: the tier's blob storage account (modules/app-storage), with
//     container-scoped grants.
// It runs after the tier's components (see tier.bicep for why it's split).
// A new domain with no components yet passes no grants.
//
// Factored out of workloads/mdm/nonprod/rg-mdm-dev without changing what it
// deploys: nested deployments keep the names that unit used ('app-insights',
// 'service-bus', 'storage').
targetScope = 'resourceGroup'

import { queueType, topicType, grantType as serviceBusGrantType } from '../service-bus/types.bicep'

@description('Domain slug, used in resource names.')
param workloadName string

@description('The tier.')
@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string

@description('The tier\'s workspace (tier.bicep\'s logAnalyticsWorkspaceId output).')
param logAnalyticsWorkspaceId string

@description('Object IDs of the identities that send telemetry (each component\'s runtime identity).')
param metricsPublisherPrincipalIds string[] = []

@description('Whether the tier has a Service Bus namespace (sb-<domain>-<tier>-eastus2-001).')
param serviceBusEnabled bool = false

@description('Service Bus queues.')
param serviceBusQueues queueType[] = []

@description('Service Bus topics and their subscriptions.')
param serviceBusTopics topicType[] = []

@description('Entity-scoped Service Bus grants (modules/service-bus grantType). Never the namespace.')
param serviceBusGrants serviceBusGrantType[] = []

@description('Whether the tier has a blob storage account (modules/app-storage). The domain must be storage-ready first: the blob zone linked to its VNet and the deploy grant allowing both data roles.')
param storageEnabled bool = false

@description('Resource ID of the tier\'s snet-pe-<tier> subnet, for the storage account\'s private endpoint. Required when storageEnabled.')
param privateEndpointSubnetId string = ''

@description('Resource ID of the privatelink.blob.core.windows.net zone the private endpoint registers in. Required when storageEnabled.')
param blobPrivateDnsZoneId string = ''

@description('Container-scoped blob grants, one per component: { principalId, containers: [{ name, access }] }.')
param storageGrants storageGrantType[] = []

param costCenter string
param owner string
param applicationName string

// modules/app-storage's grantType, which it doesn't export.
type storageGrantType = {
  principalId: string
  containers: {
    @minLength(3)
    @maxLength(63)
    name: string
    access: 'read' | 'readwrite'
  }[]
}

var regionCode = 'eastus2'

module appInsights '../app-insights/main.bicep' = {
  name: 'app-insights'
  params: {
    workloadName: workloadName
    environment: environment
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    metricsPublisherPrincipalIds: metricsPublisherPrincipalIds
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

module serviceBus '../service-bus/main.bicep' = if (serviceBusEnabled) {
  name: 'service-bus'
  params: {
    workloadName: workloadName
    environment: environment
    regionCode: regionCode
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    skuName: 'Standard'
    zoneRedundant: false
    publicNetworkAccess: 'Enabled'
    queues: serviceBusQueues
    topics: serviceBusTopics
    grants: serviceBusGrants
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

module storage '../app-storage/main.bicep' = if (storageEnabled) {
  name: 'storage'
  params: {
    workloadName: workloadName
    environment: environment
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
    privateEndpointSubnetId: privateEndpointSubnetId
    privateDnsZoneId: blobPrivateDnsZoneId
    grants: storageGrants
    costCenter: costCenter
    owner: owner
    applicationName: applicationName
  }
}

output appInsightsResourceId string = appInsights.outputs.resourceId
@description('Not a secret: App Insights local auth is off.')
output appInsightsConnectionString string = appInsights.outputs.connectionString
output serviceBusNamespaceName string = serviceBusEnabled ? serviceBus!.outputs.namespaceName : ''
output serviceBusNamespace string = serviceBusEnabled ? serviceBus!.outputs.fullyQualifiedNamespace : ''
output storageBlobEndpoint string = storageEnabled ? storage!.outputs.blobEndpoint : ''

// pike-platform :: modules/service-bus
// Wraps AVM's Service Bus namespace module: one namespace per domain tier
// (Container-Apps-Implementation-Strategy.md §3.0; test messages must
// never reach another tier), with its queues, topics, subscriptions and
// data-plane grants. Replaces closed PR #220 (plan item A3).
//
// Fixed, not parameters: Entra ID only (disableLocalAuth, and no SAS
// authorization rules at all: AVM creates RootManageSharedAccessKey unless
// told not to), TLS 1.2, diagnostics to the caller's workspace, the Pike
// tags, and data roles only for managed identities, at the scope named in
// grants. No Owner or Contributor.
//
// SKU (catalog-driven later, plan A4 and decision D-SB):
// - Standard: public endpoint, Entra only. Standard has no private
//   endpoint. Apps reach it through the hub firewall (AMQP 5671 FQDN rule,
//   as fw-rcg-mdm.bicep does by hand).
// - Premium: messaging units from capacity, and a private endpoint in the
//   tier's snet-pe subnet registered in privatelink.servicebus.windows.net
//   (not in the hub yet: plan C5). With one, public access defaults to off.
//
// Same-domain children declared in another unit (plan G1) use
// entities.bicep instead, against this namespace.
//
// Written to express MDM dev's inline namespace exactly (rg-mdm-dev,
// sb-mdm-dev-eastus2-001: Standard, no zone redundancy, public, one topic
// with one subscription, topic-scoped grants). Plan A5 moved it here with a
// zero-change what-if. The AVM version matches the one it was created with.

@description('Domain slug, used in the namespace name (sb-<workload>-<tier>-<region>-<instance>).')
param workloadName string

@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string

param regionCode string = 'eastus2'
param instance string = '001'

@description('Resource ID of the domain tier\'s Log Analytics workspace.')
param logAnalyticsWorkspaceId string

@description('Standard (public, Entra only) or Premium (private endpoint capable). Comes from the messaging catalog once plan A4 lands.')
@allowed(['Standard', 'Premium'])
param skuName string = 'Standard'

@description('Premium messaging units. Ignored on Standard.')
@allowed([1, 2, 4, 8, 16])
param capacity int = 1

@description('Zone redundancy. Off by default, as MDM dev runs. Turn on for a Premium prod namespace.')
param zoneRedundant bool = false

@description('Public network access. Empty (default): Disabled when there is a private endpoint, Enabled otherwise.')
@allowed(['', 'Enabled', 'Disabled'])
param publicNetworkAccess string = ''

@description('Premium only. Subnet resource ID for a namespace private endpoint (an snet-pe-<tier> subnet, no delegation). Empty (default) creates none. Azure refuses one on Standard. Needs privateDnsZoneId.')
param privateEndpointSubnetId string = ''

@description('Resource ID of the privatelink.servicebus.windows.net zone the private endpoint registers in, linked to the VNet the callers resolve from.')
param privateDnsZoneId string = ''

@description('Queues to create.')
param queues queueType[] = []

@description('Topics to create, each with its subscriptions.')
param topics topicType[] = []

@description('Data-plane grants: send (Data Sender) or receive (Data Receiver), on the namespace, a queue, a topic, or one subscription of a topic. Always to managed identities.')
param grants grantType[] = []

param costCenter string
param owner string
param applicationName string

import { queueType, topicType, grantType, roleIds } from 'types.bicep'

var namespaceName = 'sb-${workloadName}-${environment}-${regionCode}-${instance}'

var effectivePublicNetworkAccess = empty(publicNetworkAccess)
  ? (empty(privateEndpointSubnetId) ? 'Enabled' : 'Disabled')
  : (publicNetworkAccess == 'Disabled' ? 'Disabled' : 'Enabled')

var mandatoryTags = {
  CostCenter: costCenter
  Environment: environment
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

var queueNames = map(queues, q => q.name)
var topicNames = map(topics, t => t.name)

// Grants on the namespace and on the queues and topics declared here go to
// AVM, which names them guid(scope ID, principal ID, role definition ID).
// The rest (one subscription of a topic, which AVM can't grant on, or an
// entity not declared here) go to entities.bicep, which uses the same
// formula, so a grant can move between the two without being recreated.
var namespaceRoleAssignments = map(filter(grants, g => g.scope == 'namespace'), g => {
  principalId: g.principalId
  principalType: 'ServicePrincipal'
  roleDefinitionIdOrName: roleIds[g.access]
})

var avmQueues = map(queues, q => union(q, {
  roleAssignments: map(filter(grants, g => g.scope == 'queue' && g.?queue == q.name), g => {
    principalId: g.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionIdOrName: roleIds[g.access]
  })
}))

var avmTopics = map(topics, t => union(t, {
  roleAssignments: map(filter(grants, g => g.scope == 'topic' && g.?topic == t.name), g => {
    principalId: g.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionIdOrName: roleIds[g.access]
  })
}))

var subscriptionGrants = filter(grants, g => g.scope == 'subscription')
var undeclaredQueueGrants = filter(grants, g => g.scope == 'queue' && !contains(queueNames, g.?queue))
var undeclaredTopicGrants = filter(grants, g => g.scope == 'topic' && !contains(topicNames, g.?topic))
var otherGrants = concat(subscriptionGrants, undeclaredQueueGrants, undeclaredTopicGrants)

module namespace 'br/public:avm/res/service-bus/namespace:0.17.1' = {
  name: take('deploy-${namespaceName}', 64)
  params: {
    name: namespaceName
    tags: mandatoryTags
    // Standard takes no capacity; MDM dev's live SKU object is name only.
    skuObject: skuName == 'Premium' ? { name: 'Premium', capacity: capacity } : { name: skuName }
    zoneRedundant: zoneRedundant
    disableLocalAuth: true // not a param, see header comment
    authorizationRules: []
    minimumTlsVersion: '1.2'
    publicNetworkAccess: effectivePublicNetworkAccess
    // AVM's default categories (allLogs, AllMetrics), as MDM dev sends.
    diagnosticSettings: [
      {
        workspaceResourceId: logAnalyticsWorkspaceId
      }
    ]
    privateEndpoints: empty(privateEndpointSubnetId) ? [] : [
      {
        name: 'pe-${namespaceName}'
        service: 'namespace'
        subnetResourceId: privateEndpointSubnetId
        privateDnsZoneGroup: {
          privateDnsZoneGroupConfigs: [
            { privateDnsZoneResourceId: privateDnsZoneId }
          ]
        }
        tags: mandatoryTags
      }
    ]
    roleAssignments: namespaceRoleAssignments
    queues: avmQueues
    topics: avmTopics
  }
}

module entityGrants 'entities.bicep' = if (!empty(otherGrants)) {
  name: take('${namespaceName}-grants', 64)
  params: {
    namespaceName: namespace.outputs.name
    grants: otherGrants
  }
}

output namespaceId string = namespace.outputs.resourceId
output namespaceName string = namespace.outputs.name
@description('Fully qualified namespace host apps connect to with their managed identity, e.g. sb-mdm-dev-eastus2-001.servicebus.windows.net.')
output fullyQualifiedNamespace string = '${namespace.outputs.name}.servicebus.windows.net'
output queueNames string[] = queueNames
output topicNames string[] = topicNames

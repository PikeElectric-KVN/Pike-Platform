// pike-platform :: modules/service-bus/entities.bicep
// Queues, topics, subscriptions and data-plane grants against a namespace
// that already exists: the child-only entry point for plan decision G1
// (accepted 2026-11-05). A request's own unit adds its children to its
// domain tier's namespace by calling this module with
// scope: resourceGroup(<namespace's subscription>, <namespace's resource
// group>). main.bicep also calls it, for the grants AVM can't express
// (one subscription of a topic).
//
// Native resources, not AVM: AVM's service-bus/namespace module always
// deploys the namespace itself, with its own defaults (Premium, zone
// redundant, a SAS root key), so calling it to add one queue would rewrite
// the namespace. AVM has no published child-only module. To keep an entity
// identical whichever entry point declares it, unset settings take the
// defaults AVM 0.17.1 applies (pinned by service-bus.tests.ps1 against the
// AVM template main.bicep compiles), and role assignment names use AVM's
// formula, guid(entity ID, principal ID, role definition ID).
//
// Not yet checked (plan G1): whether a Deployment Stack detaches or deletes
// a child declared here when it's removed from the calling unit. Verify on
// a dev unit before the first use.

targetScope = 'resourceGroup'

import { queueType, topicType, topicSubscriptionsType, grantType, roleIds } from 'types.bicep'

@description('Name of the existing namespace, e.g. sb-mdm-dev-eastus2-001. Deploy this module into its resource group.')
param namespaceName string

@description('Queues to create.')
param queues queueType[] = []

@description('Topics to create, with their subscriptions.')
param topics topicType[] = []

@description('Subscriptions to add to topics that already exist.')
param topicSubscriptions topicSubscriptionsType[] = []

@description('Data-plane grants on the namespace or on its entities, existing or created here.')
param grants grantType[] = []

// What AVM service-bus/namespace 0.17.1 sends for a setting the caller
// leaves out: its child module's default, or for subscriptions the topic
// module's own override (P14D time to live, dead-lettering on filter
// errors). Premium-only settings (express entities, message size) are left
// out: AVM sends them only on Premium.
var queueDefaults = {
  lockDuration: 'PT1M'
  maxSizeInMegabytes: 1024
  requiresDuplicateDetection: false
  requiresSession: false
  defaultMessageTimeToLive: 'P14D'
  deadLetteringOnMessageExpiration: true
  enableBatchedOperations: true
  duplicateDetectionHistoryTimeWindow: 'PT10M'
  maxDeliveryCount: 10
  status: 'Active'
  enablePartitioning: false
  enableExpress: false
}

var topicDefaults = {
  maxSizeInMegabytes: 1024
  requiresDuplicateDetection: true
  defaultMessageTimeToLive: 'P14D'
  enableBatchedOperations: true
  duplicateDetectionHistoryTimeWindow: 'PT10M'
  supportOrdering: false
  status: 'Active'
  enablePartitioning: false
}

var subscriptionDefaults = {
  autoDeleteOnIdle: 'P10675198DT2H48M5.477S'
  deadLetteringOnFilterEvaluationExceptions: true
  deadLetteringOnMessageExpiration: false
  defaultMessageTimeToLive: 'P14D'
  duplicateDetectionHistoryTimeWindow: 'PT10M'
  enableBatchedOperations: true
  forwardDeadLetteredMessagesTo: ''
  isClientAffine: false
  lockDuration: 'PT1M'
  maxDeliveryCount: 10
  requiresSession: false
  status: 'Active'
}

// An entity's settings without its name and children: the caller's types
// hold only real property names, so what's left is the properties object.
func settingsOf(entity object, drop string[]) object =>
  toObject(filter(items(entity), i => !contains(drop, i.key)), i => i.key, i => i.value)

func roleDefinitionId(access string, ids object) string =>
  subscriptionResourceId('Microsoft.Authorization/roleDefinitions', ids[access])

// One row per subscription, from new topics and existing ones alike.
var subscriptionRows = concat(
  flatten(map(topics, t => map(t.?subscriptions ?? [], s => { topic: t.name, subscription: s }))),
  flatten(map(topicSubscriptions, ts => map(ts.subscriptions, s => { topic: ts.topic, subscription: s })))
)
var ruleRows = flatten(map(range(0, length(subscriptionRows)), i => map(subscriptionRows[i].subscription.?rules ?? [], r => {
  subscriptionIndex: i
  rule: r
})))

// Grants as plain objects, one list per scope. (Reading a union member's
// field with any() inside a resource name compiles to an ARM any(), which
// fails at deploy time.)
var namespaceGrants = filter(grants, g => g.scope == 'namespace')
var queueGrants = map(filter(grants, g => g.scope == 'queue'), g => {
  queue: g.?queue ?? ''
  principalId: g.principalId
  access: g.access
})
var topicGrants = map(filter(grants, g => g.scope == 'topic'), g => {
  topic: g.?topic ?? ''
  principalId: g.principalId
  access: g.access
})
var subscriptionGrants = map(filter(grants, g => g.scope == 'subscription'), g => {
  topic: g.?topic ?? ''
  subscription: g.?subscription ?? ''
  principalId: g.principalId
  access: g.access
})

resource namespace 'Microsoft.ServiceBus/namespaces@2024-01-01' existing = {
  name: namespaceName
}

resource queue 'Microsoft.ServiceBus/namespaces/queues@2024-01-01' = [for q in queues: {
  parent: namespace
  name: q.name
  properties: union(queueDefaults, settingsOf(q, ['name']))
}]

resource topic 'Microsoft.ServiceBus/namespaces/topics@2024-01-01' = [for t in topics: {
  parent: namespace
  name: t.name
  properties: union(topicDefaults, settingsOf(t, ['name', 'subscriptions']))
}]

resource subscriptionTopic 'Microsoft.ServiceBus/namespaces/topics@2024-01-01' existing = [for row in subscriptionRows: {
  parent: namespace
  name: row.topic
}]

resource subscription 'Microsoft.ServiceBus/namespaces/topics/subscriptions@2024-01-01' = [for (row, i) in subscriptionRows: {
  parent: subscriptionTopic[i]
  name: row.subscription.name
  properties: union(subscriptionDefaults, settingsOf(row.subscription, ['name', 'rules']))
  dependsOn: [
    topic
  ]
}]

resource rule 'Microsoft.ServiceBus/namespaces/topics/subscriptions/rules@2024-01-01' = [for row in ruleRows: {
  parent: subscription[row.subscriptionIndex]
  name: row.rule.name
  properties: {
    filterType: row.rule.filterType
    // AVM's SQL filter shape: compatibility level 20 unless stated.
    sqlFilter: row.rule.?sqlFilter == null ? null : {
      compatibilityLevel: 20
      sqlExpression: row.rule.sqlFilter!.sqlExpression
    }
    correlationFilter: row.rule.?correlationFilter
  }
}]

resource namespaceRoleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = [for g in namespaceGrants: {
  name: guid(namespace.id, g.principalId, roleDefinitionId(g.access, roleIds))
  scope: namespace
  properties: {
    principalId: g.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: roleDefinitionId(g.access, roleIds)
  }
}]

resource grantQueue 'Microsoft.ServiceBus/namespaces/queues@2024-01-01' existing = [for g in queueGrants: {
  parent: namespace
  name: g.queue
}]

resource queueRoleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = [for (g, i) in queueGrants: {
  name: guid(grantQueue[i].id, g.principalId, roleDefinitionId(g.access, roleIds))
  scope: grantQueue[i]
  properties: {
    principalId: g.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: roleDefinitionId(g.access, roleIds)
  }
  dependsOn: [
    queue
  ]
}]

resource grantTopic 'Microsoft.ServiceBus/namespaces/topics@2024-01-01' existing = [for g in topicGrants: {
  parent: namespace
  name: g.topic
}]

resource topicRoleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = [for (g, i) in topicGrants: {
  name: guid(grantTopic[i].id, g.principalId, roleDefinitionId(g.access, roleIds))
  scope: grantTopic[i]
  properties: {
    principalId: g.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: roleDefinitionId(g.access, roleIds)
  }
  dependsOn: [
    topic
  ]
}]

resource grantSubscriptionTopic 'Microsoft.ServiceBus/namespaces/topics@2024-01-01' existing = [for g in subscriptionGrants: {
  parent: namespace
  name: g.topic
}]

resource grantSubscription 'Microsoft.ServiceBus/namespaces/topics/subscriptions@2024-01-01' existing = [for (g, i) in subscriptionGrants: {
  parent: grantSubscriptionTopic[i]
  name: g.subscription
}]

resource subscriptionRoleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = [for (g, i) in subscriptionGrants: {
  name: guid(grantSubscription[i].id, g.principalId, roleDefinitionId(g.access, roleIds))
  scope: grantSubscription[i]
  properties: {
    principalId: g.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: roleDefinitionId(g.access, roleIds)
  }
  dependsOn: [
    subscription
  ]
}]

output queueNames string[] = map(queues, q => q.name)
output topicNames string[] = map(topics, t => t.name)
@description('Every subscription created here, as <topic>/<subscription>.')
output subscriptionNames string[] = map(subscriptionRows, r => '${r.topic}/${r.subscription.name}')

// pike-platform :: modules/service-bus types
// Shared by main.bicep (namespace and entities) and entities.bicep
// (entities and grants against an existing namespace), so an entity is
// requested the same way whichever entry point declares it.
//
// Entity settings are a subset of AVM's queueType/topicType/
// subscriptionType (service-bus/namespace 0.17.1), with the same names, so
// main.bicep passes them straight through. Anything left out (forwarding,
// auto-delete, client-affine subscriptions, Premium-only express entities,
// SAS authorization rules) is an escalation (docs/capability-intake.md).
// Queue profiles (standard, ordered, idempotent, long-running) are the
// messaging catalog's job (plan item A4): it turns a profile into these
// settings.

@export()
type queueType = {
  @description('Queue name.')
  @minLength(1)
  @maxLength(260)
  name: string

  @description('ISO 8601 peek-lock duration, at most PT5M. AVM default PT1M.')
  lockDuration: string?

  @description('Deliveries before a message is dead-lettered. AVM default 10.')
  maxDeliveryCount: int?

  @description('Dead-letter expired messages. AVM default true.')
  deadLetteringOnMessageExpiration: bool?

  @description('ISO 8601 message time to live. AVM default P14D.')
  defaultMessageTimeToLive: string?

  @description('Sessions (ordered delivery per session ID). Creation-only. AVM default false.')
  requiresSession: bool?

  @description('Duplicate detection. Creation-only. AVM default false.')
  requiresDuplicateDetection: bool?

  @description('ISO 8601 duplicate detection window. AVM default PT10M.')
  duplicateDetectionHistoryTimeWindow: string?

  @description('Queue size in MB. AVM default 1024.')
  maxSizeInMegabytes: int?

  @description('Partitioning. Creation-only. AVM default false.')
  enablePartitioning: bool?
}

@export()
type ruleType = {
  @description('Rule name. Name it $Default to replace the match-all rule Azure creates with every subscription; any other name is added beside it, and the subscription still receives everything.')
  name: string

  filterType: 'SqlFilter' | 'CorrelationFilter'

  @description('For SqlFilter, e.g. { sqlExpression: "eventType = \'employee.updated\'" }.')
  sqlFilter: {
    sqlExpression: string
  }?

  @description('For CorrelationFilter: system properties (label, correlationId, ...) and application properties to match exactly.')
  correlationFilter: object?
}

@export()
type subscriptionType = {
  @description('Subscription name, usually the consuming component.')
  @minLength(1)
  @maxLength(50)
  name: string

  @description('ISO 8601 peek-lock duration, at most PT5M. AVM default PT1M.')
  lockDuration: string?

  @description('Deliveries before a message is dead-lettered. AVM default 10.')
  maxDeliveryCount: int?

  @description('Dead-letter expired messages. AVM default false.')
  deadLetteringOnMessageExpiration: bool?

  @description('Dead-letter messages whose filter fails to evaluate. AVM default true.')
  deadLetteringOnFilterEvaluationExceptions: bool?

  @description('ISO 8601 message time to live. AVM default P14D.')
  defaultMessageTimeToLive: string?

  @description('Sessions. Creation-only. AVM default false.')
  requiresSession: bool?

  @description('Filter rules. None keeps Azure\'s match-all $Default rule.')
  rules: ruleType[]?
}

@export()
type topicType = {
  @description('Topic name, e.g. employee-changes.')
  @minLength(1)
  @maxLength(260)
  name: string

  @description('ISO 8601 message time to live. AVM default P14D.')
  defaultMessageTimeToLive: string?

  @description('Duplicate detection. Creation-only. AVM default true for topics.')
  requiresDuplicateDetection: bool?

  @description('ISO 8601 duplicate detection window. AVM default PT10M.')
  duplicateDetectionHistoryTimeWindow: string?

  @description('Topic size in MB. AVM default 1024.')
  maxSizeInMegabytes: int?

  @description('Partitioning. Creation-only. AVM default false.')
  enablePartitioning: bool?

  @description('Preserve send order. AVM default false.')
  supportOrdering: bool?

  subscriptions: subscriptionType[]?
}

@export()
@description('Subscriptions to add to a topic declared elsewhere (another unit of the same domain, plan G1).')
type topicSubscriptionsType = {
  @description('Name of the existing topic.')
  topic: string

  subscriptions: subscriptionType[]
}

// Data-plane grants. send: Azure Service Bus Data Sender. receive: Azure
// Service Bus Data Receiver. Always to a managed identity
// (principalType ServicePrincipal), at the narrowest scope named:
// namespace, queue, topic, or one subscription of a topic.
@export()
@discriminator('scope')
type grantType = namespaceGrantType | queueGrantType | topicGrantType | subscriptionGrantType

type namespaceGrantType = {
  @description('The whole namespace: every queue and topic in it. Prefer an entity scope.')
  scope: 'namespace'

  @description('Object ID of the managed identity.')
  principalId: string

  access: 'send' | 'receive'
}

type queueGrantType = {
  scope: 'queue'

  @description('Queue name.')
  queue: string

  @description('Object ID of the managed identity.')
  principalId: string

  access: 'send' | 'receive'
}

type topicGrantType = {
  @description('The topic. receive here means every subscription of it.')
  scope: 'topic'

  @description('Topic name.')
  topic: string

  @description('Object ID of the managed identity.')
  principalId: string

  access: 'send' | 'receive'
}

type subscriptionGrantType = {
  @description('One subscription of a topic. Receivers only: Azure has no send on a subscription.')
  scope: 'subscription'

  @description('Topic name.')
  topic: string

  @description('Subscription name.')
  subscription: string

  @description('Object ID of the managed identity.')
  principalId: string

  access: 'receive'
}

// One component's grant as a workload request states it (plan A4): the
// grantType scopes without principalId, which modules/app-platform-stack
// fills in with the component's own identity.
@export()
@discriminator('scope')
type componentGrantType = componentQueueGrantType | componentTopicGrantType | componentSubscriptionGrantType

type componentQueueGrantType = {
  scope: 'queue'
  queue: string
  access: 'send' | 'receive'
}

type componentTopicGrantType = {
  scope: 'topic'
  topic: string
  access: 'send' | 'receive'
}

type componentSubscriptionGrantType = {
  scope: 'subscription'
  topic: string
  subscription: string
  access: 'receive'
}

// Built-in role definition IDs.
@export()
var roleIds = {
  send: '69a216fc-b8fb-44d8-bc22-1f3c2cd27a39' // Azure Service Bus Data Sender
  receive: '4f6d3b9b-027b-4f4c-9142-0e5a2a2247e0' // Azure Service Bus Data Receiver
}

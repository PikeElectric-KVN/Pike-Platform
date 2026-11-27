// pike-platform :: modules/event-grid-system-topic
// One Event Grid system topic on a source resource (plan C3,
// Container-Apps-Implementation-Strategy.md §3.4), with subscriptions that
// deliver to Service Bus queues and dead-letter to a blob container, both
// as the topic's own identity: no keys, no connection strings, no webhook
// into an app.
//
// - The topic wraps AVM event-grid/system-topic with a system-assigned
//   identity. One topic per source resource (one per SFTP account, later a
//   Key Vault); subscriptions are per consumer.
// - The identity gets Azure Service Bus Data Sender on each subscription's
//   queue only (modules/service-bus/entities.bicep, in the namespace's
//   resource group) and Storage Blob Data Contributor on the dead-letter
//   container only (modules/storage-account/containers.bicep). The
//   subscriptions are created after those grants, so identity delivery
//   works from the first event.
// - Delivery failures go to the tier's workspace (diagnostics); alert on
//   DeadLetteredCount and DeliveryAttemptFailCount where the topic is used.
//
// Not in a request section yet: the strategy's first source is SFTP (C4,
// gated on Security's D-SFTP). Until then a cloud-team unit calls this
// directly. With Service Bus Premium and public access off, the namespace
// must allow trusted Microsoft services for delivery (strategy: verify);
// Standard (every Pike namespace today) needs nothing.

targetScope = 'resourceGroup'

@description('Topic name, e.g. egst-<source>-<tier>.')
@minLength(3)
@maxLength(128)
param name string

param location string = resourceGroup().location

@description('Resource ID of the source resource the topic listens to.')
param sourceResourceId string

@description('Event Grid topic type of the source, e.g. Microsoft.Storage.StorageAccounts or Microsoft.KeyVault.vaults.')
param topicType string

@description('Service Bus namespace the subscriptions deliver to: its name, resource group and subscription.')
param serviceBus {
  namespaceName: string
  resourceGroupName: string
  subscriptionId: string
}

@description('Blob container for events that can\'t be delivered, in a storage account the topic\'s identity is granted on.')
param deadLetter {
  storageAccountId: string
  container: string
}

@description('Subscriptions, one per consumer queue.')
param subscriptions subscriptionType[]

@description('Resource ID of the Log Analytics workspace for delivery-failure diagnostics.')
param logAnalyticsWorkspaceId string

param tags object

type subscriptionType = {
  @description('Subscription name, e.g. the consuming component.')
  @minLength(3)
  @maxLength(64)
  name: string

  @description('Queue in serviceBus.namespaceName that receives the events.')
  queue: string

  @description('Event types to deliver, e.g. Microsoft.Storage.BlobCreated.')
  @minLength(1)
  includedEventTypes: string[]

  @description('Optional subject prefix filter, e.g. /blobServices/default/containers/inbound/.')
  subjectBeginsWith: string?

  @description('Optional subject suffix filter, e.g. .csv.')
  subjectEndsWith: string?

  @description('Delivery attempts before dead-lettering. Default 10.')
  @minValue(1)
  @maxValue(30)
  maxDeliveryAttempts: int?

  @description('Minutes an event is retried before dead-lettering. Default 1440 (one day).')
  @minValue(1)
  @maxValue(1440)
  eventTimeToLiveMinutes: int?
}

var deadLetterAccount = split(deadLetter.storageAccountId, '/')

module topic 'br/public:avm/res/event-grid/system-topic:0.7.0' = {
  name: take('deploy-${name}', 64)
  params: {
    name: name
    location: location
    source: sourceResourceId
    topicType: topicType
    managedIdentities: {
      systemAssigned: true
    }
    diagnosticSettings: [
      { workspaceResourceId: logAnalyticsWorkspaceId }
    ]
    tags: tags
  }
}

// Data Sender on each subscription's queue only, nothing namespace-wide.
module queueGrants '../service-bus/entities.bicep' = {
  name: take('deploy-${name}-queue-grants', 64)
  scope: resourceGroup(serviceBus.subscriptionId, serviceBus.resourceGroupName)
  params: {
    namespaceName: serviceBus.namespaceName
    grants: [for s in union(map(subscriptions, s => s.queue), []): {
      scope: 'queue'
      queue: s
      principalId: topic.outputs.systemAssignedMIPrincipalId!
      access: 'send'
    }]
  }
}

// Write on the dead-letter container only; creates it if it's missing.
module deadLetterGrant '../storage-account/containers.bicep' = {
  name: take('deploy-${name}-dead-letter', 64)
  scope: resourceGroup(deadLetterAccount[2], deadLetterAccount[4])
  params: {
    accountName: last(deadLetterAccount)
    containers: [deadLetter.container]
    grants: [
      {
        container: deadLetter.container
        access: 'readwrite'
        principalId: topic.outputs.systemAssignedMIPrincipalId!
      }
    ]
  }
}

resource systemTopic 'Microsoft.EventGrid/systemTopics@2025-02-15' existing = {
  name: name
}

resource eventSubscriptions 'Microsoft.EventGrid/systemTopics/eventSubscriptions@2025-02-15' = [for s in subscriptions: {
  parent: systemTopic
  name: s.name
  dependsOn: [topic, queueGrants, deadLetterGrant]
  properties: {
    eventDeliverySchema: 'EventGridSchema'
    deliveryWithResourceIdentity: {
      identity: {
        type: 'SystemAssigned'
      }
      destination: {
        endpointType: 'ServiceBusQueue'
        properties: {
          resourceId: resourceId(serviceBus.subscriptionId, serviceBus.resourceGroupName, 'Microsoft.ServiceBus/namespaces/queues', serviceBus.namespaceName, s.queue)
        }
      }
    }
    filter: {
      includedEventTypes: s.includedEventTypes
      subjectBeginsWith: s.?subjectBeginsWith ?? ''
      subjectEndsWith: s.?subjectEndsWith ?? ''
    }
    retryPolicy: {
      maxDeliveryAttempts: s.?maxDeliveryAttempts ?? 10
      eventTimeToLiveInMinutes: s.?eventTimeToLiveMinutes ?? 1440
    }
    deadLetterWithResourceIdentity: {
      identity: {
        type: 'SystemAssigned'
      }
      deadLetterDestination: {
        endpointType: 'StorageBlob'
        properties: {
          resourceId: deadLetter.storageAccountId
          blobContainerName: deadLetter.container
        }
      }
    }
  }
}]

output topicId string = topic.outputs.resourceId
output principalId string = topic.outputs.systemAssignedMIPrincipalId!
output subscriptionNames string[] = [for s in subscriptions: s.name]

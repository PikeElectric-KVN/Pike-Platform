// PSRule validation fixture — not a real environment deployment config.
// A request's own unit adding children to its domain tier's namespace
// (plan G1): a queue, a subscription on an existing topic, and grants.
using 'entities.bicep'

param namespaceName = 'sb-psrtest-dev-eastus2-001'
param queues = [
  { name: 'invoices', requiresDuplicateDetection: true, duplicateDetectionHistoryTimeWindow: 'PT10M' }
]
param topicSubscriptions = [
  {
    topic: 'employee-changes'
    subscriptions: [
      {
        name: 'payroll'
        rules: [
          { name: '$Default', filterType: 'CorrelationFilter', correlationFilter: { properties: { eventType: 'employee.updated' } } }
        ]
      }
    ]
  }
]
param grants = [
  { scope: 'queue', queue: 'invoices', principalId: '11111111-1111-1111-1111-111111111111', access: 'receive' }
  { scope: 'subscription', topic: 'employee-changes', subscription: 'payroll', principalId: '11111111-1111-1111-1111-111111111111', access: 'receive' }
]

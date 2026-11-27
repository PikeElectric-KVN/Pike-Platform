// PSRule validation fixture — not a real environment deployment config.
// Standard SKU, shaped like MDM dev's namespace (one topic, one
// subscription, topic-scoped grants) plus a queue and every grant scope.
using 'main.bicep'

param workloadName = 'psrtest'
param environment = 'dev'
param logAnalyticsWorkspaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.OperationalInsights/workspaces/law-psrule-test'
param queues = [
  { name: 'orders', lockDuration: 'PT5M', maxDeliveryCount: 5 }
]
param topics = [
  {
    name: 'employee-changes'
    subscriptions: [
      { name: 'concur-connector', maxDeliveryCount: 10, deadLetteringOnMessageExpiration: true }
      {
        name: 'audit'
        rules: [
          { name: '$Default', filterType: 'SqlFilter', sqlFilter: { sqlExpression: 'eventType = \'employee.updated\'' } }
        ]
      }
    ]
  }
]
param grants = [
  { scope: 'topic', topic: 'employee-changes', principalId: '11111111-1111-1111-1111-111111111111', access: 'send' }
  { scope: 'topic', topic: 'employee-changes', principalId: '22222222-2222-2222-2222-222222222222', access: 'receive' }
  { scope: 'subscription', topic: 'employee-changes', subscription: 'audit', principalId: '33333333-3333-3333-3333-333333333333', access: 'receive' }
  { scope: 'queue', queue: 'orders', principalId: '44444444-4444-4444-4444-444444444444', access: 'send' }
  { scope: 'namespace', principalId: '55555555-5555-5555-5555-555555555555', access: 'receive' }
]
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'

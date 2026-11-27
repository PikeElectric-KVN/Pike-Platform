// PSRule validation fixture — not a real environment deployment config.
// Synthetic values only; no real subscription, account, or namespace referenced.
using 'main.bicep'

param name = 'egst-psrtest-sftp-dev'
param sourceResourceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.Storage/storageAccounts/stpsrtestsftpdev'
param topicType = 'Microsoft.Storage.StorageAccounts'
param serviceBus = {
  namespaceName: 'sb-psrtest-dev-eastus2-001'
  resourceGroupName: 'rg-psrule-shared'
  subscriptionId: '00000000-0000-0000-0000-000000000000'
}
param deadLetter = {
  storageAccountId: '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-shared/providers/Microsoft.Storage/storageAccounts/stpsrtestdev'
  container: 'event-dead-letters'
}
param subscriptions = [
  {
    name: 'psrtest-inbound'
    queue: 'psrtest-inbound-files'
    includedEventTypes: ['Microsoft.Storage.BlobCreated']
    subjectBeginsWith: '/blobServices/default/containers/inbound/'
  }
  {
    name: 'psrtest-reports'
    queue: 'psrtest-inbound-files'
    includedEventTypes: ['Microsoft.Storage.BlobCreated']
    subjectEndsWith: '.csv'
    maxDeliveryAttempts: 5
  }
]
param logAnalyticsWorkspaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.OperationalInsights/workspaces/law-psrule-test'
param tags = {
  CostCenter: 'CC-0000'
  Environment: 'dev'
  Owner: 'platform-team'
  Application: 'psrule-test'
  ManagedBy: 'pike-platform'
}

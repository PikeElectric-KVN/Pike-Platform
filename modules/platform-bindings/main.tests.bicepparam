// PSRule validation fixture — not a real environment deployment config.
using 'main.bicep'

param keyVaultName = 'kv-psrtest-dev-abc123'
param component = 'psrtest-worker'
param tier = 'dev'
param identityClientId = '00000000-0000-0000-0000-000000000001'
param serviceBusNamespace = 'sb-psrtest-dev-eastus2-001.servicebus.windows.net'
param serviceBusEntities = [
  { topic: 'psrtest-events', subscription: 'psrtest-worker', access: 'receive' }
  { queue: 'psrtest-out', access: 'send' }
]
param appInsightsConnectionString = 'InstrumentationKey=00000000-0000-0000-0000-000000000002;IngestionEndpoint=https://eastus2-0.in.applicationinsights.azure.com/'

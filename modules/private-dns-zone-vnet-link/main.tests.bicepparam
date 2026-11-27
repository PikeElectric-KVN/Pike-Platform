// PSRule validation fixture — not a real environment deployment config.
using 'main.bicep'

param zoneName = 'privatelink.postgres.database.azure.com'
param linkName = 'link-vnet-psrtest'
param virtualNetworkId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-psrule-test/providers/Microsoft.Network/virtualNetworks/vnet-psrtest'
param environment = 'dev'
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'

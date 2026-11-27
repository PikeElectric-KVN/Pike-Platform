using 'main.bicep'

param deployPrincipalId = '00000000-0000-0000-0000-000000000001'
param planPrincipalId = '00000000-0000-0000-0000-000000000002'
param grantorRoleGuid = '00000000-0000-0000-0000-000000000003'
param whatIfOperatorRoleGuid = '00000000-0000-0000-0000-000000000004'
param networkJoinerRoleGuid = '00000000-0000-0000-0000-000000000005'
param deploymentRecordsRoleGuid = '00000000-0000-0000-0000-000000000006'
param blobContainersRoleGuid = '00000000-0000-0000-0000-000000000007'
param appResourceGroupName = 'rg-demo-dev'
param appGrantableRoleIds = [
  '4633458b-17de-408a-b874-0445c86b69e6'
]
param sharedResourceGroups = [
  {
    name: 'rg-demo-shared'
    grantableRoleIds: [
      '8311e382-0749-4cb8-b61a-304f252e45ec'
    ]
    vnetName: 'vnet-demo-dev-eastus2-001'
  }
  {
    name: 'rg-demo-env-dev'
    grantableRoleIds: [
      '358470bc-b998-42bd-ab17-a7e34c199c0f'
    ]
    plan: false
    assignmentNames: {
      grantor: '11111111-2222-3333-4444-555555555555'
    }
  }
]
param privateDnsZoneIds = [
  '/subscriptions/11111111-1111-1111-1111-111111111111/resourceGroups/rg-dns/providers/Microsoft.Network/privateDnsZones/privatelink.postgres.database.azure.com'
]
param serviceBusNamespaces = [
  {
    resourceGroupName: 'rg-demo-env-dev'
    namespaceName: 'sb-demo-dev-eastus2-001'
  }
]
param storageAccounts = [
  {
    resourceGroupName: 'rg-demo-env-dev'
    accountName: 'stdemodeveastus2001'
  }
]
param developerGroupPrincipalId = '00000000-0000-0000-0000-000000000008'
param developerWorkspaceId = '/subscriptions/11111111-1111-1111-1111-111111111111/resourceGroups/rg-demo-env-dev/providers/Microsoft.OperationalInsights/workspaces/log-demo-dev-eastus2-001'

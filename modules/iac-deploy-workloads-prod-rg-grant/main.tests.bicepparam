using 'main.bicep'

param deployPrincipalId = '00000000-0000-0000-0000-000000000001'
param planPrincipalId = '00000000-0000-0000-0000-000000000002'
param grantorRoleGuid = '00000000-0000-0000-0000-000000000003'
param whatIfOperatorRoleGuid = '00000000-0000-0000-0000-000000000004'
param environmentStorageRoleGuid = '00000000-0000-0000-0000-000000000005'
param appResourceGroupName = 'rg-demo-prod'
param createAppResourceGroup = true
param appResourceGroupLocation = 'eastus2'
param appResourceGroupTags = {
  CostCenter: 'CC-DEMO'
  Environment: 'prod'
  Owner: 'demo-team'
  Application: 'Demo'
  ManagedBy: 'pike-platform'
}
param appGrantableRoleIds = [
  '4633458b-17de-408a-b874-0445c86b69e6'
]
param sharedResourceGroups = [
  {
    name: 'rg-demo-shared-prod'
    grantableRoleIds: [
      '8311e382-0749-4cb8-b61a-304f252e45ec'
    ]
  }
  {
    name: 'rg-demo-prod-env'
    grantableRoleIds: [
      '358470bc-b998-42bd-ab17-a7e34c199c0f'
    ]
    managedEnvironmentName: 'cae-demo-prod'
    plan: false
  }
]

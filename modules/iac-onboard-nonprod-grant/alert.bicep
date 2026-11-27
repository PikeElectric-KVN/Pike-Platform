// pike-platform :: modules/iac-onboard-nonprod-grant/alert.bicep
// Activity Log alert: every role assignment id-iac-onboard-nonprod writes in
// the subscription notifies the action group, so a reviewer sees each one
// (the residual-risk mitigation in main.bicep's header). Called by main.bicep.

targetScope = 'resourceGroup'

param subscriptionId string

@description('The onboarding identity\'s principal ID, which the Activity Log records as the caller of its operations.')
param callerPrincipalId string

param actionGroupId string
param tags object

resource alert 'Microsoft.Insights/activityLogAlerts@2020-10-01' = {
  name: 'alert-iac-onboard-nonprod-role-assignments'
  location: 'global'
  tags: tags
  properties: {
    enabled: true
    description: 'id-iac-onboard-nonprod wrote a role assignment. Expected only from deploy-units\' onboard job applying an approved rendered grant instance; check the assignment against modules/iac-deploy-workloads-nonprod-rg-grant/instances/.'
    scopes: [
      '/subscriptions/${subscriptionId}'
    ]
    condition: {
      allOf: [
        { field: 'category', equals: 'Administrative' }
        { field: 'operationName', equals: 'Microsoft.Authorization/roleAssignments/write' }
        { field: 'caller', equals: callerPrincipalId }
      ]
    }
    actions: {
      actionGroups: [
        { actionGroupId: actionGroupId }
      ]
    }
  }
}

// workloads/offshore-avd/prod/azureapp-auto-alerts-25a7fb-rwitteman_adm_pike_com/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'azureapp-auto-alerts-25a7fb-rwitteman_adm_pike_com' (f504c438-d687-4ff1-9477-20f902726e3a), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource azureapp_auto 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'azureapp-auto'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: [
      {
        emailAddress: 'rwitteman-adm@pike.com'
        name: 'Service Health Issues for Azure application'
      }
    ]
    azureFunctionReceivers: []
    emailReceivers: []
    enabled: true
    eventHubReceivers: []
    groupShortName: 'azureapp'
    itsmReceivers: []
    logicAppReceivers: []
    smsReceivers: []
    voiceReceivers: []
    webhookReceivers: []
  }
}

resource Service_Health_issue_in_Offshore_AVD 'Microsoft.Insights/activityLogAlerts@2026-01-01' = {
  location: 'global'
  name: 'Service Health issue in \'Offshore AVD\''
  properties: {
    actions: {
      actionGroups: [
        {
          actionGroupId: azureapp_auto.id
        }
      ]
    }
    condition: {
      allOf: [
        {
          equals: 'ServiceHealth'
          field: 'category'
        }
        {
          anyOf: [
            {
              equals: 'Incident'
              field: 'properties.incidentType'
            }
          ]
        }
      ]
    }
    description: 'Service Health issue alert for rwitteman-adm@pike.com\n[AzureApp]-[25a7fb]'
    enabled: true
    scopes: [
      '/subscriptions/f504c438-d687-4ff1-9477-20f902726e3a'
    ]
  }
}

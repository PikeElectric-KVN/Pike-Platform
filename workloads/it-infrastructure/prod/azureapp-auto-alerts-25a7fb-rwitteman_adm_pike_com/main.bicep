// workloads/it-infrastructure/prod/azureapp-auto-alerts-25a7fb-rwitteman_adm_pike_com/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'azureapp-auto-alerts-25a7fb-rwitteman_adm_pike_com' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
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
        name: 'Service Health Issues for Azure application_-AzureAppAction-'
      }
    ]
    azureFunctionReceivers: []
    emailReceivers: [
      {
        emailAddress: 'rwitteman@pike.com'
        name: 'Service Health Issues for Azure application_-EmailAction-'
        useCommonAlertSchema: false
      }
    ]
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

resource Service_Health_issue_in_IT_Infrastructure 'microsoft.insights/activitylogalerts@2026-01-01' = {
  location: 'global'
  name: 'Service Health issue in \'IT Infrastructure\''
  properties: {
    actions: {
      actionGroups: [
        {
          actionGroupId: azureapp_auto.id
          webhookProperties: {}
        }
      ]
    }
    condition: {
      allOf: [
        {
          equals: 'ServiceHealth'
          field: 'category'
        }
      ]
    }
    description: 'Service Health issue alert for rwitteman-adm@pike.com\n[AzureApp]-[25a7fb]'
    enabled: true
    scopes: [
      '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f'
    ]
  }
}

// workloads/it-infrastructure/prod/rg-avdgroupsautomation/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-avdgroupsautomation' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource microsoftforms 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'microsoftforms'
  properties: {
    api: {
      description: 'Microsoft Forms is a new part of Office 365 Education that allows teachers and students to quickly and easily create custom quizzes, surveys, questionnaires, registrations and more.'
      displayName: 'Microsoft Forms'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/microsoftforms/icon.png'
      id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/providers/Microsoft.Web/locations/eastus/managedApis/microsoftforms'
      name: 'microsoftforms'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-09-18T05:53:29.2822833Z'
    createdTime: '2025-07-16T13:28:14.5313898Z'
    customParameterValues: {}
    displayName: 'rwitteman@pike.com'
    nonSecretParameterValues: {}
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: [
      {
        method: 'get'
        requestUri: 'https://management.azure.com:443/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-avdgroupsautomation/providers/Microsoft.Web/connections/microsoftforms/extensions/proxy/formapi/api/forms?api-version=2016-06-01'
      }
    ]
  }
}

resource la_avdgroups 'Microsoft.Logic/workflows@2017-07-01' = {
  location: 'eastus'
  name: 'la-avdgroups'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Get_response_details: {
          inputs: {
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'microsoftforms\'][\'connectionId\']'
              }
            }
            method: 'get'
            path: '/formapi/api/forms(\'@{encodeURIComponent(\'T-S8n0zWfk-74BlHnDYni4W-51VczhpAmq1DM7aw3e5UN1A1UENDQlhPNTlHNFU0TEdSWTVHRVJJUi4u\')}\')/responses'
            queries: {
              response_id: '@triggerBody()?[\'resourceData\']?[\'responseId\']'
            }
          }
          runAfter: {
            Initialize_AVD_Group_IDs: [
              'Succeeded'
            ]
          }
          type: 'ApiConnection'
        }
        Initialize_AVD_Group_IDs: {
          inputs: {
            variables: [
              {
                name: 'hexEusGroupId'
                type: 'string'
                value: '7d9c27af-f814-4db1-b9db-ac7f5aabc3e5'
              }
              {
                name: 'hexCinGroupId'
                type: 'string'
                value: 'e1492f94-93f1-4ebe-b2b0-44df629d8f5c'
              }
            ]
          }
          runAfter: {}
          type: 'InitializeVariable'
        }
        Initialize_variables: {
          inputs: {
            variables: [
              {
                name: 'vendorName'
                type: 'string'
                value: '@{split(body(\'Get_response_details\')?[\'responder\'],\'-\')}'
              }
            ]
          }
          runAfter: {
            Get_response_details: [
              'Succeeded'
            ]
          }
          type: 'InitializeVariable'
        }
      }
      contentVersion: '1.0.0.0'
      outputs: {}
      parameters: {
        '$connections': {
          defaultValue: {}
          type: 'Object'
        }
      }
      triggers: {
        When_a_new_response_is_submitted: {
          inputs: {
            body: {
              eventType: 'responseAdded'
              notificationUrl: '@listCallbackUrl()'
              source: 'ms-connector'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'microsoftforms\'][\'connectionId\']'
              }
            }
            path: '/formapi/api/forms/@{encodeURIComponent(\'T-S8n0zWfk-74BlHnDYni4W-51VczhpAmq1DM7aw3e5UN1A1UENDQlhPNTlHNFU0TEdSWTVHRVJJUi4u\')}/webhooks'
          }
          splitOn: '@triggerBody()?[\'value\']'
          type: 'ApiConnectionWebhook'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          microsoftforms: {
            connectionId: microsoftforms.id
            connectionName: 'microsoftforms'
            id: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/providers/Microsoft.Web/locations/eastus/managedApis/microsoftforms'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

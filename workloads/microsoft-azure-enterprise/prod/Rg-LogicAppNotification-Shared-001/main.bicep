// workloads/microsoft-azure-enterprise/prod/Rg-LogicAppNotification-Shared-001/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Rg-LogicAppNotification-Shared-001' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (1 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  secret: secrets never belong in code; values are managed outside Git

resource keyvault_logicapp_demo 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'keyvault-logicapp-demo'
  properties: {
    accessPolicies: [
      {
        objectId: '9120a0fc-dfb9-4751-b3b7-a61969cc5ee3'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
    ]
    enablePurgeProtection: true
    enableRbacAuthorization: false
    enableSoftDelete: true
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: true
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://keyvault-logicapp-demo.vault.azure.net/'
  }
  tags: {
    displayName: 'DemoVault'
  }
}

resource keyvault 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'keyvault'
  properties: {
    api: {
      description: 'Azure Key Vault is a service to securely store and access secrets.'
      displayName: 'Azure Key Vault'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/keyvault/icon.png'
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Web/locations/eastus/managedApis/keyvault'
      name: 'keyvault'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2022-05-11T14:10:29.0142538Z'
    createdTime: '2022-04-05T17:26:27.15695Z'
    customParameterValues: {}
    displayName: 'KPatel-adm@pike.com'
    nonSecretParameterValues: {
      'token:TenantId': '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      'token:grantType': 'code'
      vaultName: 'AVSecurity'
    }
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: []
  }
}

resource keyvault_1 'Microsoft.Web/connections@2016-06-01' = {
  kind: 'V1'
  location: 'eastus'
  name: 'keyvault-1'
  properties: {
    api: {
      description: 'Azure Key Vault is a service to securely store and access secrets.'
      displayName: 'Azure Key Vault'
      iconUri: 'https://static.powerapps.com/resource/ppcr/releases/v1.0.1819/1.0.1819.4795/keyvault/icon.png'
      id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Web/locations/eastus/managedApis/keyvault'
      name: 'keyvault'
      type: 'Microsoft.Web/locations/managedApis'
    }
    changedTime: '2026-10-05T18:09:44.661868Z'
    createdTime: '2022-04-05T18:08:47.0839256Z'
    customParameterValues: {}
    displayName: 'KPatel-adm@pike.com'
    nonSecretParameterValues: {
      'token:TenantId': '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      'token:grantType': 'code'
      vaultName: 'keyvault-logicapp-demo'
    }
    statuses: [
      {
        error: {}
        status: 'Error'
        target: 'token'
      }
    ]
    testLinks: []
  }
}

resource AppRegistrationClientSecretNotification 'Microsoft.Logic/workflows@2017-07-01' = {
  location: 'eastus'
  name: 'AppRegistrationClientSecretNotification'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Get_secret: {
          inputs: {
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'keyvault_1\'][\'connectionId\']'
              }
            }
            method: 'get'
            path: '/secrets/@{encodeURIComponent(\'passwordCredentials\')}/value'
          }
          runAfter: {}
          type: 'ApiConnection'
        }
        HTTP: {
          inputs: {
            authentication: {
              audience: 'https://graph.microsoft.com'
              clientId: '@body(\'Get_secret\')?[\'value\']'
              secret: '@body(\'Get_secret\')?[\'value\']'
              tenant: '@body(\'Get_secret\')?[\'value\']'
              type: 'ActiveDirectoryOAuth'
            }
            method: 'GET'
            uri: 'https://graph.microsoft.com/v1.0/applications?$select=id,appId,displayName,passwordCredentials'
          }
          runAfter: {
            Initialize_variable: [
              'Succeeded'
            ]
          }
          type: 'Http'
        }
        Initialize_variable: {
          inputs: {
            variables: [
              {
                name: 'passwordCredentials'
                type: 'array'
              }
            ]
          }
          runAfter: {
            Get_secret: [
              'Succeeded'
            ]
          }
          type: 'InitializeVariable'
        }
        Parse_JSON: {
          inputs: {
            content: '@body(\'HTTP\')'
            schema: {}
          }
          runAfter: {
            HTTP: [
              'Succeeded'
            ]
          }
          type: 'ParseJson'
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
        Recurrence: {
          evaluatedRecurrence: {
            frequency: 'Week'
            interval: 1
            schedule: {
              weekDays: [
                'Monday'
              ]
            }
          }
          recurrence: {
            frequency: 'Week'
            interval: 1
            schedule: {
              weekDays: [
                'Monday'
              ]
            }
          }
          type: 'Recurrence'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          keyvault_1: {
            connectionId: keyvault_1.id
            connectionName: 'keyvault-1'
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Web/locations/eastus/managedApis/keyvault'
          }
        }
      }
    }
    state: 'Enabled'
  }
  tags: {
    displayName: ' Client_Secret_Expirations'
  }
}

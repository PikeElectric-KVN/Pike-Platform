// workloads/microsoft-azure-enterprise/prod/PikeTeamBusiness/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'PikeTeamBusiness' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (5); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   5  Microsoft.Storage/storageAccounts/blobServices/containers properties.immutableStorageWithVersioning
//
// Curated out of the export (29 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   25  automation-builtin-package: a module Azure ships with a runtime environment (PowerShell-5.1 and friends arrive with Azure, Azure.Storage, AuditPolicyDsc and ~50 more). The export writes them with an empty contentLink, which carries no configuration and can never match live -- and deploying an empty contentLink is worse than useless, because it describes a module with no content. A module somebody uploaded has a real contentLink uri and is kept, which is what this condition turns on
//   4  storage-service-default: this service child carries no configuration (empty CORS only), while live also returns logging and metrics defaults the export omits

resource failure_anomalies_piketeambusiness 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - piketeambusiness'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/pike-applicationinsights/providers/microsoft.insights/actiongroups/migration_ag1'
        '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/pike-applicationinsights/providers/microsoft.insights/actiongroups/migration_ag2'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourcegroups/piketeambusiness/providers/microsoft.insights/components/piketeambusiness'
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeTeamBusiness/providers/microsoft.insights/components/piketeambusiness': 'Resource'
  }
}

resource TeamBusinessRunAs 'Microsoft.Automation/automationAccounts@2024-10-23' = {
  location: 'eastus2'
  name: 'TeamBusinessRunAs'
  properties: {
    encryption: {
      identity: {}
      keySource: 'Microsoft.Automation'
    }
    sku: {
      name: 'Basic'
    }
  }
}

resource SendEmailTeamBusiness 'Microsoft.Logic/workflows@2017-07-01' = {
  location: 'eastus2'
  name: 'SendEmailTeamBusiness'
  properties: {
    definition: {
      '$schema': 'https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#'
      actions: {
        Send_an_email: {
          inputs: {
            body: {
              Body: '@triggerBody()?[\'message\']'
              Subject: '@triggerBody()?[\'Subject\']'
              To: '@triggerBody()?[\'receiver\']'
            }
            host: {
              connection: {
                name: '@parameters(\'$connections\')[\'office365\'][\'connectionId\']'
              }
            }
            method: 'post'
            path: '/Mail'
          }
          runAfter: {}
          type: 'ApiConnection'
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
        manual: {
          inputs: {
            schema: {
              properties: {
                Subject: {
                  type: 'string'
                }
                dataFactoryName: {
                  type: 'string'
                }
                message: {
                  type: 'string'
                }
                receiver: {
                  type: 'string'
                }
              }
              type: 'object'
            }
          }
          kind: 'Http'
          type: 'Request'
        }
      }
    }
    parameters: {
      '$connections': {
        value: {
          office365: {
            connectionId: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/PikeTeamBusiness/providers/Microsoft.Web/connections/office365'
            connectionName: 'office365'
            id: '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/providers/Microsoft.Web/locations/eastus2/managedApis/office365'
          }
        }
      }
    }
    state: 'Enabled'
  }
}

resource piketeamzonarabsbus 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus'
  name: 'piketeamzonarabsbus'
  properties: {
    allowBlobPublicAccess: true
    encryption: {
      keySource: 'Microsoft.Storage'
      services: {
        blob: {
          enabled: true
          keyType: 'Account'
        }
        file: {
          enabled: true
          keyType: 'Account'
        }
      }
    }
    minimumTlsVersion: 'TLS1_0'
    networkAcls: {
      bypass: 'None'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: true
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource teambussql 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  kind: 'Storage'
  location: 'eastus2'
  name: 'teambussql'
  properties: {
    allowBlobPublicAccess: true
    encryption: {
      keySource: 'Microsoft.Storage'
      services: {
        blob: {
          enabled: true
          keyType: 'Account'
        }
        file: {
          enabled: true
          keyType: 'Account'
        }
      }
    }
    minimumTlsVersion: 'TLS1_0'
    networkAcls: {
      bypass: 'None'
      defaultAction: 'Allow'
      ipRules: []
      ipv6Rules: []
      virtualNetworkRules: []
    }
    supportsHttpsTrafficOnly: false
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource TeamBusinessRunAs_AzureClassicRunAsCertificate 'Microsoft.Automation/automationAccounts/certificates@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'AzureClassicRunAsCertificate'
  properties: {
    base64Value: null
    description: 'This certificate is used to authenticate with Azure so that you can manage Azure classic resources from runbooks. For details on this certificate, or to manage it, go to this account’s Settings.  For example usage, see the tutorial runbook in this account.'
    isExportable: false
    thumbprint: '290322C99982F7A8109A36F740F2EDD04AD069A4'
  }
}

resource TeamBusinessRunAs_AzureRunAsCertificate 'Microsoft.Automation/automationAccounts/certificates@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'AzureRunAsCertificate'
  properties: {
    base64Value: null
    description: 'This certificate is used to authenticate with the service principal that was automatically created for this account. For details on this service principal and certificate, or to recreate them, go to this account’s Settings. For example usage, see the tutorial runbook in this account.'
    isExportable: true
    thumbprint: '4370DB9BF52D60EFA458A0A069FFA45DF55277C0'
  }
}

resource TeamBusinessRunAs_AzureClassicRunAsConnection 'Microsoft.Automation/automationAccounts/connections@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'AzureClassicRunAsConnection'
  properties: {
    connectionType: {
      name: 'AzureClassicCertificate'
    }
    description: 'This connection contains information needed to authenticate with Azure so that you can manage Azure classic resources from runbooks. For details on this connection, or to manage it, go to this account’s Settings.  For example usage, see the tutorial runbook in this account.'
    fieldDefinitionValues: {
      CertificateAssetName: 'AzureClassicRunAsCertificate'
      SubscriptionId: 'b0581a21-6e46-4017-b0f1-3530d11b35b3'
      SubscriptionName: 'Microsoft Azure Enterprise'
    }
  }
}

resource TeamBusinessRunAs_AzureRunAsConnection 'Microsoft.Automation/automationAccounts/connections@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'AzureRunAsConnection'
  properties: {
    connectionType: {
      name: 'AzureServicePrincipal'
    }
    description: 'This connection contains information about the service principal that was automatically created for this automation account. For details on this service principal and its certificate, or to recreate them, go to this account’s Settings. For example usage, see the tutorial runbook in this account.'
    fieldDefinitionValues: {
      ApplicationId: 'a25f193a-ea44-4095-b7f8-b33ff8a4882d'
      CertificateThumbprint: '4370DB9BF52D60EFA458A0A069FFA45DF55277C0'
      SubscriptionId: 'b0581a21-6e46-4017-b0f1-3530d11b35b3'
      TenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
  }
}

resource TeamBusinessRunAs_Azure 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'Azure'
  properties: {
    fieldDefinitions: {
      AutomationCertificateName: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
      SubscriptionID: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
    }
    isGlobal: true
  }
}

resource TeamBusinessRunAs_AzureClassicCertificate 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'AzureClassicCertificate'
  properties: {
    fieldDefinitions: {
      CertificateAssetName: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
      SubscriptionId: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
      SubscriptionName: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
    }
    isGlobal: true
  }
}

resource TeamBusinessRunAs_AzureServicePrincipal 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'AzureServicePrincipal'
  properties: {
    fieldDefinitions: {
      ApplicationId: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
      CertificateThumbprint: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
      SubscriptionId: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
      TenantId: {
        isEncrypted: false
        isOptional: false
        type: 'System.String'
      }
    }
    isGlobal: true
  }
}

resource TeamBusinessRunAs_AuditPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'AuditPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_modules_TeamBusinessRunAs_Azure 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'Azure'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_Azure_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'Azure.Storage'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_AzureRM_Automation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'AzureRM.Automation'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_AzureRM_Compute 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'AzureRM.Compute'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_AzureRM_Profile 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'AzureRM.Profile'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_AzureRM_Resources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'AzureRM.Resources'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_AzureRM_Sql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'AzureRM.Sql'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_AzureRM_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'AzureRM.Storage'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_ComputerManagementDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'ComputerManagementDsc'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_GPRegistryPolicyParser 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'GPRegistryPolicyParser'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_Microsoft_PowerShell_Core 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'Microsoft.PowerShell.Core'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_Microsoft_PowerShell_Diagnostics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'Microsoft.PowerShell.Diagnostics'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_Microsoft_PowerShell_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'Microsoft.PowerShell.Management'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_Microsoft_PowerShell_Security 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'Microsoft.PowerShell.Security'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_Microsoft_PowerShell_Utility 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'Microsoft.PowerShell.Utility'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_Microsoft_WSMan_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'Microsoft.WSMan.Management'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_Orchestrator_AssetManagement_Cmdlets 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'Orchestrator.AssetManagement.Cmdlets'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_PSDscResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'PSDscResources'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_SecurityPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'SecurityPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_StateConfigCompositeResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'StateConfigCompositeResources'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_xDSCDomainjoin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'xDSCDomainjoin'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_xPowerShellExecutionPolicy 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'xPowerShellExecutionPolicy'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_xRemoteDesktopAdmin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'xRemoteDesktopAdmin'
  properties: {
    contentLink: {}
  }
}

resource TeamBusinessRunAs_PowerShell_5_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: TeamBusinessRunAs
  location: 'eastus2'
  name: 'PowerShell-5.1'
  properties: {
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: PowerShell & Runtime version: 5.1. It automatically populates Packages defined for PowerShell 5.1 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'PowerShell'
      version: '5.1'
    }
  }
}

resource TeamBusinessRunAs_PowerShell_7_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: TeamBusinessRunAs
  location: 'eastus2'
  name: 'PowerShell-7.1'
  properties: {
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: PowerShell & Runtime version: 7.1. It automatically populates Packages defined for PowerShell 7.1 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'PowerShell'
      version: '7.1'
    }
  }
}

resource TeamBusinessRunAs_PowerShell_7_2 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: TeamBusinessRunAs
  location: 'eastus2'
  name: 'PowerShell-7.2'
  properties: {
    defaultPackages: {
      az: '8.3.0'
      'azure cli': '2.56.0'
    }
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: PowerShell & Runtime version: 7.2. It automatically populates Packages defined for PowerShell 7.2 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'PowerShell'
      version: '7.2'
    }
  }
}

resource TeamBusinessRunAs_Python_2_7 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: TeamBusinessRunAs
  location: 'eastus2'
  name: 'Python-2.7'
  properties: {
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: Python & Runtime version: 2.7. It automatically populates Packages defined for Python 2.7 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'Python'
      version: '2.7'
    }
  }
}

resource TeamBusinessRunAs_Python_3_10 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: TeamBusinessRunAs
  location: 'eastus2'
  name: 'Python-3.10'
  properties: {
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: Python & Runtime version: 3.10. It automatically populates Packages defined for Python 3.10 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'Python'
      version: '3.10'
    }
  }
}

resource TeamBusinessRunAs_Python_3_8 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: TeamBusinessRunAs
  location: 'eastus2'
  name: 'Python-3.8'
  properties: {
    description: 'System-generated Runtime Environment for your Automation account with Runtime language: Python & Runtime version: 3.8. It automatically populates Packages defined for Python 3.8 runtime version in your Automation account. This Runtime environment is non-editable. '
    runtime: {
      language: 'Python'
      version: '3.8'
    }
  }
}

resource TeamBusinessRunAs_HourlyAtBottomOfHour 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'HourlyAtBottomOfHour'
  properties: {
    expiryTime: '9999-12-31T18:59:00-05:00'
    frequency: 'Hour'
    interval: 1
    startTime: '2019-01-31T01:30:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource TeamBusinessRunAs_Nightly_File_Maintenance 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: TeamBusinessRunAs
  name: 'Nightly File Maintenance'
  properties: {
    expiryTime: '9999-12-31T18:59:00-05:00'
    frequency: 'Day'
    interval: 1
    startTime: '2019-01-31T01:00:00-05:00'
    timeZone: 'America/New_York'
  }
}

resource piketeamzonarabsbus_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: piketeamzonarabsbus
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      days: 7
      enabled: true
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource teambussql_default 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' = {
  parent: teambussql
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    deleteRetentionPolicy: {
      allowPermanentDelete: false
      enabled: false
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_piketeamzonarabsbus_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: piketeamzonarabsbus
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource Microsoft_Storage_storageAccounts_fileServices_teambussql_default 'Microsoft.Storage/storageAccounts/fileServices@2026-04-01' = {
  parent: teambussql
  name: 'default'
  properties: {
    cors: {
      corsRules: []
    }
    protocolSettings: {
      smb: {}
    }
  }
  sku: {
    name: 'Standard_LRS'
    tier: 'Standard'
  }
}

resource piketeamzonarabsbus_default_weathercsv 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamzonarabsbus_default
  name: 'weathercsv'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Container'
  }
  dependsOn: [
    piketeamzonarabsbus
  ]
}

resource piketeamzonarabsbus_default_zonarmileage 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamzonarabsbus_default
  name: 'zonarmileage'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Container'
  }
  dependsOn: [
    piketeamzonarabsbus
  ]
}

resource piketeamzonarabsbus_default_zonarpathcsv 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamzonarabsbus_default
  name: 'zonarpathcsv'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Container'
  }
  dependsOn: [
    piketeamzonarabsbus
  ]
}

resource piketeamzonarabsbus_default_zonarpto 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: piketeamzonarabsbus_default
  name: 'zonarpto'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'Container'
  }
  dependsOn: [
    piketeamzonarabsbus
  ]
}

resource teambussql_default_sqldbauditlogs 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: teambussql_default
  name: 'sqldbauditlogs'
  properties: {
    defaultEncryptionScope: '$account-encryption-key'
    denyEncryptionScopeOverride: false
    publicAccess: 'None'
  }
  dependsOn: [
    teambussql
  ]
}

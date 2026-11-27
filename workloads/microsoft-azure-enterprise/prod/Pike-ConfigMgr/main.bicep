// workloads/microsoft-azure-enterprise/prod/Pike-ConfigMgr/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Pike-ConfigMgr' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (775 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   25  automation-builtin-package: a module Azure ships with a runtime environment (PowerShell-5.1 and friends arrive with Azure, Azure.Storage, AuditPolicyDsc and ~50 more). The export writes them with an empty contentLink, which carries no configuration and can never match live -- and deploying an empty contentLink is worse than useless, because it describes a module with no content. A module somebody uploaded has a real contentLink uri and is kept, which is what this condition turns on
//   700  log-analytics-builtin-table: Azure-provided table (only custom *_CL tables are config)
//   50  log-analytics-saved-search: mostly built-in solution queries; re-add any custom ones by hand

resource Automate_8315404_EUS 'Microsoft.Automation/automationAccounts@2024-10-23' = {
  location: 'eastus2'
  name: 'Automate-8315404-EUS'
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

resource pike_configmgr 'microsoft.operationalinsights/workspaces@2025-07-01' = {
  location: 'eastus'
  name: 'pike-configmgr'
  properties: {
    features: {
      legacy: 2
      searchVersion: 1
    }
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
    retentionInDays: 30
    sku: {
      name: 'standard'
    }
    workspaceCapping: {
      dailyQuotaGb: json('-1')
    }
  }
}

resource Automate_8315404_EUS_Azure 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: Automate_8315404_EUS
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

resource Automate_8315404_EUS_AzureClassicCertificate 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: Automate_8315404_EUS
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

resource Automate_8315404_EUS_AzureServicePrincipal 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: Automate_8315404_EUS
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

resource Automate_8315404_EUS_AuditPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'AuditPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_modules_Automate_8315404_EUS_Azure 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'Azure'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_Azure_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'Azure.Storage'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_AzureRM_Automation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'AzureRM.Automation'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_AzureRM_Compute 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'AzureRM.Compute'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_AzureRM_Profile 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'AzureRM.Profile'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_AzureRM_Resources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'AzureRM.Resources'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_AzureRM_Sql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'AzureRM.Sql'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_AzureRM_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'AzureRM.Storage'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_ComputerManagementDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'ComputerManagementDsc'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_GPRegistryPolicyParser 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'GPRegistryPolicyParser'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_Microsoft_PowerShell_Core 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'Microsoft.PowerShell.Core'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_Microsoft_PowerShell_Diagnostics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'Microsoft.PowerShell.Diagnostics'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_Microsoft_PowerShell_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'Microsoft.PowerShell.Management'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_Microsoft_PowerShell_Security 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'Microsoft.PowerShell.Security'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_Microsoft_PowerShell_Utility 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'Microsoft.PowerShell.Utility'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_Microsoft_WSMan_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'Microsoft.WSMan.Management'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_Orchestrator_AssetManagement_Cmdlets 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'Orchestrator.AssetManagement.Cmdlets'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_PSDscResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'PSDscResources'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_SecurityPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'SecurityPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_StateConfigCompositeResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'StateConfigCompositeResources'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_xDSCDomainjoin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'xDSCDomainjoin'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_xPowerShellExecutionPolicy 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'xPowerShellExecutionPolicy'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_xRemoteDesktopAdmin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: Automate_8315404_EUS
  name: 'xRemoteDesktopAdmin'
  properties: {
    contentLink: {}
  }
}

resource Automate_8315404_EUS_PowerShell_5_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: Automate_8315404_EUS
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

resource Automate_8315404_EUS_PowerShell_7_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: Automate_8315404_EUS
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

resource Automate_8315404_EUS_PowerShell_7_2 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: Automate_8315404_EUS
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

resource Automate_8315404_EUS_Python_2_7 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: Automate_8315404_EUS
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

resource Automate_8315404_EUS_Python_3_10 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: Automate_8315404_EUS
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

resource Automate_8315404_EUS_Python_3_8 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: Automate_8315404_EUS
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

resource SecurityCenterFree_pike_configmgr 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'SecurityCenterFree(pike-configmgr)'
  plan: {
    name: 'SecurityCenterFree(pike-configmgr)'
    product: 'OMSGallery/SecurityCenterFree'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    containedResources: []
    workspaceResourceId: pike_configmgr.id
  }
}

resource Updates_pike_configmgr 'Microsoft.OperationsManagement/solutions@2015-11-01-preview' = {
  location: 'East US'
  name: 'Updates(pike-configmgr)'
  plan: {
    name: 'Updates(pike-configmgr)'
    product: 'OMSGallery/Updates'
    promotionCode: ''
    publisher: 'Microsoft'
  }
  properties: {
    configurations: [
      {
        name: 'SolutionTargeting'
        value: 'MicrosoftDefaultScopeConfig-Updates'
      }
    ]
    containedResources: [
      resourceId('microsoft.operationalinsights/workspaces/views', 'pike-configmgr', 'Updates(pike-configmgr)')
    ]
    workspaceResourceId: pike_configmgr.id
  }
}

resource pike_configmgr_Automation 'Microsoft.OperationalInsights/workspaces/linkedservices@2025-07-01' = {
  parent: pike_configmgr
  location: 'eastus'
  name: 'Automation'
  properties: {
    provisioningState: 'Succeeded'
    resourceId: Automate_8315404_EUS.id
  }
}

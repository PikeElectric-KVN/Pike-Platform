// workloads/microsoft-azure-enterprise/prod/RG_Automation-Repository/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'RG_Automation-Repository' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (76 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   76  automation-builtin-package: a module Azure ships with a runtime environment (PowerShell-5.1 and friends arrive with Azure, Azure.Storage, AuditPolicyDsc and ~50 more). The export writes them with an empty contentLink, which carries no configuration and can never match live -- and deploying an empty contentLink is worse than useless, because it describes a module with no content. A module somebody uploaded has a real contentLink uri and is kept, which is what this condition turns on

// az group export --skip-all-params wrote properties: {} for all three automation
// accounts below, dropping sku and encryption entirely even though both are real,
// settable configuration (not defaults or read-only state). Confirmed live via
// `az resource show` on each account 2026-10-06: all three report
// sku: { name: 'Basic' } and encryption: { identity: { userAssignedIdentity: null },
// keySource: 'Microsoft.Automation' } -- added here to match. The remaining fields
// az resource show also returns (RegistrationUrl, RuntimeConfiguration,
// automationHybridServiceUrl, creationTime, lastModifiedBy/Time,
// privateEndpointConnections, state) are server-assigned/read-only and not settable.
resource EDWCubeProcess 'Microsoft.Automation/automationAccounts@2024-10-23' = {
  location: 'eastus2'
  name: 'EDWCubeProcess'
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

resource EDWCubeUATAutomation 'Microsoft.Automation/automationAccounts@2024-10-23' = {
  location: 'eastus2'
  name: 'EDWCubeUATAutomation'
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

resource PikeTeamUAT 'Microsoft.Automation/automationAccounts@2024-10-23' = {
  location: 'eastus2'
  name: 'PikeTeamUAT'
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

resource EDWCubeProcess_AzureRunAsCertificate 'Microsoft.Automation/automationAccounts/certificates@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'AzureRunAsCertificate'
  properties: {
    base64Value: null
    description: 'This certificate is used to authenticate with the service principal that was automatically created for this account. For details on this service principal and certificate, or to recreate them, go to this account’s Settings. For example usage, see the tutorial runbook in this account.'
    isExportable: true
    thumbprint: 'AA41D714556F9CD0770D64F20211D7F93AB88CBE'
  }
}

resource EDWCubeUATAutomation_AzureRunAsCertificate 'Microsoft.Automation/automationAccounts/certificates@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'AzureRunAsCertificate'
  properties: {
    base64Value: null
    description: 'This certificate is used to authenticate with the service principal that was automatically created for this account. For details on this service principal and certificate, or to recreate them, go to this account’s Settings. For example usage, see the tutorial runbook in this account.'
    isExportable: true
    thumbprint: 'DAC03C98B19D8070025020EE24A5A3B6C9190037'
  }
}

resource PikeTeamUAT_AzureClassicRunAsCertificate 'Microsoft.Automation/automationAccounts/certificates@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'AzureClassicRunAsCertificate'
  properties: {
    base64Value: null
    description: 'This certificate is used to authenticate with Azure so that you can manage Azure classic resources from runbooks. For details on this certificate, or to manage it, go to this account’s Settings.  For example usage, see the tutorial runbook in this account.'
    isExportable: false
    thumbprint: 'EA2D547435C59A09D86A05947F3D810E9919FCDE'
  }
}

resource PikeTeamUAT_AzureRunAsCertificate 'Microsoft.Automation/automationAccounts/certificates@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'AzureRunAsCertificate'
  properties: {
    base64Value: null
    description: 'This certificate is used to authenticate with the service principal that was automatically created for this account. For details on this service principal and certificate, or to recreate them, go to this account’s Settings. For example usage, see the tutorial runbook in this account.'
    isExportable: true
    thumbprint: '6F5192EC8A8D12AD03C7844F1B9554FB6E408AFA'
  }
}

// description and fieldDefinitionValues on these Run As connections are real,
// live configuration (not secret material -- ApplicationId/TenantId/SubscriptionId
// identifiers and a certificate *thumbprint*, never the certificate or its
// private key), but `az group export` never retrieves either field on any
// automationAccounts/connections resource (confirmed: the raw export JSON for
// this resource group omits both on every connection below). Values confirmed
// live via `az resource show` on each connection 2026-10-06 and reproduced here
// to match. See noise.json for the general pattern (same fields recur on
// RG-AzureCore's AzureAutomationAccount/connections/AzureRunAsConnection).
resource EDWCubeProcess_AzureRunAsConnection 'Microsoft.Automation/automationAccounts/connections@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'AzureRunAsConnection'
  properties: {
    connectionType: {
      name: 'AzureServicePrincipal'
    }
    description: 'This connection contains information about the service principal that was automatically created for this automation account. For details on this service principal and its certificate, or to recreate them, go to this account’s Settings. For example usage, see the tutorial runbook in this account.'
    fieldDefinitionValues: {
      ApplicationId: 'c1faf397-ae38-4ca4-a519-cb2f642d7489'
      CertificateThumbprint: 'AA41D714556F9CD0770D64F20211D7F93AB88CBE'
      SubscriptionId: '92131074-5bf6-47e5-bd01-73b0ec091748'
      TenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
  }
}

resource EDWCubeUATAutomation_AzureRunAsConnection 'Microsoft.Automation/automationAccounts/connections@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'AzureRunAsConnection'
  properties: {
    connectionType: {
      name: 'AzureServicePrincipal'
    }
    description: 'This connection contains information about the service principal that was automatically created for this automation account. For details on this service principal and its certificate, or to recreate them, go to this account’s Settings. For example usage, see the tutorial runbook in this account.'
    fieldDefinitionValues: {
      ApplicationId: '93449b0f-8913-46ed-b52a-187ea6df2d79'
      CertificateThumbprint: 'DAC03C98B19D8070025020EE24A5A3B6C9190037'
      SubscriptionId: '92131074-5bf6-47e5-bd01-73b0ec091748'
      TenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
  }
}

resource PikeTeamUAT_AzureClassicRunAsConnection 'Microsoft.Automation/automationAccounts/connections@2024-10-23' = {
  parent: PikeTeamUAT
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

resource PikeTeamUAT_AzureRunAsConnection 'Microsoft.Automation/automationAccounts/connections@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'AzureRunAsConnection'
  properties: {
    connectionType: {
      name: 'AzureServicePrincipal'
    }
    description: 'This connection contains information about the service principal that was automatically created for this automation account. For details on this service principal and its certificate, or to recreate them, go to this account’s Settings. For example usage, see the tutorial runbook in this account.'
    fieldDefinitionValues: {
      ApplicationId: 'cc01b907-99bc-400f-94ce-b8ac24ae0dee'
      CertificateThumbprint: '6F5192EC8A8D12AD03C7844F1B9554FB6E408AFA'
      SubscriptionId: 'b0581a21-6e46-4017-b0f1-3530d11b35b3'
      TenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    }
  }
}

resource EDWCubeProcess_Azure 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: EDWCubeProcess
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

resource EDWCubeProcess_AzureClassicCertificate 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: EDWCubeProcess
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

resource EDWCubeProcess_AzureServicePrincipal 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: EDWCubeProcess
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

resource EDWCubeUATAutomation_Azure 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: EDWCubeUATAutomation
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

resource EDWCubeUATAutomation_AzureClassicCertificate 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: EDWCubeUATAutomation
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

resource EDWCubeUATAutomation_AzureServicePrincipal 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: EDWCubeUATAutomation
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

resource PikeTeamUAT_Azure 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: PikeTeamUAT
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

resource PikeTeamUAT_AzureClassicCertificate 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: PikeTeamUAT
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

resource PikeTeamUAT_AzureServicePrincipal 'Microsoft.Automation/automationAccounts/connectionTypes@2024-10-23' = {
  parent: PikeTeamUAT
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

resource EDWCubeUATAutomation_HRCredentialAAS 'Microsoft.Automation/automationAccounts/credentials@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'HRCredentialAAS'
  properties: {
    password: null
    userName: 'DukeQualityAudit@pike.com'
  }
}

// parameters below is real runbook configuration (plain non-secret flag
// strings), but az group export drops properties.parameters entirely on any
// jobSchedule that has one (it correctly exports {} for the one jobSchedule
// below with no parameters). Confirmed live via `az resource show` 2026-10-06.
resource PikeTeamUAT_9c8a8ef0_f3d5_420a_a27d_08972de71460 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PikeTeamUAT
  name: '9c8a8ef0-f3d5-420a-a27d-08972de71460'
  properties: {
    parameters: {
      pArchiveZonarPathFolderOnly: '"T"'
    }
    runbook: {
      name: 'ArchiveADLSFiles'
    }
    schedule: {
      name: 'HourlyAtBottomOfHour'
    }
  }
}

resource PikeTeamUAT_d2d7004b_a144_436a_9d02_4040a7c438f2 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'd2d7004b-a144-436a-9d02-4040a7c438f2'
  properties: {
    runbook: {
      name: 'DeleteFilesFromAzureBlobStorage'
    }
    schedule: {
      name: 'NightlyMaintenance'
    }
  }
}

resource PikeTeamUAT_fea60a09_70f8_4fdd_b59f_8185be52c628 'Microsoft.Automation/automationAccounts/jobSchedules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'fea60a09-70f8-4fdd-b59f-8185be52c628'
  properties: {
    parameters: {
      pArchiveZonarPathFolderOnly: '"F"'
    }
    runbook: {
      name: 'ArchiveADLSFiles'
    }
    schedule: {
      name: 'NightlyMaintenance'
    }
  }
}

resource EDWCubeProcess_AuditPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'AuditPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_modules_EDWCubeProcess_Azure 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'Azure'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_Azure_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'Azure.Storage'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_AzureRM_Automation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'AzureRM.Automation'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_AzureRM_Compute 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'AzureRM.Compute'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_AzureRM_Profile 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'AzureRM.Profile'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_AzureRM_Resources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'AzureRM.Resources'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_AzureRM_Sql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'AzureRM.Sql'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_AzureRM_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'AzureRM.Storage'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_ComputerManagementDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'ComputerManagementDsc'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_GPRegistryPolicyParser 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'GPRegistryPolicyParser'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_Microsoft_PowerShell_Core 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'Microsoft.PowerShell.Core'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_Microsoft_PowerShell_Diagnostics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'Microsoft.PowerShell.Diagnostics'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_Microsoft_PowerShell_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'Microsoft.PowerShell.Management'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_Microsoft_PowerShell_Security 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'Microsoft.PowerShell.Security'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_Microsoft_PowerShell_Utility 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'Microsoft.PowerShell.Utility'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_Microsoft_WSMan_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'Microsoft.WSMan.Management'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_Orchestrator_AssetManagement_Cmdlets 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'Orchestrator.AssetManagement.Cmdlets'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_PSDscResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'PSDscResources'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_SecurityPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'SecurityPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_StateConfigCompositeResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'StateConfigCompositeResources'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_xDSCDomainjoin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'xDSCDomainjoin'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_xPowerShellExecutionPolicy 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'xPowerShellExecutionPolicy'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_xRemoteDesktopAdmin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeProcess
  name: 'xRemoteDesktopAdmin'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_AuditPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'AuditPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_modules_EDWCubeUATAutomation_Azure 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'Azure'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_Azure_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'Azure.Storage'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_AzureRM_Automation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'AzureRM.Automation'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_AzureRM_Compute 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'AzureRM.Compute'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_AzureRM_Profile 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'AzureRM.Profile'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_AzureRM_Resources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'AzureRM.Resources'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_AzureRM_Sql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'AzureRM.Sql'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_AzureRM_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'AzureRM.Storage'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_ComputerManagementDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'ComputerManagementDsc'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_GPRegistryPolicyParser 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'GPRegistryPolicyParser'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_Microsoft_PowerShell_Core 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'Microsoft.PowerShell.Core'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_Microsoft_PowerShell_Diagnostics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'Microsoft.PowerShell.Diagnostics'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_Microsoft_PowerShell_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'Microsoft.PowerShell.Management'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_Microsoft_PowerShell_Security 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'Microsoft.PowerShell.Security'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_Microsoft_PowerShell_Utility 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'Microsoft.PowerShell.Utility'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_Microsoft_WSMan_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'Microsoft.WSMan.Management'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_Orchestrator_AssetManagement_Cmdlets 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'Orchestrator.AssetManagement.Cmdlets'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_PSDscResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'PSDscResources'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_SecurityPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'SecurityPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_StateConfigCompositeResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'StateConfigCompositeResources'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_xDSCDomainjoin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'xDSCDomainjoin'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_xPowerShellExecutionPolicy 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'xPowerShellExecutionPolicy'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeUATAutomation_xRemoteDesktopAdmin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: EDWCubeUATAutomation
  name: 'xRemoteDesktopAdmin'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_AuditPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'AuditPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource Microsoft_Automation_automationAccounts_modules_PikeTeamUAT_Azure 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'Azure'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_Azure_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'Azure.Storage'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_AzureRM_Automation 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'AzureRM.Automation'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_AzureRM_Compute 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'AzureRM.Compute'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_AzureRM_DataLakeStore 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'AzureRM.DataLakeStore'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_AzureRM_Profile 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'AzureRM.Profile'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_AzureRM_Resources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'AzureRM.Resources'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_AzureRM_Sql 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'AzureRM.Sql'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_AzureRM_Storage 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'AzureRM.Storage'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_ComputerManagementDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'ComputerManagementDsc'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_GPRegistryPolicyParser 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'GPRegistryPolicyParser'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_Microsoft_PowerShell_Core 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'Microsoft.PowerShell.Core'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_Microsoft_PowerShell_Diagnostics 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'Microsoft.PowerShell.Diagnostics'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_Microsoft_PowerShell_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'Microsoft.PowerShell.Management'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_Microsoft_PowerShell_Security 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'Microsoft.PowerShell.Security'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_Microsoft_PowerShell_Utility 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'Microsoft.PowerShell.Utility'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_Microsoft_WSMan_Management 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'Microsoft.WSMan.Management'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_Orchestrator_AssetManagement_Cmdlets 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'Orchestrator.AssetManagement.Cmdlets'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_PSDscResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'PSDscResources'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_SecurityPolicyDsc 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'SecurityPolicyDsc'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_StateConfigCompositeResources 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'StateConfigCompositeResources'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_xDSCDomainjoin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'xDSCDomainjoin'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_xPowerShellExecutionPolicy 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'xPowerShellExecutionPolicy'
  properties: {
    contentLink: {}
  }
}

resource PikeTeamUAT_xRemoteDesktopAdmin 'Microsoft.Automation/automationAccounts/modules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'xRemoteDesktopAdmin'
  properties: {
    contentLink: {}
  }
}

resource EDWCubeProcess_ASEDWProcessing 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: EDWCubeProcess
  location: 'eastus2'
  name: 'ASEDWProcessing'
  properties: {
    description: 'undefined'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource EDWCubeProcess_ASSupervisorProcessing 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: EDWCubeProcess
  location: 'eastus2'
  name: 'ASSupervisorProcessing'
  properties: {
    description: 'undefined'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource EDWCubeProcess_AzureAutomationTutorial 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: EDWCubeProcess
  location: 'eastus2'
  name: 'AzureAutomationTutorial'
  properties: {
    description: ' An example runbook which gets all the ARM resources using the Run As Account (Service Principal).'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'GraphPowerShell'
  }
}

resource EDWCubeProcess_AzureAutomationTutorialPython2 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: EDWCubeProcess
  location: 'eastus2'
  name: 'AzureAutomationTutorialPython2'
  properties: {
    description: ' An example runbook which gets all the ARM resources using the Run As Account (Service Principal).'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'Python2'
  }
}

resource EDWCubeProcess_AzureAutomationTutorialScript 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: EDWCubeProcess
  location: 'eastus2'
  name: 'AzureAutomationTutorialScript'
  properties: {
    description: ' An example runbook which gets all the ARM resources using the Run As Account (Service Principal).'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource EDWCubeUATAutomation_ASEDWUATProcessing 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: EDWCubeUATAutomation
  location: 'eastus2'
  name: 'ASEDWUATProcessing'
  properties: {
    description: 'undefined'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource EDWCubeUATAutomation_AzureAutomationTutorial 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: EDWCubeUATAutomation
  location: 'eastus2'
  name: 'AzureAutomationTutorial'
  properties: {
    description: ' An example runbook which gets all the ARM resources using the Run As Account (Service Principal).'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'GraphPowerShell'
  }
}

resource EDWCubeUATAutomation_AzureAutomationTutorialPython2 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: EDWCubeUATAutomation
  location: 'eastus2'
  name: 'AzureAutomationTutorialPython2'
  properties: {
    description: ' An example runbook which gets all the ARM resources using the Run As Account (Service Principal).'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'Python2'
  }
}

resource EDWCubeUATAutomation_AzureAutomationTutorialScript 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: EDWCubeUATAutomation
  location: 'eastus2'
  name: 'AzureAutomationTutorialScript'
  properties: {
    description: ' An example runbook which gets all the ARM resources using the Run As Account (Service Principal).'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource EDWCubeUATAutomation_IncrementalProcess 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: EDWCubeUATAutomation
  location: 'eastus2'
  name: 'IncrementalProcess'
  properties: {
    description: 'undefined'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource EDWCubeUATAutomation_ScaleDW 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: EDWCubeUATAutomation
  location: 'eastus2'
  name: 'ScaleDW'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
}

resource PikeTeamUAT_ArchiveADLSFiles 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: PikeTeamUAT
  location: 'eastus2'
  name: 'ArchiveADLSFiles'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
  tags: {
    application: 'Team'
  }
}

resource PikeTeamUAT_AzureAutomationTutorial 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: PikeTeamUAT
  location: 'eastus2'
  name: 'AzureAutomationTutorial'
  properties: {
    description: ' An example runbook which gets all the ARM resources using the Run As Account (Service Principal).'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'GraphPowerShell'
  }
  tags: {
    application: 'Team'
  }
}

resource PikeTeamUAT_AzureAutomationTutorialPython2 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: PikeTeamUAT
  location: 'eastus2'
  name: 'AzureAutomationTutorialPython2'
  properties: {
    description: ' An example runbook which gets all the ARM resources using the Run As Account (Service Principal).'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'Python2'
  }
  tags: {
    application: 'Team'
  }
}

resource PikeTeamUAT_AzureAutomationTutorialScript 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: PikeTeamUAT
  location: 'eastus2'
  name: 'AzureAutomationTutorialScript'
  properties: {
    description: ' An example runbook which gets all the ARM resources using the Run As Account (Service Principal).'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
  tags: {
    application: 'Team'
  }
}

resource PikeTeamUAT_AzureClassicAutomationTutorial 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: PikeTeamUAT
  location: 'eastus2'
  name: 'AzureClassicAutomationTutorial'
  properties: {
    description: 'An example runbook which gets all the Classic VMs in a subscription using the Classic Run As Account (certificate) and then outputs the VM name and status.'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'GraphPowerShell'
  }
  tags: {
    application: 'Team'
  }
}

resource PikeTeamUAT_AzureClassicAutomationTutorialScript 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: PikeTeamUAT
  location: 'eastus2'
  name: 'AzureClassicAutomationTutorialScript'
  properties: {
    description: 'An example runbook which gets all the Classic VMs in a subscription using the Classic Run As Account (certificate) and then outputs the VM name and status.'
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
  tags: {
    application: 'Team'
  }
}

resource PikeTeamUAT_DeleteFilesFromAzureBlobStorage 'Microsoft.Automation/automationAccounts/runbooks@2024-10-23' = {
  parent: PikeTeamUAT
  location: 'eastus2'
  name: 'DeleteFilesFromAzureBlobStorage'
  properties: {
    logActivityTrace: 0
    logProgress: false
    logVerbose: false
    runbookType: 'PowerShell'
  }
  tags: {
    application: 'Team'
  }
}

resource EDWCubeProcess_PowerShell_5_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: EDWCubeProcess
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

resource EDWCubeProcess_PowerShell_7_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: EDWCubeProcess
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

resource EDWCubeProcess_PowerShell_7_2 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: EDWCubeProcess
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

resource EDWCubeProcess_Python_2_7 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: EDWCubeProcess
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

resource EDWCubeProcess_Python_3_10 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: EDWCubeProcess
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

resource EDWCubeProcess_Python_3_8 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: EDWCubeProcess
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

resource EDWCubeUATAutomation_PowerShell_5_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: EDWCubeUATAutomation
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

resource EDWCubeUATAutomation_PowerShell_7_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: EDWCubeUATAutomation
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

resource EDWCubeUATAutomation_PowerShell_7_2 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: EDWCubeUATAutomation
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

resource EDWCubeUATAutomation_Python_2_7 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: EDWCubeUATAutomation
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

resource EDWCubeUATAutomation_Python_3_10 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: EDWCubeUATAutomation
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

resource EDWCubeUATAutomation_Python_3_8 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: EDWCubeUATAutomation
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

resource PikeTeamUAT_PowerShell_5_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: PikeTeamUAT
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

resource PikeTeamUAT_PowerShell_7_1 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: PikeTeamUAT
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

resource PikeTeamUAT_PowerShell_7_2 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: PikeTeamUAT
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

resource PikeTeamUAT_Python_2_7 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: PikeTeamUAT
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

resource PikeTeamUAT_Python_3_10 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: PikeTeamUAT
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

resource PikeTeamUAT_Python_3_8 'Microsoft.Automation/automationAccounts/runtimeEnvironments@2024-10-23' = {
  parent: PikeTeamUAT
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

resource PikeTeamUAT_HourlyAtBottomOfHour 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'HourlyAtBottomOfHour'
  properties: {
    expiryTime: '9999-12-31T18:59:00-05:00'
    frequency: 'Hour'
    interval: 1
    startTime: '2018-10-18T15:30:00-04:00'
    timeZone: 'America/New_York'
  }
}

resource PikeTeamUAT_NightlyMaintenance 'Microsoft.Automation/automationAccounts/schedules@2024-10-23' = {
  parent: PikeTeamUAT
  name: 'NightlyMaintenance'
  properties: {
    expiryTime: '9999-12-31T18:59:00-05:00'
    frequency: 'Day'
    interval: 1
    startTime: '2018-09-27T22:00:00-04:00'
    timeZone: 'America/New_York'
  }
}

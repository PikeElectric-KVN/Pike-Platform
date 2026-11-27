// workloads/trevor-sandbox/prod/rg-qaqcautomation-poc/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-qaqcautomation-poc' (1856d137-3694-42b5-a248-1059d35a886f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (6 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   6  system-rai-policy: a Microsoft-defined Responsible AI policy (Microsoft.Default, Microsoft.DefaultV2, Microsoft.MAIDefault). Under Cognitive Services accounts Azure rejects the whole deployment if one is declared -- "This is system policy which can't be updated" -- and under Machine Learning workspace connections it reports them as resources to create, which an adoption unit must never do. Matched on any type ending /raiPolicies, because both paths exist. Custom policies do not start with Microsoft. and are kept

resource di_qaqcautomation_poc 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  identity: {
    type: 'None'
  }
  kind: 'FormRecognizer'
  location: 'eastus'
  name: 'di-qaqcautomation-poc'
  properties: {
    allowProjectManagement: false
    customSubDomainName: 'di-qaqcautomation-poc'
    networkAcls: {
      defaultAction: 'Allow'
      ipRules: []
      virtualNetworkRules: []
    }
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'F0'
  }
}

resource foundry_qaqcautomation_poc 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'AIServices'
  location: 'eastus'
  name: 'foundry-qaqcautomation-poc'
  properties: {
    allowProjectManagement: true
    apiProperties: {}
    associatedProjects: [
      'qa-qc-automation-poc'
    ]
    customSubDomainName: 'foundry-qaqcautomation-poc'
    defaultProject: 'qa-qc-automation-poc'
    networkAcls: {
      defaultAction: 'Allow'
      ipRules: []
      virtualNetworkRules: []
    }
    publicNetworkAccess: 'Enabled'
    storedCompletionsDisabled: false
  }
  sku: {
    name: 'S0'
  }
}

resource tleac_mqay4im7_eastus2 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'AIServices'
  location: 'eastus2'
  name: 'tleac-mqay4im7-eastus2'
  properties: {
    allowProjectManagement: true
    apiProperties: {}
    associatedProjects: [
      'tleac-mqay4im7-eastus2_project'
    ]
    customSubDomainName: 'tleac-mqay4im7-eastus2'
    defaultProject: 'tleac-mqay4im7-eastus2_project'
    disableLocalAuth: false
    networkAcls: {
      defaultAction: 'Allow'
      ipRules: []
      virtualNetworkRules: []
    }
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'S0'
  }
}

resource foundry_qaqcautomation_poc_Default 'Microsoft.CognitiveServices/accounts/defenderForAISettings@2026-05-15-preview' = {
  parent: foundry_qaqcautomation_poc
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource tleac_mqay4im7_eastus2_Default 'Microsoft.CognitiveServices/accounts/defenderForAISettings@2026-05-15-preview' = {
  parent: tleac_mqay4im7_eastus2
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource foundry_qaqcautomation_poc_claude_opus_5 'Microsoft.CognitiveServices/accounts/deployments@2026-05-15-preview' = {
  parent: foundry_qaqcautomation_poc
  name: 'claude-opus-5'
  properties: {
    currentCapacity: 5000
    deploymentState: 'Running'
    model: {
      format: 'Anthropic'
      name: 'claude-opus-5'
      version: '2'
    }
    raiPolicyName: 'Microsoft.DefaultV2'
    versionUpgradeOption: 'OnceNewDefaultVersionAvailable'
  }
  sku: {
    capacity: 5000
    name: 'GlobalStandard'
  }
}

resource foundry_qaqcautomation_poc_claude_sonnet_5 'Microsoft.CognitiveServices/accounts/deployments@2026-05-15-preview' = {
  parent: foundry_qaqcautomation_poc
  name: 'claude-sonnet-5'
  properties: {
    currentCapacity: 5000
    deploymentState: 'Running'
    model: {
      format: 'Anthropic'
      name: 'claude-sonnet-5'
      version: '2'
    }
    raiPolicyName: 'Microsoft.DefaultV2'
    versionUpgradeOption: 'OnceNewDefaultVersionAvailable'
  }
  sku: {
    capacity: 5000
    name: 'GlobalStandard'
  }
}

resource foundry_qaqcautomation_poc_gpt_5_1 'Microsoft.CognitiveServices/accounts/deployments@2026-05-15-preview' = {
  parent: foundry_qaqcautomation_poc
  name: 'gpt-5.1'
  properties: {
    currentCapacity: 15000
    deploymentState: 'Running'
    model: {
      format: 'OpenAI'
      name: 'gpt-5.1'
      version: '2025-11-13'
    }
    raiPolicyName: 'Microsoft.DefaultV2'
    versionUpgradeOption: 'OnceNewDefaultVersionAvailable'
  }
  sku: {
    capacity: 15000
    name: 'GlobalStandard'
  }
}

resource tleac_mqay4im7_eastus2_claude_opus_4_8 'Microsoft.CognitiveServices/accounts/deployments@2026-05-15-preview' = {
  parent: tleac_mqay4im7_eastus2
  name: 'claude-opus-4-8'
  properties: {
    currentCapacity: 250
    deploymentState: 'Running'
    model: {
      format: 'Anthropic'
      name: 'claude-opus-4-8'
      version: '1'
    }
    raiPolicyName: 'Microsoft.DefaultV2'
    versionUpgradeOption: 'OnceNewDefaultVersionAvailable'
  }
  sku: {
    capacity: 250
    name: 'GlobalStandard'
  }
}

resource tleac_mqay4im7_eastus2_claude_sonnet_4_5 'Microsoft.CognitiveServices/accounts/deployments@2026-05-15-preview' = {
  parent: tleac_mqay4im7_eastus2
  name: 'claude-sonnet-4-5'
  properties: {
    currentCapacity: 250
    deploymentState: 'Running'
    model: {
      format: 'Anthropic'
      name: 'claude-sonnet-4-5'
      version: '20250929'
    }
    raiPolicyName: 'Microsoft.DefaultV2'
    versionUpgradeOption: 'OnceNewDefaultVersionAvailable'
  }
  sku: {
    capacity: 250
    name: 'GlobalStandard'
  }
}

resource foundry_qaqcautomation_poc_qa_qc_automation_poc 'Microsoft.CognitiveServices/accounts/projects@2026-05-15-preview' = {
  parent: foundry_qaqcautomation_poc
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'AIServices'
  location: 'eastus'
  name: 'qa-qc-automation-poc'
  properties: {}
}

resource tleac_mqay4im7_eastus2_tleac_mqay4im7_eastus2_project 'Microsoft.CognitiveServices/accounts/projects@2026-05-15-preview' = {
  parent: tleac_mqay4im7_eastus2
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'AIServices'
  location: 'eastus2'
  name: 'tleac-mqay4im7-eastus2_project'
  properties: {}
}

resource foundry_qaqcautomation_poc_TLeac_mqay4im7_eastus2 'Microsoft.CognitiveServices/accounts/connections@2026-05-15-preview' = {
  parent: foundry_qaqcautomation_poc
  name: 'TLeac-mqay4im7-eastus2'
  properties: {
    authType: 'ApiKey'
    category: 'AIServices'
    isSharedToAll: true
    metadata: {
      ApiType: 'Azure'
      Location: 'eastus2'
      ResourceId: tleac_mqay4im7_eastus2.id
    }
    peRequirement: 'NotRequired'
    peStatus: 'NotApplicable'
    sharedUserList: []
    target: 'https://tleac-mqay4im7-eastus2.cognitiveservices.azure.com/'
    useWorkspaceManagedIdentity: true
  }
}

resource foundry_qaqcautomation_poc_qa_qc_automation_poc_TLeac_mqay4im7_eastus2 'Microsoft.CognitiveServices/accounts/projects/connections@2026-05-15-preview' = {
  parent: foundry_qaqcautomation_poc_qa_qc_automation_poc
  name: 'TLeac-mqay4im7-eastus2'
  properties: {
    authType: 'ApiKey'
    category: 'AIServices'
    isSharedToAll: true
    metadata: {
      ApiType: 'Azure'
      Location: 'eastus2'
      ResourceId: tleac_mqay4im7_eastus2.id
    }
    peRequirement: 'NotRequired'
    peStatus: 'NotApplicable'
    sharedUserList: []
    target: 'https://tleac-mqay4im7-eastus2.cognitiveservices.azure.com/'
    useWorkspaceManagedIdentity: true
  }
  dependsOn: [
    foundry_qaqcautomation_poc
  ]
}

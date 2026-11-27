// workloads/microsoft-azure-enterprise/prod/Pike-BotFramework/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Pike-BotFramework' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (14 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  app-artifact: functions are deployed by the app's own pipeline. Covers deployment slots too -- a slot has its own functions child, and the export writes read-only fields on it
//   13  app-insights-default: default smart-detection rules

resource CognitiveServices 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  kind: 'ComputerVision'
  location: 'westus'
  name: 'CognitiveServices'
  properties: {
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'S1'
  }
}

resource EmpInfo 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  kind: 'LUIS'
  location: 'westus'
  name: 'EmpInfo'
  properties: {
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'F0'
  }
}

resource PIKECognitiveServicesDEV 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  kind: 'CognitiveServices'
  location: 'eastus2'
  name: 'PIKECognitiveServicesDEV'
  properties: {
    apiProperties: {}
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'S0'
  }
}

resource PikeLuisBotjs34uk 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'southcentralus'
  name: 'PikeLuisBotjs34uk'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'Disabled'
    RetentionInDays: 90
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
  tags: {
    'hidden-link:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/sites/PikeLuisBot': 'Resource'
  }
}

resource PikeBot 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'app'
  location: 'South Central US'
  name: 'PikeBot'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: false
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 1
    perSiteScaling: false
    reserved: false
    targetWorkerCount: 0
    targetWorkerSizeId: 0
    zoneRedundant: false
  }
  sku: {
    capacity: 0
    family: 'F'
    name: 'F1'
    size: 'F1'
    tier: 'Free'
  }
}

resource PikeCardsBot 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'app'
  location: 'South Central US'
  name: 'PikeCardsBot'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: false
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 1
    perSiteScaling: false
    reserved: false
    targetWorkerCount: 0
    targetWorkerSizeId: 0
    zoneRedundant: false
  }
  sku: {
    capacity: 0
    family: 'F'
    name: 'F1'
    size: 'F1'
    tier: 'Free'
  }
}

resource PikeCardsBotPlan 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'app'
  location: 'South Central US'
  name: 'PikeCardsBotPlan'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: false
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 1
    perSiteScaling: false
    reserved: false
    targetWorkerCount: 0
    targetWorkerSizeId: 0
    zoneRedundant: false
  }
  sku: {
    capacity: 0
    family: 'F'
    name: 'F1'
    size: 'F1'
    tier: 'Free'
  }
}

resource SouthCentralUSPlan 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'functionapp'
  location: 'South Central US'
  name: 'SouthCentralUSPlan'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: false
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 0
    perSiteScaling: false
    reserved: false
    targetWorkerCount: 0
    targetWorkerSizeId: 0
    zoneRedundant: false
  }
  sku: {
    capacity: 0
    family: 'Y'
    name: 'Y1'
    size: 'Y1'
    tier: 'Dynamic'
  }
}

resource CovanBot 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'api'
  location: 'South Central US'
  name: 'CovanBot'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: 'CE6E3171CF895029701B30D8A1D260EEF430B1DC4C90F4766DFF785D6DE1BCBC'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'covanbot.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'covanbot.scm.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: false
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: PikeCardsBot.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeCardsBot': 'empty'
  }
}

resource EmployeeChatBot 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'api'
  location: 'South Central US'
  name: 'EmployeeChatBot'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: 'CE6E3171CF895029701B30D8A1D260EEF430B1DC4C90F4766DFF785D6DE1BCBC'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'employeechatbot.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'employeechatbot.scm.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: false
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: PikeBot.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeBot': 'empty'
  }
}

resource HelloCovan 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'functionapp,botapp'
  location: 'South Central US'
  name: 'HelloCovan'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 1536
    customDomainVerificationId: 'CE6E3171CF895029701B30D8A1D260EEF430B1DC4C90F4766DFF785D6DE1BCBC'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'hellocovan.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'hellocovan.scm.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: false
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: SouthCentralUSPlan.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
}

resource Microsoft_Web_sites_PikeBot 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'api'
  location: 'South Central US'
  name: 'PikeBot'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: 'CE6E3171CF895029701B30D8A1D260EEF430B1DC4C90F4766DFF785D6DE1BCBC'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'pikebot.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'pikebot.scm.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: false
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: PikeBot.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeBot': 'empty'
  }
}

resource PikeBotNew 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'api'
  location: 'South Central US'
  name: 'PikeBotNew'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: 'CE6E3171CF895029701B30D8A1D260EEF430B1DC4C90F4766DFF785D6DE1BCBC'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'pikebotnew.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'pikebotnew.scm.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: false
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: PikeCardsBot.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeCardsBot': 'empty'
  }
}

resource Microsoft_Web_sites_PikeCardsBot 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'api'
  location: 'South Central US'
  name: 'PikeCardsBot'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: 'CE6E3171CF895029701B30D8A1D260EEF430B1DC4C90F4766DFF785D6DE1BCBC'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'pikecardsbot.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'pikecardsbot.scm.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: false
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: PikeCardsBotPlan.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeCardsBotPlan': 'empty'
  }
}

resource PikeFieldDirectory 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'api'
  location: 'South Central US'
  name: 'PikeFieldDirectory'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: 'CE6E3171CF895029701B30D8A1D260EEF430B1DC4C90F4766DFF785D6DE1BCBC'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'pikefielddirectory.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'pikefielddirectory.scm.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: false
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: PikeBot.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeBot': 'empty'
  }
}

resource PikeLuisBot 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'app,botapp'
  location: 'South Central US'
  name: 'PikeLuisBot'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: 'CE6E3171CF895029701B30D8A1D260EEF430B1DC4C90F4766DFF785D6DE1BCBC'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'pikeluisbot.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'pikeluisbot.scm.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: false
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: false
    scmSiteAlsoStopped: false
    serverFarmId: PikeBot.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: false
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
}

resource CovanBot_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: CovanBot
  location: 'South Central US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeCardsBot': 'empty'
  }
}

resource CovanBot_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: CovanBot
  location: 'South Central US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeCardsBot': 'empty'
  }
}

resource EmployeeChatBot_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: EmployeeChatBot
  location: 'South Central US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeBot': 'empty'
  }
}

resource EmployeeChatBot_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: EmployeeChatBot
  location: 'South Central US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeBot': 'empty'
  }
}

resource HelloCovan_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: HelloCovan
  location: 'South Central US'
  name: 'ftp'
  properties: {
    allow: true
  }
}

resource HelloCovan_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: HelloCovan
  location: 'South Central US'
  name: 'scm'
  properties: {
    allow: true
  }
}

resource PikeBot_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_PikeBot
  location: 'South Central US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeBot': 'empty'
  }
}

resource PikeBot_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_PikeBot
  location: 'South Central US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeBot': 'empty'
  }
}

resource PikeBotNew_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: PikeBotNew
  location: 'South Central US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeCardsBot': 'empty'
  }
}

resource PikeBotNew_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: PikeBotNew
  location: 'South Central US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeCardsBot': 'empty'
  }
}

resource PikeCardsBot_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_PikeCardsBot
  location: 'South Central US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeCardsBotPlan': 'empty'
  }
}

resource PikeCardsBot_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_PikeCardsBot
  location: 'South Central US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeCardsBotPlan': 'empty'
  }
}

resource PikeFieldDirectory_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: PikeFieldDirectory
  location: 'South Central US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeBot': 'empty'
  }
}

resource PikeFieldDirectory_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: PikeFieldDirectory
  location: 'South Central US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeBot': 'empty'
  }
}

resource PikeLuisBot_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: PikeLuisBot
  location: 'South Central US'
  name: 'ftp'
  properties: {
    allow: true
  }
}

resource PikeLuisBot_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: PikeLuisBot
  location: 'South Central US'
  name: 'scm'
  properties: {
    allow: true
  }
}

resource CovanBot_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: CovanBot
  location: 'South Central US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    apiDefinition: {
      url: 'https://covanbot.azurewebsites.net/swagger/docs/v1'
    }
    autoHealEnabled: false
    autoHealRules: {}
    azureStorageAccounts: {}
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
      'hostingstart.html'
    ]
    detailedErrorLoggingEnabled: false
    elasticWebAppScaleLimit: 0
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'AllAllowed'
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: false
    http20ProxyFlag: 0
    httpLoggingEnabled: false
    ipSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    phpVersion: '5.6'
    preWarmedInstanceCount: 0
    publishingUsername: '$CovanBot'
    remoteDebuggingEnabled: false
    requestTracingEnabled: false
    scmIpSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    scmIpSecurityRestrictionsUseMain: false
    scmMinTlsVersion: '1.0'
    scmType: 'None'
    use32BitWorkerProcess: true
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: false
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeCardsBot': 'empty'
  }
}

resource EmployeeChatBot_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: EmployeeChatBot
  location: 'South Central US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    apiDefinition: {
      url: 'https://employeechatbot.azurewebsites.net/swagger/docs/v1'
    }
    autoHealEnabled: false
    autoHealRules: {}
    azureStorageAccounts: {}
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
      'hostingstart.html'
    ]
    detailedErrorLoggingEnabled: false
    elasticWebAppScaleLimit: 0
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'AllAllowed'
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: false
    http20ProxyFlag: 0
    httpLoggingEnabled: false
    ipSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    minTlsVersion: '1.0'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    phpVersion: '5.6'
    preWarmedInstanceCount: 0
    publishingUsername: '$EmployeeChatBot'
    remoteDebuggingEnabled: false
    requestTracingEnabled: false
    scmIpSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    scmIpSecurityRestrictionsUseMain: false
    scmMinTlsVersion: '1.0'
    scmType: 'None'
    use32BitWorkerProcess: true
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: false
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeBot': 'empty'
  }
}

resource HelloCovan_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: HelloCovan
  location: 'South Central US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    autoHealEnabled: false
    autoHealRules: {}
    azureStorageAccounts: {}
    cors: {
      allowedOrigins: [
        'http://ic-devportal-local.azurewebsites.net'
        'https://ic-devportal-scratch.ic-ase-internal.p.azurewebsites.net'
        'https://ic-devportal-ppe.ic-ase-internal.p.azurewebsites.net'
        'https://ppe.botframework.com'
        'https://scratch.botframework.com'
        'https://dev.botframework.com'
      ]
      supportCredentials: false
    }
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
    ]
    detailedErrorLoggingEnabled: false
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'AllAllowed'
    functionAppScaleLimit: 0
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: false
    http20ProxyFlag: 0
    httpLoggingEnabled: false
    ipSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    minTlsVersion: '1.0'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publishingUsername: '$HelloCovan'
    remoteDebuggingEnabled: false
    requestTracingEnabled: false
    scmIpSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    scmIpSecurityRestrictionsUseMain: false
    scmMinTlsVersion: '1.0'
    scmType: 'None'
    use32BitWorkerProcess: true
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: false
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
}

resource PikeBot_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_PikeBot
  location: 'South Central US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    apiDefinition: {
      url: 'https://pikebot.azurewebsites.net/swagger/docs/v1'
    }
    autoHealEnabled: false
    autoHealRules: {}
    azureStorageAccounts: {}
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
      'hostingstart.html'
    ]
    detailedErrorLoggingEnabled: false
    elasticWebAppScaleLimit: 0
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'AllAllowed'
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: false
    http20ProxyFlag: 0
    httpLoggingEnabled: false
    ipSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    minTlsVersion: '1.0'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    phpVersion: '5.6'
    preWarmedInstanceCount: 0
    publishingUsername: '$PikeBot'
    remoteDebuggingEnabled: false
    requestTracingEnabled: false
    scmIpSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    scmIpSecurityRestrictionsUseMain: false
    scmMinTlsVersion: '1.0'
    scmType: 'None'
    use32BitWorkerProcess: true
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: false
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeBot': 'empty'
  }
}

resource PikeBotNew_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: PikeBotNew
  location: 'South Central US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    apiDefinition: {
      url: 'https://pikebotnew.azurewebsites.net/swagger/docs/v1'
    }
    autoHealEnabled: false
    autoHealRules: {}
    azureStorageAccounts: {}
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
      'hostingstart.html'
    ]
    detailedErrorLoggingEnabled: false
    elasticWebAppScaleLimit: 0
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'AllAllowed'
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: false
    http20ProxyFlag: 0
    httpLoggingEnabled: false
    ipSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    minTlsVersion: '1.0'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    phpVersion: '5.6'
    preWarmedInstanceCount: 0
    publishingUsername: '$PikeBotNew'
    remoteDebuggingEnabled: false
    requestTracingEnabled: false
    scmIpSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    scmIpSecurityRestrictionsUseMain: false
    scmMinTlsVersion: '1.0'
    scmType: 'None'
    use32BitWorkerProcess: true
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: false
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeCardsBot': 'empty'
  }
}

resource PikeCardsBot_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_PikeCardsBot
  location: 'South Central US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    apiDefinition: {
      url: 'https://pikecardsbot.azurewebsites.net/swagger/docs/v1'
    }
    autoHealEnabled: false
    autoHealRules: {}
    azureStorageAccounts: {}
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
      'hostingstart.html'
    ]
    detailedErrorLoggingEnabled: false
    elasticWebAppScaleLimit: 0
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'AllAllowed'
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: false
    http20ProxyFlag: 0
    httpLoggingEnabled: false
    ipSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    minTlsVersion: '1.0'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    phpVersion: '5.6'
    preWarmedInstanceCount: 0
    publishingUsername: '$PikeCardsBot'
    remoteDebuggingEnabled: false
    requestTracingEnabled: false
    scmIpSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    scmIpSecurityRestrictionsUseMain: false
    scmMinTlsVersion: '1.0'
    scmType: 'None'
    use32BitWorkerProcess: true
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: false
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeCardsBotPlan': 'empty'
  }
}

resource PikeFieldDirectory_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: PikeFieldDirectory
  location: 'South Central US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    apiDefinition: {
      url: 'https://pikefielddirectory.azurewebsites.net/swagger/docs/v1'
    }
    autoHealEnabled: false
    autoHealRules: {}
    azureStorageAccounts: {}
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
      'hostingstart.html'
    ]
    detailedErrorLoggingEnabled: false
    elasticWebAppScaleLimit: 0
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'AllAllowed'
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: false
    http20ProxyFlag: 0
    httpLoggingEnabled: false
    ipSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    minTlsVersion: '1.0'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    phpVersion: '5.6'
    preWarmedInstanceCount: 0
    publishingUsername: '$PikeFieldDirectory'
    remoteDebuggingEnabled: false
    requestTracingEnabled: false
    scmIpSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    scmIpSecurityRestrictionsUseMain: false
    scmMinTlsVersion: '1.0'
    scmType: 'None'
    use32BitWorkerProcess: true
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: false
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    'hidden-related:/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-BotFramework/providers/Microsoft.Web/serverfarms/PikeBot': 'empty'
  }
}

resource PikeLuisBot_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: PikeLuisBot
  location: 'South Central US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    autoHealEnabled: false
    autoHealRules: {}
    azureStorageAccounts: {}
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
      'hostingstart.html'
    ]
    detailedErrorLoggingEnabled: false
    elasticWebAppScaleLimit: 0
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'AllAllowed'
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: false
    http20ProxyFlag: 0
    httpLoggingEnabled: false
    ipSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 35
    managedPipelineMode: 'Integrated'
    minTlsVersion: '1.0'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    phpVersion: '5.6'
    preWarmedInstanceCount: 0
    publishingUsername: '$PikeLuisBot'
    remoteDebuggingEnabled: false
    requestTracingEnabled: false
    scmIpSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    scmIpSecurityRestrictionsUseMain: false
    scmMinTlsVersion: '1.0'
    scmType: 'None'
    use32BitWorkerProcess: true
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: false
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
}

resource CovanBot_covanbot_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: CovanBot
  location: 'South Central US'
  name: 'covanbot.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'CovanBot'
  }
}

resource EmployeeChatBot_employeechatbot_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: EmployeeChatBot
  location: 'South Central US'
  name: 'employeechatbot.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'EmployeeChatBot'
  }
}

resource HelloCovan_hellocovan_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: HelloCovan
  location: 'South Central US'
  name: 'hellocovan.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'HelloCovan'
  }
}

resource PikeBot_pikebot_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_PikeBot
  location: 'South Central US'
  name: 'pikebot.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'PikeBot'
  }
}

resource PikeBotNew_pikebotnew_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: PikeBotNew
  location: 'South Central US'
  name: 'pikebotnew.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'PikeBotNew'
  }
}

resource PikeCardsBot_pikecardsbot_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_PikeCardsBot
  location: 'South Central US'
  name: 'pikecardsbot.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'PikeCardsBot'
  }
}

resource PikeFieldDirectory_pikefielddirectory_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: PikeFieldDirectory
  location: 'South Central US'
  name: 'pikefielddirectory.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'PikeFieldDirectory'
  }
}

resource PikeLuisBot_pikeluisbot_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: PikeLuisBot
  location: 'South Central US'
  name: 'pikeluisbot.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'PikeLuisBot'
  }
}

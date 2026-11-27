// workloads/pike-edw/nonprod/CognitiveServicesRG/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'CognitiveServicesRG' (92131074-5bf6-47e5-bd01-73b0ec091748), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (39 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   39  app-insights-default: default smart-detection rules

resource failure_anomalies_pikechatbotdemo_ai 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - pikechatbotdemo-ai'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/pikeedwdev/providers/microsoft.insights/actiongroups/application%20insights%20smart%20detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/cognitiveservicesrg/providers/microsoft.insights/components/pikechatbotdemo-ai'
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource pikebotagent 'Microsoft.BotService/botServices@2023-09-15-preview' = {
  kind: 'sdk'
  location: 'global'
  name: 'pikebotagent'
  properties: {
    disableLocalAuth: false
    displayName: 'pikebotagent'
    endpoint: 'https://pikebotagent.azurewebsites.net/api/messages'
    iconUrl: 'https://docs.botframework.com/static/devportal/client/images/bot-framework-default.png'
    isCmekEnabled: false
    isStreamingSupported: false
    luisAppIds: []
    msaAppId: '092d025e-a408-434f-bc18-617588ac2363'
  }
  sku: {
    name: 'S1'
  }
}

resource Pikewebchartbotdemo 'Microsoft.BotService/botServices@2023-09-15-preview' = {
  kind: 'sdk'
  location: 'global'
  name: 'Pikewebchartbotdemo'
  properties: {
    developerAppInsightKey: 'b6185268-f017-49a4-85ca-16865fc0f900'
    developerAppInsightsApplicationId: '8c4af16c-91d6-4243-8fc0-e74a62653a33'
    disableLocalAuth: false
    displayName: 'Pikewebchartbotdemo'
    endpoint: 'https://pikewebchartbotdemo.azurewebsites.net/api/messages'
    iconUrl: 'https://docs.botframework.com/static/devportal/client/images/bot-framework-default.png'
    isCmekEnabled: false
    isStreamingSupported: false
    luisAppIds: []
    msaAppId: '08106cb6-60a1-4e35-bfbf-b9c3789c10a7'
  }
  sku: {
    name: 'F0'
  }
}

resource DukeImageprocess 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  kind: 'CustomVision.Training'
  location: 'eastus'
  name: 'DukeImageprocess'
  properties: {
    customSubDomainName: 'dukeimageprocess'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'S0'
  }
}

resource DukeImageprocess_Prediction 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  kind: 'CustomVision.Prediction'
  location: 'eastus'
  name: 'DukeImageprocess-Prediction'
  properties: {
    customSubDomainName: 'dukeimageprocess-prediction'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'S0'
  }
}

resource pikebotluis 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  kind: 'LUIS.Authoring'
  location: 'westus'
  name: 'pikebotluis'
  properties: {
    customSubDomainName: 'pikebotluis'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'F0'
  }
}

resource PikeFuse 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  kind: 'CognitiveServices'
  location: 'southcentralus'
  name: 'PikeFuse'
  properties: {
    apiProperties: {}
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'S0'
  }
}

resource Pike_OCR 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  kind: 'ComputerVision'
  location: 'eastus'
  name: 'Pike-OCR'
  properties: {
    customSubDomainName: 'pike-ocr'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'F0'
  }
}

resource safety 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  kind: 'CognitiveServices'
  location: 'southcentralus'
  name: 'safety'
  properties: {
    apiProperties: {}
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'S0'
  }
}

resource Speech2TextPOC 'Microsoft.CognitiveServices/accounts@2026-05-15-preview' = {
  kind: 'TextAnalytics'
  location: 'eastus'
  name: 'Speech2TextPOC'
  properties: {
    apiProperties: {}
    customSubDomainName: 'speech2textpoc'
    publicNetworkAccess: 'Enabled'
  }
  sku: {
    name: 'F0'
  }
}

resource OcrDataExtraction 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'centralus'
  name: 'OcrDataExtraction'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaWebAppExtensionCreate'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/ai_ocrdataextraction_c04cb523-6463-4c0d-9637-413676f229a9_managed/providers/Microsoft.OperationalInsights/workspaces/managed-OcrDataExtraction-ws'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource pike_form_recognizer 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'centralus'
  name: 'pike-form-recognizer'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    Request_Source: 'IbizaWebAppExtensionCreate'
    RetentionInDays: 90
    WorkspaceResourceId: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/ai_pike-form-recognizer_5f746fb9-6393-4396-8d9b-25e3ee950a38_managed/providers/Microsoft.OperationalInsights/workspaces/managed-pike-form-recognizer-ws'
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
}

resource Pikewebchartbotdemojv4txh 'microsoft.insights/components@2020-02-02' = {
  kind: 'web'
  location: 'eastus'
  name: 'Pikewebchartbotdemojv4txh'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'Disabled'
    RetentionInDays: 90
    publicNetworkAccessForIngestion: 'Enabled'
    publicNetworkAccessForQuery: 'Enabled'
  }
  tags: {
    'hidden-link:/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/CognitiveServicesRG/providers/Microsoft.BotService/botServices/Pikewebchartbotdemo': 'Resource'
    'hidden-link:/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/CognitiveServicesRG/providers/Microsoft.Web/sites/pikewebchartbotdemo': 'Resource'
  }
}

resource ASP_CognitiveServicesRG_8441 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'app'
  location: 'Central US'
  name: 'ASP-CognitiveServicesRG-8441'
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
    capacity: 1
    family: 'Pv2'
    name: 'P1v2'
    size: 'P1v2'
    tier: 'PremiumV2'
  }
}

resource Pikechatbotdemo 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'app'
  location: 'West US'
  name: 'Pikechatbotdemo'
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
    capacity: 1
    family: 'S'
    name: 'S1'
    size: 'S1'
    tier: 'Standard'
  }
}

resource Microsoft_Web_sites_pikebotagent 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'app'
  location: 'East US 2'
  name: 'pikebotagent'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: '193C01480E4F1119BC22F9CE46D38267AB772D831FA460CA604238D45FCF9F37'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'pikebotagent.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'pikebotagent.scm.azurewebsites.net'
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
    serverFarmId: '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/Dev1/providers/Microsoft.Web/serverfarms/EastUs2Plan'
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

resource failure_anomalies_ocrdataextraction 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - ocrdataextraction'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/pikeedwdev/providers/microsoft.insights/actiongroups/application insights smart detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      OcrDataExtraction.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource failure_anomalies_pike_form_recognizer 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - pike-form-recognizer'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/pikeedwdev/providers/microsoft.insights/actiongroups/application insights smart detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      pike_form_recognizer.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource failure_anomalies_pikewebchartbotdemojv4txh 'microsoft.alertsmanagement/smartdetectoralertrules@2021-04-01' = {
  location: 'global'
  name: 'failure anomalies - pikewebchartbotdemojv4txh'
  properties: {
    actionGroups: {
      groupIds: [
        '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourcegroups/pikeedwdev/providers/microsoft.insights/actiongroups/application%20insights%20smart%20detection'
      ]
    }
    description: 'Failure Anomalies notifies you of an unusual rise in the rate of failed HTTP requests or dependency calls.'
    detector: {
      id: 'FailureAnomaliesDetector'
    }
    frequency: 'PT1M'
    scope: [
      Pikewebchartbotdemojv4txh.id
    ]
    severity: 'Sev3'
    state: 'Enabled'
  }
}

resource pikebotagent_DirectLineChannel 'Microsoft.BotService/botServices/channels@2023-09-15-preview' = {
  parent: pikebotagent
  location: 'global'
  name: 'DirectLineChannel'
  properties: {
    channelName: 'DirectLineChannel'
    etag: 'W/"6a8be6a47b07c771d82636701e13bd9f9/29/2026 11:05:38 PM"'
    location: 'global'
    properties: {
      DirectLineEmbedCode: null
      extensionKey1: null
      extensionKey2: null
      isEnabled: true
      sites: [
        {
          appId: null
          isBlockUserUploadEnabled: false
          isDetailedLoggingEnabled: null
          isEnabled: true
          isEndpointParametersEnabled: null
          isNoStorageEnabled: null
          isSecureSiteEnabled: false
          isTokenEnabled: false
          isV1Enabled: true
          isV3Enabled: true
          key: null
          key1LastUpdated: null
          key2: null
          key2LastUpdated: null
          siteId: 'JFI_rlbC82Y'
          siteName: 'Default Site'
          tenantId: null
          trustedOrigins: null
        }
      ]
    }
    provisioningState: 'Succeeded'
  }
}

resource pikebotagent_MsTeamsChannel 'Microsoft.BotService/botServices/channels@2023-09-15-preview' = {
  parent: pikebotagent
  location: 'global'
  name: 'MsTeamsChannel'
  properties: {
    channelName: 'MsTeamsChannel'
    etag: 'W/"56b96b755b8886c8aa9b0676c1489f1e9/29/2026 11:05:38 PM"'
    location: 'global'
    properties: {
      acceptedTerms: true
      callingWebhook: null
      deploymentEnvironment: 'CommercialDeployment'
      enableCalling: false
      incomingCallRoute: 'graphPma'
      isEnabled: true
      isTeamsIvrEnabled: false
    }
    provisioningState: 'Succeeded'
  }
}

resource pikebotagent_WebChatChannel 'Microsoft.BotService/botServices/channels@2023-09-15-preview' = {
  parent: pikebotagent
  location: 'global'
  name: 'WebChatChannel'
  properties: {
    channelName: 'WebChatChannel'
    etag: 'W/"3a18810436f9d068dda2bc240971186a9/29/2026 11:05:38 PM"'
    location: 'global'
    properties: {
      isEnabled: true
      sites: [
        {
          appId: null
          isBlockUserUploadEnabled: false
          isDetailedLoggingEnabled: null
          isEnabled: true
          isEndpointParametersEnabled: null
          isNoStorageEnabled: null
          isTokenEnabled: false
          isWebChatSpeechEnabled: null
          isWebchatPreviewEnabled: true
          key: null
          key1LastUpdated: null
          key2: null
          key2LastUpdated: null
          siteId: 'vT57xN59rzM'
          siteName: 'Default Site'
          tenantId: null
        }
      ]
      webChatEmbedCode: null
    }
    provisioningState: 'Succeeded'
  }
}

resource Pikewebchartbotdemo_DirectLineChannel 'Microsoft.BotService/botServices/channels@2023-09-15-preview' = {
  parent: Pikewebchartbotdemo
  location: 'global'
  name: 'DirectLineChannel'
  properties: {
    channelName: 'DirectLineChannel'
    etag: 'W/"2b3f8b21f42d9c5972141ee5b1fe8c2e9/29/2026 11:05:38 PM"'
    location: 'global'
    properties: {
      DirectLineEmbedCode: null
      extensionKey1: null
      extensionKey2: null
      isEnabled: true
      sites: [
        {
          appId: null
          isBlockUserUploadEnabled: false
          isDetailedLoggingEnabled: null
          isEnabled: true
          isEndpointParametersEnabled: null
          isNoStorageEnabled: null
          isSecureSiteEnabled: false
          isTokenEnabled: false
          isV1Enabled: true
          isV3Enabled: true
          key: null
          key1LastUpdated: null
          key2: null
          key2LastUpdated: null
          siteId: 'p0tiYth5RfA'
          siteName: 'Default Site'
          tenantId: null
          trustedOrigins: null
        }
      ]
    }
    provisioningState: 'Succeeded'
  }
}

resource Pikewebchartbotdemo_MsTeamsChannel 'Microsoft.BotService/botServices/channels@2023-09-15-preview' = {
  parent: Pikewebchartbotdemo
  location: 'global'
  name: 'MsTeamsChannel'
  properties: {
    channelName: 'MsTeamsChannel'
    etag: 'W/"56b96b755b8886c8aa9b0676c1489f1e9/29/2026 11:05:38 PM"'
    location: 'global'
    properties: {
      acceptedTerms: true
      callingWebhook: null
      deploymentEnvironment: 'CommercialDeployment'
      enableCalling: false
      incomingCallRoute: 'graphPma'
      isEnabled: true
      isTeamsIvrEnabled: false
    }
    provisioningState: 'Succeeded'
  }
}

resource Pikewebchartbotdemo_WebChatChannel 'Microsoft.BotService/botServices/channels@2023-09-15-preview' = {
  parent: Pikewebchartbotdemo
  location: 'global'
  name: 'WebChatChannel'
  properties: {
    channelName: 'WebChatChannel'
    etag: 'W/"d834104f8f41d3113acd5790228c2e889/29/2026 11:05:38 PM"'
    location: 'global'
    properties: {
      isEnabled: true
      sites: [
        {
          appId: null
          isBlockUserUploadEnabled: false
          isDetailedLoggingEnabled: null
          isEnabled: true
          isEndpointParametersEnabled: null
          isNoStorageEnabled: null
          isTokenEnabled: false
          isWebChatSpeechEnabled: null
          isWebchatPreviewEnabled: true
          key: null
          key1LastUpdated: null
          key2: null
          key2LastUpdated: null
          siteId: 'LOo4CLSCinY'
          siteName: 'Default Site'
          tenantId: null
        }
      ]
      webChatEmbedCode: null
    }
    provisioningState: 'Succeeded'
  }
}

resource Microsoft_Web_sites_OcrDataExtraction 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'app'
  location: 'Central US'
  name: 'OcrDataExtraction'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: '193C01480E4F1119BC22F9CE46D38267AB772D831FA460CA604238D45FCF9F37'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'ocrdataextraction.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'ocrdataextraction.scm.azurewebsites.net'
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
    serverFarmId: ASP_CognitiveServicesRG_8441.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: true
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
}

resource Microsoft_Web_sites_pike_form_recognizer 'Microsoft.Web/sites@2024-11-01' = {
  kind: 'app'
  location: 'Central US'
  name: 'pike-form-recognizer'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: '193C01480E4F1119BC22F9CE46D38267AB772D831FA460CA604238D45FCF9F37'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'pike-form-recognizer.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'pike-form-recognizer.scm.azurewebsites.net'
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
    serverFarmId: ASP_CognitiveServicesRG_8441.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: true
      functionAppScaleLimit: 0
      http20Enabled: false
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    'hidden-link: /app-insights-resource-id': '/subscriptions/92131074-5bf6-47e5-bd01-73b0ec091748/resourceGroups/CognitiveServicesRG/providers/microsoft.insights/components/pike-form-recognizer'
  }
}

resource Microsoft_Web_sites_pikewebchartbotdemo'Microsoft.Web/sites@2024-11-01' = {
  kind: 'app'
  location: 'West US'
  name: 'pikewebchartbotdemo'
  properties: {
    clientAffinityEnabled: true
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: '193C01480E4F1119BC22F9CE46D38267AB772D831FA460CA604238D45FCF9F37'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'pikewebchartbotdemo.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'pikewebchartbotdemo.scm.azurewebsites.net'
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
    serverFarmId: Pikechatbotdemo.id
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

resource OcrDataExtraction_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_OcrDataExtraction
  location: 'Central US'
  name: 'ftp'
  properties: {
    allow: true
  }
}

resource OcrDataExtraction_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_OcrDataExtraction
  location: 'Central US'
  name: 'scm'
  properties: {
    allow: true
  }
}

resource pikebotagent_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_pikebotagent
  location: 'East US 2'
  name: 'ftp'
  properties: {
    allow: true
  }
}

resource pikebotagent_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_pikebotagent
  location: 'East US 2'
  name: 'scm'
  properties: {
    allow: true
  }
}

resource pike_form_recognizer_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_pike_form_recognizer
  location: 'Central US'
  name: 'ftp'
  properties: {
    allow: true
  }
}

resource pike_form_recognizer_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_pike_form_recognizer
  location: 'Central US'
  name: 'scm'
  properties: {
    allow: true
  }
}

resource pikewebchartbotdemo_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_pikewebchartbotdemo
  location: 'West US'
  name: 'ftp'
  properties: {
    allow: true
  }
}

resource pikewebchartbotdemo_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: Microsoft_Web_sites_pikewebchartbotdemo
  location: 'West US'
  name: 'scm'
  properties: {
    allow: true
  }
}

resource OcrDataExtraction_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_OcrDataExtraction
  location: 'Central US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: true
    autoHealEnabled: false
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
    preWarmedInstanceCount: 0
    publishingUsername: '$OcrDataExtraction'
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
        preloadEnabled: true
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
}

resource pikebotagent_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_pikebotagent
  location: 'East US 2'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    autoHealEnabled: false
    azureStorageAccounts: {}
    cors: {
      allowedOrigins: [
        'https://portal.azure.com'
        'https://botservice.hosting.portal.azure.net'
        'https://botservice-ms.hosting.portal.azure.net'
        'https://hosting.onecloud.azure-test.net/'
        'https://botservice.hosting.portal.azure.net'
        '*'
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
    publishingUsername: '$pikebotagent'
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
    webSocketsEnabled: true
  }
}

resource pike_form_recognizer_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_pike_form_recognizer
  location: 'Central US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: true
    autoHealEnabled: false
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
    preWarmedInstanceCount: 0
    publishingUsername: '$pike-form-recognizer'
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
        preloadEnabled: true
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
}

resource pikewebchartbotdemo_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: Microsoft_Web_sites_pikewebchartbotdemo
  location: 'West US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: false
    autoHealEnabled: false
    azureStorageAccounts: {}
    cors: {
      allowedOrigins: [
        'https://portal.azure.com'
        'https://botservice.hosting.portal.azure.net'
        'https://botservice-ms.hosting.portal.azure.net'
        'https://hosting.onecloud.azure-test.net/'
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
    publishingUsername: '$pikewebchartbotdemo'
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
    webSocketsEnabled: true
  }
}

resource OcrDataExtraction_ocrdataextraction_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_OcrDataExtraction
  location: 'Central US'
  name: 'ocrdataextraction.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'OcrDataExtraction'
  }
}

resource pikebotagent_pikebotagent_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_pikebotagent
  location: 'East US 2'
  name: 'pikebotagent.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'pikebotagent'
  }
}

resource pike_form_recognizer_pike_form_recognizer_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_pike_form_recognizer
  location: 'Central US'
  name: 'pike-form-recognizer.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'pike-form-recognizer'
  }
}

resource pikewebchartbotdemo_pikewebchartbotdemo_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: Microsoft_Web_sites_pikewebchartbotdemo
  location: 'West US'
  name: 'pikewebchartbotdemo.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'pikewebchartbotdemo'
  }
}

resource pikebotagent_Microsoft_AspNetCore_AzureAppServices_SiteExtension 'Microsoft.Web/sites/siteextensions@2024-11-01' = {
  parent: Microsoft_Web_sites_pikebotagent
  location: 'East US 2'
  name: 'Microsoft.AspNetCore.AzureAppServices.SiteExtension'
}

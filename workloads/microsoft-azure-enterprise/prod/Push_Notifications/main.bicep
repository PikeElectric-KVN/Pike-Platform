// workloads/microsoft-azure-enterprise/prod/Push_Notifications/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Push_Notifications' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource Dev_iOS_Push 'Microsoft.NotificationHubs/namespaces@2023-10-01-preview' = {
  location: 'East US 2'
  name: 'Dev-iOS-Push'
  properties: {
    namespaceType: 'NotificationHub'
    networkAcls: {}
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    status: 'Created'
    zoneRedundancy: 'Disabled'
  }
  sku: {
    name: 'Free'
  }
}

resource iospush 'Microsoft.NotificationHubs/namespaces@2023-10-01-preview' = {
  location: 'East US 2'
  name: 'iospush'
  properties: {
    namespaceType: 'NotificationHub'
    networkAcls: {}
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    status: 'Created'
    zoneRedundancy: 'Disabled'
  }
  sku: {
    name: 'Free'
  }
}

resource SkillsAssessmentDev 'Microsoft.NotificationHubs/namespaces@2023-10-01-preview' = {
  location: 'East US 2'
  name: 'SkillsAssessmentDev'
  properties: {
    namespaceType: 'NotificationHub'
    networkAcls: {}
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    status: 'Created'
    zoneRedundancy: 'Disabled'
  }
  sku: {
    name: 'Free'
  }
}

resource Dev_iOS_Push_RootManageSharedAccessKey 'Microsoft.NotificationHubs/namespaces/authorizationRules@2023-10-01-preview' = {
  parent: Dev_iOS_Push
  name: 'RootManageSharedAccessKey'
  properties: {
    rights: [
      'Manage'
      'Listen'
      'Send'
    ]
  }
}

resource iospush_RootManageSharedAccessKey 'Microsoft.NotificationHubs/namespaces/authorizationRules@2023-10-01-preview' = {
  parent: iospush
  name: 'RootManageSharedAccessKey'
  properties: {
    rights: [
      'Manage'
      'Listen'
      'Send'
    ]
  }
}

resource SkillsAssessmentDev_RootManageSharedAccessKey 'Microsoft.NotificationHubs/namespaces/authorizationRules@2023-10-01-preview' = {
  parent: SkillsAssessmentDev
  name: 'RootManageSharedAccessKey'
  properties: {
    rights: [
      'Manage'
      'Listen'
      'Send'
    ]
  }
}

resource dev_ios_push_dev 'Microsoft.NotificationHubs/namespaces/notificationHubs@2023-10-01-preview' = {
  location: 'East US 2'
  name: 'dev-ios-push/dev'
  properties: {
    name: 'dev'
    registrationTtl: '10675199.02:48:05.4775807'
  }
  dependsOn: [
    Dev_iOS_Push
  ]
}

resource iospush_ios_push 'Microsoft.NotificationHubs/namespaces/notificationHubs@2023-10-01-preview' = {
  parent: iospush
  location: 'East US 2'
  name: 'ios_push'
  properties: {
    name: 'ios_push'
    registrationTtl: '10675199.02:48:05.4775807'
  }
}

resource skillsassessmentdev_skillsassessmentdev 'Microsoft.NotificationHubs/namespaces/notificationHubs@2023-10-01-preview' = {
  location: 'East US 2'
  name: 'skillsassessmentdev/skillsassessmentdev'
  properties: {
    name: 'skillsassessmentdev'
    registrationTtl: '10675199.02:48:05.4775807'
  }
  dependsOn: [
    SkillsAssessmentDev
  ]
}

resource dev_ios_push_dev_DefaultFullSharedAccessSignature 'Microsoft.NotificationHubs/namespaces/notificationHubs/authorizationRules@2023-10-01-preview' = {
  parent: dev_ios_push_dev
  name: 'DefaultFullSharedAccessSignature'
  properties: {
    rights: [
      'Manage'
      'Listen'
      'Send'
    ]
  }
  dependsOn: [
    Dev_iOS_Push
  ]
}

resource dev_ios_push_dev_DefaultListenSharedAccessSignature 'Microsoft.NotificationHubs/namespaces/notificationHubs/authorizationRules@2023-10-01-preview' = {
  parent: dev_ios_push_dev
  name: 'DefaultListenSharedAccessSignature'
  properties: {
    rights: [
      'Listen'
    ]
  }
  dependsOn: [
    Dev_iOS_Push
  ]
}

resource iospush_ios_push_DefaultFullSharedAccessSignature 'Microsoft.NotificationHubs/namespaces/notificationHubs/authorizationRules@2023-10-01-preview' = {
  parent: iospush_ios_push
  name: 'DefaultFullSharedAccessSignature'
  properties: {
    rights: [
      'Manage'
      'Listen'
      'Send'
    ]
  }
  dependsOn: [
    iospush
  ]
}

resource iospush_ios_push_DefaultListenSharedAccessSignature 'Microsoft.NotificationHubs/namespaces/notificationHubs/authorizationRules@2023-10-01-preview' = {
  parent: iospush_ios_push
  name: 'DefaultListenSharedAccessSignature'
  properties: {
    rights: [
      'Listen'
    ]
  }
  dependsOn: [
    iospush
  ]
}

resource skillsassessmentdev_skillsassessmentdev_DefaultFullSharedAccessSignature 'Microsoft.NotificationHubs/namespaces/notificationHubs/authorizationRules@2023-10-01-preview' = {
  parent: skillsassessmentdev_skillsassessmentdev
  name: 'DefaultFullSharedAccessSignature'
  properties: {
    rights: [
      'Manage'
      'Listen'
      'Send'
    ]
  }
  dependsOn: [
    SkillsAssessmentDev
  ]
}

resource skillsassessmentdev_skillsassessmentdev_DefaultListenSharedAccessSignature 'Microsoft.NotificationHubs/namespaces/notificationHubs/authorizationRules@2023-10-01-preview' = {
  parent: skillsassessmentdev_skillsassessmentdev
  name: 'DefaultListenSharedAccessSignature'
  properties: {
    rights: [
      'Listen'
    ]
  }
  dependsOn: [
    SkillsAssessmentDev
  ]
}

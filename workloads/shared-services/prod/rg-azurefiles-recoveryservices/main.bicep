// workloads/shared-services/prod/rg-azurefiles-recoveryservices/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-azurefiles-recoveryservices' (dd3b0df5-64b5-4957-91d9-460799751de0), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource rsv_azurefiles 'Microsoft.RecoveryServices/vaults@2026-05-31-preview' = {
  location: 'eastus'
  name: 'rsv-azurefiles'
  properties: {
    publicNetworkAccess: 'Enabled'
    redundancySettings: {
      crossRegionRestore: 'Disabled'
      standardTierStorageRedundancy: 'GeoRedundant'
    }
    restoreSettings: {
      crossSubscriptionRestoreSettings: {
        crossSubscriptionRestoreState: 'Enabled'
      }
    }
    securitySettings: {
      immutabilitySettings: {
        state: 'Disabled'
      }
      softDeleteSettings: {
        enhancedSecurityState: 'Enabled'
        softDeleteRetentionPeriodInDays: 14
        softDeleteState: 'Enabled'
      }
      sourceScanConfiguration: {
        state: 'Disabled'
      }
    }
  }
  sku: {
    name: 'RS0'
    tier: 'Standard'
  }
}

resource rsv_azurefiles_AzureFiles_Snapshot 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: rsv_azurefiles
  name: 'AzureFiles-Snapshot'
  properties: {
    backupManagementType: 'AzureStorage'
    protectedItemsCount: 0
    retentionPolicy: {
      dailySchedule: {
        retentionDuration: {
          count: 45
          durationType: 'Days'
        }
        retentionTimes: [
          '2025-10-01T18:00:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
    }
    schedulePolicy: {
      hourlySchedule: {
        interval: 4
        scheduleWindowDuration: 12
        scheduleWindowStartTime: '2025-10-01T06:00:00Z'
      }
      schedulePolicyType: 'SimpleSchedulePolicy'
      scheduleRunFrequency: 'Hourly'
      scheduleWeeklyFrequency: 0
    }
    timeZone: 'Eastern Standard Time'
    workLoadType: 'AzureFileShare'
  }
}

resource rsv_azurefiles_DefaultPolicy 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: rsv_azurefiles
  name: 'DefaultPolicy'
  properties: {
    backupManagementType: 'AzureIaasVM'
    instantRPDetails: {}
    instantRpRetentionRangeInDays: 2
    policyType: 'V1'
    protectedItemsCount: 0
    retentionPolicy: {
      dailySchedule: {
        retentionDuration: {
          count: 30
          durationType: 'Days'
        }
        retentionTimes: [
          '2025-10-01T01:00:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
    }
    schedulePolicy: {
      schedulePolicyType: 'SimpleSchedulePolicy'
      scheduleRunFrequency: 'Daily'
      scheduleRunTimes: [
        '2025-10-01T01:00:00Z'
      ]
      scheduleWeeklyFrequency: 0
    }
    timeZone: 'UTC'
  }
}

resource rsv_azurefiles_EnhancedPolicy 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: rsv_azurefiles
  name: 'EnhancedPolicy'
  properties: {
    backupManagementType: 'AzureIaasVM'
    instantRPDetails: {}
    instantRpRetentionRangeInDays: 2
    policyType: 'V2'
    protectedItemsCount: 0
    retentionPolicy: {
      dailySchedule: {
        retentionDuration: {
          count: 30
          durationType: 'Days'
        }
        retentionTimes: [
          '2025-10-01T08:00:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
    }
    schedulePolicy: {
      hourlySchedule: {
        interval: 4
        scheduleWindowDuration: 12
        scheduleWindowStartTime: '2025-10-01T08:00:00Z'
      }
      schedulePolicyType: 'SimpleSchedulePolicyV2'
      scheduleRunFrequency: 'Hourly'
    }
    timeZone: 'UTC'
  }
}

resource rsv_azurefiles_HourlyLogBackup 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: rsv_azurefiles
  name: 'HourlyLogBackup'
  properties: {
    backupManagementType: 'AzureWorkload'
    protectedItemsCount: 0
    settings: {
      isCompression: false
      issqlcompression: false
      timeZone: 'UTC'
    }
    subProtectionPolicy: [
      {
        policyType: 'Full'
        retentionPolicy: {
          dailySchedule: {
            retentionDuration: {
              count: 30
              durationType: 'Days'
            }
            retentionTimes: [
              '2025-10-01T01:00:00Z'
            ]
          }
          retentionPolicyType: 'LongTermRetentionPolicy'
        }
        schedulePolicy: {
          schedulePolicyType: 'SimpleSchedulePolicy'
          scheduleRunFrequency: 'Daily'
          scheduleRunTimes: [
            '2025-10-01T01:00:00Z'
          ]
          scheduleWeeklyFrequency: 0
        }
      }
      {
        policyType: 'Log'
        retentionPolicy: {
          retentionDuration: {
            count: 30
            durationType: 'Days'
          }
          retentionPolicyType: 'SimpleRetentionPolicy'
        }
        schedulePolicy: {
          scheduleFrequencyInMins: 60
          schedulePolicyType: 'LogSchedulePolicy'
        }
      }
    ]
    workLoadType: 'SQLDataBase'
  }
}

resource rsv_azurefiles_defaultAlertSetting 'Microsoft.RecoveryServices/vaults/replicationAlertSettings@2026-05-31-preview' = {
  parent: rsv_azurefiles
  name: 'defaultAlertSetting'
  properties: {
    customEmailAddresses: []
    sendToOwners: 'DoNotSend'
  }
}

resource rsv_azurefiles_default 'Microsoft.RecoveryServices/vaults/replicationVaultSettings@2026-05-31-preview' = {
  parent: rsv_azurefiles
  name: 'default'
  properties: {}
}

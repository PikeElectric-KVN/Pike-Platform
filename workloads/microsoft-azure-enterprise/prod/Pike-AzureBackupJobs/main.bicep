// workloads/microsoft-azure-enterprise/prod/Pike-AzureBackupJobs/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Pike-AzureBackupJobs' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource AzureBackupJobs 'Microsoft.RecoveryServices/vaults@2026-05-31-preview' = {
  location: 'eastus'
  name: 'AzureBackupJobs'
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

resource AzureBackupJobs_Daily_90DayRetention 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: AzureBackupJobs
  name: 'Daily-90DayRetention'
  properties: {
    backupManagementType: 'AzureIaasVM'
    instantRPDetails: {}
    instantRpRetentionRangeInDays: 2
    protectedItemsCount: 0
    retentionPolicy: {
      dailySchedule: {
        retentionDuration: {
          count: 90
          durationType: 'Days'
        }
        retentionTimes: [
          '2017-04-10T05:00:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
    }
    schedulePolicy: {
      schedulePolicyType: 'SimpleSchedulePolicy'
      scheduleRunFrequency: 'Daily'
      scheduleRunTimes: [
        '2017-04-10T05:00:00Z'
      ]
      scheduleWeeklyFrequency: 0
    }
  }
}

resource AzureBackupJobs_DefaultPolicy 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: AzureBackupJobs
  name: 'DefaultPolicy'
  properties: {
    backupManagementType: 'AzureIaasVM'
    instantRPDetails: {}
    instantRpRetentionRangeInDays: 2
    protectedItemsCount: 0
    retentionPolicy: {
      dailySchedule: {
        retentionDuration: {
          count: 30
          durationType: 'Days'
        }
        retentionTimes: [
          '2017-10-28T01:30:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
    }
    schedulePolicy: {
      schedulePolicyType: 'SimpleSchedulePolicy'
      scheduleRunFrequency: 'Daily'
      scheduleRunTimes: [
        '2017-10-28T01:30:00Z'
      ]
      scheduleWeeklyFrequency: 0
    }
  }
}

resource AzureBackupJobs_EnhancedPolicy_mcc08qz3 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: AzureBackupJobs
  name: 'EnhancedPolicy-mcc08qz3'
  properties: {
    backupManagementType: 'AzureIaasVM'
    instantRPDetails: {}
    instantRpRetentionRangeInDays: 7
    policyType: 'V2'
    protectedItemsCount: 0
    retentionPolicy: {
      dailySchedule: {
        retentionDuration: {
          count: 30
          durationType: 'Days'
        }
        retentionTimes: [
          '2025-06-26T03:00:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
    }
    schedulePolicy: {
      hourlySchedule: {
        interval: 4
        scheduleWindowDuration: 12
        scheduleWindowStartTime: '2021-07-26T08:00:00Z'
      }
      schedulePolicyType: 'SimpleSchedulePolicyV2'
      scheduleRunFrequency: 'Hourly'
    }
    timeZone: 'UTC'
  }
}

resource AzureBackupJobs_HourlyLogBackup 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: AzureBackupJobs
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
              '2017-11-07T01:00:00Z'
            ]
          }
          retentionPolicyType: 'LongTermRetentionPolicy'
        }
        schedulePolicy: {
          schedulePolicyType: 'SimpleSchedulePolicy'
          scheduleRunFrequency: 'Daily'
          scheduleRunTimes: [
            '2017-11-07T01:00:00Z'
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

resource AzureBackupJobs_defaultAlertSetting 'Microsoft.RecoveryServices/vaults/replicationAlertSettings@2026-05-31-preview' = {
  parent: AzureBackupJobs
  name: 'defaultAlertSetting'
  properties: {
    customEmailAddresses: []
    sendToOwners: 'DoNotSend'
  }
}

resource AzureBackupJobs_default 'Microsoft.RecoveryServices/vaults/replicationVaultSettings@2026-05-31-preview' = {
  parent: AzureBackupJobs
  name: 'default'
  properties: {}
}

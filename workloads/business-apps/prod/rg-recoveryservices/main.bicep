// workloads/business-apps/prod/rg-recoveryservices/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-recoveryservices' (87f4a1d8-571b-4676-b2c8-42b7c0d75cf5), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource rsv_businessapps 'Microsoft.RecoveryServices/vaults@2026-05-31-preview' = {
  location: 'eastus'
  name: 'rsv-businessapps'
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

resource rsv_businessapps_DefaultPolicy 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: rsv_businessapps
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
          '2025-12-17T13:30:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
    }
    schedulePolicy: {
      schedulePolicyType: 'SimpleSchedulePolicy'
      scheduleRunFrequency: 'Daily'
      scheduleRunTimes: [
        '2025-12-17T13:30:00Z'
      ]
      scheduleWeeklyFrequency: 0
    }
    timeZone: 'UTC'
  }
}

resource rsv_businessapps_EnhancedPolicy 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: rsv_businessapps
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
          '2025-12-17T08:00:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
    }
    schedulePolicy: {
      hourlySchedule: {
        interval: 4
        scheduleWindowDuration: 12
        scheduleWindowStartTime: '2025-12-17T08:00:00Z'
      }
      schedulePolicyType: 'SimpleSchedulePolicyV2'
      scheduleRunFrequency: 'Hourly'
    }
    timeZone: 'UTC'
  }
}

resource rsv_businessapps_HourlyLogBackup 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: rsv_businessapps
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
              '2025-12-17T13:30:00Z'
            ]
          }
          retentionPolicyType: 'LongTermRetentionPolicy'
        }
        schedulePolicy: {
          schedulePolicyType: 'SimpleSchedulePolicy'
          scheduleRunFrequency: 'Daily'
          scheduleRunTimes: [
            '2025-12-17T13:30:00Z'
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

resource rsv_businessapps_VMPolicy 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: rsv_businessapps
  name: 'VMPolicy'
  properties: {
    backupManagementType: 'AzureIaasVM'
    instantRPDetails: {
      azureBackupRGNamePrefix: 'rg-recoverypoints'
    }
    instantRpRetentionRangeInDays: 7
    policyType: 'V2'
    protectedItemsCount: 0
    retentionPolicy: {
      dailySchedule: {
        retentionDuration: {
          count: 45
          durationType: 'Days'
        }
        retentionTimes: [
          '2025-12-16T06:00:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
    }
    schedulePolicy: {
      hourlySchedule: {
        interval: 4
        scheduleWindowDuration: 24
        scheduleWindowStartTime: '2025-12-16T06:00:00Z'
      }
      schedulePolicyType: 'SimpleSchedulePolicyV2'
      scheduleRunFrequency: 'Hourly'
    }
    timeZone: 'Eastern Standard Time'
  }
}

resource rsv_businessapps_defaultAlertSetting 'Microsoft.RecoveryServices/vaults/replicationAlertSettings@2026-05-31-preview' = {
  parent: rsv_businessapps
  name: 'defaultAlertSetting'
  properties: {
    customEmailAddresses: []
    sendToOwners: 'DoNotSend'
  }
}

resource rsv_businessapps_default 'Microsoft.RecoveryServices/vaults/replicationVaultSettings@2026-05-31-preview' = {
  parent: rsv_businessapps
  name: 'default'
  properties: {}
}

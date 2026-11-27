// workloads/microsoft-azure-enterprise/prod/Development/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Development' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (23 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   23  inline-duplicate: also declared inline in its parent; the inline form is kept

resource ASG_ADDMZDEV 'Microsoft.Network/applicationSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ASG-ADDMZDEV'
  properties: {}
}

resource ASG_FILEDMZDEV 'Microsoft.Network/applicationSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ASG-FILEDMZDEV'
  properties: {}
}

resource ASG_SQLDMZDEV 'Microsoft.Network/applicationSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ASG-SQLDMZDEV'
  properties: {}
}

resource ASG_WEBDMZDEV 'Microsoft.Network/applicationSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'ASG-WEBDMZDEV'
  properties: {}
}

resource AFS_DMZDEV_Backup 'Microsoft.RecoveryServices/vaults@2026-05-31-preview' = {
  location: 'eastus'
  name: 'AFS-DMZDEV-Backup'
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

resource AFS_DMZDEV_Backup_DefaultPolicy 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: AFS_DMZDEV_Backup
  name: 'DefaultPolicy'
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
          '2019-01-22T23:30:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
    }
    schedulePolicy: {
      schedulePolicyType: 'SimpleSchedulePolicy'
      scheduleRunFrequency: 'Daily'
      scheduleRunTimes: [
        '2019-01-22T23:30:00Z'
      ]
      scheduleWeeklyFrequency: 0
    }
    timeZone: 'Eastern Standard Time'
  }
}

resource AFS_DMZDEV_Backup_DefaultPolicy2 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: AFS_DMZDEV_Backup
  name: 'DefaultPolicy2'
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
          '2019-01-24T03:00:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
    }
    schedulePolicy: {
      schedulePolicyType: 'SimpleSchedulePolicy'
      scheduleRunFrequency: 'Daily'
      scheduleRunTimes: [
        '2019-01-24T03:00:00Z'
      ]
      scheduleWeeklyFrequency: 0
    }
    timeZone: 'Eastern Standard Time'
  }
}

resource AFS_DMZDEV_Backup_FileSharePolicy 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: AFS_DMZDEV_Backup
  name: 'FileSharePolicy'
  properties: {
    backupManagementType: 'AzureStorage'
    protectedItemsCount: 0
    retentionPolicy: {
      dailySchedule: {
        retentionDuration: {
          count: 90
          durationType: 'Days'
        }
        retentionTimes: [
          '2019-01-22T01:00:00Z'
        ]
      }
      retentionPolicyType: 'LongTermRetentionPolicy'
    }
    schedulePolicy: {
      schedulePolicyType: 'SimpleSchedulePolicy'
      scheduleRunFrequency: 'Daily'
      scheduleRunTimes: [
        '2019-01-22T01:00:00Z'
      ]
      scheduleWeeklyFrequency: 0
    }
    timeZone: 'Eastern Standard Time'
    workLoadType: 'AzureFileShare'
  }
}

resource AFS_DMZDEV_Backup_HourlyLogBackup 'Microsoft.RecoveryServices/vaults/backupPolicies@2026-05-31-preview' = {
  parent: AFS_DMZDEV_Backup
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
              '2018-11-17T04:30:00Z'
            ]
          }
          retentionPolicyType: 'LongTermRetentionPolicy'
        }
        schedulePolicy: {
          schedulePolicyType: 'SimpleSchedulePolicy'
          scheduleRunFrequency: 'Daily'
          scheduleRunTimes: [
            '2018-11-17T04:30:00Z'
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

resource AFS_DMZDEV_Backup_defaultAlertSetting 'Microsoft.RecoveryServices/vaults/replicationAlertSettings@2026-05-31-preview' = {
  parent: AFS_DMZDEV_Backup
  name: 'defaultAlertSetting'
  properties: {
    customEmailAddresses: []
    sendToOwners: 'DoNotSend'
  }
}

resource AFS_DMZDEV_Backup_default 'Microsoft.RecoveryServices/vaults/replicationVaultSettings@2026-05-31-preview' = {
  parent: AFS_DMZDEV_Backup
  name: 'default'
  properties: {}
}

resource NSG_DMZ_DEV 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'NSG-DMZ-DEV'
  properties: {
    securityRules: [
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-DEV', 'DenyAllInboundTCP')
        name: 'DenyAllInboundTCP'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4096
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-DEV', 'DenyAllInboundUDP')
        name: 'DenyAllInboundUDP'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4095
          protocol: 'UDP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-DEV', 'AllowAzureLBInbound')
        name: 'AllowAzureLBInbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4094
          protocol: '*'
          sourceAddressPrefix: 'AzureLoadBalancer'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-DEV',
          'AllowRDPInbound_FromOWF'
        )
        name: 'AllowRDPInbound_FromOWF'
        properties: {
          access: 'Allow'
          description: 'Allows RDP access from any IP from the OWF subnet (10.46.0.0)'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4091
          protocol: 'TCP'
          sourceAddressPrefix: '10.46.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-DEV', 'AllowRDPInbound_FromDC')
        name: 'AllowRDPInbound_FromDC'
        properties: {
          access: 'Allow'
          description: 'Allows RDP access from any IP from the Data Center subnet (10.50.0.0)'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4092
          protocol: 'TCP'
          sourceAddressPrefix: '10.50.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-DEV', 'DenyAllOutboundTCP')
        name: 'DenyAllOutboundTCP'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4096
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-DEV', 'DenyAllOutboundUDP')
        name: 'DenyAllOutboundUDP'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4095
          protocol: 'UDP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-DEV', 'AllowInternetOutBound')
        name: 'AllowInternetOutBound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: 'Internet'
          destinationAddressPrefixes: []
          destinationPortRanges: [
            '80'
            '443'
          ]
          direction: 'Outbound'
          priority: 4094
          protocol: 'TCP'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-DEV',
          'AllowAllInbound_DMZ-DataDev'
        )
        name: 'AllowAllInbound_DMZ-DataDev'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.232.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4093
          protocol: '*'
          sourceAddressPrefix: '10.40.232.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-DEV',
          'AllowAllOutnound_DMZ-DataDev'
        )
        name: 'AllowAllOutnound_DMZ-DataDev'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.232.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4092
          protocol: '*'
          sourceAddressPrefix: '10.40.232.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-DEV',
          'AllowADDSOutbound_FromDMZAppDev_ToDMZDataDev'
        )
        name: 'AllowADDSOutbound_FromDMZAppDev_ToDMZDataDev'
        properties: {
          access: 'Allow'
          destinationAddressPrefixes: []
          destinationApplicationSecurityGroups: [
            {
              id: ASG_ADDMZDEV.id
            }
          ]
          destinationPortRanges: [
            '53'
            '88'
            '123'
            '135'
            '389'
            '445'
            '464'
            '3268'
            '60000'
            '65000'
          ]
          direction: 'Outbound'
          priority: 4090
          protocol: '*'
          sourceAddressPrefix: '10.40.208.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-DEV',
          'AllowSMBOutbound_FromDMZDataDev_ToAzureStorage'
        )
        name: 'AllowSMBOutbound_FromDMZDataDev_ToAzureStorage'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: 'Storage.EastUS'
          destinationAddressPrefixes: []
          destinationPortRange: '445'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4091
          protocol: '*'
          sourceAddressPrefixes: []
          sourceApplicationSecurityGroups: [
            {
              id: ASG_FILEDMZDEV.id
            }
          ]
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-DEV',
          'AllowRDSInbound_FromASG-WEBDMZDEV_ToDCV-RDSDMZDEV'
        )
        name: 'AllowRDSInbound_FromASG-WEBDMZDEV_ToDCV-RDSDMZDEV'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.232.15'
          destinationAddressPrefixes: []
          destinationPortRanges: [
            '135'
            '137-139'
            '445'
            '49152-65535'
          ]
          direction: 'Inbound'
          priority: 4088
          protocol: '*'
          sourceAddressPrefixes: []
          sourceApplicationSecurityGroups: [
            {
              id: ASG_WEBDMZDEV.id
            }
          ]
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-DEV',
          'AllowRDSOutbound_FromASG-WEBDMZDEV_ToDCV-RDSDMZDEV'
        )
        name: 'AllowRDSOutbound_FromASG-WEBDMZDEV_ToDCV-RDSDMZDEV'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '10.40.232.15'
          destinationAddressPrefixes: []
          destinationPortRanges: [
            '135'
            '137-139'
            '445'
            '49152-65535'
          ]
          direction: 'Outbound'
          priority: 4088
          protocol: '*'
          sourceAddressPrefixes: []
          sourceApplicationSecurityGroups: [
            {
              id: ASG_WEBDMZDEV.id
            }
          ]
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-DEV',
          'AllowSMBInbound_FromOWF'
        )
        name: 'AllowSMBInbound_FromOWF'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '445'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4000
          protocol: 'TCP'
          sourceAddressPrefix: '10.46.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-DEV', 'AllowSMBInbound_FromDC')
        name: 'AllowSMBInbound_FromDC'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '445'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4001
          protocol: 'TCP'
          sourceAddressPrefix: '10.50.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-DEV', 'AllowAzureLBOutbound')
        name: 'AllowAzureLBOutbound'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: 'AzureLoadBalancer'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4093
          protocol: '*'
          sourceAddressPrefix: '*'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-DEV',
          'AllowSQLInbound_FromOWF'
        )
        name: 'AllowSQLInbound_FromOWF'
        properties: {
          access: 'Allow'
          destinationAddressPrefixes: [
            '10.40.232.6'
            '10.40.232.7'
            '10.40.232.8'
          ]
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4002
          protocol: 'TCP'
          sourceAddressPrefix: '10.46.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'NSG-DMZ-DEV', 'AllowSQLInbound_FromDC')
        name: 'AllowSQLInbound_FromDC'
        properties: {
          access: 'Allow'
          destinationAddressPrefixes: [
            '10.40.232.6'
            '10.40.232.7'
            '10.40.232.8'
          ]
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4003
          protocol: 'TCP'
          sourceAddressPrefix: '10.50.0.0/16'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-DEV',
          'AllowSQLOutbound_FromASG-WEBDMZDEV_ToSQLDMZDEV'
        )
        name: 'AllowSQLOutbound_FromASG-WEBDMZDEV_ToSQLDMZDEV'
        properties: {
          access: 'Allow'
          destinationAddressPrefixes: [
            '10.40.232.6'
            '10.40.232.7'
            '10.40.232.8'
          ]
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Outbound'
          priority: 4089
          protocol: 'TCP'
          sourceAddressPrefixes: []
          sourceApplicationSecurityGroups: [
            {
              id: ASG_WEBDMZDEV.id
            }
          ]
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-DEV',
          'AllowADDSInbound_FromDMZAppDEV_ToASG-ADDMZDEV'
        )
        name: 'AllowADDSInbound_FromDMZAppDEV_ToASG-ADDMZDEV'
        properties: {
          access: 'Allow'
          destinationAddressPrefixes: []
          destinationApplicationSecurityGroups: [
            {
              id: ASG_ADDMZDEV.id
            }
          ]
          destinationPortRanges: [
            '53'
            '88'
            '123'
            '135'
            '389'
            '445'
            '464'
            '3268'
            '60000'
            '65000'
          ]
          direction: 'Inbound'
          priority: 4090
          protocol: '*'
          sourceAddressPrefix: '10.40.208.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-DEV',
          'AllowSQLInbound_FromASG-WEBDMZDEV_ToSQLDMZDEV'
        )
        name: 'AllowSQLInbound_FromASG-WEBDMZDEV_ToSQLDMZDEV'
        properties: {
          access: 'Allow'
          destinationAddressPrefixes: [
            '10.40.232.6'
            '10.40.232.7'
            '10.40.232.8'
          ]
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4089
          protocol: 'TCP'
          sourceAddressPrefixes: []
          sourceApplicationSecurityGroups: [
            {
              id: ASG_WEBDMZDEV.id
            }
          ]
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'NSG-DMZ-DEV',
          'AllowHTTPandHTTPSInbound_FromVirtualNetworks_ToASG-WEBDMZDEV'
        )
        name: 'AllowHTTPandHTTPSInbound_FromVirtualNetworks_ToASG-WEBDMZDEV'
        properties: {
          access: 'Allow'
          destinationAddressPrefixes: []
          destinationApplicationSecurityGroups: [
            {
              id: ASG_WEBDMZDEV.id
            }
          ]
          destinationPortRanges: [
            '80'
            '443'
          ]
          direction: 'Inbound'
          priority: 4087
          protocol: 'TCP'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
}

// workloads/sandbox/nonprod/Env3Gov/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Env3Gov' (bd0cc3b6-d6f2-42b8-9f71-32af1e864dbc), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Read-only back-references stripped (2); Azure computes
// them and they can't be set. See ci/units/lib/export-curation.jq:
//   1  microsoft.insights/actionGroups properties.logicAppReceivers
//   1  microsoft.insights/actionGroups properties.webhookReceivers
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource DevAlerts 'microsoft.insights/actionGroups@2024-10-01-preview' = {
  location: 'Global'
  name: 'DevAlerts'
  properties: {
    armRoleReceivers: []
    automationRunbookReceivers: []
    azureAppPushReceivers: []
    azureFunctionReceivers: []
    emailReceivers: [
      {
        emailAddress: 'Amullick-Hexaware@pike.com'
        name: 'EnvironmentNotificationEmail'
        useCommonAlertSchema: true
      }
    ]
    enabled: true
    eventHubReceivers: []
    groupShortName: 'DevAlerts'
    itsmReceivers: []
    smsReceivers: []
    voiceReceivers: []
  }
}

resource DevResourceDeletion 'Microsoft.Insights/activityLogAlerts@2026-01-01' = {
  location: 'Global'
  name: 'DevResourceDeletion'
  properties: {
    actions: {
      actionGroups: [
        {
          actionGroupId: DevAlerts.id
        }
      ]
    }
    condition: {
      allOf: [
        {
          equals: 'Administrative'
          field: 'category'
        }
        {
          equals: 'Succeeded'
          field: 'status'
        }
        {
          equals: 'Env3'
          field: 'resourceGroup'
        }
        {
          anyOf: [
            {
              equals: 'Microsoft.Compute/virtualMachines/delete'
              field: 'operationName'
            }
            {
              equals: 'Microsoft.Compute/disks/delete'
              field: 'operationName'
            }
            {
              equals: 'Microsoft.Compute/virtualMachines/extensions/delete'
              field: 'operationName'
            }
            {
              equals: 'Microsoft.Network/networkInterfaces/delete'
              field: 'operationName'
            }
            {
              equals: 'Microsoft.Network/virtualNetworks/delete'
              field: 'operationName'
            }
            {
              equals: 'Microsoft.Network/virtualNetworks/subnets/delete'
              field: 'operationName'
            }
            {
              equals: 'Microsoft.Network/networkSecurityGroups/delete'
              field: 'operationName'
            }
            {
              equals: 'Microsoft.Network/networkSecurityGroups/securityRules/delete'
              field: 'operationName'
            }
            {
              equals: 'Microsoft.SqlVirtualMachine/sqlVirtualMachines/delete'
              field: 'operationName'
            }
            {
              equals: 'Microsoft.DevTestLab/schedules/delete'
              field: 'operationName'
            }
            {
              equals: 'Microsoft.Resources/subscriptions/resourceGroups/delete'
              field: 'operationName'
            }
            {
              equals: 'Microsoft.Authorization/locks/delete'
              field: 'operationName'
            }
          ]
        }
      ]
    }
    description: 'Dev: successful deletion operations for EaaS resource types, the resource group, and locks in Env3. Blocked deletion attempts are excluded.'
    enabled: true
    scopes: [
      '/subscriptions/bd0cc3b6-d6f2-42b8-9f71-32af1e864dbc/resourceGroups/Env3'
    ]
  }
}

resource DevServiceHealth 'Microsoft.Insights/activityLogAlerts@2026-01-01' = {
  location: 'Global'
  name: 'DevServiceHealth'
  properties: {
    actions: {
      actionGroups: [
        {
          actionGroupId: DevAlerts.id
        }
      ]
    }
    condition: {
      allOf: [
        {
          equals: 'ServiceHealth'
          field: 'category'
        }
        {
          containsAny: [
            'Virtual Machines'
            'Virtual Network'
            'SQL Server on Azure Virtual Machines'
          ]
          field: 'properties.impactedServices[*].ServiceName'
        }
        {
          containsAny: [
            'East US'
          ]
          field: 'properties.impactedServices[*].ImpactedRegions[*].RegionName'
        }
      ]
    }
    description: 'Dev: Service Health events for Virtual Machines, Virtual Network, SQL Server on Azure Virtual Machines; affected regions: East US. All event types.'
    enabled: true
    scopes: [
      '/subscriptions/bd0cc3b6-d6f2-42b8-9f71-32af1e864dbc'
    ]
  }
}

resource DevAppNetworkInTotal 'Microsoft.Insights/metricAlerts@2026-01-01' = {
  location: 'Global'
  name: 'DevAppNetworkInTotal'
  properties: {
    actions: [
      {
        actionGroupId: DevAlerts.id
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: []
          metricName: 'Network In Total'
          metricNamespace: 'Microsoft.Compute/virtualMachines'
          name: 'NetworkInTotal'
          operator: 'GreaterThan'
          threshold: json('1073741824')
          timeAggregation: 'Total'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
    }
    description: 'DevApp: Received network traffic exceeds 1073741824 bytes across all interfaces over five minutes.'
    enabled: true
    evaluationFrequency: 'PT1M'
    scopes: [
      '/subscriptions/bd0cc3b6-d6f2-42b8-9f71-32af1e864dbc/resourceGroups/Env3/providers/Microsoft.Compute/virtualMachines/DevApp'
    ]
    severity: 2
    windowSize: 'PT5M'
  }
}

resource DevAppNetworkOutTotal 'Microsoft.Insights/metricAlerts@2026-01-01' = {
  location: 'Global'
  name: 'DevAppNetworkOutTotal'
  properties: {
    actions: [
      {
        actionGroupId: DevAlerts.id
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: []
          metricName: 'Network Out Total'
          metricNamespace: 'Microsoft.Compute/virtualMachines'
          name: 'NetworkOutTotal'
          operator: 'GreaterThan'
          threshold: json('1073741824')
          timeAggregation: 'Total'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
    }
    description: 'DevApp: Sent network traffic exceeds 1073741824 bytes across all interfaces over five minutes.'
    enabled: true
    evaluationFrequency: 'PT1M'
    scopes: [
      '/subscriptions/bd0cc3b6-d6f2-42b8-9f71-32af1e864dbc/resourceGroups/Env3/providers/Microsoft.Compute/virtualMachines/DevApp'
    ]
    severity: 2
    windowSize: 'PT5M'
  }
}

resource DevAvailableMemoryPercentage 'Microsoft.Insights/metricAlerts@2026-01-01' = {
  location: 'Global'
  name: 'DevAvailableMemoryPercentage'
  properties: {
    actions: [
      {
        actionGroupId: DevAlerts.id
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: []
          metricName: 'Available Memory Percentage'
          metricNamespace: 'Microsoft.Compute/virtualMachines'
          name: 'AvailableMemoryPercentage'
          operator: 'LessThan'
          threshold: json('10')
          timeAggregation: 'Average'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.MultipleResourceMultipleMetricCriteria'
    }
    description: 'Dev: Average available memory falls below 10% over 15 minutes.'
    enabled: true
    evaluationFrequency: 'PT1M'
    scopes: [
      '/subscriptions/bd0cc3b6-d6f2-42b8-9f71-32af1e864dbc/resourceGroups/Env3'
    ]
    severity: 2
    targetResourceRegion: 'eastus'
    targetResourceType: 'Microsoft.Compute/virtualMachines'
    windowSize: 'PT15M'
  }
}

resource DevDataDiskIOPSConsumedPercentage 'Microsoft.Insights/metricAlerts@2026-01-01' = {
  location: 'Global'
  name: 'DevDataDiskIOPSConsumedPercentage'
  properties: {
    actions: [
      {
        actionGroupId: DevAlerts.id
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: [
            {
              name: 'LUN'
              operator: 'Include'
              values: [
                '*'
              ]
            }
          ]
          metricName: 'Data Disk IOPS Consumed Percentage'
          metricNamespace: 'Microsoft.Compute/virtualMachines'
          name: 'DataDiskIOPSConsumedPercentage'
          operator: 'GreaterThan'
          threshold: json('90')
          timeAggregation: 'Average'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.MultipleResourceMultipleMetricCriteria'
    }
    description: 'Dev: Average data disk IOPS utilization exceeds 90% over 15 minutes, evaluated separately for each LUN. This does not measure free disk space.'
    enabled: true
    evaluationFrequency: 'PT1M'
    scopes: [
      '/subscriptions/bd0cc3b6-d6f2-42b8-9f71-32af1e864dbc/resourceGroups/Env3'
    ]
    severity: 2
    targetResourceRegion: 'eastus'
    targetResourceType: 'Microsoft.Compute/virtualMachines'
    windowSize: 'PT15M'
  }
}

resource DevOSDiskIOPSConsumedPercentage 'Microsoft.Insights/metricAlerts@2026-01-01' = {
  location: 'Global'
  name: 'DevOSDiskIOPSConsumedPercentage'
  properties: {
    actions: [
      {
        actionGroupId: DevAlerts.id
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: [
            {
              name: 'LUN'
              operator: 'Include'
              values: [
                '*'
              ]
            }
          ]
          metricName: 'OS Disk IOPS Consumed Percentage'
          metricNamespace: 'Microsoft.Compute/virtualMachines'
          name: 'OSDiskIOPSConsumedPercentage'
          operator: 'GreaterThan'
          threshold: json('90')
          timeAggregation: 'Average'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.MultipleResourceMultipleMetricCriteria'
    }
    description: 'Dev: Average OS disk IOPS utilization exceeds 90% over 15 minutes. This does not measure free disk space.'
    enabled: true
    evaluationFrequency: 'PT1M'
    scopes: [
      '/subscriptions/bd0cc3b6-d6f2-42b8-9f71-32af1e864dbc/resourceGroups/Env3'
    ]
    severity: 2
    targetResourceRegion: 'eastus'
    targetResourceType: 'Microsoft.Compute/virtualMachines'
    windowSize: 'PT15M'
  }
}

resource DevPercentageCPU 'Microsoft.Insights/metricAlerts@2026-01-01' = {
  location: 'Global'
  name: 'DevPercentageCPU'
  properties: {
    actions: [
      {
        actionGroupId: DevAlerts.id
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: []
          metricName: 'Percentage CPU'
          metricNamespace: 'Microsoft.Compute/virtualMachines'
          name: 'PercentageCPU'
          operator: 'GreaterThan'
          threshold: json('80')
          timeAggregation: 'Average'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.MultipleResourceMultipleMetricCriteria'
    }
    description: 'Dev: Average CPU usage exceeds 80% over 15 minutes.'
    enabled: true
    evaluationFrequency: 'PT1M'
    scopes: [
      '/subscriptions/bd0cc3b6-d6f2-42b8-9f71-32af1e864dbc/resourceGroups/Env3'
    ]
    severity: 2
    targetResourceRegion: 'eastus'
    targetResourceType: 'Microsoft.Compute/virtualMachines'
    windowSize: 'PT15M'
  }
}

resource DevSqlNetworkInTotal 'Microsoft.Insights/metricAlerts@2026-01-01' = {
  location: 'Global'
  name: 'DevSqlNetworkInTotal'
  properties: {
    actions: [
      {
        actionGroupId: DevAlerts.id
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: []
          metricName: 'Network In Total'
          metricNamespace: 'Microsoft.Compute/virtualMachines'
          name: 'NetworkInTotal'
          operator: 'GreaterThan'
          threshold: json('1073741824')
          timeAggregation: 'Total'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
    }
    description: 'DevSql: Received network traffic exceeds 1073741824 bytes across all interfaces over five minutes.'
    enabled: true
    evaluationFrequency: 'PT1M'
    scopes: [
      '/subscriptions/bd0cc3b6-d6f2-42b8-9f71-32af1e864dbc/resourceGroups/Env3/providers/Microsoft.Compute/virtualMachines/DevSql'
    ]
    severity: 2
    windowSize: 'PT5M'
  }
}

resource DevSqlNetworkOutTotal 'Microsoft.Insights/metricAlerts@2026-01-01' = {
  location: 'Global'
  name: 'DevSqlNetworkOutTotal'
  properties: {
    actions: [
      {
        actionGroupId: DevAlerts.id
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: []
          metricName: 'Network Out Total'
          metricNamespace: 'Microsoft.Compute/virtualMachines'
          name: 'NetworkOutTotal'
          operator: 'GreaterThan'
          threshold: json('1073741824')
          timeAggregation: 'Total'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
    }
    description: 'DevSql: Sent network traffic exceeds 1073741824 bytes across all interfaces over five minutes.'
    enabled: true
    evaluationFrequency: 'PT1M'
    scopes: [
      '/subscriptions/bd0cc3b6-d6f2-42b8-9f71-32af1e864dbc/resourceGroups/Env3/providers/Microsoft.Compute/virtualMachines/DevSql'
    ]
    severity: 2
    windowSize: 'PT5M'
  }
}

resource DevVMAvailability 'Microsoft.Insights/metricAlerts@2026-01-01' = {
  location: 'Global'
  name: 'DevVMAvailability'
  properties: {
    actions: [
      {
        actionGroupId: DevAlerts.id
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: []
          metricName: 'VmAvailabilityMetric'
          metricNamespace: 'Microsoft.Compute/virtualMachines'
          name: 'VMAvailability'
          operator: 'LessThan'
          threshold: json('1')
          timeAggregation: 'Average'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.MultipleResourceMultipleMetricCriteria'
    }
    description: 'Dev: VM availability averages below 1 over five minutes. Planned reboots and in-guest shutdown can trigger; Azure deallocation stops metric emission.'
    enabled: true
    evaluationFrequency: 'PT1M'
    scopes: [
      '/subscriptions/bd0cc3b6-d6f2-42b8-9f71-32af1e864dbc/resourceGroups/Env3'
    ]
    severity: 1
    targetResourceRegion: 'eastus'
    targetResourceType: 'Microsoft.Compute/virtualMachines'
    windowSize: 'PT5M'
  }
}

resource DevWebNetworkInTotal 'Microsoft.Insights/metricAlerts@2026-01-01' = {
  location: 'Global'
  name: 'DevWebNetworkInTotal'
  properties: {
    actions: [
      {
        actionGroupId: DevAlerts.id
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: []
          metricName: 'Network In Total'
          metricNamespace: 'Microsoft.Compute/virtualMachines'
          name: 'NetworkInTotal'
          operator: 'GreaterThan'
          threshold: json('1073741824')
          timeAggregation: 'Total'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
    }
    description: 'DevWeb: Received network traffic exceeds 1073741824 bytes across all interfaces over five minutes.'
    enabled: false
    evaluationFrequency: 'PT1M'
    scopes: [
      '/subscriptions/bd0cc3b6-d6f2-42b8-9f71-32af1e864dbc/resourceGroups/Env3/providers/Microsoft.Compute/virtualMachines/DevWeb'
    ]
    severity: 2
    windowSize: 'PT5M'
  }
}

resource DevWebNetworkOutTotal 'Microsoft.Insights/metricAlerts@2026-01-01' = {
  location: 'Global'
  name: 'DevWebNetworkOutTotal'
  properties: {
    actions: [
      {
        actionGroupId: DevAlerts.id
      }
    ]
    autoMitigate: true
    criteria: {
      allOf: [
        {
          criterionType: 'StaticThresholdCriterion'
          dimensions: []
          metricName: 'Network Out Total'
          metricNamespace: 'Microsoft.Compute/virtualMachines'
          name: 'NetworkOutTotal'
          operator: 'GreaterThan'
          threshold: json('1073741824')
          timeAggregation: 'Total'
        }
      ]
      'odata.type': 'Microsoft.Azure.Monitor.SingleResourceMultipleMetricCriteria'
    }
    description: 'DevWeb: Sent network traffic exceeds 1073741824 bytes across all interfaces over five minutes.'
    enabled: false
    evaluationFrequency: 'PT1M'
    scopes: [
      '/subscriptions/bd0cc3b6-d6f2-42b8-9f71-32af1e864dbc/resourceGroups/Env3/providers/Microsoft.Compute/virtualMachines/DevWeb'
    ]
    severity: 2
    windowSize: 'PT5M'
  }
}

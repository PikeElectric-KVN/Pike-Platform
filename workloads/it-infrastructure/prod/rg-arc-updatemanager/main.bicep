// workloads/it-infrastructure/prod/rg-arc-updatemanager/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-arc-updatemanager' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource prtg_maintenance 'microsoft.maintenance/maintenanceconfigurations@2023-10-01-preview' = {
  location: 'eastus'
  name: 'prtg-maintenance'
  properties: {
    extensionProperties: {
      InGuestPatchMode: 'User'
    }
    installPatches: {
      linuxParameters: {
        classificationsToInclude: [
          'Critical'
          'Security'
        ]
      }
      rebootSetting: 'IfRequired'
      windowsParameters: {
        classificationsToInclude: [
          'Critical'
          'Security'
          'UpdateRollup'
          'Definition'
          'Tools'
          'Updates'
        ]
      }
    }
    maintenanceScope: 'InGuestPatch'
    maintenanceWindow: {
      duration: '03:55'
      recurEvery: '1Month Second Tuesday Offset3'
      startDateTime: '2024-11-15 22:00'
      timeZone: 'Eastern Standard Time'
    }
    visibility: 'Custom'
  }
}

resource Microsoft_EventGrid_systemTopics_prtg_maintenance 'Microsoft.EventGrid/systemTopics@2025-07-15-preview' = {
  identity: {
    type: 'SystemAssigned'
  }
  location: 'eastus'
  name: 'prtg-maintenance'
  properties: {
    source: prtg_maintenance.id
    topicType: 'Microsoft.Maintenance.MaintenanceConfigurations'
  }
}

resource prtg_maintenance_prtg_maintenance_event 'Microsoft.EventGrid/systemTopics/eventSubscriptions@2025-07-15-preview' = {
  parent: Microsoft_EventGrid_systemTopics_prtg_maintenance
  name: 'prtg-maintenance-event'
  properties: {
    deliveryWithResourceIdentity: {
      destination: {
        endpointType: 'StorageQueue'
        properties: {
          queueMessageTimeToLiveInSeconds: 604800
          queueName: 'prtg-maintenance'
          resourceId: '/subscriptions/c034023e-30f9-4cc2-bb48-3e2dd650e85f/resourceGroups/rg-func-s1-maintenance-pause/providers/Microsoft.Storage/storageAccounts/safuncitmaintenancepause'
        }
      }
      identity: {
        type: 'SystemAssigned'
      }
    }
    eventDeliverySchema: 'EventGridSchema'
    filter: {
      enableAdvancedFilteringOnArrays: true
      includedEventTypes: [
        'Microsoft.Maintenance.PreMaintenanceEvent'
        'Microsoft.Maintenance.PostMaintenanceEvent'
      ]
    }
    labels: []
    retryPolicy: {
      eventTimeToLiveInMinutes: 1440
      maxDeliveryAttempts: 30
    }
  }
}

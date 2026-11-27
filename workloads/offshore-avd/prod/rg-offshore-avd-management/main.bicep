// workloads/offshore-avd/prod/rg-offshore-avd-management/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-offshore-avd-management' (f504c438-d687-4ff1-9477-20f902726e3a), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (8 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   8  avd-session-host: a registration created when a VM joins the host pool; its state is runtime telemetry (sessions, heartbeat, agent version) and the fleet is managed by the host pool and scaling plans, not by code

resource hp_offshore_avd_eastus 'Microsoft.DesktopVirtualization/hostpools@2026-04-01-preview' = {
  identity: {
    type: 'None'
  }
  location: 'eastus'
  name: 'hp-offshore-avd-eastus'
  properties: {
    agentUpdate: {
      maintenanceWindowTimeZone: 'Eastern Standard Time'
      maintenanceWindows: [
        {
          dayOfWeek: 'Saturday'
          hour: 1
        }
      ]
      type: 'Scheduled'
    }
    allowRDPShortPathWithPrivateLink: 'Disabled'
    customRdpProperty: 'drivestoredirect:s:;audiomode:i:0;videoplaybackmode:i:1;redirectclipboard:i:1;redirectprinters:i:0;devicestoredirect:s:*;redirectcomports:i:1;redirectsmartcards:i:1;usbdevicestoredirect:s:*;enablecredsspsupport:i:1;redirectwebauthn:i:1;use multimon:i:1;enablerdsaadauth:i:1;autoreconnection enabled:i:1;'
    deploymentScope: 'Geographical'
    directUDP: 'Default'
    hostPoolType: 'Pooled'
    loadBalancerType: 'BreadthFirst'
    managedPrivateUDP: 'Default'
    managementType: 'Standard'
    maxSessionLimit: 6
    preferredAppGroupType: 'Desktop'
    publicNetworkAccess: 'Enabled'
    publicUDP: 'Default'
    relayUDP: 'Default'
    ring: 1
    startVMOnConnect: false
    validationEnvironment: false
    vmTemplate: '{"domain":"pike.com","galleryImageOffer":null,"galleryImagePublisher":null,"galleryImageSKU":null,"imageType":"CustomImage","customImageId":"/subscriptions/f504c438-d687-4ff1-9477-20f902726e3a/resourceGroups/rg-offshore-avd-image/providers/Microsoft.Compute/galleries/OffshoreAVD_prod/images/OffshoreAVD_image_prod/versions/1.0.0","namePrefix":"avd-os","osDiskType":"Premium_LRS","vmSize":{"id":"Standard_D8ads_v5","cores":8,"ram":32,"rdmaEnabled":false,"supportsMemoryPreservingMaintenance":true},"galleryItemId":null,"hibernate":false,"diskSizeGB":0,"securityType":"TrustedLaunch","secureBoot":true,"vTPM":true,"vmInfrastructureType":"Cloud","virtualProcessorCount":null,"memoryGB":null,"maximumMemoryGB":null,"minimumMemoryGB":null,"dynamicMemoryConfig":false}'
  }
}

resource aum_mc_offshore 'microsoft.maintenance/maintenanceconfigurations@2023-10-01-preview' = {
  location: 'eastus'
  name: 'aum-mc-offshore'
  properties: {
    configurationType: 'Regular' // live value; omitted by the export (adoption, 2026-09-28)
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
      rebootSetting: 'AlwaysReboot'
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
      recurEvery: '1Month Second Tuesday Offset4'
      startDateTime: '2024-05-20 12:00'
      timeZone: 'Eastern Standard Time'
    }
    visibility: 'Custom'
  }
}

resource hp_offshore_avd_eastus_DAG 'Microsoft.DesktopVirtualization/applicationgroups@2026-04-01-preview' = {
  kind: 'Desktop'
  location: 'eastus'
  name: 'hp-offshore-avd-eastus-DAG'
  properties: {
    applicationGroupType: 'Desktop'
    friendlyName: 'Offshore'
    hostPoolArmPath: hp_offshore_avd_eastus.id
  }
  tags: {
    'cm-resource-parent': '/subscriptions/f504c438-d687-4ff1-9477-20f902726e3a/resourceGroups/rg-offshore-avd-management/providers/Microsoft.DesktopVirtualization/hp-offshore-avd-eastus'
  }
}

resource avd_offshore 'Microsoft.DesktopVirtualization/workspaces@2026-04-01-preview' = {
  location: 'eastus'
  name: 'avd-offshore'
  properties: {
    applicationGroupReferences: [
      hp_offshore_avd_eastus_DAG.id
    ]
    deploymentScope: 'Geographical'
    friendlyName: 'Offshore'
    publicNetworkAccess: 'Enabled'
  }
}

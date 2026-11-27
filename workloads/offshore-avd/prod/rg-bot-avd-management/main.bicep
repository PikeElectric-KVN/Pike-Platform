// workloads/offshore-avd/prod/rg-bot-avd-management/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-bot-avd-management' (f504c438-d687-4ff1-9477-20f902726e3a), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (1 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   1  avd-session-host: a registration created when a VM joins the host pool; its state is runtime telemetry (sessions, heartbeat, agent version) and the fleet is managed by the host pool and scaling plans, not by code

resource hp_bot_avd_eastus 'Microsoft.DesktopVirtualization/hostpools@2026-04-01-preview' = {
  identity: {
    type: 'None'
  }
  location: 'eastus'
  name: 'hp-bot-avd-eastus'
  properties: {
    allowRDPShortPathWithPrivateLink: 'Disabled'
    customRdpProperty: 'drivestoredirect:s:;audiomode:i:0;videoplaybackmode:i:1;redirectclipboard:i:1;redirectprinters:i:0;devicestoredirect:s:*;redirectcomports:i:0;redirectsmartcards:i:1;usbdevicestoredirect:s:*;enablecredsspsupport:i:1;redirectwebauthn:i:1;use multimon:i:1;enablerdsaadauth:i:1;'
    deploymentScope: 'Geographical'
    directUDP: 'Default'
    hostPoolType: 'Pooled'
    loadBalancerType: 'BreadthFirst'
    managedPrivateUDP: 'Default'
    managementType: 'Standard'
    maxSessionLimit: 20
    preferredAppGroupType: 'Desktop'
    publicNetworkAccess: 'Enabled'
    publicUDP: 'Default'
    relayUDP: 'Default'
    ring: 1
    startVMOnConnect: false
    validationEnvironment: false
    vmTemplate: '{"domain":"pike.com","galleryImageOffer":null,"galleryImagePublisher":null,"galleryImageSKU":null,"imageType":"CustomImage","customImageId":"/subscriptions/f504c438-d687-4ff1-9477-20f902726e3a/resourceGroups/rg-offshore-avd-image/providers/Microsoft.Compute/galleries/OffshoreAVD_prod/images/OffshoreAVD_image_prod/versions/1.0.1","namePrefix":"avd-bot","osDiskType":"Premium_LRS","vmSize":{"id":"Standard_D4s_v3","cores":4,"ram":16,"rdmaEnabled":false,"supportsMemoryPreservingMaintenance":true},"galleryItemId":null,"hibernate":false,"diskSizeGB":0,"securityType":"TrustedLaunch","secureBoot":true,"vTPM":true,"vmInfrastructureType":"Cloud","virtualProcessorCount":null,"memoryGB":null,"maximumMemoryGB":null,"minimumMemoryGB":null,"dynamicMemoryConfig":false}'
  }
}

resource hp_bot_avd_eastus_DAG 'Microsoft.DesktopVirtualization/applicationgroups@2026-04-01-preview' = {
  kind: 'Desktop'
  location: 'eastus'
  name: 'hp-bot-avd-eastus-DAG'
  properties: {
    applicationGroupType: 'Desktop'
    description: 'Desktop Application Group created through the Hostpool Wizard'
    friendlyName: 'Default Desktop'
    hostPoolArmPath: hp_bot_avd_eastus.id
  }
  tags: {
    'cm-resource-parent': '/subscriptions/f504c438-d687-4ff1-9477-20f902726e3a/resourceGroups/rg-bot-avd-management/providers/Microsoft.DesktopVirtualization/hp-bot-avd-eastus'
  }
}

resource avd_bot 'Microsoft.DesktopVirtualization/workspaces@2026-04-01-preview' = {
  location: 'eastus'
  name: 'avd-bot'
  properties: {
    applicationGroupReferences: [
      hp_bot_avd_eastus_DAG.id
    ]
    deploymentScope: 'Geographical'
    friendlyName: 'Bot'
    publicNetworkAccess: 'Enabled'
  }
}

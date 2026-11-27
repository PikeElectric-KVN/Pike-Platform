// workloads/offshore-avd/prod/rg-offshore-avd-management-centralindia/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an export of
// resource group 'rg-offshore-avd-management-centralindia' (f504c438-d687-4ff1-9477-20f902726e3a), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (5 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   5  avd-session-host: a registration created when a VM joins the host pool; its state is runtime telemetry (sessions, heartbeat, agent version) and the fleet is managed by the host pool and scaling plans, not by code

resource hp_offshore_avd_centralindia 'Microsoft.DesktopVirtualization/hostpools@2026-04-01-preview' = {
  identity: {
    type: 'None'
  }
  location: 'centralindia'
  name: 'hp-offshore-avd-centralindia'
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
      useSessionHostLocalTime: false
    }
    allowRDPShortPathWithPrivateLink: 'Disabled'
    customRdpProperty: 'drivestoredirect:s:;audiomode:i:0;videoplaybackmode:i:1;redirectclipboard:i:1;redirectprinters:i:0;devicestoredirect:s:*;redirectcomports:i:1;redirectsmartcards:i:1;usbdevicestoredirect:s:*;enablecredsspsupport:i:1;redirectwebauthn:i:1;use multimon:i:1;enablerdsaadauth:i:1;autoreconnection enabled:i:1;'
    deploymentScope: 'Geographical'
    directUDP: 'Default'
    friendlyName: 'Offshore - Central India'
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
  }
}

resource dag_offshore_centralindia 'Microsoft.DesktopVirtualization/applicationgroups@2026-04-01-preview' = {
  kind: 'Desktop'
  location: 'centralindia'
  name: 'dag-offshore-centralindia'
  properties: {
    applicationGroupType: 'Desktop'
    friendlyName: 'Desktop - Central India'
    hostPoolArmPath: hp_offshore_avd_centralindia.id
  }
}

resource ws_offshore_avd_centralindia 'Microsoft.DesktopVirtualization/workspaces@2026-04-01-preview' = {
  location: 'centralindia'
  name: 'ws-offshore-avd-centralindia'
  properties: {
    applicationGroupReferences: [
      dag_offshore_centralindia.id
    ]
    deploymentScope: 'Geographical'
    friendlyName: 'Offshore - Central India'
    publicNetworkAccess: 'Enabled'
  }
}

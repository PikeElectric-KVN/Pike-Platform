using './main.bicep'
import { landingZone } from '../../../../landing-zone/exports.bicep' // shared IDs (GAPS #130)

param workloadName = 'mdm'
param networkEnvironment = 'dev'
param registryEnvironment = 'non-prod'

// 10.240.44.0/22 — confirmed free against live tenant address usage
// (az graph query across every real VNet, 2026-10-19) before picking
// this, not guessed. Adjacent to Field Services' own 10.240.40.0/22
// (ADR-0005's reference instance of this exact pattern): three /24
// tier subnets + one /24 held in reserve, same shape.
param addressPrefixes = ['10.240.44.0/22']
param tierSubnets = [
  // privateEndpointNetworkPolicies: 'Disabled' on the CAE subnets matches
  // live (read 2026-10-30); left out, a deploy would flip it to Enabled.
  { name: 'snet-cae-dev', addressPrefix: '10.240.44.0/24', delegation: 'Microsoft.App/environments', privateEndpointNetworkPolicies: 'Disabled' }
  { name: 'snet-cae-qa', addressPrefix: '10.240.45.0/24', delegation: 'Microsoft.App/environments', privateEndpointNetworkPolicies: 'Disabled' }
  { name: 'snet-cae-uat', addressPrefix: '10.240.46.0/24', delegation: 'Microsoft.App/environments', privateEndpointNetworkPolicies: 'Disabled' }
  // Postgres Flexible Server, VNet-integrated (Joel approved the range,
  // 2026-10-29). /26 like Field Services'; 10.240.47.64/26 and
  // 10.240.47.128/26 are left for QA and UAT. The Microsoft.Storage
  // service endpoint and privateEndpointNetworkPolicies Disabled are live
  // (read 2026-11-01): no person wrote this subnet; both appeared when
  // psql-mdm-dev-eastus2-001 was created on 2026-10-31, whose only subnet
  // writes came from the Postgres service. Left out, a deploy would remove
  // the endpoint and flip the policy to Enabled.
  { name: 'snet-postgres-dev', addressPrefix: '10.240.47.0/26', delegation: 'Microsoft.DBforPostgreSQL/flexibleServers', privateEndpointNetworkPolicies: 'Disabled', serviceEndpoints: ['Microsoft.Storage'] }
  // Private endpoints for the dev tier (Joel approved, 2026-11-02): the
  // Container Apps environment's, which the hub's shared non-prod
  // Application Gateway (agw-webservices-non-prod) reaches admin-ui
  // through. /28 like rmt-dev's snet-pe; 10.240.47.192 because .64 and
  // .128 are held for QA and UAT Postgres.
  { name: 'snet-pe-dev', addressPrefix: '10.240.47.192/28', delegation: null, privateEndpointNetworkPolicies: 'Disabled' }
]

// Real hub VNet/firewall, confirmed live (az graph query, 2026-10-19) —
// not assumed from a prior session's notes.
param hubVnetResourceId = landingZone.nonprod.hubVirtualNetworkId
param hubFirewallPrivateIp = landingZone.nonprod.hubFirewallPrivateIp

param logAnalyticsWorkspaceId = '/subscriptions/03614ca2-2e7d-4eb7-b2ec-293e243f9dc3/resourceGroups/rg-fieldservices-dev/providers/Microsoft.OperationalInsights/workspaces/log-fieldservices-dev-eastus2-001'
// ^ Placeholder: reusing Field Services' Log Analytics workspace, same
// as the subscription-vending policy assignment (GAPS.md #4 — no
// shared central workspace exists yet). Replace once MDM gets its own,
// or once GAPS.md #4 is resolved tenant-wide.

param registryPushPrincipalIds = []
param registryPullPrincipalIds = []
// Populated once the CAE's system identity and each component's CI
// deploy identity exist — empty is valid (no grants yet), not a
// placeholder error.

// The hub's Postgres zone, so psql-mdm-dev (VNet-integrated in
// snet-postgres-dev) resolves for MDM's services and from on-prem through
// the hub, as Field Services' does.
//
// The blob zone, for rg-mdm-dev's storage account private endpoint
// (full-export-job, CTE26-274). There is no blob zone in the hub's
// rg-dns-privatelink: the one the hub VNet is linked to lives in
// Pike-Network-Group (Microsoft Azure Enterprise), so that is the zone
// to register in and link to. A second zone of the same name in the hub
// couldn't be linked to the hub VNet. Decided with Joel 2026-11-03.
param privateDnsZoneIds = [
  landingZone.nonprod.privateDnsZoneIds['privatelink.postgres.database.azure.com']
  landingZone.nonprod.privateDnsZoneIds['privatelink.blob.core.windows.net']
]
param costCenter = 'CC-MDM'
param owner = 'pike-master-data-team'
param applicationName = 'Master Data Platform'

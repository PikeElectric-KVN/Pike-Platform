// pike-platform :: modules/load-balancer
// An internal, Standard-SKU load balancer for VMs or scale sets in a
// domain's VNet: Tier 3 vendor servers and Tier 4 legacy VMs
// (docs/plans/load-balancer.md, decided by Joel 2026-11-20, LB1-LB6).
// Wraps AVM network/load-balancer.
//
// What it deliberately can't do (pinned by load-balancer.tests.ps1):
//   - be public: the frontend takes a subnet, and there is no public IP
//     parameter. Inbound internet traffic stays on the hub App Gateway and
//     firewall; a public load balancer needs Security first (LB1);
//   - forward RDP/SSH or anything else by NAT: no inbound NAT rules;
//   - send traffic out: no outbound rules, and every rule disables outbound
//     SNAT, so backends leave through the hub firewall on the domain's
//     route table like everything else;
//   - front Container Apps, AKS or PaaS: they bring their own load balancer
//     or use private endpoints (LB2).
//
// One per workload, in the fronted workload's own unit, not shared in
// domain-network (LB3). Cloud-team-only (ADR-0011, network): there is no
// workload-request field for it (LB5). The frontend IP goes in the
// backends' own, non-delegated subnet; backends join through their NIC IP
// configurations, using backendPoolId.

targetScope = 'resourceGroup'

@description('Workload the load balancer fronts, e.g. "vendorapp". Used in the name.')
param workloadName string

@description('Tier. dev, qa, uat or prod (no stg for new resources).')
@allowed(['dev', 'qa', 'uat', 'prod'])
param environment string

param regionCode string = 'eastus2'
param instance string = '001'

@description('Resource ID of the backends\' own subnet, where the frontend IP goes. Must not be delegated (the Container Apps subnets are).')
param subnetId string

@description('Static frontend IP in that subnet. Empty: Azure assigns one.')
param privateIPAddress string = ''

type probeType = {
  @description('Tcp (default), Http or Https.')
  protocol: ('Tcp' | 'Http' | 'Https')?
  @description('Port to probe. Default: the rule\'s backend port.')
  @minValue(1)
  @maxValue(65535)
  port: int?
  @description('Path for Http/Https probes, e.g. /health (the Tier 1 template\'s convention). Default: /.')
  requestPath: string?
}

type ruleType = {
  @description('Rule name, unique in this load balancer, e.g. "https".')
  name: string
  @description('Tcp or Udp. No default: a rule always says what it opens.')
  protocol: ('Tcp' | 'Udp')
  @minValue(1)
  @maxValue(65535)
  frontendPort: int
  @minValue(1)
  @maxValue(65535)
  backendPort: int
  @description('Health probe. Default: TCP on backendPort every 5 s, marked down after 2 failures. A Udp rule needs an explicit Tcp or Http probe on a port the backends answer.')
  probe: probeType?
}

@description('Load-balancing rules. At least one.')
@minLength(1)
param rules ruleType[]

@description('Send AllMetrics and health event logs to logAnalyticsWorkspaceId. On by default (docs/naming-and-tagging.md, diagnostic settings); set false only with a documented reason.')
param enableDiagnostics bool = true

@description('Resource ID of the domain\'s Log Analytics workspace.')
param logAnalyticsWorkspaceId string

param costCenter string
param owner string
param applicationName string

var lbName = take('lbi-${workloadName}-${environment}-${regionCode}-${instance}', 80)
var frontendName = 'frontend'
var poolName = 'backends'

var mandatoryTags = {
  CostCenter: costCenter
  Environment: environment
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

// Zone-redundant frontend in prod only, matching the other modules.
var frontendZones = environment == 'prod' ? [1, 2, 3] : []

var probes = [for r in rules: {
  name: 'probe-${r.name}'
  protocol: r.?probe.?protocol ?? 'Tcp'
  port: r.?probe.?port ?? r.backendPort
  requestPath: (r.?probe.?protocol ?? 'Tcp') == 'Tcp' ? null : (r.?probe.?requestPath ?? '/')
  intervalInSeconds: 5
  probeThreshold: 2
}]

var lbRules = [for r in rules: {
  name: r.name
  frontendIPConfigurationName: frontendName
  backendAddressPoolName: poolName
  probeName: 'probe-${r.name}'
  protocol: r.protocol
  frontendPort: r.frontendPort
  backendPort: r.backendPort
  enableTcpReset: r.protocol == 'Tcp'
  enableFloatingIP: false
  idleTimeoutInMinutes: 4
  loadDistribution: 'Default'
  disableOutboundSnat: true
}]

module loadBalancer 'br/public:avm/res/network/load-balancer:0.8.0' = {
  name: take('deploy-${lbName}', 64)
  params: {
    name: lbName
    location: resourceGroup().location
    tags: mandatoryTags
    skuName: 'Standard'
    skuTier: 'Regional'
    // AVM picks Static allocation whenever the privateIPAddress KEY is
    // present, even as null (found by a live what-if, 2026-11-20), so the
    // key is only added when an address is set.
    frontendIPConfigurations: [
      union({
        name: frontendName
        subnetResourceId: subnetId
        availabilityZones: frontendZones
      }, empty(privateIPAddress) ? {} : { privateIPAddress: privateIPAddress })
    ]
    backendAddressPools: [
      { name: poolName }
    ]
    probes: probes
    loadBalancingRules: lbRules
    diagnosticSettings: enableDiagnostics ? [
      {
        workspaceResourceId: logAnalyticsWorkspaceId
        metricCategories: [{ category: 'AllMetrics' }]
        logCategoriesAndGroups: [{ category: 'LoadBalancerHealthEvent' }]
      }
    ] : []
  }
}

@description('Resource ID of the load balancer.')
output loadBalancerId string = loadBalancer.outputs.resourceId

@description('Name of the load balancer.')
output loadBalancerName string = lbName

@description('Resource ID of the backend pool. Backends join by listing it in their NIC IP configuration (loadBalancerBackendAddressPools).')
output backendPoolId string = resourceId('Microsoft.Network/loadBalancers/backendAddressPools', lbName, poolName)


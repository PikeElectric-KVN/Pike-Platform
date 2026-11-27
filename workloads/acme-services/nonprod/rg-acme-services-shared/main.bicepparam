// workloads/acme-services/nonprod/rg-acme-services-shared/main.bicepparam
// Shared RG for acme-services Non-Prod (capability-test): the shared VNet
// and the domain container registry, composed by ./main.bicep. Values carried
// over unchanged from environments/acme-services/{network,registry}.bicepparam.
//
// Network: one VNet, one delegated subnet per environment tier, per ADR-0001
// Rule 3 and ADR-0005's single-VNet-per-band rationale. No on-prem
// connectivity requirement, so hub peering/firewall params are omitted; a hub
// peering and exact-match return route would be required before this domain
// could reach on-prem targets (see ADR-0005). 10.10.0.0/22 is a
// capability-test placeholder: a real block from Pike's hub-connected
// 10.240.0.0/16 range must be allocated (GAPS.md item 0) if this domain ever
// needs on-prem connectivity or hub peering.
//
// networkEnvironment='dev' satisfies the network module's @allowed constraint
// while naming the shared non-prod VNet (vnet-acme-services-dev-eastus2-001);
// the module doesn't support 'nonprod' as a tier yet.
//
// Registry: one registry shared by all apps in this domain's Non-Prod
// subscription; CI identities push, Container Apps environments pull
// (ADR-0004). Generated name ~cracme-servicesnonprodeastus2001, within ACR's
// 5-50 character limit. Push/pull principals are wired once real CI
// identities exist.
//
// Placeholders, all using the zero subscription ID until the subscription is
// vended (unit.json has status: planned):
//   - logAnalyticsWorkspaceId (GAPS.md #4)
//   - networkSecurityGroupResourceId per subnet (no NSG module yet; satisfies
//     Azure.VNET.UseNSGs, same pattern as modules/network/main.tests.bicepparam)
// Purpose=capability-test tag: modules don't accept additionalTags yet, so it's
// applied post-deploy (BACKLOG.md E26 follow-up).
using './main.bicep'

param workloadName = 'acme-services'
param networkEnvironment = 'dev'
param registryEnvironment = 'non-prod'
param addressPrefixes = ['10.10.0.0/22']
param subnets = [
  { name: 'snet-cae-dev', addressPrefix: '10.10.0.0/24', networkSecurityGroupResourceId: '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-acme-services-shared/providers/Microsoft.Network/networkSecurityGroups/nsg-acme-services-dev' }
  { name: 'snet-cae-qa',  addressPrefix: '10.10.1.0/24', networkSecurityGroupResourceId: '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-acme-services-shared/providers/Microsoft.Network/networkSecurityGroups/nsg-acme-services-qa' }
]
param logAnalyticsWorkspaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-acme-services-shared/providers/Microsoft.OperationalInsights/workspaces/log-acme-services-nonprod-eastus2-001'
param registryPushPrincipalIds = []
param registryPullPrincipalIds = []
param costCenter = 'CC-ACME'
param owner = 'acme-team'
param applicationName = 'Acme Field Ops'

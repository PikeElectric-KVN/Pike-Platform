// workloads/field-services/nonprod/rg-pike-dev-sandbox/main.bicepparam
// Platform sandbox network in rg-pike-dev-sandbox, which lives in the Field
// Services - Non-Prod subscription (the RG iac-ci's what-if identity is
// scoped to, GAPS.md #61). Moved from environments/dev/network.bicepparam
// (ADR-0007 Phase 2); values unchanged.
using '../../../../modules/network/main.bicep'

param workloadName = 'sandbox'
param environment = 'dev'
param regionCode = 'eastus2'
param instance = '001'
param addressPrefixes = ['10.10.0.0/16']
// networkSecurityGroupResourceId: placeholder, same convention as
// logAnalyticsWorkspaceId below -- fill in a real NSG resource ID before
// deploying (satisfies Azure.VNET.UseNSGs; PSRule review found these
// subnets had none, GAPS.md #60).
param subnets = [
  { name: 'default', addressPrefix: '10.10.0.0/24', networkSecurityGroupResourceId: '/subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.Network/networkSecurityGroups/<nsg-name>' }
  { name: 'private-endpoints', addressPrefix: '10.10.1.0/24', networkSecurityGroupResourceId: '/subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.Network/networkSecurityGroups/<nsg-name>' }
]
// Placeholder until the real dev subscription's Log Analytics workspace exists.
// Deploying against your personal/sandbox subscription: create a throwaway
// workspace first, or temporarily hardcode a valid resource ID here.
param logAnalyticsWorkspaceId = '/subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.OperationalInsights/workspaces/<workspace-name>'
param costCenter = 'eng-platform'
param owner = 'team-platform'
param applicationName = 'sandbox-test'

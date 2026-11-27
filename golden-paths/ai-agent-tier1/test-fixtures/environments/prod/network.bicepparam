using '../../modules/network/main.bicep'

param workloadName = 'checkout'
param environment = 'prod'
param regionCode = 'eastus2'
param instance = '001'
param addressPrefixes = ['10.12.0.0/16']
// networkSecurityGroupResourceId: placeholder, same convention as
// logAnalyticsWorkspaceId below -- fill in a real NSG resource ID before
// deploying (satisfies Azure.VNET.UseNSGs; PSRule review found these
// subnets had none, GAPS.md #60).
param subnets = [
  { name: 'default', addressPrefix: '10.12.0.0/24', networkSecurityGroupResourceId: '/subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.Network/networkSecurityGroups/<nsg-name>' }
  { name: 'private-endpoints', addressPrefix: '10.12.1.0/24', networkSecurityGroupResourceId: '/subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.Network/networkSecurityGroups/<nsg-name>' }
]
// Placeholder — set once the real Log Analytics workspace exists (bootstrap step 5).
param logAnalyticsWorkspaceId = '/subscriptions/<sub-id>/resourceGroups/<rg>/providers/Microsoft.OperationalInsights/workspaces/<workspace-name>'
param costCenter = 'eng-platform'
param owner = 'team-platform'
param applicationName = 'checkout'

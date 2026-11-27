// workloads/acme-services/nonprod/rg-acme-services-dev/main.bicepparam
// Container Apps managed environment for the dev tier of the acme-services
// domain (capability-test). Deploys into snet-cae-dev from the shared
// non-prod VNet in rg-acme-services-shared (unit rg-acme-services-shared,
// which this unit dependsOn). Its own RG per ADR-0007: dev and qa don't share
// a blast radius. Moved from environments/acme-services/container-apps.dev.bicepparam.
//
// subnetId: replace with the real output from the network deployment.
// Placeholder format matches the real subnet that would exist post-deploy.
//
// logAnalyticsWorkspaceId: placeholder (GAPS.md #4). Replace with the real
// shared workspace ID once the landing zone is deployed.
using '../../../../modules/container-apps/main.bicep'

param workloadName = 'acme-services'
param environment = 'dev'
param subnetId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-acme-services-shared/providers/Microsoft.Network/virtualNetworks/vnet-acme-services-dev-eastus2-001/subnets/snet-cae-dev'
param logAnalyticsWorkspaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-acme-services-shared/providers/Microsoft.OperationalInsights/workspaces/log-acme-services-nonprod-eastus2-001'
param costCenter = 'CC-ACME'
param owner = 'acme-team'
param applicationName = 'Acme Field Ops'

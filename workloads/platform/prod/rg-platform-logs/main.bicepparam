// workloads/platform/prod/rg-platform-logs/main.bicepparam
// Central Log Analytics workspaces per band (ADR-0014). Deployed from a
// prod/ tag by deploy-prod.yml, once its grant instance
// (modules/iac-deploy-workloads-prod-rg-grant/instances/
// platform-prod-rg-platform-logs.bicepparam) is applied by hand.
using './main.bicep'

param costCenter = 'CC-PLATFORM'
param owner = 'team-platform'
param applicationName = 'Pike Platform Central Logging'

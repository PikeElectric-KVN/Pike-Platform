// PSRule validation fixture, not a real deployment config.
using 'main.bicep'

param workloadName = 'mdm'
param environment = 'dev'
param logAnalyticsWorkspaceId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-mdm-dev/providers/Microsoft.OperationalInsights/workspaces/log-mdm-dev-eastus2-001'
param registeredJobs = loadJsonContent('../../workloads/mdm/nonprod/rg-mdm-dev/jobs.json').jobs
param unit = 'workloads/mdm/nonprod/rg-mdm-dev'
param costCenter = 'CC-MDM'
param owner = 'pike-master-data-team'
param applicationName = 'Master Data Platform'

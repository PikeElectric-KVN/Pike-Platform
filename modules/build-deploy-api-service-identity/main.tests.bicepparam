// PSRule validation fixture — not a real environment deployment config.
using 'main.bicep'

param workloadName = 'build-deploy-api-service'
param environment = 'dev'
param githubOrg = 'PikeElectric'
param githubRepo = 'pike-trac-webservice'
param githubOrgId = '2332488'
param githubRepoId = '1299690910'
param githubEnvironment = 'dev'
param targetSubscriptionId = '00000000-0000-0000-0000-000000000000'
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'

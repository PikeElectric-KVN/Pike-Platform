// PSRule validation fixture — not a real environment deployment config.
using 'main.bicep'

param workloadName = 'ai-agent-factory'
param environment = 'dev'
param githubOrg = 'PikeElectric'
param githubRepo = 'pike-platform'
param githubOrgId = '2332488'
param githubRepoId = '1383830109'
param githubRef = 'refs/heads/main'
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'

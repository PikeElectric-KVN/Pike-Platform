// PSRule validation fixture — not a real environment deployment config.
using 'main.bicep'

param workloadName = 'ai-agent-tier1'
param environment = 'dev'
param githubOrg = 'pike-org'
param githubRepo = 'ai-agent-tooling'
param githubOrgId = '00000000'
param githubRepoId = '00000000'
param githubRef = 'refs/heads/main'
param targetSubscriptionIds = ['00000000-0000-0000-0000-000000000000']
param nonProdWriteSubscriptionIds = ['00000000-0000-0000-0000-000000000000']
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'

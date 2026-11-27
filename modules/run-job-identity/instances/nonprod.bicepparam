// Applied by hand by a cloud team lead (ADR-0008; docs/runbooks/jobs.md),
// into rg-pike-dev-sandbox (Field Services - Non-Prod,
// 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3), beside the other pipeline
// identities. Tags as id-iac-deploy-workloads-nonprod's.
using '../main.bicep'

param band = 'nonprod'
param githubOrgId = '2332488'
param githubRepoId = '1383830109'
param costCenter = 'eng-platform'
param owner = 'team-platform'
param applicationName = 'pike-platform-ci'

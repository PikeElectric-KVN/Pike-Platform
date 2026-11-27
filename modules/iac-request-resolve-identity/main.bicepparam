// id-iac-request-resolve-dev-eastus2-001 in rg-pike-dev-sandbox, next to the
// other pipeline identities (Field Services - Non-Prod). Deployed by hand
// under adm with Privileged Role Administrator and write on the RG:
// docs/runbooks/pipeline-identities.md, "Request resolve identity".
using 'main.bicep'

param githubOrgId = '2332488'
param githubRepoId = '1383830109'

// Same tags as the other pipeline identities in rg-pike-dev-sandbox.
param costCenter = 'eng-platform'
param owner = 'team-platform'
param applicationName = 'pike-platform-ci'

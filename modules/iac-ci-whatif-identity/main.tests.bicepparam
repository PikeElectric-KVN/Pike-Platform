// PSRule validation fixture — not a real environment deployment config.
using 'main.bicep'

param workloadName = 'iac-ci-whatif'
param environment = 'dev'
param githubOrg = 'PikeElectric'
param githubRepo = 'pike-platform'
param githubOrgId = '2332488'
param githubRepoId = '1383830109'
param costCenter = 'CC-0000'
param owner = 'platform-team'
param applicationName = 'psrule-test'
// Fake GUID: the real one is modules/iac-whatif-operator-role's output.
param whatIfOperatorRoleDefinitionGuid = '00000000-0000-0000-0000-00000000a001'

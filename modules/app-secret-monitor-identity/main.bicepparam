// id-app-secret-monitor-dev-eastus2-001 in rg-pike-dev-sandbox, next to the
// other pipeline identities (Field Services - Non-Prod). Deploy by hand,
// under adm with Privileged Role Administrator and write on the RG:
//   az deployment group create --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 \
//     -g rg-pike-dev-sandbox --name app-secret-monitor-identity \
//     --template-file modules/app-secret-monitor-identity/main.bicep \
//     --parameters modules/app-secret-monitor-identity/main.bicepparam
// then:
//   gh variable set APP_SECRET_MONITOR_CLIENT_ID --body "$(az deployment group show \
//     --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 -g rg-pike-dev-sandbox \
//     --name app-secret-monitor-identity --query properties.outputs.clientId.value -o tsv)"
using 'main.bicep'

param githubOrgId = '2332488'
param githubRepoId = '1383830109'

// Same tags as the other pipeline identities in rg-pike-dev-sandbox.
param costCenter = 'eng-platform'
param owner = 'team-platform'
param applicationName = 'pike-platform-ci'

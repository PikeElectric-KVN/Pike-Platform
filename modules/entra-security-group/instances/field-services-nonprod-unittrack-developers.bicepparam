// UnitTrack non-prod developers (Joel approved 2026-11-16). The `developers`
// group in workload-requests/field-services/unittrack.json: Reader on
// UnitTrack's dev, qa and uat resource groups and Log Analytics Reader on the
// Field Services workspace, so the team can see its own jobs and logs. Read
// only, non-prod only (#470). One group per workload, so a member reads only
// UnitTrack. It replaces granting a developer by hand.
//
// Deploy by hand under a privileged session, never the pipeline. The
// resource group only holds the deployment record; Graph groups aren't
// resources in it:
//   az deployment group create --resource-group rg-fieldservices-shared \
//     --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 \
//     --name entra-security-group-field-services-nonprod-unittrack-developers \
//     --template-file modules/entra-security-group/main.bicep \
//     --parameters modules/entra-security-group/instances/field-services-nonprod-unittrack-developers.bicepparam \
//     --query properties.outputs.groupIds.value
using '../main.bicep'

param groups = [
  {
    displayName: 'Azure - UnitTrack Non-Prod Developers'
    mailNickname: 'azure-unittrack-nonprod-developers'
    description: 'Read access to UnitTrack\'s non-prod resources and logs, for its developers. Pike staff and approved contractors. Managed in pike-platform (modules/entra-security-group); granted through the workload request\'s developers.'
  }
]

// Joel Schrock owns it for now and manages membership: add UnitTrack's
// developers as members in Entra. Owners aren't members.
param ownerIds = [
  '7174c869-9650-47a4-a605-c16d9c76db72'
]

// Field Services non-prod Secrets Officers (Joel approved 2026-11-10). Key
// Vault Secrets Officer on Field Services non-prod app vaults, so a person can
// seed an app's secrets. One group for the domain, not one per app: request
// files name it in secretsOfficers, and --resolve turns it into the object ID
// the unit grants. It replaces "Azure - Field Services Non-Prod Contributor"
// for this, which has no members. A prod group comes later, with prod.
//
// Deploy by hand under a privileged session, never the pipeline. The
// resource group only holds the deployment record; Graph groups aren't
// resources in it:
//   az deployment group create --resource-group rg-fieldservices-shared \
//     --subscription 03614ca2-2e7d-4eb7-b2ec-293e243f9dc3 \
//     --name entra-security-group-field-services-nonprod-secrets-officers \
//     --template-file modules/entra-security-group/main.bicep \
//     --parameters modules/entra-security-group/instances/field-services-nonprod-secrets-officers.bicepparam \
//     --query properties.outputs.groupIds.value
using '../main.bicep'

// Named like MDM's ("Azure - MDM Non-Prod Secrets Officers").
param groups = [
  {
    displayName: 'Azure - Field Services Non-Prod Secrets Officers'
    mailNickname: 'azure-field-services-nonprod-secrets-officers'
    description: 'Key Vault Secrets Officer on Field Services non-prod app vaults, for people who seed app secrets. Pike staff only; no guests. Managed in pike-platform (modules/entra-security-group).'
  }
]

// Joel Schrock owns it for now and manages membership: add the people who
// seed Field Services non-prod secrets as members in Entra. Owners aren't
// members.
param ownerIds = [
  '7174c869-9650-47a4-a605-c16d9c76db72'
]

// MDM non-prod Secrets Officers (Joel approved 2026-11-04). Key Vault
// Secrets Officer on each MDM dev vault that holds a value a person seeds
// (Concur and Oracle credentials, admin-ui's sign-in secret). The grant
// itself is in workloads/mdm/nonprod/rg-mdm-dev/main.bicepparam, by this
// group's object ID. A prod group comes later, with prod.
//
// Deploy by hand under a privileged session, never the pipeline:
//   az deployment group create --resource-group rg-mdm-dev \
//     --subscription ad482d17-e1b7-496f-9d97-f56b905c6530 \
//     --name entra-security-group-mdm-nonprod-secrets-officers \
//     --template-file modules/entra-security-group/main.bicep \
//     --parameters modules/entra-security-group/instances/mdm-nonprod-secrets-officers.bicepparam \
//     --query properties.outputs.groupIds.value
using '../main.bicep'

// Named like Pike's other vault-access groups ("Azure - Bot Key Vault
// Secrets Officers", "Azure - CTT Key Vault Secrets Officer UAT").
param groups = [
  {
    displayName: 'Azure - MDM Non-Prod Secrets Officers'
    mailNickname: 'azure-mdm-nonprod-secrets-officers'
    description: 'Key Vault Secrets Officer on MDM non-prod vaults that hold credentials a person seeds. Pike staff only; no guests. Managed in pike-platform (modules/entra-security-group).'
  }
]

// Joel Schrock owns it for now and manages membership: add the people who
// seed MDM dev credentials as members in Entra. Owners aren't members.
param ownerIds = [
  '7174c869-9650-47a4-a605-c16d9c76db72'
]

// Field Services prod Secrets Officers (Joel approved 2026-11-06). Key Vault
// Secrets Officer on Field Services prod app vaults, starting with
// aep-oncor-pdf-extractor's (rg-pdf-extractor-prod), so a person can seed the
// Anthropic key and sign-in secrets. Non-prod uses "Azure - Field Services
// Non-Prod Contributor" for this; prod gets a group that holds only vault
// access, like "Azure - MDM Non-Prod Secrets Officers". The grant itself is
// in the prod unit's secretsOfficerPrincipalIds, by this group's object ID.
//
// Deploy by hand under a privileged session, never the pipeline:
//   az deployment group create --resource-group rg-fieldservices-prod \
//     --subscription 368a720d-0c06-465b-aefe-9d5645f77283 \
//     --name entra-security-group-field-services-prod-secrets-officers \
//     --template-file modules/entra-security-group/main.bicep \
//     --parameters modules/entra-security-group/instances/field-services-prod-secrets-officers.bicepparam \
//     --query properties.outputs.groupIds.value
using '../main.bicep'

param groups = [
  {
    displayName: 'Azure - Field Services Prod Secrets Officers'
    mailNickname: 'azure-field-services-prod-secrets-officers'
    description: 'Key Vault Secrets Officer on Field Services prod app vaults that hold credentials a person seeds. Pike staff only; no guests. Activate membership just in time; no standing members. Managed in pike-platform (modules/entra-security-group).'
  }
]

// Joel Schrock owns it for now and manages membership. Owners aren't members.
param ownerIds = [
  '7174c869-9650-47a4-a605-c16d9c76db72'
]

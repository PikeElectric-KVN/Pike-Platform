// Field Services prod Contributors (PIM, Joel approved 2026-11-20). The group
// ci/pim/field-services-prod.json makes ELIGIBLE for Contributor on Field
// Services - Prod: members activate it just in time (8 hours, MFA,
// justification, Joel approves), so nobody holds standing prod access.
// Eligibility never expires; who's in the group is what gets reviewed.
// Named like the live non-prod group, "Azure - Field Services Non-Prod
// Contributor" (docs/rbac-design.md).
//
// Deploy by hand under a privileged session, never the pipeline:
//   az deployment group create --resource-group rg-fieldservices-prod \
//     --subscription 368a720d-0c06-465b-aefe-9d5645f77283 \
//     --name entra-security-group-field-services-prod-contributors \
//     --template-file modules/entra-security-group/main.bicep \
//     --parameters modules/entra-security-group/instances/field-services-prod-contributors.bicepparam \
//     --query properties.outputs.groupIds.value
using '../main.bicep'

param groups = [
  {
    displayName: 'Azure - Field Services Prod Contributor'
    mailNickname: 'azure-field-services-prod-contributor'
    description: 'PIM-eligible for Contributor on Field Services - Prod (activate just in time; Joel approves). Pike staff only; no guests. Managed in pike-platform (modules/entra-security-group, ci/pim/).'
  }
]

// Joel Schrock owns it for now and manages membership. Owners aren't members.
param ownerIds = [
  '7174c869-9650-47a4-a605-c16d9c76db72'
]

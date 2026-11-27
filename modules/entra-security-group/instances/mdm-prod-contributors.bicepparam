// MDM prod Contributors (PIM, Joel approved 2026-11-20). The group
// ci/pim/mdm-prod.json makes ELIGIBLE for Contributor on Master Data
// Platform - Prod: members activate it just in time (8 hours, MFA,
// justification, Joel approves), so nobody holds standing prod access.
// Eligibility never expires; who's in the group is what gets reviewed.
// "MDM" like "Azure - MDM Non-Prod Secrets Officers".
//
// MDM Prod has no resource groups yet, so the deployment record goes in
// rg-mdm-dev (the group itself is a tenant object, not in any RG).
// Deploy by hand under a privileged session, never the pipeline:
//   az deployment group create --resource-group rg-mdm-dev \
//     --subscription ad482d17-e1b7-496f-9d97-f56b905c6530 \
//     --name entra-security-group-mdm-prod-contributors \
//     --template-file modules/entra-security-group/main.bicep \
//     --parameters modules/entra-security-group/instances/mdm-prod-contributors.bicepparam \
//     --query properties.outputs.groupIds.value
using '../main.bicep'

param groups = [
  {
    displayName: 'Azure - MDM Prod Contributor'
    mailNickname: 'azure-mdm-prod-contributor'
    description: 'PIM-eligible for Contributor on Master Data Platform - Prod (activate just in time; Joel approves). Pike staff only; no guests. Managed in pike-platform (modules/entra-security-group, ci/pim/).'
  }
]

// Joel Schrock owns it for now and manages membership. Owners aren't members.
param ownerIds = [
  '7174c869-9650-47a4-a605-c16d9c76db72'
]

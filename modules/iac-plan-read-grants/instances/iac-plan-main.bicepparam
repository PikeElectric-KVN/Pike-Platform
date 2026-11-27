// id-iac-plan-main: read access on every adopted subscription, for the
// nightly what-if snapshot, drift-detect and deploy-units' what-if
// re-check. Until this is applied the plan identity reads only the
// handful of workload RGs it was granted, and on 2026-11-05 the snapshot
// failed 597 of ~600 units with "Subscription '...' not found".
//
// Scopes mirror id-iac-plan-pr's live grants (read 2026-11-05), which
// already cover every adopted unit (the PR what-if previews them all),
// minus three that sit under a granted management group
// (Research and Development, SB - Database Team, rg-hub-network).
//
// Left out: Ayan Mullick Sandbox (bd0cc3b6-…, mg-disabled). The
// subscription is Disabled, so Azure refuses any role assignment write
// (ReadOnlyDisabledSubscription, 2026-11-05). Its units can't be previewed
// by this identity until it is re-enabled or its units retired.
//
// Apply (tenant root, under a PIM role that can write role assignments
// there, e.g. User Access Administrator):
//   az deployment mg create --management-group-id 9fbce44f-d64c-4f7e-bbe0-19479c36278b \
//     --location eastus2 --name iac-plan-read-grants-plan-main \
//     --template-file modules/iac-plan-read-grants/main.bicep \
//     --parameters modules/iac-plan-read-grants/instances/iac-plan-main.bicepparam
using '../main.bicep'

// id-iac-plan-main-dev-eastus2-001 (rg-pike-dev-sandbox).
param principalId = '90656269-0397-4a88-96a2-84d8db15fe8c'

param whatIfOperatorRoleGuid = 'bd618c3b-cec0-59dc-949d-0f4f5eb32452'
param whatIfOperatorTenantRootRoleGuid = '0e163610-d75f-57a6-a935-917ed52e4d05'

param managementGroups = [
  { name: 'mg-businessapps' }
  { name: 'mg-engineering' }
  { name: 'mg-itinfrastructure' }
  { name: 'mg-itinnovations' }
  { name: 'mg-itsecurity' }
  { name: 'mg-itsupport' }
  { name: 'mg-sandbox' }
  { name: 'mg-sharedservices' }
  { name: 'mg-telecom' }
  { name: 'mg-transmission' }
  { name: 'mg-vendorvdi' }
  { name: 'mg-electriccode', outsidePikeRoot: true }
]

param subscriptions = [
  { id: '0c8fbed1-5596-4c39-a2ad-22051644875d' } // Lift and Shift Migration Test (mg-pikeroot)
  { id: '84bebef4-e2e3-4326-9391-19dff7a96fe2' } // Lift and Shift Migration (mg-pikeroot)
  { id: '49521f20-7af0-4335-a130-05f0172def8e' } // Power Contracting (mg-pikeroot)
  { id: 'b0581a21-6e46-4017-b0f1-3530d11b35b3' } // Microsoft Azure Enterprise (mg-pikeenterprises)
  { id: 'b360c1fa-450d-4c93-99ad-a3e5f321660c' } // Cloud Subscription (mg-pikeenterprises)
  { id: 'd3223ff9-6b6c-441b-ace2-6c4a54fa49ea' } // Marketplace Procurement (mg-pikeenterprises)
  { id: 'edf911cc-5f55-424e-8b51-ca648884e6e3' } // Pike Enterprises (mg-pikeenterprises)
  { id: 'ff0eee08-880a-4093-8bad-8a49846fea02' } // Pike Electric (mg-pikeenterprises)
  { id: 'e1d047b6-f4f1-41a7-bbab-0459a254f7d5' } // Engineering AVD (mg-rootvdi)
  { id: '196c414f-5ca3-4acf-8161-f81d55500a89', outsidePikeRoot: true } // Azure DevTest subscription 1 (tenant root)
  { id: '51d269a4-7274-4e65-8229-91b4e11a3d40', outsidePikeRoot: true } // RW - Sandbox (tenant root)
]

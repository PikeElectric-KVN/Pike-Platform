// PENDING-IDENTITY: set pimPrincipalId and pimOperatorRoleGuid once the identity and role exist (runbook "PIM identity"), then delete this line.
// Master Data Platform - Prod (b0c7b5ab-35e4-424f-b3c7-df00eb1e9bcf). Apply with: az deployment sub create --subscription b0c7b5ab-35e4-424f-b3c7-df00eb1e9bcf --location eastus2 \
//   --name iac-pim-operator-grant --template-file modules/iac-pim-operator-grant/main.bicep \
//   --parameters modules/iac-pim-operator-grant/instances/mdm-prod.bicepparam
using '../main.bicep'

param pimPrincipalId = '00000000-0000-0000-0000-000000000000'
param pimOperatorRoleGuid = '00000000-0000-0000-0000-000000000000'

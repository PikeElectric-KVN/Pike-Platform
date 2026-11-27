// PENDING-IDENTITY: set pimPrincipalId and pimOperatorRoleGuid once the identity and role exist (runbook "PIM identity"), then delete this line.
// Field Services - Prod (368a720d-0c06-465b-aefe-9d5645f77283). Apply with: az deployment sub create --subscription 368a720d-0c06-465b-aefe-9d5645f77283 --location eastus2 \
//   --name iac-pim-operator-grant --template-file modules/iac-pim-operator-grant/main.bicep \
//   --parameters modules/iac-pim-operator-grant/instances/field-services-prod.bicepparam
using '../main.bicep'

param pimPrincipalId = '00000000-0000-0000-0000-000000000000'
param pimOperatorRoleGuid = '00000000-0000-0000-0000-000000000000'

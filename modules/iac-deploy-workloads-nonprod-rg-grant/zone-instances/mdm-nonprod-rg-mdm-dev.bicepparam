// rg-mdm-dev's hub DNS-zone joins, split out of
// ../instances/mdm-nonprod-rg-mdm-dev.bicepparam when that became
// pipeline-applied (2026-11-09, Joel, option A). A cloud team lead deploys
// this at subscription scope in Master Data Platform - Non-Prod
// (ad482d17-e1b7-496f-9d97-f56b905c6530) under their own access:
// docs/runbooks/pipeline-identities.md, "Grant a workload RG from code".
// Every assignment exists live (read 2026-11-09), so deploying it changes
// nothing.
using '../zone-joins.bicep'

// id-iac-deploy-workloads-nonprod-dev-eastus2-001.
param deployPrincipalId = 'ad0f642c-9314-4de3-a409-c43085552016'
param networkJoinerRoleGuid = 'c633f96c-2bfc-5e9d-b624-624da7fa3026'

// Postgres registers here. The zone is already linked to the MDM VNet
// by rg-mdm-shared, so joining is all the server needs. The Container
// Apps environment's private endpoint registers in the hub's
// azurecontainerapps zone (2026-11-02). The storage account's blob
// endpoint registers in Pike-Network-Group's blob zone, the one the hub
// uses (2026-11-03). Its group is spelled Pike-Network-Group here, as
// it was when the live assignment was made: the assignment's name is a
// guid() of the zone ID, so the casing keeps it 891ea669-..., and
// deploying this changes nothing (the instance had pike-network-group,
// which would hash to a second name and fail as RoleAssignmentExists).
param privateDnsZoneIds = [
  '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-dns-privatelink/providers/Microsoft.Network/privateDnsZones/privatelink.postgres.database.azure.com'
  '/subscriptions/dd3b0df5-64b5-4957-91d9-460799751de0/resourceGroups/rg-dns-privatelink/providers/Microsoft.Network/privateDnsZones/privatelink.eastus2.azurecontainerapps.io'
  '/subscriptions/b0581a21-6e46-4017-b0f1-3530d11b35b3/resourceGroups/Pike-Network-Group/providers/Microsoft.Network/privateDnsZones/privatelink.blob.core.windows.net'
]

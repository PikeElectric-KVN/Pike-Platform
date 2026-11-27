// workloads/it-security-redcanary/prod/rg-entralogs-redcanary/main.bicepparam
// `az group export` left both of main.bicep's params without a defaultValue
// (unusual -- it normally fills in the current resource name), so they're
// supplied here instead, read directly off the live resources
// (`az monitor log-analytics workspace show` / `... data-export show`,
// 2026-10-06) so the unit matches live exactly, per ADR-0007.
using './main.bicep'

param workspaces_law_entraid_redcanary_name = 'law-entraid-redcanary'

// Destination of the RC-MSFT-Entra-ID-Data-Export rule below: RedCanary's own
// Event Hub namespace, in RedCanary's subscription (3df43e8d-e830-4d35-92b6-
// 68309c81a5ab), not Pike's. Not a secret (it's a resourceId, the same shape
// as a cross-subscription peering or private-endpoint target, and the export
// itself carries it inline) -- but flagged per this adoption's sensitivity
// note since it names the vendor's MDR log-ingestion endpoint. Confirmed live
// via `az monitor log-analytics workspace data-export show` on 2026-10-06.
param namespaces_rc_azure_log_ingest_eastus_externalid = '/subscriptions/3df43e8d-e830-4d35-92b6-68309c81a5ab/resourceGroups/azure-log-ingest/providers/Microsoft.EventHub/namespaces/rc-azure-log-ingest-eastus'

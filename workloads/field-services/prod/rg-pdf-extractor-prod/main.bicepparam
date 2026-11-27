// workloads/field-services/prod/rg-pdf-extractor-prod/main.bicepparam
// Prod counterpart of nonprod/rg-pdf-extractor-uat/main.bicepparam: the Key
// Vault, deploy identity and NFS session share (./main.bicep) for
// aep-oncor-pdf-extractor in "Field Services - Prod". The deploy identity trusts only the app repo's `prod` GitHub
// Environment, which needs a reviewer's approval (promote-prod.yml).
//
// Deployed only by deploy-prod.yml, as id-iac-deploy-workloads-prod, for a
// `prod/` tag on a main commit after the `prod` environment's approval
// (docs/plans/prod-stage.md). Never by hand. The resource group and the
// identity's conditioned grant come from
// modules/iac-deploy-workloads-prod-rg-grant/instances/field-services-prod-rg-pdf-extractor-prod.bicepparam,
// which a cloud team lead applies first.
//
// Secret values are seeded separately via
// modules/app-platform-stack/seed-secrets.sh, never in Bicep.
using './main.bicep'
import { landingZone } from '../../../../landing-zone/exports.bicep' // shared IDs (GAPS #130)

param appName = 'pdf-extractor'
param tier = 'prod'
param logAnalyticsWorkspaceId = '/subscriptions/368a720d-0c06-465b-aefe-9d5645f77283/resourceGroups/rg-fieldservices-prod/providers/Microsoft.OperationalInsights/workspaces/log-fieldservices-prod-eastus2-001'
param sharedAcrName = 'crfieldservicesprodeastus2001'
param sharedAcrResourceGroupName = 'rg-fieldservices-shared-prod'
param containerAppsEnvironmentName = 'cae-fieldservices-prod-eastus2-001'
param containerAppsEnvironmentResourceGroupName = 'rg-fieldservices-prod'
param githubOrg = 'PikeElectric'
param githubOrgId = '2332488'
param githubRepo = 'aep-oncor-pdf-extractor'
param githubRepoId = '1393462073'
// 'Azure - Field Services Prod Secrets Officers' (modules/entra-security-group,
// #338): no standing members, activated just in time to seed secrets.
param secretsOfficerPrincipalIds = ['9553bed0-a079-4328-be87-37d467253f3c']
// The vault's private endpoint (docs/plans/prod-vault-private-endpoint.md
// PV-2): snet-pe in the apps' VNet, registered in the zone the hub resolves
// from (D1), so the Container App and a laptop on Pike's network reach it.
param keyVaultPrivateEndpointSubnetId = '/subscriptions/368a720d-0c06-465b-aefe-9d5645f77283/resourceGroups/rg-fieldservices-prod/providers/Microsoft.Network/virtualNetworks/vnet-fieldservices-prod-eastus2-001/subnets/snet-pe'
param keyVaultPrivateDnsZoneId = landingZone.prod.privateDnsZoneIds['privatelink.vaultcore.azure.net']
// The session share's endpoint registers in the file zone the hub resolves
// (core-shared, used by 23 of the tenant's 25 file endpoints;
// docs/plans/app-session-share.md D1). It shares snet-pe with the vault's.
param sessionSharePrivateDnsZoneId = landingZone.prod.privateDnsZoneIds['privatelink.file.core.windows.net']
param costCenter = 'CC-FIELDSERVICES'
param owner = 'field-services-team'
param applicationName = 'AEP Oncor PDF Extractor'

// workloads/field-services/prod/rg-ops-request-assistant-prod/main.bicepparam
// Prod counterpart of nonprod/rg-ops-request-assistant-uat (see main.bicep for
// why it's hand-written and why its database differs from non-prod's).
//
// Deployed only by deploy-prod.yml, as id-iac-deploy-workloads-prod, for a
// `prod/` tag on a main commit after the `prod` environment's approval
// (docs/runbooks/deploy-to-prod.md). Never by hand. The resource group and the
// identity's conditioned grant come from
// modules/iac-deploy-workloads-prod-rg-grant/instances/field-services-prod-rg-ops-request-assistant-prod.bicepparam,
// which a cloud team lead applies first.
//
// Values are domains/field-services.json tiers.prod's and the catalog's
// prod-standard, as the engine renders them. Secrets are seeded separately
// (modules/app-platform-stack/seed-secrets.sh) by someone activated into the
// prod Secrets Officers group, never in Bicep.
using './main.bicep'
import { landingZone } from '../../../../landing-zone/exports.bicep' // shared IDs (GAPS #130)

param appName = 'ops-request-assistant'
param tier = 'prod'
param logAnalyticsWorkspaceId = '/subscriptions/368a720d-0c06-465b-aefe-9d5645f77283/resourceGroups/rg-fieldservices-prod/providers/Microsoft.OperationalInsights/workspaces/log-fieldservices-prod-eastus2-001'
param sharedAcrName = 'crfieldservicesprodeastus2001'
param sharedAcrResourceGroupName = 'rg-fieldservices-shared-prod'
param containerAppsEnvironmentName = 'cae-fieldservices-prod-eastus2-001'
param containerAppsEnvironmentResourceGroupName = 'rg-fieldservices-prod'
param githubOrg = 'PikeElectric'
param githubOrgId = '2332488'
param githubRepo = 'ops-request-assistant'
param githubRepoId = '1402444300'
param secretsOfficerPrincipalIds = ['9553bed0-a079-4328-be87-37d467253f3c'] // Azure - Field Services Prod Secrets Officers
// The vault's private endpoint (prod vaults have public access disabled): the domain's
// prod endpoint subnet, registered in the vault zone the hub resolves from.
param keyVaultPrivateEndpointSubnetId = '/subscriptions/368a720d-0c06-465b-aefe-9d5645f77283/resourceGroups/rg-fieldservices-prod/providers/Microsoft.Network/virtualNetworks/vnet-fieldservices-prod-eastus2-001/subnets/snet-pe'
param keyVaultPrivateDnsZoneId = landingZone.prod.privateDnsZoneIds['privatelink.vaultcore.azure.net']
param costCenter = 'CC-FIELDSERVICES'
param owner = 'field-services-team'
param applicationName = 'Ops Request Assistant'
// database (capabilities/postgresql-flexible-server, profile prod-standard): psql-ops-request-assistant-prod-eastus2-001,
// admin id-migrate-ops-request-assistant-prod (no GitHub credential in prod). Removing it detaches the server;
// it stays in Azure, with its data, until the cloud team removes it.
param postgresDelegatedSubnetId = '/subscriptions/368a720d-0c06-465b-aefe-9d5645f77283/resourceGroups/rg-fieldservices-prod/providers/Microsoft.Network/virtualNetworks/vnet-fieldservices-prod-eastus2-001/subnets/snet-db'
param postgresPrivateDnsZoneId = landingZone.prod.privateDnsZoneIds['privatelink.postgres.database.azure.com']
param postgresSkuName = 'Standard_D4ds_v5'
param postgresTier = 'GeneralPurpose'
param postgresHighAvailability = 'ZoneRedundant'
param postgresGeoRedundantBackup = 'Enabled'
param postgresBackupRetentionDays = 35
param postgresInstance = '001'

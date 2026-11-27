// workloads/field-services/nonprod/rg-ops-request-assistant-uat/main.bicepparam
// UAT-tier counterpart of rg-ops-request-assistant-dev/main.bicepparam — see
// that file for the full rationale.
// Redeployed 2026-11-10 (comment only): deploy-units skipped this unit's
// deploys from O5 (#361) until #398 fixed the deploy condition.
using './main.bicep'

param appName = 'ops-request-assistant'
param tier = 'uat'
param logAnalyticsWorkspaceId = '/subscriptions/03614ca2-2e7d-4eb7-b2ec-293e243f9dc3/resourceGroups/rg-fieldservices-uat/providers/Microsoft.OperationalInsights/workspaces/log-fieldservices-uat-eastus2-001'
param sharedAcrName = 'crfieldservicesnonprodeastus2001'
param sharedAcrResourceGroupName = 'rg-fieldservices-shared'
param containerAppsEnvironmentName = 'cae-fieldservices-uat-eastus2-001'
param containerAppsEnvironmentResourceGroupName = 'rg-fieldservices-uat'
param githubOrg = 'PikeElectric'
param githubOrgId = '2332488'
param githubRepo = 'ops-request-assistant'
param githubRepoId = '1402444300'
param secretsOfficerPrincipalIds = ['a690387c-c696-4f01-876b-4424d7edc38b'] // JSchrock-adm (sole secrets officer for now — confirmed via az ad signed-in-user show, expand to a real group once Field Services' Entra group structure is sorted out)
param officerPrincipalType = 'User'
param costCenter = 'CC-FIELDSERVICES'
param owner = 'field-services-team'
param applicationName = 'Ops Request Assistant'

// The adopted Postgres server's native admin login, as live (D4, 2026-11-10;
// see main.bicep). Immutable: changing it fails the deploy.
param adoptedServerAdminLogin = 'pgadminembx4mirrp4gg'

// workloads/field-services/nonprod/rg-pdf-extractor-uat/main.bicepparam
// Force-redeploy touch #6 (2026-10-02): adds containerAppsEnvironmentName/
// containerAppsEnvironmentResourceGroupName — see rg-pdf-extractor-dev's
// main.bicepparam for the full rationale.
// Force-redeploy touch #5 (2026-10-02): the previous automated run (merge
// of #149) hit Azure's known Deployment Stacks reconciliation hang
// (dev's own stack stuck "Running" 17+ min with all child resources
// already Succeeded) and was cancelled + the stuck deployment cancelled
// directly. This forces a clean retry with #148's Contributor and
// #149's AcrPush + grantor-condition fixes all live.
// Force-redeploy touch #4 (2026-10-02): exercises the
// deployments/operationstatuses/read fix (#144), live in Azure already
// but this merge only touched the role module, not these unit files.
// Force-redeploy touch #3 (2026-10-02): the Log Analytics sharedkeys
// grant (#142) is live in Azure already, but this merge only touched the
// role module, not these unit files, so deploy-units found 0 affected
// units and skipped the deploy. Forces a fresh run that actually attempts
// dev/qa/uat with the grant now in place.
// Force-redeploy touch #2 (2026-10-02): re-triggers deploy-units so the
// override-carry-forward fix (deploy-units.yml, this same day) is the one
// actually exercised, not a rerun pinned to the pre-fix workflow snapshot.
// Same property-removal noise as before (isolationScope default) — see
// the first force-redeploy touch's comment above for the full context.
// Force-redeploy touch (2026-10-02): every prior deploy-units attempt
// for this unit reran against the ORIGINAL triggering commit from #130's
// merge — GitHub Actions reruns always use that commit's snapshot, never
// latest main, so none of #133/#135/#136/#137's fixes (real param
// values, corrected RBAC, auto-clear of stuck deployments) actually took
// effect in any rerun since. This line forces affected-units.sh to see
// this unit as changed against current main, so the next deploy-units
// run picks up everything merged since.
// UAT-tier counterpart of rg-pdf-extractor-dev/main.bicepparam — see that
// file for the full rationale. Same Anthropic key value as dev/qa, seeded
// separately per tier via modules/app-platform-stack/seed-secrets.sh
// (never shared across vaults, never in Bicep).
using './main.bicep'

param appName = 'pdf-extractor'
param tier = 'uat'
param logAnalyticsWorkspaceId = '/subscriptions/03614ca2-2e7d-4eb7-b2ec-293e243f9dc3/resourceGroups/rg-fieldservices-uat/providers/Microsoft.OperationalInsights/workspaces/log-fieldservices-uat-eastus2-001'
param sharedAcrName = 'crfieldservicesnonprodeastus2001'
param sharedAcrResourceGroupName = 'rg-fieldservices-shared'
param containerAppsEnvironmentName = 'cae-fieldservices-uat-eastus2-001'
param containerAppsEnvironmentResourceGroupName = 'rg-fieldservices-uat'
param githubOrg = 'PikeElectric'
param githubOrgId = '2332488'
param githubRepo = 'aep-oncor-pdf-extractor'
param githubRepoId = '1393462073'
param secretsOfficerPrincipalIds = ['af296139-56ca-47ff-8910-fb5530e7a65d'] // 'Azure - Field Services Non-Prod Contributor'
// The session share's firewall allows only the environment's own subnet,
// by service endpoint, as live (docs/plans/app-session-share.md SS-5).
param sessionShareSubnetId = '/subscriptions/03614ca2-2e7d-4eb7-b2ec-293e243f9dc3/resourceGroups/rg-fieldservices-shared/providers/Microsoft.Network/virtualNetworks/vnet-fieldservices-nonprod-eastus2-001/subnets/snet-cae-uat'
param costCenter = 'CC-FIELDSERVICES'
param owner = 'field-services-team'
param applicationName = 'AEP Oncor PDF Extractor'

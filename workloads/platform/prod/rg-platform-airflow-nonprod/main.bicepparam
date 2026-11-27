// workloads/platform/prod/rg-platform-airflow-nonprod/main.bicepparam
// The non-prod Airflow (ADR-0013 Phase 3). Deployed from a prod/ tag by
// deploy-prod.yml, once its grant instance
// (modules/iac-deploy-workloads-prod-rg-grant/instances/
// platform-prod-rg-platform-airflow-nonprod.bicepparam) is applied by hand.
// Steps in order: docs/runbooks/airflow.md.
using './main.bicep'

// Domains with jobs in a DAG (airflow/dags/dags.json). Field Services
// joined with ofs-spl in uat (2026-11-21).
param domains = ['mdm', 'field-services']

// The Entra sign-in registration
// (modules/entra-app-registration/instances/platform-airflow-nonprod.bicepparam),
// applied by hand: its clientId output, and its GRP_SEC_Platform Airflow
// Admins group's object ID. Registered 2026-11-20 (runbook step 5).
param ssoClientId = 'f3fe0e20-da59-4d9b-b125-887df1e56384' // Pike Airflow (non-prod)
param adminGroupObjectId = 'c5b56c8c-ae56-447c-9f5b-900eecc8e46e' // GRP_SEC_Platform Airflow Admins

param costCenter = 'CC-PLATFORM'
param owner = 'team-platform'
param applicationName = 'Pike Platform Airflow'

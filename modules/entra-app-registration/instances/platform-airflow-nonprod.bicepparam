// The non-prod Airflow's Entra sign-in (ADR-0013 Phase 3; Joel, 2026-11-19:
// public UI, Entra as the gate). Deploy by hand under a privileged session,
// never the pipeline: docs/runbooks/airflow.md and
// docs/runbooks/entra-app-registration.md.
//   az deployment group create --resource-group rg-platform-airflow-nonprod \
//     --subscription dd3b0df5-64b5-4957-91d9-460799751de0 \
//     --template-file modules/entra-app-registration/main.bicep \
//     --parameters modules/entra-app-registration/instances/platform-airflow-nonprod.bicepparam
using '../main.bicep'

param appName = 'platform-airflow'
// The registration's own tier label. The one Airflow serves dev, qa and uat
// (one instance per band, ADR-0013 D3); 'dev' is the module's non-prod value.
param tier = 'dev'
param displayName = 'Pike Airflow (non-prod)'

// rg-platform-airflow-nonprod's airflowUrl output (deployed 2026-11-20),
// plus /auth/oauth-authorized/azure (FAB's OAuth callback, under the
// /auth path Airflow 3 mounts the FAB auth manager at).
param redirectUri = 'https://ca-airflow-api-nonprod.orangesky-81d7af3d.eastus2.azurecontainerapps.io/auth/oauth-authorized/azure' // airflowUrl from prod/2026.11.20-2

// Exact, case-sensitive: airflow/webserver_config.py maps each value to the
// Airflow role of the same name (ADR-0013 D6). A domain's two roles reach
// only that domain's DAGs (each DAG's access_control, from dags.json).
param appRoles = [
  {
    value: 'Admin'
    displayName: 'Airflow Admin'
    description: 'The cloud team: every DAG, Airflow settings and users.'
  }
  {
    value: 'mdm-op'
    displayName: 'MDM job owner'
    description: 'Trigger, clear and re-run MDM\'s DAGs. Nothing else.'
  }
  {
    value: 'mdm-viewer'
    displayName: 'MDM job viewer'
    description: 'Read MDM\'s DAGs, runs and logs.'
  }
  {
    value: 'field-services-op'
    displayName: 'Field Services job owner'
    description: 'Trigger, clear and re-run Field Services\' DAGs. Nothing else.'
  }
  {
    value: 'field-services-viewer'
    displayName: 'Field Services job viewer'
    description: 'Read Field Services\' DAGs, runs and logs.'
  }
]

// Pike staff in these groups only: anyone else can't sign in at all.
param appRoleAssignmentRequired = true

param accessGroups = [
  {
    displayName: 'GRP_SEC_Platform Airflow Admins'
    mailNickname: 'grp-sec-platform-airflow-admins'
    description: 'Non-prod Airflow: Admin (the cloud team). Also Key Vault Secrets Officer on kv-airflow-np-eus2-001, to seed the sign-in secret. Pike staff only; no guests.'
    role: 'Admin'
  }
  {
    displayName: 'GRP_SEC_MDM Job Owners'
    mailNickname: 'grp-sec-mdm-job-owners'
    description: 'Non-prod Airflow: trigger, clear and re-run MDM\'s DAGs (ADR-0013 D6). Pike staff only; no guests.'
    role: 'mdm-op'
  }
  {
    displayName: 'GRP_SEC_MDM Job Viewers'
    mailNickname: 'grp-sec-mdm-job-viewers'
    description: 'Non-prod Airflow: read MDM\'s DAGs, runs and logs. Pike staff only; no guests.'
    role: 'mdm-viewer'
  }
  {
    displayName: 'GRP_SEC_Field Services Job Owners'
    mailNickname: 'grp-sec-field-services-job-owners'
    description: 'Non-prod Airflow: trigger, clear and re-run Field Services\' DAGs (ADR-0013 D6). Pike staff only; no guests.'
    role: 'field-services-op'
  }
  {
    displayName: 'GRP_SEC_Field Services Job Viewers'
    mailNickname: 'grp-sec-field-services-job-viewers'
    description: 'Non-prod Airflow: read Field Services\' DAGs, runs and logs. Pike staff only; no guests.'
    role: 'field-services-viewer'
  }
]

// Joel Schrock owns every group for now (2026-11-19; Field Services' two added
// 2026-11-21) and manages membership.
param groupOwnerIds = [
  '7174c869-9650-47a4-a605-c16d9c76db72'
]

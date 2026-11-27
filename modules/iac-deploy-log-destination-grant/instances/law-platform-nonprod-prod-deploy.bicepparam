// Log Destination on law-platform-nonprod for id-iac-deploy-workloads-prod
// (ADR-0014, ADR-0013 Phase 3): the non-prod Airflow
// (workloads/platform/prod/rg-platform-airflow-nonprod) is a prod-stage unit,
// deployed by the prod identity, but its logs are non-prod and go to the
// non-prod workspace. Deploy at resource-group scope in Shared Services
// (dd3b0df5-64b5-4957-91d9-460799751de0), rg-platform-logs, after the
// workspace exists: docs/runbooks/pipeline-identities.md, "Let a band's
// deploy identity log to its central workspace".
// APPLIED BY HAND, NEVER BY A PIPELINE.
using '../main.bicep'

param workspaceName = 'law-platform-nonprod'
// id-iac-deploy-workloads-prod-prod-eastus2-001: its principalId output.
param deployPrincipalId = '62e0b60d-3c59-4dbb-a13e-2bd0fe73a1d2'
// Pike IaC Deploy Log Destination: guid(mg-pikeroot, roleName).
param logDestinationRoleGuid = '3305a24d-dc79-527b-8507-5043e8b661fa'

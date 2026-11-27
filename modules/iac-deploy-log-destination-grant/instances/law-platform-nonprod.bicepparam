// Log Destination on law-platform-nonprod for id-iac-deploy-workloads-nonprod
// (ADR-0014): non-prod app units send their diagnostics and Application
// Insights to the central non-prod workspace. Deploy at resource-group
// scope in Shared Services (dd3b0df5-64b5-4957-91d9-460799751de0),
// rg-platform-logs, after the workspace exists:
// docs/runbooks/pipeline-identities.md, "Let a band's deploy identity log
// to its central workspace". APPLIED BY HAND, NEVER BY A PIPELINE.
using '../main.bicep'

param workspaceName = 'law-platform-nonprod'
// id-iac-deploy-workloads-nonprod-dev-eastus2-001: its principalId output.
param deployPrincipalId = 'ad0f642c-9314-4de3-a409-c43085552016'
// Pike IaC Deploy Log Destination: guid(mg-pikeroot, roleName).
param logDestinationRoleGuid = '3305a24d-dc79-527b-8507-5043e8b661fa'

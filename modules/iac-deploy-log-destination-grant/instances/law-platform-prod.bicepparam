// Log Destination on law-platform-prod for id-iac-deploy-workloads-prod
// (ADR-0014): prod app units send their diagnostics and Application
// Insights to the central prod workspace. Deploy at resource-group scope
// in Shared Services (dd3b0df5-64b5-4957-91d9-460799751de0),
// rg-platform-logs, after the workspace exists:
// docs/runbooks/pipeline-identities.md, "Let a band's deploy identity log
// to its central workspace". APPLIED BY HAND, NEVER BY A PIPELINE.
using '../main.bicep'

param workspaceName = 'law-platform-prod'
// id-iac-deploy-workloads-prod-prod-eastus2-001: its principalId output.
param deployPrincipalId = '62e0b60d-3c59-4dbb-a13e-2bd0fe73a1d2'
// Pike IaC Deploy Log Destination: guid(mg-pikeroot, roleName).
param logDestinationRoleGuid = '3305a24d-dc79-527b-8507-5043e8b661fa'

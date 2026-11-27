// pike-platform :: modules/job-starter-role
// ADR-0013 decision 7 (D5, approved 2026-11-16): the custom role that may
// start a Container Apps Job and read it and its execution history, and
// nothing else. Granted per job, by that job's unit
// (modules/job-start-grants), to the run-job dispatch identity (and, in
// Phase 3, the scheduler's).
//
// Not the built-in Container Apps Jobs Operator or Jobs Contributor: both
// include Microsoft.App/jobs/*/action, which matches listSecrets (Microsoft
// Learn, Container Apps jobs, "Security"). Start rights still amount to the
// job's own identity, because the start API accepts a template override;
// the run-job workflow never sends one, and whoever holds this role is
// treated as holding the job's identity.
//
// The three actions are exactly D5's. Polling an execution uses the
// execution-history list (jobs/executions/read), not the single-execution
// read (jobs/execution/read), so nothing more is needed.
//
// Deployed once at mg-pikeroot (as the other Pike custom roles), so it can
// be assigned on any job below it; its GUID is guid(mg-pikeroot, roleName):
// 620058a8-7ec4-5a17-a934-4c18c3713864. A role definition is a tenant-level
// object; creating it is landing-zone-level work a cloud team lead runs by
// hand (ADR-0008, docs/runbooks/jobs.md).

targetScope = 'managementGroup'

@description('Display name of the custom role. Changing it changes the role GUID (it seeds guid()), so treat it as fixed once deployed.')
param roleName string = 'Pike Container Apps Job Starter'

@description('Where the role may be assigned. Default: this management group and everything under it.')
param assignableScopes array = [
  managementGroup().id
]

var actions = [
  'Microsoft.App/jobs/start/action'
  'Microsoft.App/jobs/read'
  'Microsoft.App/jobs/executions/read'
]

resource role 'Microsoft.Authorization/roleDefinitions@2022-04-01' = {
  name: guid(managementGroup().id, roleName)
  properties: {
    roleName: roleName
    description: 'Start a Container Apps Job and read it and its execution history. No write, no secrets (not listSecrets), no stop. Granted per job. Managed by pike-platform (ADR-0013 D5).'
    type: 'CustomRole'
    permissions: [
      {
        actions: actions
        notActions: []
        dataActions: []
        notDataActions: []
      }
    ]
    assignableScopes: assignableScopes
  }
}

@description('Role definition GUID. Units pass it to modules/job-start-grants (jobStarterRoleGuid).')
output roleDefinitionGuid string = role.name

@description('Full resource ID of the role definition.')
output roleDefinitionId string = role.id

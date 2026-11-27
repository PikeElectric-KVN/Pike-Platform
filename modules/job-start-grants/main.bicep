// pike-platform :: modules/job-start-grants
// ADR-0013 decision 7 (D5): Pike Container Apps Job Starter
// (modules/job-starter-role) on each registered job, one assignment per job
// and principal, scoped to the job itself. Called by the job's own unit with
// its registered jobs (jobs.json), so removing a job from the request
// removes its grant from the unit (detached, never left unmanaged on the
// RG), and nothing here can start a job the unit didn't register.
//
// Each job must exist: a role assignment can't be scoped to a missing
// resource. A new job's first deploy comes first, as for its failure alert.
//
// The deploy identity can only make these assignments once its RBAC Grantor
// condition on the RG lists the role's GUID (the unit's grant instance,
// redeployed by hand: docs/runbooks/jobs.md).

targetScope = 'resourceGroup'

@description('Jobs in this resource group to grant start on.')
param jobNames string[]

@description('Principals (service principals) that may start each job: the run-job dispatch identity, and later the scheduler\'s.')
param principalIds string[]

@description('GUID of Pike Container Apps Job Starter (modules/job-starter-role): 620058a8-7ec4-5a17-a934-4c18c3713864 at mg-pikeroot.')
param roleDefinitionGuid string

@description('Who the grant is for, in each assignment\'s description.')
param purpose string = 'run-job dispatch (ADR-0013 D5)'

var pairs = flatten(map(jobNames, j => map(principalIds, p => {
  job: j
  principalId: p
})))

resource jobs 'Microsoft.App/jobs@2024-03-01' existing = [for p in pairs: {
  name: p.job
}]

resource grants 'Microsoft.Authorization/roleAssignments@2022-04-01' = [for (p, i) in pairs: {
  name: guid(jobs[i].id, p.principalId, roleDefinitionGuid)
  scope: jobs[i]
  properties: {
    principalId: p.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', roleDefinitionGuid)
    description: 'Start ${p.job}: ${purpose}.'
  }
}]

output grantCount int = length(pairs)

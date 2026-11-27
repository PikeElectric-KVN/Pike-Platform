// pike-platform :: modules/job-fail-drill
// ADR-0013 Phase 2 gate: a failed-execution alert proven to fire. This is a
// platform-owned Manual job that does nothing but fail: its one container
// prints a line and exits 1, with no retry. The alert fire test
// (ci/alert-fire-test, scenario kind job-failed-execution) starts it as the
// tier's alert-fire-test identity and proves the job's failure alert
// (modules/alerts-container-apps-job, created by the caller) fires and
// reaches the action group.
//
// Why a job of its own: no real job can be made to fail on purpose without
// a start-time template override, and overrides are what D5 rules out. A
// job that always fails needs none, so its starter holds only Pike
// Container Apps Job Starter on it, exactly what run-job holds on the
// registered jobs: the drill also proves that role is enough to start a job
// and follow its execution.
//
// Fully declared here (image, command, trigger), not deployed by
// build-deploy, so the unit owns all of it and what-if previews it. The
// image is the domain registry's imported Azure Linux Python base
// (golden-paths/containerize-service import-base-images.sh), pulled as its
// own identity, which has AcrPull on that registry and nothing else. It
// reads nothing, writes nothing and holds no secret.

targetScope = 'resourceGroup'

@description('Domain slug, e.g. "mdm".')
param workloadName string

param regionCode string = 'eastus2'
param instance string = '001'
param location string = resourceGroup().location

@description('Resource ID of the tier\'s Container Apps environment.')
param containerAppsEnvironmentId string

@description('The domain registry (its name and resource group), which holds the imported base image.')
param registryName string
param registryResourceGroupName string

@description('Base image path in that registry: a Python image, since the container runs python3.')
param baseImage string = 'azurelinux/base/python:3.12'

@description('Principals that may start the drill (the alert-fire-test identity), with Pike Container Apps Job Starter on this job only. Empty: none.')
param starterPrincipalIds string[] = []

@description('GUID of Pike Container Apps Job Starter. Required with starterPrincipalIds.')
param starterRoleGuid string = ''

param costCenter string
param owner string
param applicationName string

// Dev only, fixed: a drill never runs in qa, uat or prod.
var environment = 'dev'
var jobName = 'job-fail-drill'
var identityName = 'id-job-fail-drill-${workloadName}-${environment}-${regionCode}-${instance}'

var mandatoryTags = {
  CostCenter: costCenter
  Environment: environment
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

resource identity 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: identityName
  location: location
  tags: mandatoryTags
}

module acrPull '../container-registry/acr-pull-assignment.bicep' = {
  name: take('acrpull-${jobName}-${workloadName}', 64)
  scope: resourceGroup(registryResourceGroupName)
  params: {
    registryName: registryName
    principalId: identity.properties.principalId
    role: 'AcrPull'
  }
}

resource job 'Microsoft.App/jobs@2024-03-01' = {
  name: jobName
  location: location
  tags: mandatoryTags
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${identity.id}': {}
    }
  }
  properties: {
    environmentId: containerAppsEnvironmentId
    workloadProfileName: 'Consumption'
    configuration: {
      triggerType: 'Manual'
      replicaTimeout: 120
      replicaRetryLimit: 0
      manualTriggerConfig: {
        parallelism: 1
        replicaCompletionCount: 1
      }
      registries: [
        {
          server: '${registryName}.azurecr.io'
          identity: identity.id
        }
      ]
    }
    template: {
      containers: [
        {
          name: jobName
          image: '${registryName}.azurecr.io/${baseImage}'
          command: [
            'python3'
            '-c'
            'import sys; print("job-fail-drill: a synthetic failed execution for the job alert drill (ADR-0013 Phase 2). Exits 1 on purpose."); sys.exit(1)'
          ]
          resources: {
            cpu: json('0.25')
            memory: '0.5Gi'
          }
        }
      ]
    }
  }
  dependsOn: [
    acrPull
  ]
}

resource starterGrants 'Microsoft.Authorization/roleAssignments@2022-04-01' = [for p in (empty(starterRoleGuid) ? [] : starterPrincipalIds): {
  name: guid(job.id, p, starterRoleGuid)
  scope: job
  properties: {
    principalId: p
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', starterRoleGuid)
    description: 'Start job-fail-drill: the alert fire test (ADR-0013 Phase 2).'
  }
}]

output jobName string = job.name
output jobResourceId string = job.id
output identityPrincipalId string = identity.properties.principalId

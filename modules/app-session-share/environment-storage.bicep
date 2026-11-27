// pike-platform :: modules/app-session-share/environment-storage.bicep
// Registers an app's NFS session share on the domain's shared Container Apps
// environment, so the app's own app.bicep can mount it by name. Deployed
// scoped to the environment's resource group (cross-RG, like
// modules/container-apps/environment-join-assignment.bicep).
//
// The deploying identity needs "Pike IaC Deploy Environment Storage" on the
// environment (modules/iac-deploy-environment-storage-role, plan SS-1):
// read the environment and write its storage registrations, nothing else.
// NFS registrations carry no account key.

@description('Name of the existing Container Apps environment, in the resource group this deployment targets.')
param environmentName string

@description('Registration name the app mounts: <appName>-<tier>-sessions.')
param storageName string

@description('Storage account that holds the share.')
param storageAccountName string

@description('NFS share name in that account.')
param shareName string

resource managedEnvironment 'Microsoft.App/managedEnvironments@2026-01-01' existing = {
  name: environmentName
}

resource sessions 'Microsoft.App/managedEnvironments/storages@2026-01-01' = {
  parent: managedEnvironment
  name: storageName
  properties: {
    nfsAzureFile: {
      accessMode: 'ReadWrite'
      server: '${storageAccountName}.file.${environment().suffixes.storage}'
      shareName: '/${storageAccountName}/${shareName}'
    }
  }
}

output storageName string = sessions.name

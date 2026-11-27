using 'containers.bicep'

param accountName = 'stdemodeveastus2001'
param containers = [
  'crew-exports'
  'crew-imports'
]
param grants = [
  {
    container: 'crew-exports'
    access: 'readwrite'
    principalId: '00000000-0000-0000-0000-000000000001'
  }
  {
    container: 'crew-imports'
    access: 'read'
    principalId: '00000000-0000-0000-0000-000000000001'
  }
]

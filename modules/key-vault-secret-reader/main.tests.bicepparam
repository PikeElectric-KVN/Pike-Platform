using 'main.bicep'

param keyVaultName = 'kv-con-dev-abcdefghijklm'
param secretName = 'concur-mdm-access-token'
param principalIds = [
  '00000000-0000-0000-0000-000000000001'
  '00000000-0000-0000-0000-000000000002'
]

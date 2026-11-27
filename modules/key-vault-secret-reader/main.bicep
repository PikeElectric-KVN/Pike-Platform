// pike-platform :: modules/key-vault-secret-reader
// Grants identities Key Vault Secrets User on ONE secret in an existing
// vault, not the whole vault. For a secret one component owns and others
// must read (MDM's concur-mdm-access-token, CTE26-276, 2026-11-03: the four
// Concur jobs read it from concur-connector's vault, and must not read that
// vault's refresh token or Concur company credentials).
//
// The secret must already exist: Azure refuses a role assignment on a
// missing secret, so the deploy fails rather than granting anything wider.
// Its value is never in the repo; seed it with
// modules/app-platform-stack/seed-secrets.sh (a placeholder is fine when the
// owning component writes the real value at runtime). Deploy this scoped to
// the vault's resource group.

@description('Name of the existing Key Vault (RBAC-auth) holding the secret.')
param keyVaultName string

@description('Name of the existing secret.')
param secretName string

@description('Object IDs of the managed identities that may read this secret.')
@minLength(1)
param principalIds string[]

var kvSecretsUserRoleId = '4633458b-17de-408a-b874-0445c86b69e6' // Key Vault Secrets User

resource vault 'Microsoft.KeyVault/vaults@2023-07-01' existing = {
  name: keyVaultName
}

resource secret 'Microsoft.KeyVault/vaults/secrets@2023-07-01' existing = {
  parent: vault
  name: secretName
}

resource readers 'Microsoft.Authorization/roleAssignments@2022-04-01' = [for principalId in principalIds: {
  name: guid(secret.id, principalId, kvSecretsUserRoleId)
  scope: secret
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', kvSecretsUserRoleId)
    principalId: principalId
    principalType: 'ServicePrincipal'
  }
}]

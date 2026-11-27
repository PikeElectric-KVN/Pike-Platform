// workloads/electriccode/prod/MARC-Prod/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'MARC-Prod' (7e8ce1e2-5b16-4b88-b2b4-b81f7712ee5f), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (13 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   2  app-deployment-history: a record of a past deploy (Kudu), not configuration
//   3  key-vault-key: key material is generated in the vault and can't be expressed in code (the export omits kty and keyOps, so the template wouldn't even round-trip), and declaring a key resource creates a new key version rather than describing the existing one
//   8  secret: secrets never belong in code; values are managed outside Git

resource marc_service_prod_fd_policy 'Microsoft.Cdn/profiles@2025-12-01' = {
  kind: 'frontdoor'
  location: 'Global'
  name: 'marc-service-prod-fd-policy'
  properties: {
    originResponseTimeoutSeconds: 60
  }
  sku: {
    name: 'Premium_AzureFrontDoor'
  }
  tags: {
    Environment: 'MARC-Prod'
  }
}

resource marc_website_prod_fd_policy 'Microsoft.Cdn/profiles@2025-12-01' = {
  kind: 'frontdoor'
  location: 'Global'
  name: 'marc-website-prod-fd-policy'
  properties: {
    originResponseTimeoutSeconds: 60
  }
  sku: {
    name: 'Premium_AzureFrontDoor'
  }
  tags: {
    Environment: 'MARC-Prod'
  }
}

resource marc_prod_keyvault 'Microsoft.KeyVault/vaults@2026-03-01-preview' = {
  location: 'eastus'
  name: 'marc-prod-keyvault'
  properties: {
    accessPolicies: [
      {
        objectId: '6790ff34-f708-43a8-82c9-bb618ea8f1b5'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '1f38335e-f355-4ec5-a909-edaf8dca5a32'
        permissions: {
          certificates: []
          keys: []
          secrets: [
            'Get'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: 'ad0b406d-d744-490b-b948-97d310334b87'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '9120a0fc-dfb9-4751-b3b7-a61969cc5ee3'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'GetRotationPolicy'
            'SetRotationPolicy'
            'Rotate'
          ]
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
          storage: []
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
      {
        objectId: '41568dc1-1082-47f3-a006-d2f59f828283'
        permissions: {
          certificates: [
            'Get'
            'List'
            'Update'
            'Create'
            'Import'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
            'ManageContacts'
            'ManageIssuers'
            'GetIssuers'
            'ListIssuers'
            'SetIssuers'
            'DeleteIssuers'
          ]
          keys: []
          secrets: [
            'Get'
            'List'
            'Set'
            'Delete'
            'Recover'
            'Backup'
            'Restore'
          ]
        }
        tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
      }
    ]
    enablePurgeProtection: true
    enableRbacAuthorization: false
    enableSoftDelete: true
    enabledForDeployment: false
    enabledForDiskEncryption: false
    enabledForTemplateDeployment: false
    provisioningState: 'Succeeded'
    publicNetworkAccess: 'Enabled'
    sku: {
      family: 'A'
      name: 'standard'
    }
    softDeleteRetentionInDays: 90
    tenantId: '9fbce44f-d64c-4f7e-bbe0-19479c36278b'
    vaultUri: 'https://marc-prod-keyvault.vault.azure.net/'
  }
  tags: {
    Environment: 'MARC-Prod'
  }
}

resource MARCServiceWAFPolicyProd 'Microsoft.Network/frontdoorwebapplicationfirewallpolicies@2025-11-01' = {
  location: 'Global'
  name: 'MARCServiceWAFPolicyProd'
  properties: {
    customRules: {
      rules: []
    }
    managedRules: {
      exceptionsList: {
        exceptions: []
      }
      managedRuleSets: [
        {
          exclusions: []
          ruleGroupOverrides: [
            {
              exclusions: []
              ruleGroupName: 'RCE'
              rules: [
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '932180'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '932171'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '932170'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '932160'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '932150'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '932140'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '932130'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '932120'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '932115'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '932110'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '932105'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '932100'
                }
              ]
            }
            {
              exclusions: []
              ruleGroupName: 'PHP'
              rules: [
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '933110'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '933210'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '933200'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '933180'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '933170'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '933160'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '933151'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '933150'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '933140'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '933130'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '933120'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '933100'
                }
              ]
            }
            {
              exclusions: []
              ruleGroupName: 'RFI'
              rules: [
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '931130'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '931120'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '931110'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '931100'
                }
              ]
            }
            {
              exclusions: []
              ruleGroupName: 'PROTOCOL-ENFORCEMENT'
              rules: [
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920440'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920480'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920470'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920450'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920430'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920420'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920350'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920341'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920340'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920330'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920320'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920311'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920310'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920300'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920290'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920280'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920271'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920270'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920260'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920240'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920230'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920220'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920210'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920201'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920200'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920190'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920180'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920171'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920170'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920160'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920121'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920120'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '920100'
                }
              ]
            }
            {
              exclusions: []
              ruleGroupName: 'LFI'
              rules: [
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '930130'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '930120'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '930110'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '930100'
                }
              ]
            }
            {
              exclusions: []
              ruleGroupName: 'NODEJS'
              rules: [
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '934100'
                }
              ]
            }
            {
              exclusions: []
              ruleGroupName: 'General'
              rules: [
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Disabled'
                  exclusions: []
                  ruleId: '200003'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '200002'
                }
              ]
            }
            {
              exclusions: []
              ruleGroupName: 'METHOD-ENFORCEMENT'
              rules: [
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '911100'
                }
              ]
            }
            {
              exclusions: []
              ruleGroupName: 'JAVA'
              rules: [
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '944250'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '944240'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '944210'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '944200'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '944130'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '944120'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '944110'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '944100'
                }
              ]
            }
            {
              exclusions: []
              ruleGroupName: 'FIX'
              rules: [
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '943120'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '943110'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '943100'
                }
              ]
            }
            {
              exclusions: []
              ruleGroupName: 'SQLI'
              rules: [
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942510'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942500'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942480'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942470'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942450'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942410'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942400'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942390'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942380'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942370'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942361'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942360'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942350'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942340'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942330'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942320'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942310'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942300'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942290'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942280'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942270'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942260'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942250'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942240'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942230'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942220'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942210'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942200'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942190'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942180'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942170'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942160'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942150'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942140'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942120'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '942100'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Disabled'
                  exclusions: []
                  ruleId: '942440'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Disabled'
                  exclusions: []
                  ruleId: '942430'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Disabled'
                  exclusions: []
                  ruleId: '942110'
                }
              ]
            }
            {
              exclusions: []
              ruleGroupName: 'XSS'
              rules: [
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941380'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941370'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941360'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941350'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941340'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941330'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941320'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941310'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941300'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941290'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941280'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941270'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941260'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941250'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941240'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941230'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941220'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941210'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941200'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941190'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941180'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941170'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941160'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941150'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941140'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941130'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941120'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941110'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941101'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '941100'
                }
              ]
            }
            {
              exclusions: []
              ruleGroupName: 'PROTOCOL-ATTACK'
              rules: [
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '921151'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '921160'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '921150'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '921140'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '921130'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '921120'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '921110'
                }
              ]
            }
            {
              exclusions: []
              ruleGroupName: 'MS-ThreatIntel-CVEs'
              rules: [
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '99001001'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Disabled'
                  exclusions: []
                  ruleId: '99001016'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Disabled'
                  exclusions: []
                  ruleId: '99001015'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Disabled'
                  exclusions: []
                  ruleId: '99001014'
                }
              ]
            }
            {
              exclusions: []
              ruleGroupName: 'MS-ThreatIntel-SQLI'
              rules: [
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '99031002'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '99031001'
                }
              ]
            }
            {
              exclusions: []
              ruleGroupName: 'MS-ThreatIntel-AppSec'
              rules: [
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '99030002'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '99030001'
                }
              ]
            }
            {
              exclusions: []
              ruleGroupName: 'MS-ThreatIntel-WebShells'
              rules: [
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '99005004'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '99005003'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Enabled'
                  exclusions: []
                  ruleId: '99005002'
                }
                {
                  action: 'AnomalyScoring'
                  enabledState: 'Disabled'
                  exclusions: []
                  ruleId: '99005006'
                }
              ]
            }
          ]
          ruleSetAction: 'Block'
          ruleSetType: 'Microsoft_DefaultRuleSet'
          ruleSetVersion: '2.0'
        }
      ]
    }
    policySettings: {
      customBlockResponseBody: 'VGVzdA=='
      customBlockResponseStatusCode: 403
      enabledState: 'Enabled'
      mode: 'Prevention'
      requestBodyCheck: 'Enabled'
    }
  }
  sku: {
    name: 'Premium_AzureFrontDoor'
  }
  tags: {
    Environment: 'MARC-Prod'
  }
}

resource MARCWebsiteWAFPolicyProd 'Microsoft.Network/frontdoorwebapplicationfirewallpolicies@2025-11-01' = {
  location: 'Global'
  name: 'MARCWebsiteWAFPolicyProd'
  properties: {
    customRules: {
      rules: []
    }
    managedRules: {
      exceptionsList: {
        exceptions: []
      }
      managedRuleSets: [
        {
          exclusions: []
          ruleGroupOverrides: []
          ruleSetAction: 'Block'
          ruleSetType: 'Microsoft_DefaultRuleSet'
          ruleSetVersion: '2.0'
        }
      ]
    }
    policySettings: {
      customBlockResponseStatusCode: 403
      enabledState: 'Enabled'
      mode: 'Prevention'
      requestBodyCheck: 'Enabled'
    }
  }
  sku: {
    name: 'Premium_AzureFrontDoor'
  }
  tags: {
    Environment: 'MARC-Prod'
  }
}

resource marcprod 'Microsoft.Sql/servers@2025-02-01-preview' = {
  kind: 'v12.0'
  location: 'eastus'
  name: 'marcprod'
  properties: {
    administratorLogin: 'padmin'
    minimalTlsVersion: '1.2'
    publicNetworkAccess: 'Enabled'
    restrictOutboundNetworkAccess: 'Disabled'
    retentionDays: 7
    version: '12.0'
  }
  tags: {
    Environment: 'MARC-Prod'
  }
}

resource MARC_PROD_App_Plan 'Microsoft.Web/serverfarms@2024-11-01' = {
  kind: 'linux'
  location: 'East US'
  name: 'MARC-PROD-App-Plan'
  properties: {
    asyncScalingEnabled: false
    elasticScaleEnabled: false
    hyperV: false
    isSpot: false
    isXenon: false
    maximumElasticWorkerCount: 1
    perSiteScaling: false
    reserved: true
    targetWorkerCount: 0
    targetWorkerSizeId: 0
    zoneRedundant: false
  }
  sku: {
    capacity: 1
    family: 'Pv2'
    name: 'P1v2'
    size: 'P1v2'
    tier: 'PremiumV2'
  }
  tags: {
    Environment: 'MARC-Prod'
  }
}

resource MARC_Prod_Website 'Microsoft.Web/staticSites@2024-11-01' = {
  location: 'Central US'
  name: 'MARC-Prod-Website'
  properties: {
    allowConfigFileUpdates: true
    branch: 'PROD-Release1'
    enterpriseGradeCdnStatus: 'Disabled'
    provider: 'GitHub'
    repositoryUrl: 'https://github.com/PikeElectric/MARC_Website'
    stagingEnvironmentPolicy: 'Enabled'
  }
  sku: {
    name: 'Standard'
    tier: 'Standard'
  }
  tags: {
    Environment: 'MARC-Prod'
  }
}

resource marc_service_prod_fd_policy_marc_service_prod 'Microsoft.Cdn/profiles/afdendpoints@2025-12-01' = {
  parent: marc_service_prod_fd_policy
  location: 'Global'
  name: 'marc-service-prod'
  properties: {
    enabledState: 'Enabled'
    enforceMtls: 'Unset'
  }
}

resource marc_website_prod_fd_policy_marc_website_prod 'Microsoft.Cdn/profiles/afdendpoints@2025-12-01' = {
  parent: marc_website_prod_fd_policy
  location: 'Global'
  name: 'marc-website-prod'
  properties: {
    enabledState: 'Enabled'
    enforceMtls: 'Unset'
  }
}

resource marc_service_prod_fd_policy_default_origin_group 'Microsoft.Cdn/profiles/origingroups@2025-12-01' = {
  parent: marc_service_prod_fd_policy
  name: 'default-origin-group'
  properties: {
    healthProbeSettings: {
      probeIntervalInSeconds: 100
      probePath: '/'
      probeProtocol: 'Http'
      probeRequestType: 'HEAD'
    }
    loadBalancingSettings: {
      additionalLatencyInMilliseconds: 50
      sampleSize: 4
      successfulSamplesRequired: 3
    }
    sessionAffinityState: 'Disabled'
  }
}

resource marc_website_prod_fd_policy_default_origin_group 'Microsoft.Cdn/profiles/origingroups@2025-12-01' = {
  parent: marc_website_prod_fd_policy
  name: 'default-origin-group'
  properties: {
    healthProbeSettings: {
      probeIntervalInSeconds: 100
      probePath: '/'
      probeProtocol: 'Http'
      probeRequestType: 'HEAD'
    }
    loadBalancingSettings: {
      additionalLatencyInMilliseconds: 50
      sampleSize: 4
      successfulSamplesRequired: 3
    }
    sessionAffinityState: 'Disabled'
  }
}

resource marc_service_prod_fd_policy_389198f2_8425_41a9_921a_468601e0adf3_api_marcevent_com 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_service_prod_fd_policy
  name: '389198f2-8425-41a9-921a-468601e0adf3-api-marcevent-com'
  properties: {
    parameters: {
      expirationDate: '2026-11-27T23:59:59'
      subject: 'CN=api.marcevent.com'
      type: 'ManagedCertificate'
    }
  }
}

resource marc_website_prod_fd_policy_afd3fb76_c828_4b95_bb7f_7339ce8d866b_marcevent_com 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_website_prod_fd_policy
  name: 'afd3fb76-c828-4b95-bb7f-7339ce8d866b-marcevent-com'
  properties: {
    parameters: {
      expirationDate: '2026-12-11T23:59:59'
      subject: 'CN=marcevent.com'
      type: 'ManagedCertificate'
    }
  }
}

resource marc_website_prod_fd_policy_afd3fb76_c828_4b95_bb7f_7339ce8d866b_www_marcevent_com 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_website_prod_fd_policy
  name: 'afd3fb76-c828-4b95-bb7f-7339ce8d866b-www-marcevent-com'
  properties: {
    parameters: {
      expirationDate: '2026-12-11T23:59:59'
      subject: 'CN=www.marcevent.com'
      type: 'ManagedCertificate'
    }
  }
}

resource marcprod_Default 'Microsoft.Sql/servers/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: marcprod
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource marcprod_CreateIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: marcprod
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource marcprod_DbParameterization 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: marcprod
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource marcprod_DefragmentIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: marcprod
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource marcprod_DropIndex 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: marcprod
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
}

resource marcprod_ForceLastGoodPlan 'Microsoft.Sql/servers/advisors@2014-04-01' = {
  parent: marcprod
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
}

resource Microsoft_Sql_servers_auditingPolicies_marcprod_Default 'Microsoft.Sql/servers/auditingPolicies@2014-04-01' = {
  parent: marcprod
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
}

resource Microsoft_Sql_servers_auditingSettings_marcprod_Default 'Microsoft.Sql/servers/auditingSettings@2025-02-01-preview' = {
  parent: marcprod
  name: 'default'
  properties: {
    auditActionsAndGroups: []
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    isStorageSecondaryKeyInUse: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource Microsoft_Sql_servers_connectionPolicies_marcprod_default 'Microsoft.Sql/servers/connectionPolicies@2025-02-01-preview' = {
  parent: marcprod
  location: 'eastus'
  name: 'default'
  properties: {
    connectionType: 'Default'
  }
}

resource marcprod_MARC 'Microsoft.Sql/servers/databases@2025-02-01-preview' = {
  parent: marcprod
  kind: 'v12.0,user'
  location: 'eastus'
  name: 'MARC'
  properties: {
    availabilityZone: 'NoPreference'
    catalogCollation: 'SQL_Latin1_General_CP1_CI_AS'
    collation: 'SQL_Latin1_General_CP1_CI_AS'
    isLedgerOn: false
    maintenanceConfigurationId: '/subscriptions/7e8ce1e2-5b16-4b88-b2b4-b81f7712ee5f/providers/Microsoft.Maintenance/publicMaintenanceConfigurations/SQL_Default'
    maxSizeBytes: 268435456000
    readScale: 'Disabled'
    requestedBackupStorageRedundancy: 'Geo'
    zoneRedundant: false
  }
  sku: {
    capacity: 20
    name: 'S1'
    tier: 'Standard'
  }
  tags: {
    Environment: 'MARC-Prod'
  }
}

resource marcprod_master_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  name: 'marcprod/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    marcprod
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_marcprod_master_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  location: 'East US'
  name: 'marcprod/master/Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    marcprod
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_marcprod_master_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  name: 'marcprod/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    marcprod
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_marcprod_master_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  name: 'marcprod/master/Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    marcprod
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_marcprod_master_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  name: 'marcprod/master/Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    marcprod
  ]
}

resource marcprod_master_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  name: 'marcprod/master/Current'
  properties: {}
  dependsOn: [
    marcprod
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_marcprod_master_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  name: 'marcprod/master/Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    marcprod
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_marcprod_master_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  name: 'marcprod/master/Current'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    marcprod
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_marcprod_master_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  name: 'marcprod/master/Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    marcprod
  ]
}

resource Microsoft_Sql_servers_devOpsAuditingSettings_marcprod_Default 'Microsoft.Sql/servers/devOpsAuditingSettings@2025-02-01-preview' = {
  parent: marcprod
  name: 'Default'
  properties: {
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource marcprod_current 'Microsoft.Sql/servers/encryptionProtector@2025-02-01-preview' = {
  parent: marcprod
  kind: 'servicemanaged'
  name: 'current'
  properties: {
    autoRotationEnabled: false
    serverKeyName: 'ServiceManaged'
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_extendedAuditingSettings_marcprod_Default 'Microsoft.Sql/servers/extendedAuditingSettings@2025-02-01-preview' = {
  parent: marcprod
  name: 'default'
  properties: {
    auditActionsAndGroups: []
    isAzureMonitorTargetEnabled: false
    isManagedIdentityInUse: false
    isStorageSecondaryKeyInUse: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
}

resource marcprod_AllowAllWindowsAzureIps 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: marcprod
  name: 'AllowAllWindowsAzureIps'
  properties: {
    endIpAddress: '0.0.0.0'
    startIpAddress: '0.0.0.0'
  }
}

resource marcprod_ClientIPAddress_2022_06_13_02_36_46 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: marcprod
  name: 'ClientIPAddress_2022-06-13_02:36:46'
  properties: {
    endIpAddress: '122.174.91.167'
    startIpAddress: '122.174.91.167'
  }
}

resource marcprod_ClientIPAddress_2022_5_19_12_29_13 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: marcprod
  name: 'ClientIPAddress_2022-5-19_12-29-13'
  properties: {
    endIpAddress: '104.218.24.23'
    startIpAddress: '104.218.24.23'
  }
}

resource marcprod_PikeVPN_Manikandan 'Microsoft.Sql/servers/firewallRules@2025-02-01-preview' = {
  parent: marcprod
  name: 'PikeVPN-Manikandan'
  properties: {
    endIpAddress: '104.218.24.255'
    startIpAddress: '104.218.24.0'
  }
}

resource marcprod_ServiceManaged 'Microsoft.Sql/servers/keys@2025-02-01-preview' = {
  parent: marcprod
  kind: 'servicemanaged'
  name: 'ServiceManaged'
  properties: {
    serverKeyType: 'ServiceManaged'
  }
}

resource Microsoft_Sql_servers_securityAlertPolicies_marcprod_Default 'Microsoft.Sql/servers/securityAlertPolicies@2025-02-01-preview' = {
  parent: marcprod
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
}

resource Microsoft_Sql_servers_sqlVulnerabilityAssessments_marcprod_Default 'Microsoft.Sql/servers/sqlVulnerabilityAssessments@2025-02-01-preview' = {
  parent: marcprod
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
}

resource Microsoft_Sql_servers_vulnerabilityAssessments_marcprod_Default 'Microsoft.Sql/servers/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: marcprod
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
    storageContainerPath: null
  }
}

resource MARC_Prod_Service 'Microsoft.Web/sites@2024-11-01' = {
  identity: {
    type: 'SystemAssigned'
  }
  kind: 'app,linux'
  location: 'East US'
  name: 'MARC-Prod-Service'
  properties: {
    clientAffinityEnabled: false
    clientAffinityProxyEnabled: false
    clientCertEnabled: false
    clientCertMode: 'Required'
    containerSize: 0
    customDomainVerificationId: '06E4704FB63E5B491CBBB8E38C0BEC8596F3A8AF559C2B4C77006E254562B362'
    dailyMemoryTimeQuota: 0
    dnsConfiguration: {}
    enabled: true
    endToEndEncryptionEnabled: false
    hostNameSslStates: [
      {
        hostType: 'Standard'
        name: 'marc-prod-service.azurewebsites.net'
        sslState: 'Disabled'
      }
      {
        hostType: 'Repository'
        name: 'marc-prod-service.scm.azurewebsites.net'
        sslState: 'Disabled'
      }
    ]
    hostNamesDisabled: false
    httpsOnly: false
    hyperV: false
    ipMode: 'IPv4'
    isXenon: false
    keyVaultReferenceIdentity: 'SystemAssigned'
    outboundVnetRouting: {
      allTraffic: false
      applicationTraffic: false
      contentShareTraffic: false
      imagePullTraffic: false
    }
    publicNetworkAccess: 'Enabled'
    redundancyMode: 'None'
    reserved: true
    scmSiteAlsoStopped: false
    serverFarmId: MARC_PROD_App_Plan.id
    siteConfig: {
      acrUseManagedIdentityCreds: false
      alwaysOn: true
      functionAppScaleLimit: 0
      http20Enabled: false
      linuxFxVersion: 'NODE|16-lts'
      minimumElasticInstanceCount: 0
      numberOfWorkers: 1
    }
    storageAccountRequired: false
  }
  tags: {
    Environment: 'MARC-Prod'
  }
}

resource MARC_Prod_Service_ftp 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: MARC_Prod_Service
  location: 'East US'
  name: 'ftp'
  properties: {
    allow: true
  }
  tags: {
    Environment: 'MARC-Prod'
  }
}

resource MARC_Prod_Service_scm 'Microsoft.Web/sites/basicPublishingCredentialsPolicies@2024-11-01' = {
  parent: MARC_Prod_Service
  location: 'East US'
  name: 'scm'
  properties: {
    allow: true
  }
  tags: {
    Environment: 'MARC-Prod'
  }
}

resource MARC_Prod_Service_web 'Microsoft.Web/sites/config@2024-11-01' = {
  parent: MARC_Prod_Service
  location: 'East US'
  name: 'web'
  properties: {
    acrUseManagedIdentityCreds: false
    alwaysOn: true
    autoHealEnabled: false
    azureStorageAccounts: {}
    defaultDocuments: [
      'Default.htm'
      'Default.html'
      'Default.asp'
      'index.htm'
      'index.html'
      'iisstart.htm'
      'default.aspx'
      'index.php'
      'hostingstart.html'
    ]
    detailedErrorLoggingEnabled: false
    elasticWebAppScaleLimit: 0
    experiments: {
      rampUpRules: []
    }
    ftpsState: 'AllAllowed'
    functionsRuntimeScaleMonitoringEnabled: false
    http20Enabled: false
    http20ProxyFlag: 0
    httpLoggingEnabled: true
    ipSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    linuxFxVersion: 'NODE|16-lts'
    loadBalancing: 'LeastRequests'
    localMySqlEnabled: false
    logsDirectorySizeLimit: 100
    managedPipelineMode: 'Integrated'
    managedServiceIdentityId: 1017
    minTlsVersion: '1.2'
    minimumElasticInstanceCount: 0
    netFrameworkVersion: 'v4.0'
    numberOfWorkers: 1
    preWarmedInstanceCount: 0
    publishingUsername: '$MARC-Prod-Service'
    remoteDebuggingEnabled: false
    requestTracingEnabled: false
    scmIpSecurityRestrictions: [
      {
        action: 'Allow'
        description: 'Allow all access'
        ipAddress: 'Any'
        name: 'Allow all'
        priority: 2147483647
      }
    ]
    scmIpSecurityRestrictionsUseMain: false
    scmMinTlsVersion: '1.0'
    scmType: 'None'
    use32BitWorkerProcess: true
    virtualApplications: [
      {
        physicalPath: 'site\\wwwroot'
        preloadEnabled: true
        virtualPath: '/'
      }
    ]
    vnetPrivatePortsCount: 0
    vnetRouteAllEnabled: false
    webSocketsEnabled: false
  }
  tags: {
    Environment: 'MARC-Prod'
  }
}

resource MARC_Prod_Service_marc_prod_service_azurewebsites_net 'Microsoft.Web/sites/hostNameBindings@2024-11-01' = {
  parent: MARC_Prod_Service
  location: 'East US'
  name: 'marc-prod-service.azurewebsites.net'
  properties: {
    hostNameType: 'Verified'
    siteName: 'MARC-Prod-Service'
  }
}

resource MARC_Prod_Website_default 'Microsoft.Web/staticSites/basicAuth@2024-11-01' = {
  parent: MARC_Prod_Website
  location: 'Central US'
  name: 'default'
  properties: {
    applicableEnvironmentsMode: 'SpecifiedEnvironments'
  }
}

resource marc_service_prod_fd_policy_api_marcevent_com 'Microsoft.Cdn/profiles/customdomains@2025-12-01' = {
  parent: marc_service_prod_fd_policy
  name: 'api-marcevent-com'
  properties: {
    hostName: 'api.marcevent.com'
    tlsSettings: {
      certificateType: 'ManagedCertificate'
      cipherSuiteSetType: 'TLS12_2022'
      minimumTlsVersion: 'TLS12'
      secret: {
        id: marc_service_prod_fd_policy_389198f2_8425_41a9_921a_468601e0adf3_api_marcevent_com.id
      }
    }
  }
}

resource marc_website_prod_fd_policy_marcevent_com 'Microsoft.Cdn/profiles/customdomains@2025-12-01' = {
  parent: marc_website_prod_fd_policy
  name: 'marcevent-com'
  properties: {
    hostName: 'marcevent.com'
    tlsSettings: {
      certificateType: 'ManagedCertificate'
      cipherSuiteSetType: 'TLS12_2022'
      minimumTlsVersion: 'TLS12'
      secret: {
        id: marc_website_prod_fd_policy_afd3fb76_c828_4b95_bb7f_7339ce8d866b_marcevent_com.id
      }
    }
  }
}

resource marc_website_prod_fd_policy_www_marcevent_com 'Microsoft.Cdn/profiles/customdomains@2025-12-01' = {
  parent: marc_website_prod_fd_policy
  name: 'www-marcevent-com'
  properties: {
    hostName: 'www.marcevent.com'
    tlsSettings: {
      certificateType: 'ManagedCertificate'
      cipherSuiteSetType: 'TLS12_2022'
      minimumTlsVersion: 'TLS12'
      secret: {
        id: marc_website_prod_fd_policy_afd3fb76_c828_4b95_bb7f_7339ce8d866b_www_marcevent_com.id
      }
    }
  }
}

resource marc_service_prod_fd_policy_default_origin_group_default_origin 'Microsoft.Cdn/profiles/origingroups/origins@2025-12-01' = {
  parent: marc_service_prod_fd_policy_default_origin_group
  name: 'default-origin'
  properties: {
    enabledState: 'Enabled'
    enforceCertificateNameCheck: true
    hostName: 'marc-prod-service.azurewebsites.net'
    httpPort: 80
    httpsPort: 443
    originHostHeader: 'marc-prod-service.azurewebsites.net'
    priority: 1
    weight: 1000
  }
  dependsOn: [
    marc_service_prod_fd_policy
  ]
}

resource marc_website_prod_fd_policy_default_origin_group_default_origin 'Microsoft.Cdn/profiles/origingroups/origins@2025-12-01' = {
  parent: marc_website_prod_fd_policy_default_origin_group
  name: 'default-origin'
  properties: {
    enabledState: 'Enabled'
    enforceCertificateNameCheck: true
    hostName: 'black-island-0b2c7bc10.1.azurestaticapps.net'
    httpPort: 80
    httpsPort: 443
    originHostHeader: 'black-island-0b2c7bc10.1.azurestaticapps.net'
    priority: 1
    weight: 1000
  }
  dependsOn: [
    marc_website_prod_fd_policy
  ]
}

resource marc_service_prod_fd_policy_marc_prod_keyvault_Marcevent2024_6bc796195ca54112a65cb3c176142518 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_service_prod_fd_policy
  name: 'marc-prod-keyvault-Marcevent2024-6bc796195ca54112a65cb3c176142518'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2025-07-16T16:39:31+00:00'
      secretSource: {
        id: resourceId('Microsoft.KeyVault/vaults/secrets', 'marc-prod-keyvault', 'Marcevent2024')
      }
      secretVersion: '6bc796195ca54112a65cb3c176142518'
      subject: 'marcevent.com'
      subjectAlternativeNames: [
        'marc-event.com'
        'www.marcevent.com'
        'uat.marcevent.com'
        'www.dev.marcevent.com'
        'www.api.dev.marcevent.com'
        'marc-events.com'
        'www.api.uat.marcevent.com'
        'www.marc-event.com'
        'api.dev.marcevent.com'
        'api.marcevent.com'
        'www.uat.marcevent.com'
        'www.api.marcevent.com'
        'www.marc-events.com'
        'api.uat.marcevent.com'
        'dev.marcevent.com'
        'marcevent.com'
      ]
      thumbprint: 'D850C879CA8CDF9C64EAAF670D50CC6E27C92917'
      type: 'CustomerCertificate'
      useLatestVersion: false
    }
  }
}

resource marc_service_prod_fd_policy_marc_prod_keyvault_Marcevent2024_latest 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_service_prod_fd_policy
  name: 'marc-prod-keyvault-Marcevent2024-latest'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2025-07-16T16:39:31+00:00'
      secretSource: {
        id: resourceId('Microsoft.KeyVault/vaults/secrets', 'marc-prod-keyvault', 'Marcevent2024')
      }
      secretVersion: '6bc796195ca54112a65cb3c176142518'
      subject: 'marcevent.com'
      subjectAlternativeNames: [
        'marc-event.com'
        'www.marcevent.com'
        'uat.marcevent.com'
        'www.dev.marcevent.com'
        'www.api.dev.marcevent.com'
        'marc-events.com'
        'www.api.uat.marcevent.com'
        'www.marc-event.com'
        'api.dev.marcevent.com'
        'api.marcevent.com'
        'www.uat.marcevent.com'
        'www.api.marcevent.com'
        'www.marc-events.com'
        'api.uat.marcevent.com'
        'dev.marcevent.com'
        'marcevent.com'
      ]
      thumbprint: 'D850C879CA8CDF9C64EAAF670D50CC6E27C92917'
      type: 'CustomerCertificate'
      useLatestVersion: true
    }
  }
}

resource marc_service_prod_fd_policy_marc_prod_keyvault_MarceventSAN2023_latest 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_service_prod_fd_policy
  name: 'marc-prod-keyvault-MarceventSAN2023-latest'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2023-07-18T07:07:21+00:00'
      secretSource: {
        id: '${resourceId('Microsoft.KeyVault/vaults/secrets','marc-prod-keyvault','marcevent')}SAN2023'
      }
      secretVersion: '620ffdcff0f54ecd9e238dd9850d474a'
      subject: 'marcevent.com'
      subjectAlternativeNames: [
        'marcevent.com'
        'www.marcevent.com'
        'www.api.uat.marcevent.com'
        'www.marc-event.com'
        'api.uat.marcevent.com'
        'dev.marcevent.com'
        'uat.marcevent.com'
        'www.dev.marcevent.com'
        'www.api.dev.marcevent.com'
        'marc-events.com'
        'www.api.marcevent.com'
        'www.marc-events.com'
        'marc-event.com'
        'api.dev.marcevent.com'
        'api.marcevent.com'
        'www.uat.marcevent.com'
      ]
      thumbprint: '902B9EB33FAC3D4DE0B65BF2EC6539682F6A2EB7'
      type: 'CustomerCertificate'
      useLatestVersion: true
    }
  }
}

resource marc_website_prod_fd_policy_marc_prod_keyvault_Marcevent2024_6bc796195ca54112a65cb3c176142518 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_website_prod_fd_policy
  name: 'marc-prod-keyvault-Marcevent2024-6bc796195ca54112a65cb3c176142518'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2025-07-16T16:39:31+00:00'
      secretSource: {
        id: resourceId('Microsoft.KeyVault/vaults/secrets', 'marc-prod-keyvault', 'Marcevent2024')
      }
      secretVersion: '6bc796195ca54112a65cb3c176142518'
      subject: 'marcevent.com'
      subjectAlternativeNames: [
        'marc-event.com'
        'www.marcevent.com'
        'uat.marcevent.com'
        'www.dev.marcevent.com'
        'www.api.dev.marcevent.com'
        'marc-events.com'
        'www.api.uat.marcevent.com'
        'www.marc-event.com'
        'api.dev.marcevent.com'
        'api.marcevent.com'
        'www.uat.marcevent.com'
        'www.api.marcevent.com'
        'www.marc-events.com'
        'api.uat.marcevent.com'
        'dev.marcevent.com'
        'marcevent.com'
      ]
      thumbprint: 'D850C879CA8CDF9C64EAAF670D50CC6E27C92917'
      type: 'CustomerCertificate'
      useLatestVersion: false
    }
  }
}

resource marc_website_prod_fd_policy_marc_prod_keyvault_Marcevent2024_latest 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_website_prod_fd_policy
  name: 'marc-prod-keyvault-Marcevent2024-latest'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2025-07-16T16:39:31+00:00'
      secretSource: {
        id: resourceId('Microsoft.KeyVault/vaults/secrets', 'marc-prod-keyvault', 'Marcevent2024')
      }
      secretVersion: '6bc796195ca54112a65cb3c176142518'
      subject: 'marcevent.com'
      subjectAlternativeNames: [
        'marc-event.com'
        'www.marcevent.com'
        'uat.marcevent.com'
        'www.dev.marcevent.com'
        'www.api.dev.marcevent.com'
        'marc-events.com'
        'www.api.uat.marcevent.com'
        'www.marc-event.com'
        'api.dev.marcevent.com'
        'api.marcevent.com'
        'www.uat.marcevent.com'
        'www.api.marcevent.com'
        'www.marc-events.com'
        'api.uat.marcevent.com'
        'dev.marcevent.com'
        'marcevent.com'
      ]
      thumbprint: 'D850C879CA8CDF9C64EAAF670D50CC6E27C92917'
      type: 'CustomerCertificate'
      useLatestVersion: true
    }
  }
}

resource marc_website_prod_fd_policy_marc_prod_keyvault_MarceventSAN2023_latest 'Microsoft.Cdn/profiles/secrets@2025-12-01' = {
  parent: marc_website_prod_fd_policy
  name: 'marc-prod-keyvault-MarceventSAN2023-latest'
  properties: {
    parameters: {
      certificateAuthority: 'CN=Go Daddy Secure Certificate Authority - G2, OU=http://certs.godaddy.com/repository/, O="GoDaddy.com, Inc.", L=Scottsdale, S=Arizona, C=US'
      expirationDate: '2023-07-18T07:07:21+00:00'
      secretSource: {
        id: '${resourceId('Microsoft.KeyVault/vaults/secrets','marc-prod-keyvault','marcevent')}SAN2023'
      }
      secretVersion: '620ffdcff0f54ecd9e238dd9850d474a'
      subject: 'marcevent.com'
      subjectAlternativeNames: [
        'marcevent.com'
        'www.marcevent.com'
        'www.api.uat.marcevent.com'
        'www.marc-event.com'
        'api.uat.marcevent.com'
        'dev.marcevent.com'
        'uat.marcevent.com'
        'www.dev.marcevent.com'
        'www.api.dev.marcevent.com'
        'marc-events.com'
        'www.api.marcevent.com'
        'www.marc-events.com'
        'marc-event.com'
        'api.dev.marcevent.com'
        'api.marcevent.com'
        'www.uat.marcevent.com'
      ]
      thumbprint: '902B9EB33FAC3D4DE0B65BF2EC6539682F6A2EB7'
      type: 'CustomerCertificate'
      useLatestVersion: true
    }
  }
}

resource marcprod_MARC_Default 'Microsoft.Sql/servers/databases/advancedThreatProtectionSettings@2025-02-01-preview' = {
  parent: marcprod_MARC
  name: 'Default'
  properties: {
    state: 'Disabled'
  }
  dependsOn: [
    marcprod
  ]
}

resource marcprod_MARC_CreateIndex 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: marcprod_MARC
  name: 'CreateIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    marcprod
  ]
}

resource marcprod_MARC_DbParameterization 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: marcprod_MARC
  name: 'DbParameterization'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    marcprod
  ]
}

resource marcprod_MARC_DefragmentIndex 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: marcprod_MARC
  name: 'DefragmentIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    marcprod
  ]
}

resource marcprod_MARC_DropIndex 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: marcprod_MARC
  name: 'DropIndex'
  properties: {
    autoExecuteValue: 'Disabled'
  }
  dependsOn: [
    marcprod
  ]
}

resource marcprod_MARC_ForceLastGoodPlan 'Microsoft.Sql/servers/databases/advisors@2014-04-01' = {
  parent: marcprod_MARC
  name: 'ForceLastGoodPlan'
  properties: {
    autoExecuteValue: 'Enabled'
  }
  dependsOn: [
    marcprod
  ]
}

resource Microsoft_Sql_servers_databases_auditingPolicies_marcprod_MARC_Default 'Microsoft.Sql/servers/databases/auditingPolicies@2014-04-01' = {
  parent: marcprod_MARC
  location: 'East US'
  name: 'Default'
  properties: {
    auditingState: 'Disabled'
  }
  dependsOn: [
    marcprod
  ]
}

resource Microsoft_Sql_servers_databases_auditingSettings_marcprod_MARC_Default 'Microsoft.Sql/servers/databases/auditingSettings@2025-02-01-preview' = {
  parent: marcprod_MARC
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    marcprod
  ]
}

resource Microsoft_Sql_servers_databases_backupLongTermRetentionPolicies_marcprod_MARC_default 'Microsoft.Sql/servers/databases/backupLongTermRetentionPolicies@2025-02-01-preview' = {
  parent: marcprod_MARC
  name: 'default'
  properties: {
    monthlyRetention: 'PT0S'
    timeBasedImmutability: 'Disabled'
    weekOfYear: 0
    weeklyRetention: 'PT0S'
    yearlyRetention: 'PT0S'
  }
  dependsOn: [
    marcprod
  ]
}

resource Microsoft_Sql_servers_databases_backupShortTermRetentionPolicies_marcprod_MARC_default 'Microsoft.Sql/servers/databases/backupShortTermRetentionPolicies@2025-02-01-preview' = {
  parent: marcprod_MARC
  name: 'default'
  properties: {
    diffBackupIntervalInHours: 24
    retentionDays: 7
  }
  dependsOn: [
    marcprod
  ]
}

resource Microsoft_Sql_servers_databases_extendedAuditingSettings_marcprod_MARC_Default 'Microsoft.Sql/servers/databases/extendedAuditingSettings@2025-02-01-preview' = {
  parent: marcprod_MARC
  name: 'default'
  properties: {
    isAzureMonitorTargetEnabled: false
    retentionDays: 0
    state: 'Disabled'
    storageAccountSubscriptionId: '00000000-0000-0000-0000-000000000000'
  }
  dependsOn: [
    marcprod
  ]
}

resource Microsoft_Sql_servers_databases_geoBackupPolicies_marcprod_MARC_Default 'Microsoft.Sql/servers/databases/geoBackupPolicies@2025-02-01-preview' = {
  parent: marcprod_MARC
  name: 'Default'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    marcprod
  ]
}

resource marcprod_MARC_Current 'Microsoft.Sql/servers/databases/ledgerDigestUploads@2025-02-01-preview' = {
  parent: marcprod_MARC
  name: 'Current'
  properties: {}
  dependsOn: [
    marcprod
  ]
}

resource Microsoft_Sql_servers_databases_securityAlertPolicies_marcprod_MARC_Default 'Microsoft.Sql/servers/databases/securityAlertPolicies@2025-02-01-preview' = {
  parent: marcprod_MARC
  name: 'Default'
  properties: {
    disabledAlerts: [
      ''
    ]
    emailAccountAdmins: false
    emailAddresses: [
      ''
    ]
    retentionDays: 0
    state: 'Disabled'
  }
  dependsOn: [
    marcprod
  ]
}

resource Microsoft_Sql_servers_databases_transparentDataEncryption_marcprod_MARC_Current 'Microsoft.Sql/servers/databases/transparentDataEncryption@2025-02-01-preview' = {
  parent: marcprod_MARC
  name: 'Current'
  properties: {
    state: 'Enabled'
  }
  dependsOn: [
    marcprod
  ]
}

resource Microsoft_Sql_servers_databases_vulnerabilityAssessments_marcprod_MARC_Default 'Microsoft.Sql/servers/databases/vulnerabilityAssessments@2025-02-01-preview' = {
  parent: marcprod_MARC
  name: 'Default'
  properties: {
    recurringScans: {
      emailSubscriptionAdmins: true
      isEnabled: false
    }
  }
  dependsOn: [
    marcprod
  ]
}

resource marc_service_prod_fd_policy_marc_service_prod_default_route 'Microsoft.Cdn/profiles/afdendpoints/routes@2025-12-01' = {
  parent: marc_service_prod_fd_policy_marc_service_prod
  name: 'default-route'
  properties: {
    customDomains: []
    enabledState: 'Enabled'
    forwardingProtocol: 'MatchRequest'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Enabled'
    originGroup: {
      id: marc_service_prod_fd_policy_default_origin_group.id
    }
    patternsToMatch: [
      '/*'
    ]
    ruleSets: []
    supportedProtocols: [
      'Http'
      'Https'
    ]
  }
  dependsOn: [
    marc_service_prod_fd_policy
  ]
}

resource marc_website_prod_fd_policy_marc_website_prod_default_route 'Microsoft.Cdn/profiles/afdendpoints/routes@2025-12-01' = {
  parent: marc_website_prod_fd_policy_marc_website_prod
  name: 'default-route'
  properties: {
    cacheConfiguration: {
      compressionSettings: {
        contentTypesToCompress: [
          'application/eot'
          'application/font'
          'application/font-sfnt'
          'application/javascript'
          'application/json'
          'application/opentype'
          'application/otf'
          'application/pkcs7-mime'
          'application/truetype'
          'application/ttf'
          'application/vnd.ms-fontobject'
          'application/xhtml+xml'
          'application/xml'
          'application/xml+rss'
          'application/x-font-opentype'
          'application/x-font-truetype'
          'application/x-font-ttf'
          'application/x-httpd-cgi'
          'application/x-javascript'
          'application/x-mpegurl'
          'application/x-opentype'
          'application/x-otf'
          'application/x-perl'
          'application/x-ttf'
          'font/eot'
          'font/ttf'
          'font/otf'
          'font/opentype'
          'image/svg+xml'
          'text/css'
          'text/csv'
          'text/html'
          'text/javascript'
          'text/js'
          'text/plain'
          'text/richtext'
          'text/tab-separated-values'
          'text/xml'
          'text/x-script'
          'text/x-component'
          'text/x-java-source'
        ]
        isCompressionEnabled: true
      }
      queryStringCachingBehavior: 'UseQueryString'
    }
    customDomains: []
    enabledState: 'Enabled'
    forwardingProtocol: 'MatchRequest'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Enabled'
    originGroup: {
      id: marc_website_prod_fd_policy_default_origin_group.id
    }
    patternsToMatch: [
      '/*'
    ]
    ruleSets: []
    supportedProtocols: [
      'Http'
      'Https'
    ]
  }
  dependsOn: [
    marc_website_prod_fd_policy
  ]
}

resource marc_service_prod_fd_policy_marc_service_prod_api_prod_marcevent_com 'Microsoft.Cdn/profiles/afdendpoints/routes@2025-12-01' = {
  parent: marc_service_prod_fd_policy_marc_service_prod
  name: 'api-prod-marcevent-com'
  properties: {
    customDomains: [
      {
        id: marc_service_prod_fd_policy_api_marcevent_com.id
      }
    ]
    enabledState: 'Enabled'
    forwardingProtocol: 'MatchRequest'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Disabled'
    originGroup: {
      id: marc_service_prod_fd_policy_default_origin_group.id
    }
    patternsToMatch: [
      '/*'
    ]
    ruleSets: []
    supportedProtocols: [
      'Http'
      'Https'
    ]
  }
  dependsOn: [
    marc_service_prod_fd_policy
  ]
}

resource marc_website_prod_fd_policy_marc_website_prod_prod_marcevent_com 'Microsoft.Cdn/profiles/afdendpoints/routes@2025-12-01' = {
  parent: marc_website_prod_fd_policy_marc_website_prod
  name: 'prod-marcevent-com'
  properties: {
    cacheConfiguration: {
      compressionSettings: {
        contentTypesToCompress: [
          'application/eot'
          'application/font'
          'application/font-sfnt'
          'application/javascript'
          'application/json'
          'application/opentype'
          'application/otf'
          'application/pkcs7-mime'
          'application/truetype'
          'application/ttf'
          'application/vnd.ms-fontobject'
          'application/xhtml+xml'
          'application/xml'
          'application/xml+rss'
          'application/x-font-opentype'
          'application/x-font-truetype'
          'application/x-font-ttf'
          'application/x-httpd-cgi'
          'application/x-javascript'
          'application/x-mpegurl'
          'application/x-opentype'
          'application/x-otf'
          'application/x-perl'
          'application/x-ttf'
          'font/eot'
          'font/ttf'
          'font/otf'
          'font/opentype'
          'image/svg+xml'
          'text/css'
          'text/csv'
          'text/html'
          'text/javascript'
          'text/js'
          'text/plain'
          'text/richtext'
          'text/tab-separated-values'
          'text/xml'
          'text/x-script'
          'text/x-component'
          'text/x-java-source'
        ]
        isCompressionEnabled: true
      }
      queryStringCachingBehavior: 'UseQueryString'
    }
    customDomains: [
      {
        id: marc_website_prod_fd_policy_marcevent_com.id
      }
    ]
    enabledState: 'Enabled'
    forwardingProtocol: 'MatchRequest'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Disabled'
    originGroup: {
      id: marc_website_prod_fd_policy_default_origin_group.id
    }
    patternsToMatch: [
      '/*'
    ]
    ruleSets: []
    supportedProtocols: [
      'Http'
      'Https'
    ]
  }
  dependsOn: [
    marc_website_prod_fd_policy
  ]
}

resource marc_website_prod_fd_policy_marc_website_prod_prod_www_marcevent_com 'Microsoft.Cdn/profiles/afdendpoints/routes@2025-12-01' = {
  parent: marc_website_prod_fd_policy_marc_website_prod
  name: 'prod-www-marcevent-com'
  properties: {
    cacheConfiguration: {
      compressionSettings: {
        contentTypesToCompress: [
          'application/eot'
          'application/font'
          'application/font-sfnt'
          'application/javascript'
          'application/json'
          'application/opentype'
          'application/otf'
          'application/pkcs7-mime'
          'application/truetype'
          'application/ttf'
          'application/vnd.ms-fontobject'
          'application/xhtml+xml'
          'application/xml'
          'application/xml+rss'
          'application/x-font-opentype'
          'application/x-font-truetype'
          'application/x-font-ttf'
          'application/x-httpd-cgi'
          'application/x-javascript'
          'application/x-mpegurl'
          'application/x-opentype'
          'application/x-otf'
          'application/x-perl'
          'application/x-ttf'
          'font/eot'
          'font/ttf'
          'font/otf'
          'font/opentype'
          'image/svg+xml'
          'text/css'
          'text/csv'
          'text/html'
          'text/javascript'
          'text/js'
          'text/plain'
          'text/richtext'
          'text/tab-separated-values'
          'text/xml'
          'text/x-script'
          'text/x-component'
          'text/x-java-source'
        ]
        isCompressionEnabled: true
      }
      queryStringCachingBehavior: 'UseQueryString'
    }
    customDomains: [
      {
        id: marc_website_prod_fd_policy_www_marcevent_com.id
      }
    ]
    enabledState: 'Enabled'
    forwardingProtocol: 'MatchRequest'
    httpsRedirect: 'Enabled'
    linkToDefaultDomain: 'Disabled'
    originGroup: {
      id: marc_website_prod_fd_policy_default_origin_group.id
    }
    patternsToMatch: [
      '/*'
    ]
    ruleSets: []
    supportedProtocols: [
      'Http'
      'Https'
    ]
  }
  dependsOn: [
    marc_website_prod_fd_policy
  ]
}

resource marc_service_prod_fd_policy_MARCServiceWAFPolicyProd_97b0e8ae 'Microsoft.Cdn/profiles/securitypolicies@2025-12-01' = {
  parent: marc_service_prod_fd_policy
  name: 'MARCServiceWAFPolicyProd-97b0e8ae'
  properties: {
    parameters: {
      associations: [
        {
          domains: [
            {
              id: marc_service_prod_fd_policy_marc_service_prod.id
              isActive: true
            }
            {
              id: marc_service_prod_fd_policy_api_marcevent_com.id
              isActive: true
            }
          ]
          patternsToMatch: [
            '/*'
          ]
        }
      ]
      type: 'WebApplicationFirewall'
      wafPolicy: {
        id: MARCServiceWAFPolicyProd.id
      }
    }
  }
}

resource marc_website_prod_fd_policy_MARCWebsiteWAFPolicyProd_77bd90f7 'Microsoft.Cdn/profiles/securitypolicies@2025-12-01' = {
  parent: marc_website_prod_fd_policy
  name: 'MARCWebsiteWAFPolicyProd-77bd90f7'
  properties: {
    parameters: {
      associations: [
        {
          domains: [
            {
              id: marc_website_prod_fd_policy_marc_website_prod.id
              isActive: true
            }
            {
              id: marc_website_prod_fd_policy_marcevent_com.id
              isActive: true
            }
            {
              id: marc_website_prod_fd_policy_www_marcevent_com.id
              isActive: true
            }
          ]
          patternsToMatch: [
            '/*'
          ]
        }
      ]
      type: 'WebApplicationFirewall'
      wafPolicy: {
        id: MARCWebsiteWAFPolicyProd.id
      }
    }
  }
}

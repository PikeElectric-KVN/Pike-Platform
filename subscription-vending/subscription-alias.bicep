// pike-platform :: subscription-vending/subscription-alias.bicep
// Tenant-scope deployment that creates a new subscription via the
// Microsoft.Subscription/aliases resource. Requires a credential with
// Contributor (or the narrower "Azure subscription creator" role) on
// the target Invoice Section of Pike's MCA billing account.
//
// Corrected 2026-09-18: Pike's live billing account is a **Microsoft
// Customer Agreement**, not an Enterprise Agreement — confirmed
// directly via the Microsoft.Billing/billingAccounts API itself
// (agreementType: "MicrosoftCustomerAgreement", hasReadAccess: true),
// which is more authoritative than the EA-looking quotaId
// ("EnterpriseAgreement_2014-09-01") found on individual subscriptions
// on 2026-09-17 — that quotaId is a legacy artifact preserved on
// subscriptions created before Pike's account moved to MCA, not a
// live indicator of the current billing model. There is no
// Enrollment Account under MCA; billingScope here should be an
// Invoice Section resource ID, not an EA scope. See GAPS.md #13.

targetScope = 'tenant'

@description('Display name for the new subscription, e.g. pike-sandbox-checkout.')
param displayName string

@description('Unique alias name — must be globally unique within the billing account, not just Pike.')
param aliasName string

@description('Billing scope resource ID — an MCA Invoice Section, e.g. /providers/Microsoft.Billing/billingAccounts/{ba}/billingProfiles/{bp}/invoiceSections/{is}. See GAPS.md #13.')
param billingScope string

@allowed(['DevTest', 'Production'])
@description('Subscription offer type. DevTest for sandbox subscriptions — discounted, non-production-eligible pricing.')
param workload string = 'DevTest'

resource subscriptionAlias 'Microsoft.Subscription/aliases@2021-10-01' = {
  name: aliasName
  properties: {
    displayName: displayName
    billingScope: billingScope
    workload: workload
  }
}

@description('The newly created subscription ID — consumed by the vend-subscription.yml workflow to place it under a management group.')
output subscriptionId string = subscriptionAlias.properties.subscriptionId

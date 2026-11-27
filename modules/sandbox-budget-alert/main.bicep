// pike-platform :: modules/sandbox-budget-alert
// Wraps AVM's consumption/budget module. Cost anomaly alerting for
// individual and team sandbox subscriptions (GAPS.md #14-16).
// Deliberately alert-only, not auto-disable: per Joel's direction
// (2026-09-17), the concern early in rollout is visibility for
// Shannon/leadership, not stopping someone's experiment mid-flight.
// Thresholds and amount are both parameters, not hardcoded — meant to
// start loose and tighten deliberately as adoption grows, not to
// encode a specific dollar figure as if it were already agreed
// (GAPS.md #14: $200/$500 in docs/environment-strategy.md are
// explicitly placeholders, not decided numbers).
//
// Deployed at subscription scope — a sandbox subscription is the
// natural budget boundary here, whether it belongs to an individual
// or a team (both are supported; see docs/environment-strategy.md).
targetScope = 'subscription'

@description('Sandbox owner name (individual) or team name — used only for the budget\'s own naming, e.g. "jschrock" or "field-services-team".')
param sandboxOwnerName string

@description('Monthly budget amount in the subscription\'s billing currency. Not a fixed platform default — set per sandbox, and expected to change over time (start loose, tighten as adoption grows).')
param budgetAmount int

@description('Percent-of-budget thresholds to alert at (actual spend, not forecast). Alert-only — nothing here disables or blocks resources.')
param thresholds array = [50, 75, 90, 100]

@description('Resource ID of the action group (modules/action-group) notifying Shannon/leadership.')
param actionGroupId string

@description('Additional direct email contacts for this specific budget, beyond the action group.')
param contactEmails array = []

module budget 'br/public:avm/res/consumption/budget:0.3.8' = {
  name: 'deploy-budget-sandbox-${sandboxOwnerName}'
  params: {
    name: 'budget-sandbox-${sandboxOwnerName}'
    amount: budgetAmount
    category: 'Cost'
    resetPeriod: 'Monthly'
    thresholds: thresholds
    thresholdType: 'Actual'
    filter: {}
    contactEmails: contactEmails
    contactRoles: []
    actionGroups: [actionGroupId]
  }
}

output budgetId string = budget.outputs.resourceId

// subscription-vending/subscriptions/finance-automations-nonprod/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Finance-Automations-Non-prod' (29a4eeca-9de2-4c1b-badf-9a420c90d2ce), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

resource subscriptionTags 'Microsoft.Resources/tags@2024-03-01' = {
  name: 'default'
  properties: {
    tags: {
      'used by': 'nathan team'
    }
  }
}

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-finance-automations-dev'
  location: 'eastus2'
  tags: {
    'cost-center': 'Finance'
    environment: 'dev'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/finance-automations'
    workload: 'finance-automations'
  }
}


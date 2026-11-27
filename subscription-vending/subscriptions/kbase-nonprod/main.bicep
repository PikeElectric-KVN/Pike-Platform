// subscription-vending/subscriptions/kbase-nonprod/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'KBase - Non-Prod' (917ba7ac-2fb3-4012-8c6e-0e0eb347ba0c), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

// The subscription has no tags today.

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-kbase-dev'
  location: 'eastus2'
  tags: {}
}

resource rg1 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-kbase-dev-foundry'
  location: 'eastus'
  tags: {
    'used by': 'k-base-dev'
  }
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-kbase-qa'
  location: 'eastus2'
  tags: {}
}

resource rg3 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-kbase-qa-foundry'
  location: 'eastus'
  tags: {
    'used by': 'k-base-qa'
  }
}

resource rg4 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-kbase-uat'
  location: 'eastus2'
  tags: {}
}


// subscription-vending/subscriptions/ugs-rmt-nonprod/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'UGS RMT - Non-Prod' (8dfda7ed-b89e-4b8d-8f28-bf68c89c90f0), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

// The subscription has no tags today.

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NetworkWatcherRG'
  location: 'eastus2'
  tags: {}
}

resource rg1 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-rmt-dev'
  location: 'eastus2'
  tags: {}
}


// subscription-vending/subscriptions/dotkonnekt-uat-nonprod/main.bicep
// DRAFT scaffolded 2026-09-29 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Dotkonnekt UAT' (b833e15a-2a8a-4df5-94f0-742be7aa9af8), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

// The subscription has no tags today.

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'dotkonnekt-pike-rg-uat'
  location: 'eastus'
  tags: {
    environment: 'uat'
    owner: 'dotkonnekt'
  }
}

resource rg1 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NetworkWatcherRG'
  location: 'eastus'
  tags: {}
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-loadtesting-uat'
  location: 'eastus'
  tags: {}
}


// subscription-vending/subscriptions/dotkonnekt-dev-nonprod/main.bicep
// DRAFT scaffolded 2026-09-29 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Dotkonnekt Dev' (3b51ec7b-6288-4183-b0a0-fe83812795b6), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

// The subscription has no tags today.

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'cloud-shell-storage-eastus'
  location: 'eastus'
  tags: {}
}

resource rg1 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'dotkonnekt-pike-rg-dev'
  location: 'eastus'
  tags: {
    environment: 'dev'
    owner: 'dotkonnekt'
  }
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NetworkWatcherRG'
  location: 'eastus'
  tags: {}
}


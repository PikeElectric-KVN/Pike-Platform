// subscription-vending/subscriptions/vigilant-avd-prod/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Vigilant AVD' (0ba0a302-a202-40f5-99d6-88c944033141), in mode: adoption.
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
  location: 'eastus'
  tags: {}
}

resource rg1 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-vigilant-avd-hosts-eastus'
  location: 'eastus'
  tags: {}
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-vigilant-avd-infrastructure-eastus'
  location: 'eastus'
  tags: {}
}

resource rg3 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-vigilant-avd-management-eastus'
  location: 'eastus'
  tags: {}
}


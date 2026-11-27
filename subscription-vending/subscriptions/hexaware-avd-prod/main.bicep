// subscription-vending/subscriptions/hexaware-avd-prod/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Hexaware AVD' (9e9fee84-0d2e-418e-b70d-44b491a4ee7b), in mode: adoption.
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
  name: 'rg-hexaware-avd-hosts-centralindia'
  location: 'centralindia'
  tags: {}
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-hexaware-avd-hosts-eastus'
  location: 'eastus'
  tags: {}
}

resource rg3 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-hexaware-avd-infrastructure-centralindia'
  location: 'centralindia'
  tags: {}
}

resource rg4 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-hexaware-avd-infrastructure-eastus'
  location: 'eastus'
  tags: {}
}

resource rg5 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-hexaware-avd-management-centralindia'
  location: 'centralindia'
  tags: {}
}

resource rg6 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-hexaware-avd-management-eastus'
  location: 'eastus'
  tags: {}
}


// subscription-vending/subscriptions/ltim-avd-prod/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'LTIM AVD' (1a56be6d-2f4e-4f61-b861-357a63643590), in mode: adoption.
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
  location: 'centralindia'
  tags: {}
}

resource rg1 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-lti-ad-avd-hosts-centralindia'
  location: 'centralindia'
  tags: {}
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-lti-ad-avd-infrastructure-centralindia'
  location: 'centralindia'
  tags: {}
}

resource rg3 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-lti-ad-avd-management-centralindia'
  location: 'centralindia'
  tags: {}
}

resource rg4 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-lti-avd-hosts-centralindia'
  location: 'centralindia'
  tags: {}
}

resource rg5 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-lti-avd-hosts-eastus'
  location: 'eastus'
  tags: {}
}

resource rg6 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-lti-avd-infrastructure-centralindia'
  location: 'centralindia'
  tags: {}
}

resource rg7 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-lti-avd-infrastructure-eastus'
  location: 'eastus'
  tags: {}
}

resource rg8 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-lti-avd-management-centralindia'
  location: 'centralindia'
  tags: {}
}

resource rg9 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-lti-avd-management-eastus'
  location: 'eastus'
  tags: {}
}


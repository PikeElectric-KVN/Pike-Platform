// subscription-vending/subscriptions/pike-engineering-prod/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Pike Engineering' (6608dcae-39ef-4c90-9c34-6673f18bc746), in mode: adoption.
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
  name: 'rg-arc-fps'
  location: 'eastus'
  tags: {}
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-ctt-functions-prod'
  location: 'eastus'
  tags: {}
}

resource rg3 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-engineering-files'
  location: 'eastus'
  tags: {}
}

resource rg4 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-engineering-infrastructure'
  location: 'eastus'
  tags: {}
}

resource rg5 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-fps-fileshares'
  location: 'eastus'
  tags: {}
}

resource rg6 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-infrastructure-prod'
  location: 'eastus'
  tags: {}
}

resource rg7 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-maps'
  location: 'eastus'
  tags: {}
}

resource rg8 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-mongodb-billing'
  location: 'eastus'
  tags: {}
}

resource rg9 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-monitoring'
  location: 'eastus'
  tags: {}
}

resource rg10 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-test-keyvaults'
  location: 'eastus'
  tags: {}
}


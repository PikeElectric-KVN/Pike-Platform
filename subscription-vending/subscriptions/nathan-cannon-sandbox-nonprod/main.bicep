// subscription-vending/subscriptions/nathan-cannon-sandbox-nonprod/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Nathan Cannon Sandbox' (2b456635-429a-44af-9a5b-22912f404e38), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

// The subscription has no tags today.

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'ENG_StandardsHelper'
  location: 'eastus'
  tags: {}
}

resource rg1 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'pike-telecom-fileauto-sbx-rg'
  location: 'eastus2'
  tags: {}
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-identity'
  location: 'eastus'
  tags: {}
}

resource rg3 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-nathan-foundry'
  location: 'eastus'
  tags: {}
}

resource rg4 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pike-exchange-cleanup-dev-eus'
  location: 'eastus'
  tags: {
    application: 'azfn-exchange-group-cleanup'
    environment: 'dev'
    managedBy: 'github-actions'
    version: '64b4ee5ee91b17289e076c51b8c14fc5de427923'
  }
}

resource rg5 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rmt-prod'
  location: 'eastus2'
  tags: {}
}


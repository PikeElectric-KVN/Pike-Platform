// subscription-vending/subscriptions/mdm-nonprod/main.bicep
// DRAFT scaffolded 2026-11-10 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Master Data Platform - Non-Prod' (ad482d17-e1b7-496f-9d97-f56b905c6530), in mode: adoption.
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
      ManagedBy: 'pike-platform'
    }
  }
}

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NetworkWatcherRG'
  location: 'eastus2'
  tags: {}
}

resource rg1 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-mdm-dev'
  location: 'eastus2'
  tags: {}
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-mdm-shared'
  location: 'eastus2'
  tags: {}
}


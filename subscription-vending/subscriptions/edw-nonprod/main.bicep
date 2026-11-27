// subscription-vending/subscriptions/edw-nonprod/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'EDW - Non-Prod' (f8220797-80f4-49f2-8d85-092193eee049), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

// The subscription has no tags today.

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'DefaultResourceGroup-EUS'
  location: 'eastus'
  tags: {}
}

resource rg1 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NetworkWatcherRG'
  location: 'eastus'
  tags: {}
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-edw-dev-fc'
  location: 'eastus'
  tags: {}
}

resource rg3 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-edw-nonprod-fc'
  location: 'northcentralus'
  tags: {
    'used by': 'edw team'
  }
}

resource rg4 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-edw-uat-fc'
  location: 'eastus'
  tags: {}
}


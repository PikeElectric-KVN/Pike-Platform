// subscription-vending/subscriptions/vzw-form3-prod/main.bicep
// DRAFT scaffolded 2026-09-29 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'VZW Form3 - Prod' (f0557fbf-9320-4a27-9235-7c0ae545794c), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

// The subscription has no tags today.

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-vzw-form3-prod'
  location: 'eastus'
  tags: {}
}


// subscription-vending/subscriptions/it-security-redcanary-prod/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'IT Security - RedCanary' (be6cf8cf-73ec-4f39-ac4f-c8f79e1d1180), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

// The subscription has no tags today.

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-entralogs-redcanary'
  location: 'eastus'
  tags: {}
}


// subscription-vending/subscriptions/srinadh-katta-sandbox-nonprod/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Srinadh Katta Sandbox' (aea0e798-b4fd-4978-9773-5ef983bba0b2), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

// The subscription has no tags today.

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-oracle-agent-int'
  location: 'eastus2'
  tags: {
    'used by': 'skatta'
  }
}


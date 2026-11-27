// subscription-vending/subscriptions/edw-prod/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'EDW - Prod' (a8d4d386-7352-4ada-adfc-fb15f69403e6), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

// The subscription has no tags today.

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-edw-ai-fc'
  location: 'northcentralus'
  tags: {
    'used by': 'edw team for ai models'
  }
}

resource rg1 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-edw-prod-fc'
  location: 'northcentralus'
  tags: {
    'used by': 'edw team'
  }
}


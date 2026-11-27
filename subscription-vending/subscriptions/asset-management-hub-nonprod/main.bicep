// subscription-vending/subscriptions/asset-management-hub-nonprod/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Asset Management Hub - non-prod' (58f6c806-1a1f-4de4-ac7c-4f087fdf2163), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
//
// This subscription has no resource groups. The unit records that it
// exists and is known, and carries its subscription tags if any.
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

resource subscriptionTags 'Microsoft.Resources/tags@2024-03-01' = {
  name: 'default'
  properties: {
    tags: {
      'used by': 'nathan team'
    }
  }
}


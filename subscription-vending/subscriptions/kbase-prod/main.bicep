// subscription-vending/subscriptions/kbase-prod/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'KBase - Prod' (8c69e00c-4740-43c1-9e42-a8f10d8802b3), in mode: adoption.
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
      'used by': 'kbase-prod'
    }
  }
}

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-kbase-prod'
  location: 'eastus2'
  tags: {
    'used by': 'kbase-prod'
  }
}

resource rg1 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-kbase-prod-foundry'
  location: 'eastus'
  tags: {
    'used by': 'kbase-prod'
  }
}

// Added 2026-10-05: appeared live since this unit was first scaffolded
// (PR #104) -- Azure auto-creates this RG the first time Network Watcher
// is enabled in a region. Not in the original inventory snapshot; added now
// to reconcile adoption with the current live state (ADR-0007 zero-diff).
resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NetworkWatcherRG'
  location: 'eastus2'
  tags: {}
}


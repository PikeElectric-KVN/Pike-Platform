// subscription-vending/subscriptions/hcm-automations-nonprod/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'HCM Automations - Non-Prod' (90f2161c-3a2e-4510-bd26-28fa111ad81f), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

// The subscription has no tags today.

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-hcm-automations-dev'
  location: 'eastus2'
  tags: {
    'cost-center': 'HRIS'
    environment: 'dev'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
}

resource rg1 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-hcm-automations-qa'
  location: 'eastus2'
  tags: {
    'cost-center': 'HRIS'
    environment: 'qa'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-hcm-automations-uat'
  location: 'eastus2'
  tags: {
    'cost-center': 'HRIS'
    environment: 'uat'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
}


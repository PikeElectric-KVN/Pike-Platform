// subscription-vending/subscriptions/hcm-automations-prod/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'HCM Automations - Prod' (844758ea-a053-40b7-a212-dc15a40ab0a8), in mode: adoption.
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
      'used by': 'nathan team'
    }
  }
}

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-hcm-automations-prod'
  location: 'eastus2'
  tags: {
    'cost-center': 'HRIS'
    environment: 'prod'
    owner: 'Artificial Intelligence'
    repo: 'https://github.com/PikeElectric/hcm-automations'
    workload: 'hcm-automations'
  }
}


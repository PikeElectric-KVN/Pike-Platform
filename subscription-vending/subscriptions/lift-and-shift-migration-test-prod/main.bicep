// subscription-vending/subscriptions/lift-and-shift-migration-test-prod/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Lift and Shift Migration Test' (0c8fbed1-5596-4c39-a2ad-22051644875d), in mode: adoption.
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
  name: 'DefaultResourceGroup-WUS'
  location: 'westus'
  tags: {}
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'DefaultResourceGroup-WUS2'
  location: 'westus2'
  tags: {}
}

resource rg3 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NetworkWatcherRG'
  location: 'eastus'
  tags: {}
}

resource rg4 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-dev-test'
  location: 'eastus'
  tags: {
    BusinessUnit: 'Pike Corp Business Unit'
    Businesscriticality: 'Medium'
    CostCentre: '4340'
    Environment: 'Non Prod'
    Owner: 'Hoefle'
    Region: 'EastUs'
    application: 'Azure DevOPS agent'
    resourcetype: 'Dedicated'
  }
}

resource rg5 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'RG_Liftandshift_Migration_Test'
  location: 'eastus'
  tags: {}
}


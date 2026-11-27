// subscription-vending/subscriptions/pike-edw-prod/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Pike Enterprises Data Warehouse - Prod' (47e828b0-eef6-4f8d-a8df-1078c92062ec), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

// The subscription has no tags today.

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'azureapp-auto-alerts-25a7fb-rwitteman_adm_pike_com'
  location: 'eastus'
  tags: {}
}

resource rg1 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'dashboards'
  location: 'eastus'
  tags: {}
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'DefaultResourceGroup-EUS'
  location: 'eastus'
  tags: {}
}

resource rg3 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NetworkWatcherRG'
  location: 'eastus'
  tags: {}
}

resource rg4 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-edw'
  location: 'eastus'
  tags: {}
}

resource rg5 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-edw'
  location: 'eastus'
  tags: {}
}

resource rg6 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-edw-prod-eastus-001'
  location: 'eastus'
  tags: {
    Environment: 'EDW Prod Controlled Environment'
  }
}

resource rg7 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-edw-sql-sl-prod'
  location: 'eastus'
  tags: {}
}

resource rg8 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-migration-test'
  location: 'eastus'
  tags: {}
}


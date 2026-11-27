// subscription-vending/subscriptions/research-development-prod/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Research and Development' (2fa45aec-148d-4cf7-b03e-5447c5a84162), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

// The subscription has no tags today.

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'cdconnor-sandbox'
  location: 'eastus'
  tags: {
    Environment: 'R&D'
  }
}

resource rg1 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'dashboard-test'
  location: 'eastus'
  tags: {}
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'DefaultResourceGroup-EUS'
  location: 'eastus'
  tags: {}
}

resource rg3 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'EPappas-sandbox'
  location: 'eastus'
  tags: {}
}

resource rg4 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'estanley-sandbox'
  location: 'eastus'
  tags: {}
}

resource rg5 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'it-alr-prd'
  location: 'eastus'
  tags: {}
}

resource rg6 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'it-eacc-prd'
  location: 'eastus'
  tags: {}
}

resource rg7 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'jgregorio-Sandbox'
  location: 'eastus'
  tags: {}
}

resource rg8 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'joebarrett_Sandbox'
  location: 'eastus'
  tags: {}
}

resource rg9 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Kiran-Sandbox'
  location: 'eastus'
  tags: {}
}

resource rg10 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'LogAnalyticsDefaultResources'
  location: 'eastus'
  tags: {}
}

resource rg11 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NetworkWatcherRG'
  location: 'eastus'
  tags: {}
}

resource rg12 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'resource-graph-queries'
  location: 'eastus'
  tags: {}
}

resource rg13 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-azure-ca-demo-dev'
  location: 'eastus2'
  tags: {}
}

resource rg14 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-azure-ca-demo-prod'
  location: 'eastus2'
  tags: {}
}

resource rg15 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-azure-ca-demo-qa'
  location: 'eastus2'
  tags: {}
}

resource rg16 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-azure-ca-demo-uat'
  location: 'eastus2'
  tags: {}
}

resource rg17 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-kiranbase'
  location: 'eastus'
  tags: {}
}

resource rg18 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pb-testing'
  location: 'eastus2'
  tags: {}
}

resource rg19 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pbinkley-testing'
  location: 'eastus'
  tags: {}
}

resource rg20 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-rw-ai'
  location: 'eastus2'
  tags: {}
}

resource rg21 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rw-sql-testing'
  location: 'eastus2'
  tags: {}
}

resource rg22 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rw-static-app-testing'
  location: 'eastus2'
  tags: {}
}

resource rg23 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rw-vnet-peering'
  location: 'eastus'
  tags: {}
}

resource rg24 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rw-whg'
  location: 'eastus'
  tags: {}
}

resource rg25 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rwitteman-sandbox'
  location: 'eastus'
  tags: {}
}

resource rg26 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rwitteman-synapse-sandbox'
  location: 'eastus'
  tags: {}
}

resource rg27 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'skatta-sandbox'
  location: 'eastus'
  tags: {}
}


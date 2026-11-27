// subscription-vending/subscriptions/joel-schrock-sandbox-nonprod/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Joel Schrock Sandbox' (0bd53422-507a-4055-a1a3-d9a7aeef4815), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

// The subscription has no tags today.

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'DefaultResourceGroup-CUS'
  location: 'centralus'
  tags: {}
}

resource rg1 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'DefaultResourceGroup-EUS'
  location: 'eastus'
  tags: {}
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'DefaultResourceGroup-EUS2'
  location: 'eastus2'
  tags: {}
}

resource rg3 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'DefaultResourceGroup-NCUS'
  location: 'northcentralus'
  tags: {}
}

resource rg4 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'DefaultResourceGroup-SCUS'
  location: 'southcentralus'
  tags: {}
}

resource rg5 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'DefaultResourceGroup-USW3'
  location: 'westus3'
  tags: {}
}

resource rg6 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'DefaultResourceGroup-WUS2'
  location: 'westus2'
  tags: {}
}

resource rg7 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NetworkWatcherRG'
  location: 'eastus2'
  tags: {}
}

resource rg8 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-field-intelligence-suite'
  location: 'eastus'
  tags: {}
}

resource rg9 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pike-photo-cicd'
  location: 'eastus'
  tags: {}
}

resource rg10 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pike-photo-demo'
  location: 'eastus2'
  tags: {}
}

resource rg11 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pike-photo-sandbox'
  location: 'eastus'
  tags: {
    brd: 'BRD-2026-0142'
    environment: 'sandbox'
    project: 'field-photo-conversion-pipeline'
  }
}

resource rg12 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-piketrack-sandbox'
  location: 'eastus'
  tags: {}
}

resource rg13 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-unittrack-ai-dev'
  location: 'eastus'
  tags: {}
}


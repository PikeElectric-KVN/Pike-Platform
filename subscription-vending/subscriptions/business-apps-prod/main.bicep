// subscription-vending/subscriptions/business-apps-prod/main.bicep
// DRAFT scaffolded 2026-09-28 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Business Apps - Prod' (87f4a1d8-571b-4676-b2c8-42b7c0d75cf5), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

// The subscription has no tags today.

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'defaultresourcegroup-eus'
  location: 'eastus'
  tags: {}
}

resource rg1 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'DefaultResourceGroup-EUS2'
  location: 'eastus2'
  tags: {}
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NetworkWatcherRG'
  location: 'eastus'
  tags: {}
}

resource rg3 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-apps'
  location: 'eastus'
  tags: {}
}

resource rg4 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-apps'
  location: 'eastus'
  tags: {}
}

resource rg5 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-dmzweb'
  location: 'eastus'
  tags: {}
}

resource rg6 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-misc'
  location: 'eastus'
  tags: {}
}

resource rg7 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-perceptive'
  location: 'eastus'
  tags: {}
}

resource rg8 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-dmzweb'
  location: 'eastus'
  tags: {}
}

resource rg9 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-elk'
  location: 'eastus'
  tags: {}
}

resource rg10 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-fabric-gw'
  location: 'eastus'
  tags: {
    'used by': 'edw team'
  }
}

resource rg11 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-infrastructure-prod'
  location: 'eastus'
  tags: {}
}

resource rg12 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-learnupon-content'
  location: 'eastus'
  tags: {}
}

resource rg13 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-migration-test'
  location: 'eastus'
  tags: {}
}

resource rg14 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-misc'
  location: 'eastus'
  tags: {}
}

resource rg15 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-monitoring-prod'
  location: 'eastus'
  tags: {}
}

resource rg16 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-perceptive'
  location: 'eastus'
  tags: {}
}

resource rg17 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pike-crew-audit-prod'
  location: 'eastus'
  tags: {}
}

resource rg18 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pike-public-websites'
  location: 'eastus'
  tags: {}
}

resource rg19 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-recoveryservices'
  location: 'eastus'
  tags: {}
}

resource rg20 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-talos'
  location: 'eastus'
  tags: {}
}

resource rg21 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-talos-ai'
  location: 'eastus'
  tags: {}
}


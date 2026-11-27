// subscription-vending/subscriptions/pike-edw-nonprod/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Pike Enterprises Data Warehouse - non prod' (92131074-5bf6-47e5-bd01-73b0ec091748), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

// The subscription has no tags today.

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'CognitiveServicesRG'
  location: 'eastus'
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
  name: 'Dev1'
  location: 'eastus2'
  tags: {}
}

resource rg4 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Dev2'
  location: 'eastus2'
  tags: {}
}

resource rg5 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'EDW_DEVOPS'
  location: 'eastus'
  tags: {}
}

resource rg6 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Form-Recognizer'
  location: 'eastus'
  tags: {}
}

resource rg7 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Fulcrum-prod'
  location: 'westus'
  tags: {}
}

resource rg8 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NetworkWatcherRG'
  location: 'eastus2'
  tags: {}
}

resource rg9 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'pikeadfmonitor'
  location: 'eastus2'
  tags: {}
}

resource rg10 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'powerbiadminapi'
  location: 'eastus'
  tags: {}
}

resource rg11 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-ado-agent'
  location: 'eastus'
  tags: {}
}

resource rg12 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-edw'
  location: 'eastus'
  tags: {}
}

resource rg13 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-edw'
  location: 'eastus'
  tags: {}
}

resource rg14 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-edw-sql-sl-dev'
  location: 'eastus'
  tags: {}
}

resource rg15 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-edw-sql-sl-uat'
  location: 'eastus'
  tags: {}
}

resource rg16 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-edw-uat-eastus-001'
  location: 'eastus'
  tags: {
    Environment: 'EDW UAT Controlled Environment'
  }
}

resource rg17 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-foundry-sandbox'
  location: 'eastus'
  tags: {}
}

resource rg18 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-migration-test'
  location: 'eastus'
  tags: {}
}

resource rg19 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'RG_D365_DEV'
  location: 'eastus'
  tags: {
    Owner: 'Luis Guevara'
    application: 'Dynamics 365'
  }
}


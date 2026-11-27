// subscription-vending/subscriptions/field-services-nonprod/main.bicep
// DRAFT scaffolded 2026-09-27 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Field Services - Non-Prod' (03614ca2-2e7d-4eb7-b2ec-293e243f9dc3), in mode: adoption.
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
      ManagedBy: 'pike-platform'
    }
  }
}

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NetworkWatcherRG'
  location: 'eastus2'
  tags: {}
}

resource rg1 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-fieldservices-dev'
  location: 'eastus2'
  tags: {}
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-fieldservices-qa'
  location: 'eastus2'
  tags: {}
}

resource rg3 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-fieldservices-shared'
  location: 'eastus2'
  tags: {}
}

resource rg4 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-fieldservices-uat'
  location: 'eastus2'
  tags: {}
}

resource rg5 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pike-dev-sandbox'
  location: 'eastus2'
  tags: {
    Application: 'sandbox-test'
    CostCenter: 'eng-platform'
    Owner: 'team-platform'
    Purpose: 'iac-ci-whatif-target'
  }
}

resource rg6 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pike-photo-cicd'
  location: 'eastus'
  tags: {}
}

resource rg7 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pike-photo-dev'
  location: 'eastus'
  tags: {
    brd: 'BRD-2026-0142'
    environment: 'dev'
    project: 'field-photo-conversion-pipeline'
  }
}

resource rg8 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-piketrack-ext'
  location: 'eastus2'
  tags: {}
}

resource rg9 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-piketrack-qa'
  location: 'eastus'
  tags: {}
}


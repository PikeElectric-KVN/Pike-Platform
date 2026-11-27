// subscription-vending/subscriptions/pike-it-security-prod/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Pike IT Security' (d6d77122-e24c-4324-872c-ef9856238764), in mode: adoption.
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
  name: 'itsec-appinstallers'
  location: 'eastus'
  tags: {}
}

resource rg4 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'itsec-forensics'
  location: 'eastus'
  tags: {}
}

resource rg5 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'LogAnalyticsDefaultResources'
  location: 'eastus'
  tags: {}
}

resource rg6 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NetworkWatcherRG'
  location: 'eastus'
  tags: {}
}

resource rg7 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-iam'
  location: 'eastus'
  tags: {}
}

resource rg8 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-iam-dev'
  location: 'eastus'
  tags: {}
}

resource rg9 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-itsec'
  location: 'eastus'
  tags: {}
}

resource rg10 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-iam'
  location: 'centralus'
  tags: {}
}

resource rg11 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-itsec'
  location: 'eastus'
  tags: {}
}

resource rg12 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-itsec-infrastructure'
  location: 'eastus'
  tags: {
    used_by: 'normalyze-k08ktmn0xvzwptf85v06'
  }
}

resource rg13 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-itsec-okta'
  location: 'eastus'
  tags: {}
}

resource rg14 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-itsec-sentinel'
  location: 'eastus'
  tags: {}
}

resource rg15 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-itsec-utility'
  location: 'eastus'
  tags: {}
}

resource rg16 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-migration-test'
  location: 'eastus'
  tags: {}
}

resource rg17 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-ms-security-copilot'
  location: 'eastus'
  tags: {}
}

resource rg18 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-nessus'
  location: 'eastus'
  tags: {}
}


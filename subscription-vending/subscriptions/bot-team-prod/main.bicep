// subscription-vending/subscriptions/bot-team-prod/main.bicep
// DRAFT scaffolded 2026-09-29 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Bot Team' (b8e6a398-8a21-45ae-9737-bb7754600385), in mode: adoption.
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
  name: 'NetworkWatcherRG'
  location: 'eastus'
  tags: {}
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-bot'
  location: 'eastus'
  tags: {}
}

resource rg3 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-uipath'
  location: 'eastus'
  tags: {}
}

resource rg4 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-bot'
  location: 'eastus'
  tags: {}
}

resource rg5 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-bot-oncor-dyn-prd'
  location: 'eastus'
  tags: {}
}

resource rg6 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-fpl-cnc-smartsheet-citrix-bot'
  location: 'eastus'
  tags: {}
}

resource rg7 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-migration-test'
  location: 'eastus'
  tags: {}
}

resource rg8 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-oncor-bot'
  location: 'eastus'
  tags: {}
}

resource rg9 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pad-035'
  location: 'eastus'
  tags: {}
}

resource rg10 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pad-ARAeging'
  location: 'eastus'
  tags: {}
}

resource rg11 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pad-ARAeging-PROD'
  location: 'eastus'
  tags: {}
}

resource rg12 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pad-ARAeging-TST'
  location: 'eastus'
  tags: {}
}

resource rg13 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pad-BurfordExcel'
  location: 'eastus'
  tags: {}
}

resource rg14 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pad-Dyn-B2B-FileMigration'
  location: 'eastus'
  tags: {}
}

resource rg15 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pad-Dyn-B2B-FileMigration-prd'
  location: 'eastus'
  tags: {}
}

resource rg16 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pad-Dyn-B2B-FileMigration-uat'
  location: 'eastus'
  tags: {}
}

resource rg17 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pad-dyn-storm-ts'
  location: 'eastus'
  tags: {}
}

resource rg18 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pad-generic'
  location: 'eastus'
  tags: {}
}

resource rg19 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pad-generic-prod'
  location: 'eastus'
  tags: {}
}

resource rg20 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pad-procore-data'
  location: 'eastus'
  tags: {}
}

resource rg21 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pad-rpa-oracle'
  location: 'eastus'
  tags: {}
}

resource rg22 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pad-rpa-pad-dev'
  location: 'eastus'
  tags: {}
}

resource rg23 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pad-rpa-pad-Duke-Maximo'
  location: 'eastus'
  tags: {}
}

resource rg24 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pad-stromtimesheet'
  location: 'eastus'
  tags: {}
}

resource rg25 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pike-Exit_Interview_process'
  location: 'eastus'
  tags: {}
}

resource rg26 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-repairbot'
  location: 'eastus'
  tags: {}
}

resource rg27 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-rpa-infrastructure'
  location: 'eastus'
  tags: {}
}


// subscription-vending/subscriptions/it-infrastructure-prod/main.bicep
// DRAFT scaffolded 2026-09-30 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'IT Infrastructure' (c034023e-30f9-4cc2-bb48-3e2dd650e85f), in mode: adoption.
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
  name: 'defaultresourcegroup-eus'
  location: 'eastus'
  tags: {}
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'LogAnalyticsDefaultResources'
  location: 'centralindia'
  tags: {}
}

resource rg3 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NetworkWatcherRG'
  location: 'eastus'
  tags: {}
}

resource rg4 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-dmz-infra'
  location: 'eastus'
  tags: {}
}

resource rg5 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-dmz-sql'
  location: 'eastus'
  tags: {}
}

resource rg6 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-domaincontrollers'
  location: 'eastus'
  tags: {}
}

resource rg7 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-file'
  location: 'eastus'
  tags: {}
}

resource rg8 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-infra'
  location: 'eastus'
  tags: {}
}

resource rg9 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-license'
  location: 'eastus'
  tags: {}
}

resource rg10 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-logicmonitor'
  location: 'eastus'
  tags: {}
}

resource rg11 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-mgmt'
  location: 'eastus'
  tags: {}
}

resource rg12 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-print'
  location: 'eastus'
  tags: {}
}

resource rg13 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-prtg'
  location: 'eastus'
  tags: {}
}

resource rg14 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-sql'
  location: 'eastus'
  tags: {}
}

resource rg15 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-updatemanager'
  location: 'eastus'
  tags: {}
}

resource rg16 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-vcenter'
  location: 'eastus'
  tags: {}
}

resource rg17 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-avdgroupsautomation'
  location: 'eastus'
  tags: {}
}

resource rg18 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-cohesity-archive'
  location: 'eastus'
  tags: {}
}

resource rg19 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-containerjobs'
  location: 'eastus'
  tags: {}
}

resource rg20 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-dba-datafactory'
  location: 'eastus'
  tags: {}
}

resource rg21 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-dmz-sql'
  location: 'eastus'
  tags: {}
}

resource rg22 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-dmz-sql-dev-cloudwitness'
  location: 'eastus'
  tags: {}
}

resource rg23 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-dns-backups'
  location: 'eastus'
  tags: {}
}

resource rg24 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-emptytest'
  location: 'eastus'
  tags: {}
}

resource rg25 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-entra-logs-notifications'
  location: 'eastus'
  tags: {}
}

resource rg26 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-file'
  location: 'eastus'
  tags: {}
}

resource rg27 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-func-s1-maintenance-pause'
  location: 'eastus'
  tags: {}
}

resource rg28 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-func-validemails'
  location: 'eastus'
  tags: {}
}

resource rg29 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-graph-queries'
  location: 'eastus'
  tags: {}
}

resource rg30 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-infra'
  location: 'eastus'
  tags: {}
}

resource rg31 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-infra-aum-notifications-prod'
  location: 'eastus'
  tags: {}
}

resource rg32 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-infra-avd-hosts-eastus'
  location: 'eastus'
  tags: {}
}

resource rg33 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-infra-avd-infrastructure'
  location: 'eastus'
  tags: {}
}

resource rg34 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-infra-avd-management'
  location: 'eastus'
  tags: {}
}

resource rg35 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-infra-utility'
  location: 'eastus'
  tags: {}
}

resource rg36 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-infrastructure-shared'
  location: 'eastus'
  tags: {}
}

resource rg37 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-intuneapps'
  location: 'eastus'
  tags: {}
}

resource rg38 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-intuneiOSupdate'
  location: 'eastus'
  tags: {}
}

resource rg39 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-it-fileshares'
  location: 'eastus'
  tags: {}
}

resource rg40 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-license'
  location: 'eastus'
  tags: {}
}

resource rg41 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-logicmonitor'
  location: 'eastus'
  tags: {}
}

resource rg42 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-ltim-recast'
  location: 'eastus'
  tags: {}
}

resource rg43 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-manageengine'
  location: 'eastus'
  tags: {}
}

resource rg44 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-mfa-howto-staticapp'
  location: 'eastus2'
  tags: {}
}

resource rg45 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-migration-test'
  location: 'eastus'
  tags: {}
}

resource rg46 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-monitoring'
  location: 'eastus'
  tags: {}
}

resource rg47 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-ms-appproxy'
  location: 'eastus'
  tags: {}
}

resource rg48 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-phpipam'
  location: 'eastus'
  tags: {}
}

resource rg49 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-print'
  location: 'eastus'
  tags: {}
}

resource rg50 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-sccm-cmg'
  location: 'eastus'
  tags: {}
}

resource rg51 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-sql'
  location: 'eastus'
  tags: {}
}

resource rg52 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-sql-prod-witness'
  location: 'eastus'
  tags: {}
}

resource rg53 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-vm-intune-cert-connector'
  location: 'eastus'
  tags: {}
}


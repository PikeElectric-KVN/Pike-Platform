// subscription-vending/subscriptions/microsoft-azure-enterprise-prod/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an inventory
// snapshot, for subscription 'Microsoft Azure Enterprise' (b0581a21-6e46-4017-b0f1-3530d11b35b3), in mode: adoption.
// It declares what exists today, exactly as it is (ADR-0007: codified as-is,
// tags reproduced live per §8). Iterate until the what-if gate shows zero diff.
//
// Not in the inventory, so not here yet: budgets, activity-log diagnostic
// settings, subscription-scope role assignments and policy assignments. Add
// what exists before switching this unit to mode: managed.
targetScope = 'subscription'

// The subscription has no tags today.

resource rg0 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: '02b7872ec8214382855f3ae0'
  location: 'eastus'
  tags: {}
}

resource rg1 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: '2021-MSExRt-LumenCloudConnect'
  location: 'eastus'
  tags: {}
}

resource rg2 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'AADLogs'
  location: 'eastus'
  tags: {}
}

resource rg3 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'AppGwTest'
  location: 'eastus'
  tags: {}
}

resource rg4 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'ASR_VMWare'
  location: 'westus2'
  tags: {}
}

resource rg5 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'avd-image'
  location: 'eastus'
  tags: {}
}

resource rg6 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'azureapp-auto-alerts-25a7fb-rwitteman_adm_pike_com'
  location: 'eastus'
  tags: {}
}

resource rg7 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'cloud-shell-storage-eastus'
  location: 'eastus'
  tags: {}
}

resource rg8 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'cloud-shell-storage-southcentralus'
  location: 'southcentralus'
  tags: {}
}

resource rg9 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'copilot-credits-rg'
  location: 'eastus'
  tags: {}
}

resource rg10 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'core-shared'
  location: 'eastus'
  tags: {}
}

resource rg11 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'dashboards'
  location: 'eastus'
  tags: {}
}

resource rg12 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Datawarehose'
  location: 'eastus2'
  tags: {}
}

resource rg13 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Default-Storage-EastUS'
  location: 'eastus'
  tags: {}
}

resource rg14 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'DefaultResourceGroup-EUS'
  location: 'eastus'
  tags: {}
}

resource rg15 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'DefaultResourceGroup-EUS2'
  location: 'eastus2'
  tags: {}
}

resource rg16 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Development'
  location: 'eastus2'
  tags: {}
}

resource rg17 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'DynamicsBilling'
  location: 'eastus'
  tags: {}
}

resource rg18 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'eng-avd'
  location: 'eastus'
  tags: {}
}

resource rg19 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'eng-avd-monitoring'
  location: 'eastus'
  tags: {}
}

resource rg20 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'GuestUserMgmt'
  location: 'eastus'
  tags: {}
}

resource rg21 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'IE-EDGE-policy'
  location: 'eastus'
  tags: {}
}

resource rg22 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'it-compliancetranser'
  location: 'eastus'
  tags: {}
}

resource rg23 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'LogAnalyticsDefaultResources'
  location: 'eastus'
  tags: {}
}

resource rg24 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'LUISbasicbot'
  location: 'southcentralus'
  tags: {}
}

resource rg25 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Mesa-Files-SecuredFolders'
  location: 'eastus'
  tags: {}
}

resource rg26 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'MigWiz'
  location: 'eastus'
  tags: {}
}

resource rg27 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NetworkWatcherRG'
  location: 'eastus'
  tags: {}
}

resource rg28 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'normalyze-k08ktmn0xvzwptf85v06-australiaeast'
  location: 'australiaeast'
  tags: {
    project: 'normalyze-k08ktmn0xvzwptf85v06'
  }
}

resource rg29 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'normalyze-k08ktmn0xvzwptf85v06-centralindia'
  location: 'centralindia'
  tags: {
    project: 'normalyze-k08ktmn0xvzwptf85v06'
  }
}

resource rg30 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'normalyze-k08ktmn0xvzwptf85v06-eastus'
  location: 'eastus'
  tags: {
    Normalyze: 'k08ktmn0xvzwptf85v06'
    project: 'normalyze-k08ktmn0xvzwptf85v06'
  }
}

resource rg31 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'normalyze-k08ktmn0xvzwptf85v06-japaneast'
  location: 'japaneast'
  tags: {
    project: 'normalyze-k08ktmn0xvzwptf85v06'
  }
}

resource rg32 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'normalyze-k08ktmn0xvzwptf85v06-northeurope'
  location: 'northeurope'
  tags: {
    project: 'normalyze-k08ktmn0xvzwptf85v06'
  }
}

resource rg33 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'normalyze-k08ktmn0xvzwptf85v06-southafricanorth'
  location: 'southafricanorth'
  tags: {
    project: 'normalyze-k08ktmn0xvzwptf85v06'
  }
}

resource rg34 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NSG-Development'
  location: 'eastus'
  tags: {}
}

resource rg35 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NSG-DMZ1'
  location: 'eastus'
  tags: {}
}

resource rg36 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NSG-Perimeter1'
  location: 'eastus'
  tags: {}
}

resource rg37 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NSG-PerimeterDev'
  location: 'eastus'
  tags: {}
}

resource rg38 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NSG-PerimeterProd'
  location: 'eastus'
  tags: {}
}

resource rg39 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NSG-PerimeterStage'
  location: 'eastus'
  tags: {}
}

resource rg40 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NSG-PerimeterTest'
  location: 'eastus'
  tags: {}
}

resource rg41 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NSG-Production'
  location: 'eastus'
  tags: {}
}

resource rg42 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NSG-SQL-Production'
  location: 'eastus'
  tags: {}
}

resource rg43 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NSG-SQL-Staging'
  location: 'eastus'
  tags: {}
}

resource rg44 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'NSG-Stage'
  location: 'eastus'
  tags: {}
}

resource rg45 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Oracle-Recruiting'
  location: 'eastus'
  tags: {}
}

resource rg46 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-ApplicationInsights'
  location: 'eastus'
  tags: {}
}

resource rg47 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-AzureBackupJobs'
  location: 'eastus'
  tags: {}
}

resource rg48 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-BotFramework'
  location: 'eastus'
  tags: {}
}

resource rg49 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-ConfigMgr'
  location: 'eastus'
  tags: {}
}

resource rg50 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-Desktops'
  location: 'eastus'
  tags: {}
}

resource rg51 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-DevelopementServers'
  location: 'eastus'
  tags: {}
}

resource rg52 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-DMZ'
  location: 'eastus'
  tags: {}
}

resource rg53 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-DMZTest'
  location: 'eastus'
  tags: {}
}

resource rg54 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-ExpressRoute'
  location: 'eastus'
  tags: {}
}

resource rg55 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'pike-foundation'
  location: 'eastus'
  tags: {
    provider: '8A854576-f4B7-4344-954B-DE5fBB1F5BDD'
  }
}

resource rg56 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-IT-Dept'
  location: 'eastus'
  tags: {}
}

resource rg57 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-Machine-Learning'
  location: 'eastus'
  tags: {}
}

resource rg58 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-Network-Group'
  location: 'eastus'
  tags: {}
}

resource rg59 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-Perimeter'
  location: 'eastus'
  tags: {}
}

resource rg60 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-PerimeterDev'
  location: 'eastus'
  tags: {}
}

resource rg61 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-PerimeterProd'
  location: 'eastus'
  tags: {}
}

resource rg62 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-PerimeterStage'
  location: 'eastus'
  tags: {}
}

resource rg63 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-SCCM'
  location: 'eastus'
  tags: {}
}

resource rg64 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-Security'
  location: 'eastus'
  tags: {
    used_by: 'normalyze-k08ktmn0xvzwptf85v06'
  }
}

resource rg65 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-Servers'
  location: 'eastus'
  tags: {
    Zerto: 'pid-84d2edc4-86bd-439c-8373-e9f04e0f5ad2'
  }
}

resource rg66 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-SQL-Staging'
  location: 'eastus'
  tags: {}
}

resource rg67 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike-StagingServers'
  location: 'eastus'
  tags: {}
}

resource rg68 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Pike_-_A-zca-rg-76c1'
  location: 'eastus'
  tags: {
    Zerto: 'pid-84d2edc4-86bd-439c-8373-e9f04e0f5ad2'
  }
}

resource rg69 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'PikeSafetyAudit'
  location: 'northcentralus'
  tags: {}
}

resource rg70 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'PikeTeamBusiness'
  location: 'eastus2'
  tags: {}
}

resource rg71 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'PikeTeamDev'
  location: 'eastus2'
  tags: {}
}

resource rg72 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'PikeTEAMPreProd'
  location: 'eastus2'
  tags: {}
}

resource rg73 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'PikeTeamProduction'
  location: 'eastus'
  tags: {}
}

resource rg74 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'PikeTeamUAT'
  location: 'eastus'
  tags: {}
}

resource rg75 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'PikeTestAO'
  location: 'eastus'
  tags: {}
}

resource rg76 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'PikeUAT'
  location: 'eastus'
  tags: {}
}

resource rg77 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'PikeUATTeam'
  location: 'eastus2'
  tags: {}
}

resource rg78 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Production'
  location: 'eastus2'
  tags: {}
}

resource rg79 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Push_Notifications'
  location: 'eastus2'
  tags: {}
}

resource rg80 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'resource-graph-queries'
  location: 'eastus'
  tags: {}
}

resource rg81 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'ResourceMoverRG-eastus2-eastus-eus2'
  location: 'eastus2'
  tags: {}
}

resource rg82 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-arc-sql-dev'
  location: 'eastus'
  tags: {}
}

resource rg83 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'RG-AzureArc'
  location: 'eastus'
  tags: {}
}

resource rg84 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'RG-AzureCore'
  location: 'eastus'
  tags: {}
}

resource rg85 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'RG-AzureMonitor'
  location: 'eastus'
  tags: {
    application: 'Azure Core Monitoring'
  }
}

resource rg86 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-dcv-app-snapshot'
  location: 'eastus'
  tags: {}
}

resource rg87 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-it-githubrunner'
  location: 'eastus'
  tags: {}
}

resource rg88 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'RG-Lighthouse'
  location: 'eastus'
  tags: {}
}

resource rg89 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Rg-LogicAppNotification-Shared-001'
  location: 'northcentralus'
  tags: {}
}

resource rg90 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-pike-crew-audit-dev'
  location: 'eastus'
  tags: {}
}

resource rg91 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'RG-PikeB2C'
  location: 'eastus'
  tags: {}
}

resource rg92 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'RG-QuickBooks'
  location: 'eastus'
  tags: {}
}

resource rg93 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-sage-snapshots'
  location: 'eastus'
  tags: {}
}

resource rg94 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'RG_Automation-Repository'
  location: 'eastus'
  tags: {
    Automation: 'Do Not Use'
    Creator: 'tstrader@pike.com'
    Runbooks: 'Repository'
  }
}

resource rg95 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rw-testing'
  location: 'eastus2'
  tags: {}
}

resource rg96 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rwitteman-temp'
  location: 'eastus'
  tags: {}
}

resource rg97 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'UAT'
  location: 'eastus'
  tags: {}
}

resource rg98 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'vNet-DevTest'
  location: 'eastus'
  tags: {}
}

resource rg99 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'vNet-DevTest-EDW'
  location: 'eastus'
  tags: {
    Critical: 'No'
    Environment: 'Dev'
    application: 'EDW'
  }
}

resource rg100 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'walter_test'
  location: 'eastus'
  tags: {}
}

resource rg101 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Work-Order'
  location: 'eastus2'
  tags: {}
}

resource rg102 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'workbooks'
  location: 'eastus'
  tags: {}
}

resource rg103 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'Zerto_f819f5ad-1e0e-417d-9159-f2361b9f446bRG'
  location: 'eastus'
  tags: {}
}


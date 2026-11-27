// workloads/sandbox/nonprod/Env4/main.bicep
// DRAFT scaffolded 2026-10-06 by ci/units/scaffold-adoption.sh from an export of
// resource group 'Env4' (bd0cc3b6-d6f2-42b8-9f71-32af1e864dbc), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (8 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:
//   8  inline-duplicate: also declared inline in its parent; the inline form is kept

resource DevNsg 'Microsoft.Network/networkSecurityGroups@2025-07-01' = {
  location: 'eastus'
  name: 'DevNsg'
  properties: {
    securityRules: [
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'DevNsg', 'AllowApplicationFromWebTier')
        name: 'AllowApplicationFromWebTier'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '172.18.1.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '8080'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1000
          protocol: 'Tcp'
          sourceAddressPrefix: '172.18.0.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId(
          'Microsoft.Network/networkSecurityGroups/securityRules',
          'DevNsg',
          'AllowRdpFromWebToApplicationTier'
        )
        name: 'AllowRdpFromWebToApplicationTier'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '172.18.1.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1010
          protocol: 'Tcp'
          sourceAddressPrefix: '172.18.0.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'DevNsg', 'AllowSqlFromApplicationTier')
        name: 'AllowSqlFromApplicationTier'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '172.18.2.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '1433'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1020
          protocol: 'Tcp'
          sourceAddressPrefix: '172.18.1.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'DevNsg', 'AllowRdpFromWebToDataTier')
        name: 'AllowRdpFromWebToDataTier'
        properties: {
          access: 'Allow'
          destinationAddressPrefix: '172.18.2.0/24'
          destinationAddressPrefixes: []
          destinationPortRange: '3389'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 1030
          protocol: 'Tcp'
          sourceAddressPrefix: '172.18.0.0/24'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
      {
        id: resourceId('Microsoft.Network/networkSecurityGroups/securityRules', 'DevNsg', 'DenyOtherVnetInbound')
        name: 'DenyOtherVnetInbound'
        properties: {
          access: 'Deny'
          destinationAddressPrefix: '*'
          destinationAddressPrefixes: []
          destinationPortRange: '*'
          destinationPortRanges: []
          direction: 'Inbound'
          priority: 4096
          protocol: '*'
          sourceAddressPrefix: 'VirtualNetwork'
          sourceAddressPrefixes: []
          sourcePortRange: '*'
          sourcePortRanges: []
        }
      }
    ]
  }
}

resource DevApp 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  location: 'eastus'
  name: 'DevApp'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2as_v7'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: DevAppNic.id
          properties: {
            deleteOption: 'Delete'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'pikeadmin'
      allowExtensionOperations: true
      computerName: 'DevApp'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            rebootSetting: 'IfRequired'
          }
          enableHotpatching: true
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    storageProfile: {
      dataDisks: [
        {
          caching: 'None'
          createOption: 'Empty'
          deleteOption: 'Delete'
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DevAppDataDisk')
          }
          name: 'DevAppDataDisk'
          toBeDetached: false
        }
      ]
      diskControllerType: 'NVMe'
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2025-datacenter-azure-edition'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DevAppOsDisk')
        }
        name: 'DevAppOsDisk'
        osType: 'Windows'
      }
    }
  }
}

resource DevSql 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  location: 'eastus'
  name: 'DevSql'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_E2s_v7'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: DevSqlNic.id
          properties: {
            deleteOption: 'Delete'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'pikeadmin'
      allowExtensionOperations: true
      computerName: 'DevSql'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          enableHotpatching: false
          patchMode: 'AutomaticByOS'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    storageProfile: {
      dataDisks: [
        {
          caching: 'ReadOnly'
          createOption: 'Empty'
          deleteOption: 'Delete'
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DevSqlDataDisk')
          }
          name: 'DevSqlDataDisk'
          toBeDetached: false
        }
        {
          caching: 'None'
          createOption: 'Empty'
          deleteOption: 'Delete'
          lun: 1
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DevSqlLogDisk')
          }
          name: 'DevSqlLogDisk'
          toBeDetached: false
        }
        {
          caching: 'ReadOnly'
          createOption: 'Empty'
          deleteOption: 'Delete'
          lun: 2
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DevSqlTempDbDisk')
          }
          name: 'DevSqlTempDbDisk'
          toBeDetached: false
        }
      ]
      diskControllerType: 'NVMe'
      imageReference: {
        offer: 'SQL2022-WS2022'
        publisher: 'MicrosoftSQLServer'
        sku: 'SQLDEV-GEN2'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DevSqlOsDisk')
        }
        name: 'DevSqlOsDisk'
        osType: 'Windows'
      }
    }
  }
}

resource DevWeb 'Microsoft.Compute/virtualMachines@2026-03-01' = {
  location: 'eastus'
  name: 'DevWeb'
  properties: {
    diagnosticsProfile: {
      bootDiagnostics: {
        enabled: true
      }
    }
    hardwareProfile: {
      vmSize: 'Standard_D2as_v7'
    }
    licenseType: 'Windows_Server'
    networkProfile: {
      networkInterfaces: [
        {
          id: DevWebNic.id
          properties: {
            deleteOption: 'Delete'
          }
        }
      ]
    }
    osProfile: {
      adminUsername: 'pikeadmin'
      allowExtensionOperations: true
      computerName: 'DevWeb'
      requireGuestProvisionSignal: true
      secrets: []
      windowsConfiguration: {
        enableAutomaticUpdates: true
        patchSettings: {
          assessmentMode: 'AutomaticByPlatform'
          automaticByPlatformSettings: {
            rebootSetting: 'IfRequired'
          }
          enableHotpatching: true
          patchMode: 'AutomaticByPlatform'
        }
        provisionVMAgent: true
      }
    }
    securityProfile: {
      securityType: 'TrustedLaunch'
      uefiSettings: {
        secureBootEnabled: true
        vTpmEnabled: true
      }
    }
    storageProfile: {
      dataDisks: [
        {
          caching: 'None'
          createOption: 'Empty'
          deleteOption: 'Delete'
          lun: 0
          managedDisk: {
            id: resourceId('Microsoft.Compute/disks', 'DevWebDataDisk')
          }
          name: 'DevWebDataDisk'
          toBeDetached: false
        }
      ]
      diskControllerType: 'NVMe'
      imageReference: {
        offer: 'WindowsServer'
        publisher: 'MicrosoftWindowsServer'
        sku: '2025-datacenter-azure-edition'
        version: 'latest'
      }
      osDisk: {
        caching: 'ReadWrite'
        createOption: 'FromImage'
        deleteOption: 'Delete'
        managedDisk: {
          id: resourceId('Microsoft.Compute/disks', 'DevWebOsDisk')
        }
        name: 'DevWebOsDisk'
        osType: 'Windows'
      }
    }
  }
}

resource DevApp_ConfigureApp 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DevApp
  location: 'eastus'
  name: 'ConfigureApp'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Compute'
    settings: {
      commandToExecute: 'powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$volume = Get-Volume -DriveLetter F -ErrorAction SilentlyContinue; if (-not $volume) { $disk = Get-Disk | Where-Object PartitionStyle -eq \'RAW\' | Sort-Object Number | Select-Object -First 1; if (-not $disk) { throw \'No RAW data disk is available for drive F.\' }; $disk | Initialize-Disk -PartitionStyle GPT -PassThru | New-Partition -UseMaximumSize -DriveLetter F | Format-Volume -FileSystem NTFS -AllocationUnitSize 65536 -NewFileSystemLabel \'AppData\' -Confirm:$false }; New-Item -ItemType Directory -Path \'F:\\App\' -Force | Out-Null"'
    }
    type: 'CustomScriptExtension'
    typeHandlerVersion: '1.10'
  }
}

resource DevWeb_InstallIIS 'Microsoft.Compute/virtualMachines/extensions@2026-03-01' = {
  parent: DevWeb
  location: 'eastus'
  name: 'InstallIIS'
  properties: {
    autoUpgradeMinorVersion: true
    protectedSettings: {}
    publisher: 'Microsoft.Compute'
    settings: {
      commandToExecute: 'powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$volume = Get-Volume -DriveLetter F -ErrorAction SilentlyContinue; if (-not $volume) { $disk = Get-Disk | Where-Object PartitionStyle -eq \'RAW\' | Sort-Object Number | Select-Object -First 1; if (-not $disk) { throw \'No RAW data disk is available for drive F.\' }; $disk | Initialize-Disk -PartitionStyle GPT -PassThru | New-Partition -UseMaximumSize -DriveLetter F | Format-Volume -FileSystem NTFS -AllocationUnitSize 65536 -NewFileSystemLabel \'WebData\' -Confirm:$false }; New-Item -ItemType Directory -Path \'F:\\Web\' -Force | Out-Null; Install-WindowsFeature -Name Web-Server -IncludeManagementTools"'
    }
    type: 'CustomScriptExtension'
    typeHandlerVersion: '1.10'
  }
}

resource shutdown_computevm_devapp 'microsoft.devtestlab/schedules@2018-09-15' = {
  location: 'eastus'
  name: 'shutdown-computevm-devapp'
  properties: {
    dailyRecurrence: {
      time: '1900'
    }
    notificationSettings: {
      emailRecipient: 'Amullick-Hexaware@pike.com'
      notificationLocale: 'en'
      status: 'Enabled'
      timeInMinutes: 30
    }
    status: 'Enabled'
    targetResourceId: DevApp.id
    taskType: 'ComputeVmShutdownTask'
    timeZoneId: 'Eastern Standard Time'
  }
}

resource shutdown_computevm_devsql 'microsoft.devtestlab/schedules@2018-09-15' = {
  location: 'eastus'
  name: 'shutdown-computevm-devsql'
  properties: {
    dailyRecurrence: {
      time: '1900'
    }
    notificationSettings: {
      emailRecipient: 'Amullick-Hexaware@pike.com'
      notificationLocale: 'en'
      status: 'Enabled'
      timeInMinutes: 30
    }
    status: 'Enabled'
    targetResourceId: DevSql.id
    taskType: 'ComputeVmShutdownTask'
    timeZoneId: 'Eastern Standard Time'
  }
}

resource shutdown_computevm_devweb 'microsoft.devtestlab/schedules@2018-09-15' = {
  location: 'eastus'
  name: 'shutdown-computevm-devweb'
  properties: {
    dailyRecurrence: {
      time: '1900'
    }
    notificationSettings: {
      emailRecipient: 'Amullick-Hexaware@pike.com'
      notificationLocale: 'en'
      status: 'Enabled'
      timeInMinutes: 30
    }
    status: 'Enabled'
    targetResourceId: DevWeb.id
    taskType: 'ComputeVmShutdownTask'
    timeZoneId: 'Eastern Standard Time'
  }
}

resource DevAppNic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'DevAppNic'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'DevAppNic', 'IpConfig1')
        name: 'IpConfig1'
        properties: {
          primary: true
          privateIPAddress: '172.18.1.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'DevVnet', 'AppSubnet')
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  dependsOn: []
}

resource DevSqlNic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'DevSqlNic'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'DevSqlNic', 'IpConfig1')
        name: 'IpConfig1'
        properties: {
          primary: true
          privateIPAddress: '172.18.2.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'DevVnet', 'DataSubnet')
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  dependsOn: []
}

resource DevWebNic 'Microsoft.Network/networkInterfaces@2025-07-01' = {
  kind: 'Regular'
  location: 'eastus'
  name: 'DevWebNic'
  properties: {
    auxiliaryMode: 'None'
    auxiliarySku: 'None'
    disableTcpStateTracking: false
    dnsSettings: {
      dnsServers: []
    }
    enableIPForwarding: false
    ipConfigurations: [
      {
        id: resourceId('Microsoft.Network/networkInterfaces/ipConfigurations', 'DevWebNic', 'IpConfig1')
        name: 'IpConfig1'
        properties: {
          primary: true
          privateIPAddress: '172.18.0.4'
          privateIPAddressVersion: 'IPv4'
          privateIPAllocationMethod: 'Dynamic'
          subnet: {
            id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'DevVnet', 'WebSubnet')
          }
        }
      }
    ]
    nicType: 'Standard'
  }
  dependsOn: []
}

resource DevVnet 'Microsoft.Network/virtualNetworks@2025-07-01' = {
  location: 'eastus'
  name: 'DevVnet'
  properties: {
    addressSpace: {
      addressPrefixes: [
        '172.18.0.0/16'
      ]
    }
    enableDdosProtection: false
    privateEndpointVNetPolicies: 'Disabled'
    subnets: [
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'DevVnet', 'WebSubnet')
        name: 'WebSubnet'
        properties: {
          addressPrefix: '172.18.0.0/24'
          defaultOutboundAccess: false
          delegations: []
          networkSecurityGroup: {
            id: DevNsg.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'DevVnet', 'AppSubnet')
        name: 'AppSubnet'
        properties: {
          addressPrefix: '172.18.1.0/24'
          defaultOutboundAccess: false
          delegations: []
          networkSecurityGroup: {
            id: DevNsg.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
      {
        id: resourceId('Microsoft.Network/virtualNetworks/subnets', 'DevVnet', 'DataSubnet')
        name: 'DataSubnet'
        properties: {
          addressPrefix: '172.18.2.0/24'
          defaultOutboundAccess: false
          delegations: []
          networkSecurityGroup: {
            id: DevNsg.id
          }
          privateEndpointNetworkPolicies: 'Disabled'
          privateLinkServiceNetworkPolicies: 'Enabled'
        }
      }
    ]
    virtualNetworkPeerings: []
  }
}

resource Microsoft_SqlVirtualMachine_sqlVirtualMachines_DevSql 'Microsoft.SqlVirtualMachine/sqlVirtualMachines@2023-10-01' = {
  location: 'eastus'
  name: 'DevSql'
  properties: {
    enableAutomaticUpgrade: true
    leastPrivilegeMode: 'Enabled'
    sqlImageOffer: 'SQL2022-WS2022'
    sqlImageSku: 'Developer'
    sqlManagement: 'Full'
    sqlServerLicenseType: 'PAYG'
    virtualMachineResourceId: DevSql.id
  }
}

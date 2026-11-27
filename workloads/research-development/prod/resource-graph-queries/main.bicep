// workloads/research-development/prod/resource-graph-queries/main.bicep
// DRAFT scaffolded 2026-10-05 by ci/units/scaffold-adoption.sh from an export of
// resource group 'resource-graph-queries' (2fa45aec-148d-4cf7-b03e-5447c5a84162), in mode: adoption. Exports are a starting
// point, not the finished code: expect what-if noise and unsupported types.
// Iterate until the what-if gate shows zero diff, then refactor onto repo
// modules in managed mode. Tags stay exactly as live (ADR-0007 §8).
//
// Curated out of the export (0 resources; not configuration,
// or must not be in code). See ci/units/lib/export-curation.jq:

resource Empty_resource_groups 'microsoft.resourcegraph/queries@2024-04-01' = {
  location: 'global'
  name: 'Empty resource groups'
  properties: {
    description: 'My shared query'
    query: 'resourcecontainers\r\n| where type == "microsoft.resources/subscriptions/resourcegroups"\r\n| extend rgId = strcat("/subscriptions/",subscriptionId,"/resourceGroups/",resourceGroup)\r\n| join kind=leftouter (\r\n    resources\r\n    | extend rgId = strcat("/subscriptions/",subscriptionId,"/resourceGroups/",resourceGroup)\r\n    | project subscriptionId,resourceGroup,rgId,name\r\n    | summarize count() by rgId\r\n) on rgId\r\n| where isnull(count_)'
  }
}

resource NICs_not_attached_to_VM_or_PrivateLink 'microsoft.resourcegraph/queries@2024-04-01' = {
  location: 'global'
  name: 'NICs not attached to VM or PrivateLink'
  properties: {
    query: 'resources\r\n| where type == "microsoft.network/networkinterfaces" and isnull(properties.virtualMachine) and isnull(properties.privateEndpoint)\r\n| extend props = parse_json(properties)\r\n| mv-expand ipConfig = props.ipConfigurations\r\n| parse tostring(ipConfig.properties.subnet.id) with "/subscriptions/" vnetSubscriptionId "/resourceGroups/" vnetResourceGroupName "/providers/Microsoft.Network/virtualNetworks/" vnetName "/subnets/" subnetName\r\n| project subscriptionId,resourceGroup,name,vnetName,subnetName'
  }
}

resource Unattached_NSGs 'microsoft.resourcegraph/queries@2024-04-01' = {
  location: 'global'
  name: 'Unattached NSGs'
  properties: {
    description: 'Not attached to NIC or subnet'
    query: 'resources\n| where type =~ \'microsoft.network/networksecuritygroups\'\n| where isempty(properties.networkInterfaces) and isempty(properties.subnets)'
  }
}

resource Unused_Public_IPs 'microsoft.resourcegraph/queries@2024-04-01' = {
  location: 'global'
  name: 'Unused Public IPs'
  properties: {
    description: 'My shared query'
    query: 'Resources\r\n| where type contains \'publicIPAddresses\' and isempty(properties.ipConfiguration)'
  }
}

resource vNets_with_no_NICs_attached 'microsoft.resourcegraph/queries@2024-04-01' = {
  location: 'global'
  name: 'vNets with no NICs attached'
  properties: {
    query: 'resources\r\n| where type == "microsoft.network/virtualnetworks"\r\n| join kind=leftouter (\r\n    resources\r\n    | where type == "microsoft.network/networkinterfaces" or type == "microsoft.network/virtualnetworkgateways"\r\n    | mv-expand ipConfig = properties.ipConfigurations\r\n    | extend subnetId = tostring(ipConfig.properties.subnet.id)\r\n    | extend id = substring(subnetId, 0, indexof(subnetId, "/", 0, -1, 9))\r\n    | summarize count() by id\r\n    | union (\r\n        resources\r\n        | where type =~ \'microsoft.network/applicationgateways\'\r\n        | mv-expand ipConfig = properties.gatewayIPConfigurations\r\n        | extend subnetId = ipConfig.properties.subnet.id\r\n        | extend id = substring(subnetId, 0, indexof(subnetId, "/", 0, -1, 9))\r\n        | summarize count () by id\r\n    )\r\n) on id\r\n//| mv-expand addressSpace = properties.addressSpace.addressPrefixes\r\n| where isnull(count_) \r\n//| project id,name,resourceGroup,addressSpace,type,location,subscriptionId,properties\r\n| project id,name,resourceGroup,type,location,subscriptionId,properties'
  }
}

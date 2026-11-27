// pike-platform :: modules/platform-workbook
// Hand-rolled, not an AVM wrapper: no AVM module exists for
// Microsoft.Insights/workbooks (checked against the MCR bicep registry
// directly — none found), the documented-deviation case CONTRIBUTING.md
// calls for.
//
// A single cross-golden-path dashboard (docs/launch-readiness-checklist.md's
// "a dashboard exists... filterable by owning team"), using an Azure
// Resource Graph query rather than per-resource-type dashboards, so it
// doesn't need updating every time a new golden path adds a resource
// type — it already covers anything tagged ManagedBy=pike-platform.

@description('Where the workbook is saved/scoped — typically the subscription or a shared platform resource group.')
param location string = resourceGroup().location

@description('Resource ID this workbook is associated with in the portal (commonly the Log Analytics workspace or the resource group itself).')
param sourceId string

param costCenter string
param owner string
param applicationName string

var mandatoryTags = {
  CostCenter: costCenter
  Environment: 'shared'
  Owner: owner
  Application: applicationName
  ManagedBy: 'pike-platform'
}

var workbookContent = {
  version: 'Notebook/1.0'
  items: [
    {
      type: 9
      content: {
        version: 'KqlParameterItem/1.0'
        parameters: [
          {
            id: 'owner-param'
            version: 'KqlParameterItem/1.0'
            name: 'Owner'
            label: 'Owner (blank = all teams)'
            type: 1
            isRequired: false
          }
        ]
      }
      name: 'owner-filter'
    }
    {
      type: 3
      content: {
        version: 'KqlItem/1.0'
        query: 'Resources\n| where tags[\'ManagedBy\'] =~ \'pike-platform\'\n| where isempty(\'{Owner}\') or tags[\'Owner\'] =~ \'{Owner}\'\n| project Name = name, Type = type, ResourceGroup = resourceGroup, Location = location, Owner = tostring(tags[\'Owner\']), Application = tostring(tags[\'Application\']), Environment = tostring(tags[\'Environment\'])\n| order by Owner asc, Name asc'
        queryType: 1
        resourceType: 'microsoft.resourcegraph/resources'
      }
      name: 'platform-resources'
    }
  ]
  fallbackResourceIds: [
    sourceId
  ]
}

resource workbook 'Microsoft.Insights/workbooks@2022-04-01' = {
  name: guid(resourceGroup().id, 'pike-platform-workbook')
  location: location
  tags: mandatoryTags
  kind: 'shared'
  properties: {
    displayName: 'Pike Platform — Resources by Owner'
    serializedData: string(workbookContent)
    category: 'workbook'
    sourceId: sourceId
  }
}

output workbookId string = workbook.id

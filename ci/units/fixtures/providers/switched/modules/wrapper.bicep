param eventHubName string

module hub 'hub.bicep' = if (!empty(eventHubName)) {
  name: 'hub'
  params: { name: eventHubName }
}

// Modules behind conditions the unit's parameter file decides.
//   messaging  if (!empty(serviceBusNamespaceName))  Microsoft.ServiceBus
//   relay      if (enableRelay)                      Microsoft.Relay
//   wrapper    passes eventHubName on; its own if (!empty(...)) gates
//              Microsoft.EventHub one module down
//   guess      if (length(tag) > 3): not resolved     Microsoft.EventGrid
param serviceBusNamespaceName string = ''
param enableRelay bool = true
param eventHubName string = ''
param tag string = ''

module messaging 'modules/bus.bicep' = if (!empty(serviceBusNamespaceName)) {
  name: 'messaging'
  params: { name: serviceBusNamespaceName }
}

module relay 'modules/relay.bicep' = if (enableRelay) {
  name: 'relay'
}

module wrapper 'modules/wrapper.bicep' = {
  name: 'wrapper'
  params: { eventHubName: eventHubName }
}

module guess 'modules/grid.bicep' = if (length(tag) > 3) {
  name: 'guess'
}

// pike-platform :: modules/platform-bindings shape
// The platform-bindings document (plan item B0d, decision D-BIND): what the
// platform tells one component about the platform pieces it uses, so the
// app team never copies them by hand. main.bicep writes it into the
// component's own vault; build-deploy's runtime-config action reads it
// (.github/actions/runtime-config/apply-runtime-config.sh) and sets the
// documented env vars.
//
// Kept as a function so the shape is tested on literal inputs
// (bindings.shape.bicepparam, evaluated by `bicep build-params`) without
// depending on any secret value being visible.
//
// schemaVersion changes only on a breaking change to this shape (a key
// removed, renamed or retyped). Adding an optional key keeps it at 1. The
// action refuses a version it doesn't know.

@export()
type serviceBusEntityType = {
  @description('Queue name. Set exactly one of queue or topic.')
  queue: string?

  @description('Topic name.')
  topic: string?

  @description('Subscription on topic the component receives from. Only with topic and access receive.')
  subscription: string?

  @description('What the component\'s identity is granted on the entity.')
  access: 'send' | 'receive'
}

@export()
@description('The platform-bindings document, version 1. An empty serviceBusNamespace or appInsightsConnectionString leaves that section out.')
func platformBindings(component string, tier string, identityClientId string, serviceBusNamespace string, serviceBusEntities serviceBusEntityType[], appInsightsConnectionString string) object => union(
  {
    schemaVersion: 1
    component: component
    tier: tier
    identity: {
      clientId: identityClientId
    }
  },
  empty(serviceBusNamespace) ? {} : {
    serviceBus: {
      namespace: serviceBusNamespace
      entities: serviceBusEntities
    }
  },
  empty(appInsightsConnectionString) ? {} : {
    appInsights: {
      connectionString: appInsightsConnectionString
    }
  }
)

# Each scope needs specific IDs, and must not carry IDs for other scopes.
# Emits one error string per line; no output means valid.
{ tenant: ["location"],
  managementGroup: ["managementGroupId", "location"],
  subscription: ["subscriptionId", "location"],
  resourceGroup: ["subscriptionId", "resourceGroup"] } as $need
| ["managementGroupId", "subscriptionId", "resourceGroup"] as $ids
| . as $u
# A planned unit's subscription doesn't exist yet, so it may omit
# subscriptionId (and must say so explicitly with status: planned).
| ($need[$u.scope] | if ($u.status // "active") == "planned" then map(select(. != "subscriptionId")) else . end) as $req
| ( [ $req[] | select($u[.] == null) | "unit: scope '\($u.scope)' requires '\(.)'" ]
  + [ $ids[] | select(($u[.] != null) and (. as $i | $need[$u.scope] | index($i) | not))
      | "unit: '\(.)' does not apply to scope '\($u.scope)'" ] )
| .[]

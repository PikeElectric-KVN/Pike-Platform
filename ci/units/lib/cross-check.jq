# Rules across all units (input: the array of discovered units).
# Emits "<repo-relative file>\t<message>" per problem; no output means valid.
. as $all
| ($all | map(.name)) as $names
| (
    # Unique names: the name is also the Deployment Stack name.
    [ $all | group_by(.name)[] | select(length > 1)
      | {file: (.[0].path + "/unit.json"), msg: "unit name '\(.[0].name)' is also used by: \(map(.path) | .[1:] | join(", "))"} ]
    # Units cannot nest.
    + [ $all[] as $a | $all[] as $b | select($a.path != $b.path and ($b.path | startswith($a.path + "/")))
        | {file: ($b.path + "/unit.json"), msg: "unit is nested inside unit '\($a.path)'; units cannot nest"} ]
    # One unit per resource group (ADR-0007 decision 3).
    + [ $all | map(select(.scope == "resourceGroup"))
        # Planned units may have no subscriptionId yet; key those by their
        # domain/stage folder so two planned units still can't claim one RG.
        | group_by(((.subscriptionId // ("planned:" + (.path | split("/")[0:3] | join("/")))) | ascii_downcase) + "/" + (.resourceGroup | ascii_downcase))[] | select(length > 1)
        | {file: (.[1].path + "/unit.json"), msg: "resource group '\(.[0].resourceGroup)' is already owned by unit '\(.[0].path)' (one unit per resource group)"} ]
    # One subscription-scope unit per subscription.
    + [ $all | map(select(.scope == "subscription" and .subscriptionId != null))
        | group_by(.subscriptionId | ascii_downcase)[] | select(length > 1)
        | {file: (.[1].path + "/unit.json"), msg: "subscription '\(.[0].subscriptionId)' already has a subscription-scope unit: '\(.[0].path)'"} ]
    # dependsOn must name real units.
    + [ $all[] as $u | ($u.dependsOn // [])[] | select(. as $d | $names | index($d) | not)
        | {file: ($u.path + "/unit.json"), msg: "dependsOn '\(.)' is not a known unit name"} ]
    # No cycles. Kahn's algorithm: whatever can't be ordered is on or behind a cycle.
    + ( {done: [], rest: [ $all[] | {name, path, deps: ((.dependsOn // []) | map(select(. as $d | $names | index($d))))} ]}
        | until(
            (.rest | length) == 0 or (.done as $d | [ .rest[] | select((.deps - $d) | length == 0) ] | length) == 0;
            .done as $d
            | ([ .rest[] | select((.deps - $d) | length == 0) | .name ]) as $ready
            | .done += $ready
            | .rest |= map(select(.name as $n | any($ready[]; . == $n) | not))
          )
        | [ .rest[] | {file: (.path + "/unit.json"), msg: "dependsOn cycle involving: \(.name)"} ] )
  )
| .[] | "\(.file)\t\(.msg)"

# Input: affected-units.sh output. Output: the deploy plan (see
# deploy-plan.sh for the rules). Errors go in .errors; the caller fails on them.
def stage_rank: {global: 0, nonprod: 1, prod: 2}[.] // 9;

def skip_reason:
  if .previewOnly then "preview only: only a global tooling file changed, nothing in the unit itself"
  elif (.status // "active") == "planned" then "planned: no subscription yet"
  elif (.status // "active") == "disabled" then "disabled: the subscription is disabled in Azure (read-only)"
  elif .mode == "adoption" then "adoption mode: the unit exists to prove the code matches live; deploying it would take ownership of live resources, which is never automatic (ADR-0006/ADR-0007)"
  elif (.path | startswith("workloads/") | not) then "out of scope for Phase 3: \(.path | split("/")[0])/ units deploy in a later phase"
  elif .scope != "resourceGroup" then "out of scope for Phase 3: \(.scope)-scope units deploy in a later phase"
  else null end;

def command:
  "az stack group create --name \(.name) --subscription \(.subscriptionId) --resource-group \(.resourceGroup)"
  + " --template-file \(.template) --parameters \(.parameters)"
  + " --action-on-unmanage \(.stack.actionOnUnmanage) --deny-settings-mode \(.stack.denySettingsMode) --yes";

# Kahn's algorithm over one wave; deps outside the wave are treated as done.
def order_wave:
  . as $wave
  | ($wave | map(.name)) as $names
  | {done: [], out: [], rest: [ $wave[] | . + {deps: ((.dependsOn // []) | map(select(. as $d | $names | index($d))))} ]}
  | until(
      (.rest | length) == 0 or (.done as $d | [ .rest[] | select((.deps - $d) | length == 0) ] | length) == 0;
      .done as $d
      | ([ .rest[] | select((.deps - $d) | length == 0) ] | sort_by(.path)) as $ready
      | .done += [ $ready[].name ]
      | .out += $ready
      | .rest |= map(select(.name as $n | any($ready[]; .name == $n) | not))
    )
  | {ordered: [ .out[] | del(.deps) ], stuck: [ .rest[].name ]};

[ .units[] | . + {skip: skip_reason} ] as $all
| [ $all[] | select(.skip == null) ] as $deploy
| ($deploy | map({key: .name, value: .stage}) | from_entries) as $stageOf
| [ $deploy[] as $u | ($u.dependsOn // [])[]
    | select($stageOf[.] != null and (($stageOf[.] | stage_rank) > ($u.stage | stage_rank)))
    | "unit \($u.name) (\($u.stage)) dependsOn \(.) (\($stageOf[.])), which deploys in a later wave" ] as $crossStage
| [ ["global", "nonprod", "prod"][] as $st
    | [ $deploy[] | select(.stage == $st) ] | select(length > 0)
    | order_wave as $o
    | {stage: $st, requiresApproval: ($st == "prod"), stuck: $o.stuck,
       units: [ $o.ordered[] | {name, path, subscriptionId, resourceGroup, mode, command: command} ]}
  ] as $waves
| {
    mode: "dry-run",
    deployCount: ($deploy | length),
    waves: ($waves | to_entries | map(.value + {order: (.key + 1)} | del(.stuck))),
    skipped: [ $all[] | select(.skip != null) | {name, path, reason: .skip} ],
    errors: ($crossStage + [ $waves[] | .stuck[] | "dependsOn cycle involving \(.)" ])
  }

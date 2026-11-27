#!/usr/bin/env bash
# pike-platform :: ci/units/job-triggers.sh
#
# ADR-0013 Phase 1: a unit owns its Container Apps Jobs' triggers. The
# request engine renders each registered job into jobs.json in the unit's
# folder (a request's jobs section, or workload-requests/<domain>/jobs.json
# for hand-written units). This script compares that file with the live
# jobs in the unit's resource group and, with --apply, patches the ones that
# differ.
#
# Why not Bicep: the unit doesn't create the job (build-deploy does, with its
# image, identity and config), and ARM can only PUT a whole job. Re-declaring
# a live job from `existing` makes what-if show unevaluated reference()
# expressions as a Modify (tried on rg-mdm-dev, 2026-11-16), so the gate
# could never be clean. A PATCH of the trigger and timeout alone touches
# nothing build-deploy owns, needs no listSecrets, and is what build-deploy's
# own "Switch an existing Job's trigger type" step already sends.
#
# What it compares and patches, per registered job: the trigger type, the
# schedule's cron, the trigger's parallelism and replica completion count,
# and replicaTimeout. Nothing else on the job.
#   - A job that doesn't exist yet is "not created": its first deploy
#     creates it (build-deploy, trigger-type Registry creates it Manual), and
#     the unit's next deploy applies its trigger, as for its failure alert.
#   - An event job's KEDA rules come from its config-file (build-deploy,
#     trigger-type Event), so an event job that isn't Event is reported
#     ("needs its app's deploy") and never patched; its timeout is.
#   - Jobs in the resource group that no jobs.json registers are listed, not
#     changed.
#
# Usage:
#   job-triggers.sh --plan  --units <affected-units.json> [--markdown <file>]
#   job-triggers.sh --plan  --unit <unit folder>          [--markdown <file>]
#   job-triggers.sh --apply --unit <unit folder>          [--markdown <file>]
# --units reads affected-units.sh output and plans every unit in it that has
# a jobs.json (planned and disabled units are skipped, as the what-if gate
# skips them). Needs az signed in: Reader on the resource group for --plan,
# Microsoft.App/jobs/write for --apply (the workloads deploy identity's
# Contributor on an app resource group).
# Env: PIKE_REPO_ROOT (default: this checkout).
# Stdout: JSON {mode, changeCount, notCreated, units: [...]}.
# Exit: 0 ok (a plan with changes is ok: changing a schedule is what a PR
# is for), 1 a call failed or a patch didn't take, 2 usage.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
ROOT="$(cd "${PIKE_REPO_ROOT:-$HERE/../..}" && pwd -P)"
API="2024-03-01"

MODE="" UNITS_FILE="" UNIT="" MARKDOWN=""
while [ $# -gt 0 ]; do
  case "$1" in
    --plan) MODE=plan; shift ;;
    --apply) MODE=apply; shift ;;
    --units) UNITS_FILE="${2:-}"; shift 2 ;;
    --unit) UNIT="${2:-}"; shift 2 ;;
    --markdown) MARKDOWN="${2:-}"; shift 2 ;;
    *) echo "::error::job-triggers.sh: unknown argument $1" >&2; exit 2 ;;
  esac
done
[ -n "$MODE" ] || { echo "::error::job-triggers.sh: pass --plan or --apply" >&2; exit 2; }
if { [ -n "$UNITS_FILE" ] && [ -n "$UNIT" ]; } || { [ -z "$UNITS_FILE" ] && [ -z "$UNIT" ]; }; then
  echo "::error::job-triggers.sh: pass exactly one of --units or --unit" >&2; exit 2
fi
if [ "$MODE" = apply ] && [ -z "$UNIT" ]; then
  echo "::error::job-triggers.sh: --apply takes one --unit (deploy-units applies each unit after it deploys)" >&2; exit 2
fi

# The unit folders to look at, relative to ROOT.
if [ -n "$UNIT" ]; then
  FOLDERS="${UNIT%/}"
else
  jq -e '.units | type == "array"' "$UNITS_FILE" >/dev/null 2>&1 || { echo "::error::job-triggers.sh: $UNITS_FILE isn't affected-units.sh output" >&2; exit 2; }
  FOLDERS=$(jq -r '.units[] | select((.status // "active") == "active") | .path' "$UNITS_FILE")
fi

# What one registered job should change on its live configuration, as a
# JSON array of {field, from, to}. $live is the job's properties.configuration.
diff_job() {
  jq -c --argjson live "$1" '
    . as $want
    | ($live.triggerType) as $type
    | ({Schedule: "scheduleTriggerConfig", Manual: "manualTriggerConfig", Event: "eventTriggerConfig"}[$want.triggerType]) as $key
    | [
        (if $type != $want.triggerType then {field: "triggerType", from: $type, to: $want.triggerType} else empty end),
        (if $want.triggerType == "Schedule" and ($live.scheduleTriggerConfig.cronExpression // null) != $want.cronExpression
         then {field: "cronExpression", from: ($live.scheduleTriggerConfig.cronExpression // null), to: $want.cronExpression} else empty end),
        (if $type == $want.triggerType and ($live[$key].parallelism // null) != $want.parallelism
         then {field: "parallelism", from: ($live[$key].parallelism // null), to: $want.parallelism} else empty end),
        (if $type == $want.triggerType and ($live[$key].replicaCompletionCount // null) != $want.replicaCompletionCount
         then {field: "replicaCompletionCount", from: ($live[$key].replicaCompletionCount // null), to: $want.replicaCompletionCount} else empty end),
        (if ($live.replicaTimeout // null) != $want.replicaTimeout then {field: "replicaTimeout", from: ($live.replicaTimeout // null), to: $want.replicaTimeout} else empty end)
      ]'
}

# The merge patch for a registered job: the whole trigger (the old trigger
# types' configs cleared with null), or for an Event job only its timeout.
# The job's provisioning state once Azure has finished applying a patch:
# a PATCH returns while the job is still InProgress, so poll until it isn't
# (JOB_TRIGGERS_POLL_TRIES reads, JOB_TRIGGERS_POLL_SECONDS apart; 5 minutes
# by default). Prints the last state read.
patched_state() {
  local tries=${JOB_TRIGGERS_POLL_TRIES:-30} pause=${JOB_TRIGGERS_POLL_SECONDS:-10} state="" i
  for ((i = 1; i <= tries; i++)); do
    state=$(az rest --method get --url "https://management.azure.com$1?api-version=$API" --query properties.provisioningState --output tsv) || return 1
    case "$state" in InProgress|Updating|Accepted|Provisioning) ;; *) break ;; esac
    [ "$i" -lt "$tries" ] && sleep "$pause"
  done
  echo "$state"
}

patch_body() {
  jq -c '
    if .triggerType == "Event" then {properties: {configuration: {replicaTimeout: .replicaTimeout}}}
    else
      ({parallelism, replicaCompletionCount}) as $run
      | {properties: {configuration: (
          {triggerType, replicaTimeout, scheduleTriggerConfig: null, manualTriggerConfig: null, eventTriggerConfig: null}
          + (if .triggerType == "Schedule" then {scheduleTriggerConfig: ($run + {cronExpression})} else {manualTriggerConfig: $run} end)
        )}}
    end'
}

RESULTS='[]'
fail=0
for folder in $FOLDERS; do
  jobs_file="$ROOT/$folder/jobs.json"
  [ -f "$jobs_file" ] || continue
  unit_json="$ROOT/$folder/unit.json"
  sub=$(jq -r '.subscriptionId // empty' "$unit_json")
  rg=$(jq -r '.resourceGroup // empty' "$unit_json")
  if [ -z "$sub" ] || [ -z "$rg" ]; then
    echo "::error::job-triggers.sh: $folder/unit.json has no subscriptionId or resourceGroup" >&2
    fail=1; continue
  fi
  base="/subscriptions/$sub/resourceGroups/$rg/providers/Microsoft.App/jobs"
  if ! live=$(az rest --method get --url "https://management.azure.com$base?api-version=$API" --output json 2>/dev/null); then
    echo "::error::job-triggers.sh: couldn't list the jobs in $rg ($folder)" >&2
    RESULTS=$(jq -c --arg u "$folder" --arg rg "$rg" '. + [{unit: $u, resourceGroup: $rg, error: "couldn'"'"'t list the jobs"}]' <<<"$RESULTS")
    fail=1; continue
  fi
  live=$(jq -c '[.value[]? | {name, configuration: .properties.configuration}]' <<<"$live")

  unit_jobs='[]'
  while IFS= read -r want; do
    name=$(jq -r .name <<<"$want")
    conf=$(jq -c --arg n "$name" 'map(select(.name == $n))[0].configuration // empty' <<<"$live")
    if [ -z "$conf" ]; then
      unit_jobs=$(jq -c --arg n "$name" '. + [{name: $n, status: "not-created", changes: []}]' <<<"$unit_jobs")
      continue
    fi
    changes=$(diff_job "$conf" <<<"$want")
    status=nochange
    if [ "$(jq length <<<"$changes")" != 0 ]; then
      status=change
      if [ "$(jq -r .triggerType <<<"$want")" = Event ] && [ "$(jq -r .triggerType <<<"$conf")" != Event ]; then
        # Its rules aren't here; only its app's deploy can set them.
        status=needs-app-deploy
      fi
    fi
    if [ "$MODE" = apply ] && [ "$status" != nochange ]; then
      body=$(patch_body <<<"$want")
      if [ "$status" = needs-app-deploy ] && [ "$(jq '[.[] | select(.field != "replicaTimeout")] | length' <<<"$changes")" = "$(jq length <<<"$changes")" ]; then
        body=""
      fi
      state=""
      if [ -n "$body" ]; then
        if az rest --method patch --url "https://management.azure.com$base/$name?api-version=$API" --body "$body" --output none \
           && state=$(patched_state "$base/$name") \
           && [ "$state" = Succeeded ]; then
          [ "$status" = change ] && status=applied
        else
          echo "::error::job-triggers.sh: patching $name in $rg didn't take (state: ${state:-unknown})" >&2
          status=failed; fail=1
        fi
      fi
      if [ "$status" = needs-app-deploy ]; then
        echo "::warning::$name is registered as an event job but is $(jq -r .triggerType <<<"$conf") in $rg: its KEDA rules come from its config-file, so deploy it with build-deploy's trigger-type Event." >&2
      fi
    fi
    unit_jobs=$(jq -c --arg n "$name" --arg s "$status" --argjson c "$changes" '. + [{name: $n, status: $s, changes: $c}]' <<<"$unit_jobs")
  done < <(jq -c '.jobs[]' "$jobs_file")

  unregistered=$(jq -c --slurpfile f "$jobs_file" '[.[].name] - [$f[0].jobs[].name] | sort' <<<"$live")
  RESULTS=$(jq -c --arg u "$folder" --arg rg "$rg" --argjson j "$unit_jobs" --argjson x "$unregistered" \
    '. + [{unit: $u, resourceGroup: $rg, jobs: $j, unregistered: $x}]' <<<"$RESULTS")
done

SUMMARY=$(jq -c --arg m "$MODE" '{
  mode: $m,
  changeCount: ([.[].jobs[]? | select(.status != "nochange" and .status != "not-created")] | length),
  notCreated: ([.[].jobs[]? | select(.status == "not-created")] | length),
  units: .
}' <<<"$RESULTS")

if [ -n "$MARKDOWN" ]; then
  jq -r '
    def cell: if . == null then "none" else tostring end;
    "### Job triggers (ADR-0013)\n",
    (if (.units | length) == 0 then "No unit here registers jobs.\n" else
      (.units[] |
        if .error then "- `\(.unit)`: **\(.error)**\n" else
          "**`\(.unit)`** (\(.resourceGroup)): \(.jobs | length) registered; "
          + "\([.jobs[] | select(.status == "nochange")] | length) match, "
          + "\([.jobs[] | select(.status == "change" or .status == "applied")] | length) "
          + (if $mode == "apply" then "changed" else "to change" end)
          + ", \([.jobs[] | select(.status == "not-created")] | length) not created yet\n",
          ([.jobs[] | select(.status != "nochange")] | if length == 0 then empty else
            "| Job | Result | What changes |\n|---|---|---|",
            (.[] | "| `\(.name)` | \(.status) | \(if .status == "not-created" then "its first deploy creates it; the next unit deploy applies the trigger" else [.changes[] | "\(.field): \(.from | cell) → \(.to | cell)"] | join("; ") end) |"),
            ""
          end),
          (if (.unregistered | length) > 0 then "Not registered (left alone): \(.unregistered | map("`\(.)`") | join(", "))\n" else empty end)
        end)
    end)
  ' --arg mode "$MODE" <<<"$SUMMARY" >> "$MARKDOWN"
fi

echo "$SUMMARY" | jq .
exit "$fail"

#!/usr/bin/env bash
# pike-platform :: ci/units/run-job.sh
#
# ADR-0013 Phase 2: starts one execution of a registered Container Apps Job
# for .github/workflows/run-job.yml, the audited "run job". Two steps, so
# the workflow can sign in between them:
#
#   --resolve: finds the job among the units' rendered jobs.json files
#     (ADR-0013 Phase 1) for the environment, and prints its subscription,
#     resource group and unit as GitHub outputs. Refuses a job that isn't
#     registered there (only registered jobs are startable: the identity
#     holds Pike Container Apps Job Starter on those alone), an event job
#     (it runs per message; send one instead), and a name two units
#     register in one environment.
#   --start: starts one execution with an EMPTY body and waits for it. The
#     start API accepts a template override (image, command, env), which
#     would let a caller run anything as the job's identity (Microsoft
#     Learn, Container Apps jobs, "Security"); this sends none, ever, and
#     takes no input that could become one. It polls the execution history
#     (jobs/executions/read), the only read D5's role allows besides the job.
#
# Every run is recorded twice: who started what is the Actions run (actor,
# job, execution, result in the job summary), and the start itself is in
# the ARM Activity Log as the run-job identity.
#
# Usage:
#   run-job.sh --resolve --job <name> --environment <dev|qa|uat|prod>
#   run-job.sh --start --subscription <id> --resource-group <rg> --job <name>
#              [--no-wait] [--actor <login>] [--summary <file>]
# Env: PIKE_REPO_ROOT (default: this checkout), POLL_SECONDS (default 30).
# Exit: 0 resolved / started (and, waiting, Succeeded); 1 refused or the
# execution didn't succeed; 2 usage.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
ROOT="$(cd "${PIKE_REPO_ROOT:-$HERE/../..}" && pwd -P)"
API="2024-03-01"
POLL="${POLL_SECONDS:-30}"

mode="" job="" env="" sub="" rg="" wait=1 actor="" summary="${GITHUB_STEP_SUMMARY:-/dev/null}"
while [ $# -gt 0 ]; do
  case "$1" in
    --resolve) mode=resolve; shift ;;
    --start) mode=start; shift ;;
    --job) job="${2:-}"; shift 2 ;;
    --environment) env="${2:-}"; shift 2 ;;
    --subscription) sub="${2:-}"; shift 2 ;;
    --resource-group) rg="${2:-}"; shift 2 ;;
    --no-wait) wait=0; shift ;;
    --actor) actor="${2:-}"; shift 2 ;;
    --summary) summary="${2:-}"; shift 2 ;;
    *) echo "::error::run-job.sh: unknown argument $1" >&2; exit 2 ;;
  esac
done

# A job name as Container Apps allows it; anything else never reaches a URL.
[[ "$job" =~ ^[a-z][a-z0-9-]{0,30}[a-z0-9]$ ]] || { echo "::error::run-job.sh: '$job' isn't a job name" >&2; exit 2; }

if [ "$mode" = resolve ]; then
  case "$env" in dev|qa|uat|prod) ;; *) echo "::error::run-job.sh: --environment is dev, qa, uat or prod" >&2; exit 2 ;; esac
  matches='[]'
  while IFS= read -r file; do
    unit_dir=$(dirname "$file")
    doc=$(cat "$file")
    [ "$(jq -r '.environment // empty' <<<"$doc")" = "$env" ] || continue
    entry=$(jq -c --arg j "$job" '.jobs[] | select(.name == $j)' <<<"$doc")
    [ -n "$entry" ] || continue
    unit_rel="${unit_dir#"$ROOT"/}"
    matches=$(jq -c --arg u "$unit_rel" --argjson e "$entry" --slurpfile unit "$unit_dir/unit.json" \
      '. + [$e + {unit: $u, subscriptionId: $unit[0].subscriptionId, resourceGroup: $unit[0].resourceGroup}]' <<<"$matches")
  done < <(find "$ROOT/workloads" -name jobs.json -type f | sort)
  count=$(jq length <<<"$matches")
  if [ "$count" = 0 ]; then
    known=$(find "$ROOT/workloads" -name jobs.json -type f -exec jq -r --arg e "$env" 'select(.environment == $e) | .jobs[] | select(.triggerType != "Event") | .name' {} + | sort | paste -sd, - | sed 's/,/, /g')
    echo "::error::$job isn't a registered job in $env. Registered and startable there: ${known:-none}. Register a job in its workload request's jobs section (ADR-0013)." >&2
    exit 1
  fi
  if [ "$count" != 1 ]; then
    echo "::error::$job is registered in more than one $env unit ($(jq -r 'map(.unit) | join(", ")' <<<"$matches")); refusing to guess." >&2
    exit 1
  fi
  m=$(jq -c '.[0]' <<<"$matches")
  if [ "$(jq -r .triggerType <<<"$m")" = Event ]; then
    echo "::error::$job is an event job: it runs once per Service Bus message, so send it a message instead of starting it." >&2
    exit 1
  fi
  jq -r '"subscription=\(.subscriptionId)", "resource-group=\(.resourceGroup)", "unit=\(.unit)", "trigger=\(.triggerType)", "timeout=\(.replicaTimeout)"' <<<"$m"
  exit 0
fi

[ "$mode" = start ] || { echo "::error::run-job.sh: pass --resolve or --start" >&2; exit 2; }
[[ "$sub" =~ ^[0-9a-f-]{36}$ ]] && [[ "$rg" =~ ^[-A-Za-z0-9._()]{1,90}$ ]] || { echo "::error::run-job.sh: --start needs --subscription and --resource-group" >&2; exit 2; }

base="https://management.azure.com/subscriptions/$sub/resourceGroups/$rg/providers/Microsoft.App/jobs/$job"
timeout=$(az rest --method get --url "$base?api-version=$API" --query properties.configuration.replicaTimeout --output tsv) \
  || { echo "::error::can't read $job in $rg" >&2; exit 1; }
started_at=$(date -u +%Y-%m-%dT%H:%M:%SZ)
# No --body: an empty start runs the job exactly as deployed. Never a template.
execution=$(az rest --method post --url "$base/start?api-version=$API" --query name --output tsv) \
  || { echo "::error::starting $job in $rg failed" >&2; exit 1; }
[ -n "$execution" ] || { echo "::error::starting $job returned no execution name" >&2; exit 1; }
echo "Started $job execution $execution"
{
  echo "## Run job: \`$job\`"
  echo
  echo "| | |"
  echo "|---|---|"
  echo "| Started by | ${actor:-unknown} |"
  echo "| Job | \`$job\` in \`$rg\` |"
  echo "| Execution | \`$execution\` at $started_at |"
} >> "$summary"

if [ "$wait" = 0 ]; then
  echo "| Result | not waited for |" >> "$summary"
  exit 0
fi

# Wait as long as the job may run, plus five minutes.
deadline=$(( $(date +%s) + ${timeout:-1800} + 300 ))
status=""
while :; do
  status=$(az rest --method get --url "$base/executions?api-version=$API" --output json \
    | jq -r --arg e "$execution" '[.value[]? | select(.name == $e)][0].properties.status // ""')
  case "$status" in
    Succeeded|Failed|Stopped|Degraded) break ;;
  esac
  if [ "$(date +%s)" -ge "$deadline" ]; then
    status="${status:-Unknown} (still not finished after its ${timeout}s timeout)"
    break
  fi
  sleep "$POLL"
done
echo "| Result | $status |" >> "$summary"
if [ "$status" != Succeeded ]; then
  echo "| Logs | Jobs workbook, or \`ContainerAppConsoleLogs_CL \| where ContainerGroupName_s startswith '$execution-'\` |" >> "$summary"
  echo "::error::$job execution $execution ended $status" >&2
  exit 1
fi
echo "$job execution $execution succeeded."

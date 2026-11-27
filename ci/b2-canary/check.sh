#!/usr/bin/env bash
# pike-platform :: ci/b2-canary/check.sh
#
# Proves build-deploy's trigger-type Event (plan B2) against the live B2
# canary job in MDM dev (ci/b2-canary/README.md): N messages on its queue
# start N executions that succeed, the queue drains, and once it's empty no
# more executions start (back to zero). .github/workflows/b2-canary.yml runs
# it signed in as the canary's own identity (send and receive on its queue,
# Contributor on rg-mdm-dev from app-platform-stack).
#
# 1. The job's trigger is Event, and the queue is empty (a leftover message
#    would start an execution that isn't this run's).
# 2. Sends N messages (MessageId b2-canary-<run id>-<n>, one-hour TTL).
# 3. Polls the job's executions started after the send until N succeeded
#    and the queue is empty. Any Failed execution fails the run. More than
#    N executions is allowed: KEDA can start one for a message another
#    execution is about to complete, and that one exits 0 with nothing.
# 4. Waits SETTLE_SECONDS and checks no execution started or is running.
#
# Every Azure Resource Manager read is scoped to the job's resource group.
# A read that fails or returns an unexpected body stops the run with the
# API's error instead of reaching jq.
#
# Usage: check.sh --subscription <id> --resource-group <rg> --job <name>
#                 --namespace <sb namespace> --queue <name> --run-id <id>
#                 [--count N] [--timeout-minutes M] [--summary <file>]
#   --summary defaults to $GITHUB_STEP_SUMMARY, or stdout.
# Env: POLL_SECONDS (default 30), SETTLE_SECONDS (default 120).
#
# Needs az (signed in) and curl, jq. Exit 0: proven.

set -euo pipefail

sub=""; rg=""; job=""; ns=""; queue=""; run_id=""
count=3
timeout_minutes=15
summary="${GITHUB_STEP_SUMMARY:-/dev/stdout}"
poll="${POLL_SECONDS:-30}"
settle="${SETTLE_SECONDS:-120}"
apps_api="2024-03-01"
sb_api="2022-10-01-preview"

while [ $# -gt 0 ]; do
  case "$1" in
    --subscription) sub="$2"; shift 2 ;;
    --resource-group) rg="$2"; shift 2 ;;
    --job) job="$2"; shift 2 ;;
    --namespace) ns="$2"; shift 2 ;;
    --queue) queue="$2"; shift 2 ;;
    --run-id) run_id="$2"; shift 2 ;;
    --count) count="$2"; shift 2 ;;
    --timeout-minutes) timeout_minutes="$2"; shift 2 ;;
    --summary) summary="$2"; shift 2 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

for v in sub rg job ns queue run_id; do
  [ -n "${!v}" ] || { echo "missing --${v/_/-} (see the usage in $0)" >&2; exit 2; }
done
[[ "$count" =~ ^[1-9][0-9]?$ ]] || { echo "--count must be 1-99" >&2; exit 2; }

tmp=$(mktemp -d)
COMPLETED=""
# shellcheck disable=SC2329  # invoked by the EXIT trap
on_exit() {
  local rc=$?
  rm -rf "$tmp"
  if [ -z "$COMPLETED" ] && [ "$rc" -eq 0 ]; then
    echo "::error::check.sh aborted before finishing; treating as a failure" >&2
    rc=1
  fi
  exit "$rc"
}
trap on_exit EXIT

fail() { echo "::error::$*" >&2; printf '\n**Failed:** %s\n' "$*" >> "$summary"; exit 1; }

rg_url="https://management.azure.com/subscriptions/$sub/resourceGroups/$rg/providers"
job_url="$rg_url/Microsoft.App/jobs/$job"
queue_url="$rg_url/Microsoft.ServiceBus/namespaces/$ns/queues/$queue"
host="https://$ns.servicebus.windows.net"

sb_token() { az account get-access-token --resource https://servicebus.azure.net --query accessToken -o tsv; }

# GETs an ARM URL and prints the body, if the call succeeds and the body
# passes the jq test $2. Otherwise writes why to $tmp/arm-error, returns 1.
arm_get() {
  local url="$1" shape="$2" body
  if ! body=$(az rest --method get --url "$url" -o json 2>"$tmp/arm-stderr"); then
    printf 'GET %s failed: %s' "${url%%\?*}" "$(grep -v '^WARNING' "$tmp/arm-stderr" | tr '\n' ' ')" > "$tmp/arm-error"
    return 1
  fi
  if ! jq -e "$shape" >/dev/null 2>&1 <<<"$body"; then
    printf 'GET %s returned an unexpected body (wanted %s): %s' "${url%%\?*}" "$shape" "$(head -c 500 <<<"$body" | tr '\n' ' ')" > "$tmp/arm-error"
    return 1
  fi
  printf '%s\n' "$body"
}
arm_error() { cat "$tmp/arm-error"; }

active_messages() {
  local body
  body=$(arm_get "$queue_url?api-version=$sb_api" '.properties.countDetails.activeMessageCount | type == "number"') || return 1
  jq -r '.properties.countDetails.activeMessageCount' <<<"$body"
}

# Executions as {name, status, start}.
executions() {
  local body
  body=$(arm_get "$job_url/executions?api-version=$apps_api" '.value | type == "array"') || return 1
  jq '[.value[] | {name, status: .properties.status, start: .properties.startTime}]' <<<"$body"
}

# 1. Preconditions.
job_body=$(arm_get "$job_url?api-version=$apps_api" '.properties.configuration.triggerType | type == "string"') \
  || fail "can't read job $job: $(arm_error)"
trigger=$(jq -r '.properties.configuration.triggerType' <<<"$job_body")
[ "$trigger" = "Event" ] || fail "job $job's trigger is $trigger, not Event; deploy it with trigger-type: Event first"
waiting=$(active_messages) || fail "can't read queue $queue: $(arm_error)"
[ "$waiting" = "0" ] || fail "$waiting message(s) already wait on $queue; an execution for one of them isn't this run's. They expire within an hour."
before=$(executions) || fail "can't list $job's executions: $(arm_error)"
jq -r '.[].name' <<<"$before" > "$tmp/before"

# 2. The messages.
sent_at=$(date -u +%Y-%m-%dT%H:%M:%SZ)
token=$(sb_token)
for i in $(seq 1 "$count"); do
  id="b2-canary-$run_id-$i"
  code=$(curl -sS -X POST -o "$tmp/send" -w '%{http_code}' \
    -H "Authorization: Bearer $token" \
    -H "Content-Type: application/json" \
    -H "BrokerProperties: {\"MessageId\":\"$id\",\"Label\":\"b2-canary\",\"TimeToLive\":3600}" \
    --data "{\"run\":\"$run_id\",\"n\":$i}" \
    "$host/$queue/messages")
  [ "$code" = "201" ] || fail "sending $id to $queue returned HTTP $code: $(cat "$tmp/send")"
done

{
  echo "| | |"
  echo "|---|---|"
  echo "| Job | \`$rg/$job\` (trigger $trigger) |"
  echo "| Sent | $count message(s) to \`$ns/$queue\` at $sent_at |"
} >> "$summary"

# New executions only: names not seen before the send.
new_executions() {
  local all
  all=$(executions) || return 1
  jq --rawfile seen "$tmp/before" '[.[] | select(.name as $n | ($seen | split("\n") | index($n)) | not)]' <<<"$all"
}

# 3. One execution per message, all succeeded, queue drained.
deadline=$(( $(date +%s) + timeout_minutes * 60 ))
while :; do
  new=$(new_executions) || fail "can't list $job's executions: $(arm_error)"
  failed=$(jq -r '[.[] | select(.status == "Failed") | .name] | join(", ")' <<<"$new")
  [ -z "$failed" ] || fail "execution(s) failed: $failed (az containerapp job execution show -n $job -g $rg --job-execution-name <name>)"
  succeeded=$(jq '[.[] | select(.status == "Succeeded")] | length' <<<"$new")
  running=$(jq '[.[] | select(.status == "Running" or .status == "Processing")] | length' <<<"$new")
  waiting=$(active_messages) || fail "can't read queue $queue: $(arm_error)"
  echo "$(date -u +%H:%M:%S) executions: $(jq length <<<"$new") new, $succeeded succeeded, $running running; $waiting message(s) waiting"
  if [ "$succeeded" -ge "$count" ] && [ "$running" = "0" ] && [ "$waiting" = "0" ]; then
    break
  fi
  if [ "$(date +%s)" -ge "$deadline" ]; then
    if [ "$(jq length <<<"$new")" = "0" ]; then
      fail "no execution started in ${timeout_minutes} minutes with $waiting message(s) waiting: KEDA didn't scale the job. Look for scaler errors in ContainerAppSystemLogs_CL for $job; if they're authorization errors, the identity's Data Receiver isn't enough (GAPS #197)."
    fi
    fail "timed out after ${timeout_minutes} minutes: $succeeded of $count execution(s) succeeded, $running running, $waiting message(s) waiting"
  fi
  sleep "$poll"
done
proven=$(jq length <<<"$new")

# 4. Back to zero: nothing new starts and nothing runs once the queue is empty.
sleep "$settle"
after=$(new_executions) || fail "can't list $job's executions: $(arm_error)"
late=$(( $(jq length <<<"$after") - proven ))
running=$(jq '[.[] | select(.status == "Running" or .status == "Processing")] | length' <<<"$after")
[ "$late" -le 0 ] && [ "$running" = "0" ] \
  || fail "the job didn't stay at zero with the queue empty: $late more execution(s) started and $running are running ${settle}s later"

{
  echo "| Executions | $proven started after the send, $succeeded succeeded, none failed |"
  echo "| Back to zero | no execution started or running ${settle}s after the queue emptied |"
  echo
  echo "**Proven:** trigger-type Event starts one execution per message and stops when the queue is empty."
} >> "$summary"
echo "B2 canary proven: $count message(s), $proven execution(s), back to zero."
COMPLETED=1

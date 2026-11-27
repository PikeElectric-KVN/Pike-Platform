#!/usr/bin/env bash
# pike-platform :: ci/alert-fire-test/run.sh
#
# Raises one real fault for an alert scenario (scenarios.json), proves the
# alert fired and reached its action group, and cleans the fault up
# (AGENTS.md §4; Joel, 2026-11-08). .github/workflows/alert-fire-test.yml
# runs it signed in as the tier's alert-fire-test identity
# (modules/alert-fire-test-identity). Dev tiers only.
#
# Kinds:
#   servicebus-deadletter  Sends one message that isn't JSON to the topic.
#     The subscription's consumer can't parse it, retries, and dead-letters
#     it. Waits for a NEW alert from the rule (fired after the send), then
#     for its "ActionsTriggered" history event naming the action group.
#     Finally takes the message back off the subscription's dead-letter
#     queue by its message ID; every other dead-lettered message is unlocked
#     untouched.
#   job-failed-execution  (ADR-0013 Phase 2) Starts the scenario's drill job
#     (modules/job-fail-drill: exits 1, no retry) with an empty start body,
#     as an identity holding only Pike Container Apps Job Starter on it.
#     Waits for the execution to end Failed, then for a NEW alert from the
#     job's failure rule and its "ActionsTriggered" event. Nothing to clean
#     up: the failed execution is the record.
#
# Every Azure Resource Manager read is scoped to the scenario's resource
# group: the identity has Monitoring Reader there and nowhere else, so a
# subscription-scope alerts call is refused (first run, 2026-11-09). A read
# that fails or returns an unexpected body stops the run with the API's
# error; after the send, the cleanup still runs first.
#
# The alert is stateful, per dimension: if the rule has already fired and
# not resolved, a new fault raises no new alert, so the run refuses to start
# rather than report an old alert as proof.
#
# Usage: run.sh --scenario <name> --run-id <id> [--scenarios <file>]
#               [--summary <file>] [--cleanup-only <message id>]
#   --cleanup-only purges that message from the dead-letter queue and stops
#     (a run that timed out before the message was dead-lettered).
#   --summary defaults to $GITHUB_STEP_SUMMARY, or stdout.
# Env: POLL_SECONDS (default 30) between checks.
#
# Needs az (signed in) and curl, jq. Exit 0: alert proven (or cleanup done).

set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
scenarios_file="$here/scenarios.json"
scenario=""
run_id=""
cleanup_only=""
summary="${GITHUB_STEP_SUMMARY:-/dev/stdout}"
poll="${POLL_SECONDS:-30}"
alerts_api="2019-05-05-preview"

while [ $# -gt 0 ]; do
  case "$1" in
    --scenario) scenario="$2"; shift 2 ;;
    --run-id) run_id="$2"; shift 2 ;;
    --scenarios) scenarios_file="$2"; shift 2 ;;
    --summary) summary="$2"; shift 2 ;;
    --cleanup-only) cleanup_only="$2"; shift 2 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

fail() { echo "::error::$*" >&2; printf '\n**Failed:** %s\n' "$*" >> "$summary"; exit 1; }

[ -n "$scenario" ] || { echo "--scenario is required" >&2; exit 2; }
s=$(jq -e --arg n "$scenario" '.scenarios[] | select(.name == $n)' "$scenarios_file") \
  || { echo "no scenario named $scenario in $scenarios_file" >&2; exit 2; }
field() { jq -r "$1" <<<"$s"; }

[ "$(field .tier)" = "dev" ] || fail "scenario $scenario is not a dev tier; fault tests only run in dev"
kind=$(field .kind)
case "$kind" in servicebus-deadletter|job-failed-execution) ;; *) fail "unknown kind $kind" ;; esac

sub=$(field .subscriptionId)
rg=$(field .resourceGroup)
rule=$(field .alertRule)
action_group=$(field .actionGroup)
ns=$(field '.serviceBus.namespace // ""')
topic=$(field '.serviceBus.topic // ""')
sbsub=$(field '.serviceBus.subscription // ""')
timeout_s=$(( $(field .timeoutMinutes) * 60 ))
host="https://$ns.servicebus.windows.net"
dlq="$topic/subscriptions/$sbsub/\$DeadLetterQueue"
rule_id_lc=$(echo "/subscriptions/$sub/resourceGroups/$rg/providers/Microsoft.Insights/metricAlerts/$rule" | tr '[:upper:]' '[:lower:]')

rg_url="https://management.azure.com/subscriptions/$sub/resourceGroups/$rg/providers"

sb_token() { az account get-access-token --resource https://servicebus.azure.net --query accessToken -o tsv; }

# GETs an ARM URL and prints the body, if the call succeeds and the body
# passes the jq test $2. Otherwise writes why (with the API's own error) to
# $tmp/arm-error and returns 1, so no error body ever reaches jq.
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

# Alerts from this rule, newest first, as {id, start, condition}.
rule_alerts() {
  local body
  body=$(arm_get "$rg_url/Microsoft.AlertsManagement/alerts?api-version=$alerts_api&timeRange=1d" '.value | type == "array"') || return 1
  jq --arg r "$rule_id_lc" '[.value[] | select((.properties.essentials.alertRule | ascii_downcase) == $r)
      | {id, start: .properties.essentials.startDateTime, condition: .properties.essentials.monitorCondition}]
      | sort_by(.start) | reverse' <<<"$body"
}

# Takes the message with this ID off the dead-letter queue; unlocks the rest.
# Prints "purged" or "not-found".
purge_dead_letter() {
  local id="$1" token result="not-found" code props loc
  local -a held=()
  token=$(sb_token)
  for _ in $(seq 1 100); do
    code=$(curl -sS -X POST -D "$tmp/h" -o /dev/null -w '%{http_code}' \
      -H "Authorization: Bearer $token" -H "Content-Length: 0" \
      "$host/$dlq/messages/head?timeout=5")
    [ "$code" = "201" ] || break
    props=$(grep -i '^BrokerProperties:' "$tmp/h" | cut -d' ' -f2- | tr -d '\r')
    loc=$(grep -i '^Location:' "$tmp/h" | cut -d' ' -f2- | tr -d '\r')
    if [ "$(jq -r .MessageId <<<"$props")" = "$id" ]; then
      curl -sS -X DELETE -o /dev/null -H "Authorization: Bearer $token" "$loc"
      result="purged"
      break
    fi
    held+=("$loc")
  done
  for loc in "${held[@]+"${held[@]}"}"; do
    curl -sS -X PUT -o /dev/null -H "Authorization: Bearer $token" -H "Content-Length: 0" "$loc"
  done
  echo "$result"
}

tmp=$(mktemp -d)
# bash 3.2 (macOS) exits 0 on a fatal error in a script with an EXIT trap;
# any exit before COMPLETED is set counts as a failure (ci/units/units.tests.ps1).
COMPLETED=""
# shellcheck disable=SC2329  # invoked by the EXIT trap
on_exit() {
  local rc=$?
  rm -rf "$tmp"
  if [ -z "$COMPLETED" ] && [ "$rc" -eq 0 ]; then
    echo "::error::alert-fire-test aborted before finishing; treating as a failure" >&2
    rc=1
  fi
  exit "$rc"
}
trap on_exit EXIT

{
  echo "## Alert fire test: $scenario"
  echo
  field .description
  echo
} >> "$summary"

if [ -n "$cleanup_only" ]; then
  r=$(purge_dead_letter "$cleanup_only")
  echo "| Cleanup of \`$cleanup_only\` | $r |" >> "$summary"
  [ "$r" = "purged" ] || fail "message $cleanup_only is not on $dlq"
  COMPLETED=1
  exit 0
fi

[ -n "$run_id" ] || { echo "--run-id is required" >&2; exit 2; }

# 1. The rule exists and is enabled, and isn't already firing.
rule_body=$(arm_get "$rg_url/Microsoft.Insights/metricAlerts/$rule?api-version=2018-03-01" '.properties.enabled | type == "boolean"') \
  || fail "can't read alert rule $rule: $(arm_error)"
[ "$(jq -r .properties.enabled <<<"$rule_body")" = "true" ] || fail "alert rule $rule is not enabled"
alerts=$(rule_alerts) || fail "can't list alerts in $rg: $(arm_error)"
firing=$(jq '[.[] | select(.condition == "Fired")] | length' <<<"$alerts")
[ "$firing" = "0" ] || fail "$rule is already firing; a new fault would raise no new alert. Resolve the cause first."

# --- job-failed-execution (ADR-0013 Phase 2) ---------------------------------
# Starts the scenario's drill job (modules/job-fail-drill: exits 1, no
# retry) with an EMPTY start body, as the alert-fire-test identity, which
# holds only Pike Container Apps Job Starter on that job. Waits for the
# execution to end Failed (the execution history, jobs/executions/read),
# then for a NEW alert from the job's failure rule and its ActionsTriggered
# event. Nothing to clean up: the failed execution is the record.
if [ "$kind" = "job-failed-execution" ]; then
  job=$(field .job)
  job_url="$rg_url/Microsoft.App/jobs/$job"
  started_at=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  execution=$(az rest --method post --url "$job_url/start?api-version=2024-03-01" --query name -o tsv 2>"$tmp/start-err") \
    || fail "starting $job failed: $(grep -v '^WARNING' "$tmp/start-err" | tr '\n' ' ')"
  [ -n "$execution" ] || fail "starting $job returned no execution name"
  {
    echo "| | |"
    echo "|---|---|"
    echo "| Job | \`$job\` in \`$rg\` |"
    echo "| Execution | \`$execution\`, started $started_at with no template override |"
  } >> "$summary"

  deadline=$(( $(date +%s) + timeout_s ))
  status=""
  while :; do
    body=$(arm_get "$job_url/executions?api-version=2024-03-01" '.value | type == "array"') || fail "can't read $job's executions: $(arm_error)"
    status=$(jq -r --arg e "$execution" '[.value[] | select(.name == $e)][0].properties.status // ""' <<<"$body")
    case "$status" in Failed|Succeeded|Stopped|Degraded) break ;; esac
    [ "$(date +%s)" -lt "$deadline" ] || break
    sleep "$poll"
  done
  echo "| Execution result | ${status:-unknown} |" >> "$summary"
  [ "$status" = "Failed" ] || fail "$job execution $execution ended ${status:-unfinished}, not Failed: the drill proves nothing"

  alert_id=""
  fired_at=""
  while :; do
    alerts=$(rule_alerts) || fail "can't list alerts in $rg: $(arm_error)"
    a=$(jq -c --arg t "$started_at" '[.[] | select(.start >= $t)][0] // empty' <<<"$alerts")
    if [ -n "$a" ]; then
      alert_id=$(jq -r .id <<<"$a")
      fired_at=$(jq -r .start <<<"$a")
      break
    fi
    [ "$(date +%s)" -lt "$deadline" ] || break
    sleep "$poll"
  done
  [ -n "$alert_id" ] || fail "$rule did not fire within $(field .timeoutMinutes) minutes of the start"
  echo "| Alert | \`$alert_id\` fired at $fired_at |" >> "$summary"

  delivered=""
  for _ in $(seq 1 20); do
    history=$(arm_get "$rg_url/Microsoft.AlertsManagement/alerts/${alert_id##*/}/history?api-version=$alerts_api" '.properties.modifications | type == "array"') \
      || fail "can't read the history of alert $alert_id: $(arm_error)"
    delivered=$(jq -c --arg ag "$action_group" '[.properties.modifications[]
        | select(.modificationEvent == "ActionsTriggered" and (.description | contains($ag)))][0] // empty' <<<"$history")
    [ -n "$delivered" ] && break
    sleep "$poll"
  done
  [ -n "$delivered" ] || fail "alert $alert_id fired but has no ActionsTriggered event for $action_group"
  echo "| Action group | $(jq -r .description <<<"$delivered") at $(jq -r .modifiedAt <<<"$delivered") |" >> "$summary"
  echo "| Left behind | $(field .leftovers) |" >> "$summary"
  echo >> "$summary"
  echo "**Passed.**" >> "$summary"
  COMPLETED=1
  exit 0
fi

# 2. The fault: one message that isn't JSON. A one-hour TTL means a message
# the consumer never sees still dead-letters (deadLetteringOnMessageExpiration).
message_id="alert-fire-test-$run_id"
correlation_id=$(cat /proc/sys/kernel/random/uuid 2>/dev/null || uuidgen | tr '[:upper:]' '[:lower:]')
sent_at=$(date -u +%Y-%m-%dT%H:%M:%SZ)
code=$(curl -sS -X POST -o "$tmp/send" -w '%{http_code}' \
  -H "Authorization: Bearer $(sb_token)" \
  -H "Content-Type: text/plain" \
  -H "BrokerProperties: {\"MessageId\":\"$message_id\",\"CorrelationId\":\"$correlation_id\",\"Label\":\"alert-fire-test\",\"TimeToLive\":3600}" \
  --data "alert-fire-test $run_id: deliberately not JSON" \
  "$host/$topic/messages")
[ "$code" = "201" ] || fail "sending to $topic returned HTTP $code: $(cat "$tmp/send")"

{
  echo "| | |"
  echo "|---|---|"
  echo "| Message ID | \`$message_id\` |"
  echo "| Sent to | \`$ns/$topic\` at $sent_at |"
} >> "$summary"

# 3. A new alert from the rule, then the action group's execution.
# An API error from here on stops polling, but the cleanup still runs.
alert_id=""
fired_at=""
api_failure=""
deadline=$(( $(date +%s) + timeout_s ))
while [ "$(date +%s)" -lt "$deadline" ]; do
  if ! alerts=$(rule_alerts); then
    api_failure="can't list alerts in $rg: $(arm_error)"
    break
  fi
  a=$(jq -c --arg t "$sent_at" '[.[] | select(.start >= $t)][0] // empty' <<<"$alerts")
  if [ -n "$a" ]; then
    alert_id=$(jq -r .id <<<"$a")
    fired_at=$(jq -r .start <<<"$a")
    break
  fi
  sleep "$poll"
done

if [ -n "$api_failure" ]; then
  r=$(purge_dead_letter "$message_id")
  echo "| Cleanup | $r (if not-found, rerun with cleanup-message-id \`$message_id\`) |" >> "$summary"
  fail "$api_failure"
fi
if [ -z "$alert_id" ]; then
  echo "| Alert | none from \`$rule\` within $(field .timeoutMinutes) minutes |" >> "$summary"
  r=$(purge_dead_letter "$message_id")
  echo "| Cleanup | $r (if not-found, the message dead-letters within its 1 h TTL: rerun with cleanup-message-id \`$message_id\`) |" >> "$summary"
  fail "$rule did not fire"
fi
echo "| Alert | \`$alert_id\` fired at $fired_at |" >> "$summary"

delivered=""
for _ in $(seq 1 20); do
  if ! history=$(arm_get "$rg_url/Microsoft.AlertsManagement/alerts/${alert_id##*/}/history?api-version=$alerts_api" '.properties.modifications | type == "array"'); then
    api_failure="can't read the history of alert $alert_id: $(arm_error)"
    break
  fi
  delivered=$(jq -c --arg ag "$action_group" '[.properties.modifications[]
      | select(.modificationEvent == "ActionsTriggered" and (.description | contains($ag)))][0] // empty' <<<"$history")
  [ -n "$delivered" ] && break
  sleep "$poll"
done

# 4. Clean up whatever happened above.
r=$(purge_dead_letter "$message_id")
echo "| Cleanup | dead-lettered message $r |" >> "$summary"
echo "| Left behind | $(field .leftovers) |" >> "$summary"

[ -z "$api_failure" ] || fail "$api_failure"
[ -n "$delivered" ] || fail "alert $alert_id fired but has no ActionsTriggered event for $action_group"
echo "| Action group | $(jq -r .description <<<"$delivered") at $(jq -r .modifiedAt <<<"$delivered") |" >> "$summary"
[ "$r" = "purged" ] || fail "the alert is proven, but $message_id wasn't on $dlq to purge"
echo >> "$summary"
echo "**Passed.**" >> "$summary"
COMPLETED=1

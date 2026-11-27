#!/usr/bin/env bash
# pike-platform :: ci/telemetry-canary/check.sh
#
# Proves each template's telemetry bootstrap (plan A8, GAPS #199) against
# the live telemetry canaries in MDM dev (ci/telemetry-canary/README.md):
# for every canary, a record in the tier's App Insights with its own
# cloud_RoleName, sent after this run's deploy.
#
# - An HTTP canary (python, dotnet, node, api-service): its bootstrap's
#   startup line, "Telemetry on: sending to Application Insights as <app>",
#   in `traces`. The environment has public network access off, so a
#   GitHub runner can't send it requests; the startup line is sent the same
#   way (Distro, Entra token as the app's identity, its role name).
# - A worker canary: its `heartbeat` spans in `requests`, which it sends
#   every 30 seconds with no ingress.
#
# Ingestion takes minutes, so it polls until every canary has a record or
# the timeout passes. .github/workflows/telemetry-canary.yml runs it signed
# in as a canary identity, whose Contributor on rg-mdm-dev (app-platform-
# stack) covers App Insights' query action. Every read is scoped to the
# component.
#
# Usage: check.sh --subscription <id> --resource-group <rg>
#                 --app-insights <component> --since <ISO 8601 UTC>
#                 --http <app>[,<app>...] --worker <app>[,<app>...]
#                 [--timeout-minutes M] [--summary <file>]
#   --summary defaults to $GITHUB_STEP_SUMMARY, or stdout.
# Env: POLL_SECONDS (default 30).
#
# Needs az (signed in) and jq. Exit 0: every canary is in App Insights.

set -euo pipefail

sub=""; rg=""; appi=""; since=""; http=""; worker=""
timeout_minutes=15
summary="${GITHUB_STEP_SUMMARY:-/dev/stdout}"
poll="${POLL_SECONDS:-30}"
api="2018-04-20"

while [ $# -gt 0 ]; do
  case "$1" in
    --subscription) sub="$2"; shift 2 ;;
    --resource-group) rg="$2"; shift 2 ;;
    --app-insights) appi="$2"; shift 2 ;;
    --since) since="$2"; shift 2 ;;
    --http) http="$2"; shift 2 ;;
    --worker) worker="$2"; shift 2 ;;
    --timeout-minutes) timeout_minutes="$2"; shift 2 ;;
    --summary) summary="$2"; shift 2 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

for v in sub rg appi since; do
  [ -n "${!v}" ] || { echo "missing --${v/appi/app-insights} (see the usage in $0)" >&2; exit 2; }
done
[ -n "$http$worker" ] || { echo "name at least one canary with --http or --worker" >&2; exit 2; }
[[ "$since" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$ ]] \
  || { echo "--since must be UTC, like 2026-11-16T22:00:00Z" >&2; exit 2; }
# Comma lists to KQL lists. Names are checked here, so quoting them into
# KQL is safe.
name_re='^[a-z0-9][a-z0-9-]*$'
for a in ${http//,/ } ${worker//,/ }; do
  [[ "$a" =~ $name_re ]] || { echo "not an app name: '$a'" >&2; exit 2; }
done
kql_list() {
  local out="" a
  for a in ${1//,/ }; do out+="${out:+,}'$a'"; done
  echo "$out"
}
http_kql=$(kql_list "$http")
worker_kql=$(kql_list "$worker")
expected="${http//,/ } ${worker//,/ }"

fail() { echo "::error::$*" >&2; printf '\n**Failed:** %s\n' "$*" >> "$summary"; exit 1; }

url="https://management.azure.com/subscriptions/$sub/resourceGroups/$rg/providers/Microsoft.Insights/components/$appi/query?api-version=$api"

# One KQL query for every canary: a row per canary that has a record since
# --since.
kql="let since = datetime($since);"
parts=""
if [ -n "$http_kql" ]; then
  kql+=" let http = traces | where timestamp > since and cloud_RoleName in ($http_kql) and message == strcat('Telemetry on: sending to Application Insights as ', cloud_RoleName) | summarize n = count(), firstSeen = min(timestamp) by cloud_RoleName, record = 'startup log';"
  parts="http"
fi
if [ -n "$worker_kql" ]; then
  kql+=" let worker = requests | where timestamp > since and cloud_RoleName in ($worker_kql) and name == 'heartbeat' | summarize n = count(), firstSeen = min(timestamp) by cloud_RoleName, record = 'heartbeat request';"
  parts+="${parts:+, }worker"
fi
kql+=" union $parts | project cloud_RoleName, record, n, firstSeen"

body_file=$(mktemp)
# bash 3.2 (macOS) exits 0 on a fatal error in a script with an EXIT trap,
# so a crash looks like success. COMPLETED is set only at the very end;
# exiting without it is always a failure.
COMPLETED=""
# shellcheck disable=SC2329  # invoked by the EXIT trap
on_exit() {
  local rc=$?
  rm -f "$body_file" "$body_file.err"
  if [ -z "$COMPLETED" ] && [ "$rc" -eq 0 ]; then
    echo "::error::telemetry-canary check aborted before finishing; treating as a failure" >&2
    rc=1
  fi
  exit "$rc"
}
trap on_exit EXIT
jq -n --arg q "$kql" '{query: $q}' > "$body_file"

deadline=$(( $(date +%s) + timeout_minutes * 60 ))
rows="[]"
while :; do
  if ! out=$(az rest --method post --url "$url" --body "@$body_file" -o json 2>"$body_file.err"); then
    fail "App Insights query failed: $(head -c 500 "$body_file.err")"
  fi
  if ! rows=$(jq -c '.tables[0] as $t | [$t.rows[] | [($t.columns | map(.name)), .] | transpose | map({(.[0]): .[1]}) | add]' <<<"$out" 2>/dev/null); then
    fail "unexpected App Insights response: $(head -c 300 <<<"$out")"
  fi
  missing=""
  for a in $expected; do
    jq -e --arg a "$a" 'any(.[]; .cloud_RoleName == $a and .n > 0)' <<<"$rows" >/dev/null || missing+="${missing:+ }$a"
  done
  [ -z "$missing" ] && break
  if [ "$(date +%s)" -ge "$deadline" ]; then
    {
      echo "## Telemetry canary: not proven"
      echo
      echo "No record since $since in $appi after $timeout_minutes minutes for: $missing."
      echo "Check each app's console log for \`telemetry is off\`, \`CredentialUnavailableError\` or a 403 (containerize-service README, \"If nothing arrives\")."
    } >> "$summary"
    fail "no telemetry from $missing in $appi since $since"
  fi
  echo "Waiting for $missing (ingestion takes a few minutes)..."
  sleep "$poll"
done

{
  echo "## Telemetry canary: proven"
  echo
  echo "Each canary's telemetry reached \`$appi\` under its own \`cloud_RoleName\`, sent with its managed identity (local auth is off), after $since."
  echo
  echo "| cloud_RoleName | Record | Count | First seen |"
  echo "|---|---|---|---|"
  jq -r '.[] | "| \(.cloud_RoleName) | \(.record) | \(.n) | \(.firstSeen) |"' <<<"$rows"
} >> "$summary"
echo "Every canary ($expected) reported to $appi."
COMPLETED=1

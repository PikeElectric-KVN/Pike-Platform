#!/usr/bin/env bash
# pike-platform :: ci/units/provider-preflight.sh
#
# Checks, before anything deploys, that every resource provider a unit's
# template uses is registered on the unit's subscription. Found 2026-11-03:
# MDM dev's first storage deploy failed partway with
# MissingSubscriptionRegistration (Microsoft.Storage wasn't registered on
# Master Data Platform - Non-Prod). The pipeline identities can't register
# providers, so it took a person to fix, after a half-applied deploy.
#
# For each unit: compile its template (`az bicep build`), walk the ARM,
# nested deployments included (lib/required-providers.jq), skipping
# modules whose condition the unit's parameter file certainly switches off,
# and look each
# namespace up in required-providers.json (check: false entries are skipped,
# with the reason). Then one read-only `az provider show` per (subscription,
# namespace). Never registers anything.
#
# Usage: provider-preflight.sh --units <units.json> [--markdown <out.md>]
#                              [--catalog <required-providers.json>]
#                              [--unreadable block|warn]
#   --units        affected-units format. Pass what will deploy
#                  (deploy-plan.sh --units-out), not everything affected:
#                  adoption units never deploy. Planned and disabled units,
#                  and units with no subscriptionId, are skipped.
#   --unreadable   what to do when provider state can't be read (e.g. the
#                  identity has no read at subscription scope). Default block.
# Env:
#   PROVIDER_PREFLIGHT_AZ   az binary to call (default: az). Tests stub it.
#   PIKE_REPO_ROOT          repo to resolve template paths against.
# Stdout: JSON report. Exit: 0 all registered, 2 missing registrations (or
# unreadable with --unreadable block), 1 usage or compile error.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${PIKE_REPO_ROOT:-$HERE/../..}" && pwd)"
CATALOG="$HERE/required-providers.json"
UNITS_FILE=""
MARKDOWN_FILE=""
UNREADABLE="block"
AZ="${PROVIDER_PREFLIGHT_AZ:-az}"

while [ $# -gt 0 ]; do
  case "$1" in
    --units) UNITS_FILE="${2:-}"; shift 2 ;;
    --markdown) MARKDOWN_FILE="${2:-}"; shift 2 ;;
    --catalog) CATALOG="${2:-}"; shift 2 ;;
    --unreadable) UNREADABLE="${2:-}"; shift 2 ;;
    *) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
  esac
done

case "$UNREADABLE" in
  block|warn) ;;
  *) echo "::error::--unreadable must be block or warn, got '${UNREADABLE}'" >&2; exit 1 ;;
esac
if [ -z "$UNITS_FILE" ] || ! jq -e '.units | type == "array"' "$UNITS_FILE" >/dev/null 2>&1; then
  echo "::error::--units must be affected-units.sh output (a JSON object with a .units array)" >&2
  exit 1
fi
if ! jq -e '.providers | type == "object"' "$CATALOG" >/dev/null 2>&1; then
  echo "::error::catalog missing or has no .providers object: ${CATALOG}" >&2
  exit 1
fi

WORK="$(mktemp -d)"
# Fail closed: under bash 3.2 (macOS) a fatal error in a script with an
# EXIT trap exits 0. COMPLETED is set only at the very end; exiting without
# it is always a failure (same as run-gate.sh).
COMPLETED=""
# shellcheck disable=SC2329  # invoked by the EXIT trap
on_exit() {
  local rc=$?
  rm -rf "$WORK"
  if [ -z "$COMPLETED" ] && [ "$rc" -eq 0 ]; then
    echo "::error::provider-preflight aborted before finishing; treating as a failure" >&2
    rc=1
  fi
  exit "$rc"
}
trap on_exit EXIT
: > "$WORK/units.jsonl"
: > "$WORK/states.jsonl"

# 1. What each unit needs, from its compiled template.
while IFS=$'\t' read -r name sub template params; do
  src="$REPO_ROOT/$template"
  arm="$WORK/arm.json"
  case "$template" in
    *.json) cp "$src" "$arm" ;;
    *)
      if ! "$AZ" bicep build --file "$src" --stdout > "$arm" 2> "$WORK/build.err"; then
        echo "::error::provider pre-flight: couldn't compile ${template} for unit ${name}" >&2
        cat "$WORK/build.err" >&2
        exit 1
      fi
      ;;
  esac
  # The unit's parameter values, so a module switched off for this unit
  # doesn't count. No parameter file: null, and nothing is skipped.
  values="null"
  if [ -n "$params" ] && [ -f "$REPO_ROOT/$params" ]; then
    case "$params" in
      *.bicepparam)
        if ! "$AZ" bicep build-params --file "$REPO_ROOT/$params" --stdout > "$WORK/params.json" 2> "$WORK/build.err"; then
          echo "::error::provider pre-flight: couldn't compile ${params} for unit ${name}" >&2
          cat "$WORK/build.err" >&2
          exit 1
        fi
        values="$(jq -c '.parametersJson | fromjson | .parameters // {} | with_entries(select(.value | has("value")) | .value = .value.value)' "$WORK/params.json")"
        ;;
      *.json)
        values="$(jq -c '.parameters // {} | with_entries(select(.value | has("value")) | .value = .value.value)' "$REPO_ROOT/$params")"
        ;;
    esac
  fi
  jq -f "$HERE/lib/required-providers.jq" --argjson params "$values" "$arm" \
    | jq -c --arg name "$name" --arg sub "$sub" --slurpfile catalog "$CATALOG" '
        ($catalog[0].providers | with_entries(.key |= ascii_downcase)) as $cat
        # Not in the catalog: checked anyway. Spelled out, not
        # (.entry.check // true), because jq // treats false as missing.
        | [ .providers[] | . + {entry: $cat[.namespace | ascii_downcase]}
            | . + {checked: (.entry == null or .entry.check == true)} ] as $p
        | {
            name: $name,
            subscriptionId: $sub,
            check: [ $p[] | select(.checked and (.crossSubscription | not)) | .namespace ],
            skipped: [ $p[] | select(.checked | not) | {namespace, why: .entry.why} ],
            otherSubscription: [ $p[] | select(.checked and .crossSubscription) | .namespace ],
            uncatalogued: [ $p[] | select(.entry == null) | .namespace ],
            unresolved: .unresolved,
            switchedOff: .switchedOff
          }' >> "$WORK/units.jsonl"
done < <(jq -r '.units[]
  | select(((.status // "active") | IN("planned", "disabled") | not) and ((.subscriptionId // "") != ""))
  | [.name, .subscriptionId, .template, (.parameters // "")] | @tsv' "$UNITS_FILE")

# 2. One read per (subscription, namespace), however many units share it.
while IFS=$'\t' read -r sub ns; do
  [ -n "$sub" ] || continue
  if state="$("$AZ" provider show --namespace "$ns" --subscription "$sub" --query registrationState -o tsv 2> "$WORK/show.err")"; then
    jq -nc --arg s "$sub" --arg n "$ns" --arg st "$state" '{subscriptionId: $s, namespace: $n, state: $st}' >> "$WORK/states.jsonl"
  else
    jq -nc --arg s "$sub" --arg n "$ns" --arg d "$(grep -m1 . "$WORK/show.err" || true)" \
      '{subscriptionId: $s, namespace: $n, state: "Unreadable", detail: $d}' >> "$WORK/states.jsonl"
  fi
done < <(jq -rs '[ .[] | .subscriptionId as $s | .check[] | {s: $s, n: .} ] | unique_by([.s, (.n | ascii_downcase)]) | .[] | [.s, .n] | @tsv' "$WORK/units.jsonl")

REPORT="$(jq -n --slurpfile units "$WORK/units.jsonl" --slurpfile states "$WORK/states.jsonl" '
  def by_sub(want):
    [ $states[] | select(.state | want) ] | group_by(.subscriptionId)
    | map(.[0].subscriptionId as $s | {
        subscriptionId: $s,
        namespaces: map(.namespace),
        states: map({key: .namespace, value: .state}) | from_entries,
        detail: (map(.detail // empty) | first // null),
        units: [ $units[] | select(.subscriptionId == $s) | .name ]
      });
  {
    units: $units,
    states: $states,
    missing: by_sub(. != "Registered" and . != "Unreadable"),
    unreadable: by_sub(. == "Unreadable")
  }')"

# 3. Say what's wrong once per subscription, and exactly what to ask for.
while IFS= read -r m; do
  echo "::error::$m" >&2
done < <(echo "$REPORT" | jq -r '.missing[] |
  "Subscription \(.subscriptionId) is missing resource provider registration for "
  + ([ .states | to_entries[] | .key + (if .value == "Registering" then " (Registering: started, not finished yet)" else " (\(.value))" end) ] | join(", "))
  + ", needed by unit(s) \(.units | join(", ")). Deploying now would fail partway with MissingSubscriptionRegistration, and the pipeline identity can'"'"'t register providers."
  + " Ask the cloud team to register them, then re-run this job: "
  + ([ .namespaces[] as $n | "az provider register --subscription \(.subscriptionId) --namespace \($n)" ] | join(" && "))')

level="error"; [ "$UNREADABLE" = "warn" ] && level="warning"
while IFS= read -r m; do
  echo "::${level}::$m" >&2
done < <(echo "$REPORT" | jq -r '.unreadable[] |
  "Couldn'"'"'t read resource provider registration on subscription \(.subscriptionId) (\(.namespaces | join(", ")); unit(s) \(.units | join(", "))), so it wasn'"'"'t checked: \(.detail // "no error text")"')

while IFS= read -r m; do
  echo "::notice::$m" >&2
done < <(echo "$REPORT" | jq -r '
  (.units[] | select(.uncatalogued | length > 0)
   | "Unit \(.name) uses \(.uncatalogued | join(", ")), not in ci/units/required-providers.json. Checked anyway; add an entry."),
  (.units[] | select(.otherSubscription | length > 0)
   | "Unit \(.name): \(.otherSubscription | join(", ")) only in nested deployments into another subscription; not checked here."),
  (.units[] | select(.unresolved | length > 0)
   | "Unit \(.name): nested deployment(s) with a linked template, not inspected: \(.unresolved | join(", "))"),
  (.units[] | select(.switchedOff | length > 0)
   | "Unit \(.name): switched off by its parameters, so their providers are not required: \(.switchedOff | join(", "))")')

if [ -n "$MARKDOWN_FILE" ]; then
  echo "$REPORT" | jq -r --arg unreadable "$UNREADABLE" '
    "### Resource provider pre-flight",
    "",
    (if (.units | length) == 0 then "No units to check."
     elif (.missing | length) == 0 and (.unreadable | length) == 0 then
       "All \([.states[]] | length) provider registration(s) needed by \(.units | length) unit(s) are in place."
     else empty end),
    (.missing[] |
      "❌ Subscription `\(.subscriptionId)` is missing: " + ([ .states | to_entries[] | "`\(.key)` (\(.value))" ] | join(", "))
      + " (unit(s): \(.units | map("`\(.)`") | join(", "))). Ask the cloud team to register:",
      "",
      "```bash",
      (.namespaces[] as $n | "az provider register --subscription \(.subscriptionId) --namespace \($n)"),
      "```",
      ""),
    (.unreadable[] |
      (if $unreadable == "block" then "❌" else "⚠️" end)
      + " Couldn'"'"'t read provider registration on `\(.subscriptionId)`, so it wasn'"'"'t checked: \(.detail // "no error text")"),
    ""
  ' >> "$MARKDOWN_FILE"
fi

echo "$REPORT"
rc=0
if [ "$(echo "$REPORT" | jq '.missing | length')" -gt 0 ]; then rc=2; fi
if [ "$UNREADABLE" = "block" ] && [ "$(echo "$REPORT" | jq '.unreadable | length')" -gt 0 ]; then rc=2; fi
COMPLETED=1
exit "$rc"

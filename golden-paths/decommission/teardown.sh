#!/usr/bin/env bash
# pike-platform :: golden-paths/decommission/teardown.sh
#
# Removes one app unit's resource group (ADR-0009 §3, issue #536). Two modes:
#
#   plan     read-only: what would be deleted, what Azure keeps afterwards,
#            and every reason the teardown would be refused. Never changes
#            anything.
#   destroy  the same checks, then a typed confirmation, then the group is
#            tagged PikeState=Deleting and deleted.
#
# Usage:
#   teardown.sh plan    <subscription-id> <resource-group> <stage>
#   teardown.sh destroy <subscription-id> <resource-group> <stage> <confirm>
#
#   stage    nonprod or prod: which deploy identity and approval the caller
#            runs under. A group tagged Environment=prod is refused unless
#            stage is prod.
#   confirm  must be exactly "destroy-<resource-group>".
#
# Refused (exit 3) when:
#   - a unit in this repo still declares the group: remove the unit first,
#     so the repo never claims to manage something being destroyed
#     (ADR-0009 §4; decision 2: removing the unit first is allowed);
#   - the group is Azure-owned (managedBy set): it goes with its owner;
#   - the group or anything in it has a lock: locks are removed by a person,
#     on purpose, never by this path;
#   - a prod-tagged group is asked for with stage nonprod;
#   - destroy's confirmation doesn't match.
#
# Subscriptions are never cancelled here: that needs Owner and stays a named
# human step (ADR-0009 §3a, Joel 2026-11-23). Soft-deleted Key Vaults are
# reported, never purged (purge protection is always on).
#
# Prints one JSON report on stdout. Exit codes: 0 plan or destroy finished
# (result PLAN, NOTHING TO DO, DESTROYED or CLEAN-UP NEEDED), 3 refused,
# 1 failed. Environment: REPO_ROOT (default: this repo), AZ (default: az).

set -euo pipefail

MODE="${1:-}"
SUB="${2:-}"
RG="${3:-}"
STAGE="${4:-}"
CONFIRM="${5:-}"
REPO_ROOT="${REPO_ROOT:-$(cd "$(dirname "$0")/../.." && pwd)}"
AZ="${AZ:-az}"

usage() { echo "usage: teardown.sh plan|destroy <subscription-id> <resource-group> <nonprod|prod> [confirm]" >&2; exit 2; }
[[ "$MODE" == "plan" || "$MODE" == "destroy" ]] || usage
[[ "$SUB" =~ ^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$ ]] || usage
[[ "$RG" =~ ^[-A-Za-z0-9_.()]{1,90}$ ]] || usage
[[ "$STAGE" == "nonprod" || "$STAGE" == "prod" ]] || usage

refusals=()
report() {
  # report <result> [extra-json]
  local result="$1" extra="${2:-}"
  [[ -n "$extra" ]] || extra='{}'
  local refused_json
  refused_json=$(printf '%s\n' "${refusals[@]+"${refusals[@]}"}" | jq -R . | jq -s 'map(select(length > 0))')
  jq -n --arg result "$result" --arg mode "$MODE" --arg sub "$SUB" --arg rg "$RG" --arg stage "$STAGE" \
    --argjson refused "$refused_json" --argjson extra "$extra" \
    '{result: $result, mode: $mode, subscriptionId: $sub, resourceGroup: $rg, stage: $stage, refused: $refused} + $extra'
}

# --- 1. Does the group exist?
if ! group=$("$AZ" group show --subscription "$SUB" --name "$RG" -o json 2>/dev/null); then
  if "$AZ" account show --subscription "$SUB" -o none 2>/dev/null; then
    report "NOTHING TO DO" '{"note": "The resource group does not exist (or this identity cannot see it)."}'
    exit 0
  fi
  report "FAILED" '{"note": "Cannot read the subscription with this identity."}'
  exit 1
fi

tags=$(jq -c '.tags // {}' <<<"$group")
managed_by=$(jq -r '.managedBy // empty' <<<"$group")
env_tag=$(jq -r '(.tags // {}) | to_entries | map(select(.key | ascii_downcase == "environment")) | .[0].value // empty' <<<"$group")

# --- 2. Does a unit still declare it?
# shellcheck disable=SC2016 # jq program, not shell
declaring=$(find "$REPO_ROOT" -name unit.json -not -path '*/node_modules/*' -not -path '*/.git/*' -print0 2>/dev/null \
  | xargs -0 -r jq -r --arg sub "$SUB" --arg rg "$RG" \
      'select((.subscriptionId // "" | ascii_downcase) == ($sub | ascii_downcase) and ((.resourceGroup // "") | ascii_downcase) == ($rg | ascii_downcase)) | input_filename' 2>/dev/null \
  | sed "s#^$REPO_ROOT/##" || true)
if [[ -n "$declaring" ]]; then
  while IFS= read -r f; do refusals+=("A unit still declares this resource group: $f. Remove the unit in a reviewed PR first."); done <<<"$declaring"
fi

# --- 3. Azure-owned?
[[ -n "$managed_by" ]] && refusals+=("The resource group is managed by $managed_by. Azure removes it with its owner.")

# --- 4. Stage.
if [[ "$(tr '[:upper:]' '[:lower:]' <<<"$env_tag")" == "prod" && "$STAGE" != "prod" ]]; then
  refusals+=("The resource group is tagged Environment=prod. Run with stage prod, which needs the prod approval.")
fi

# --- 5. Locks (on the group and on anything in it).
locks=$("$AZ" lock list --subscription "$SUB" --resource-group "$RG" -o json 2>/dev/null || echo '[]')
lock_count=$(jq 'length' <<<"$locks")
if (( lock_count > 0 )); then
  while IFS= read -r l; do refusals+=("Lock $l. A person removes locks on purpose; this path never does."); done \
    < <(jq -r '.[] | "\(.name) (\(.level))"' <<<"$locks")
fi

# --- 6. Inventory.
resources=$("$AZ" resource list --subscription "$SUB" --resource-group "$RG" -o json 2>/dev/null || echo '[]')
inventory=$(jq -c 'map({name, type}) | sort_by(.type, .name)' <<<"$resources")
by_type=$(jq -c 'group_by(.type) | map({type: .[0].type, count: length})' <<<"$resources")
vaults=$(jq -c '[.[] | select(.type | ascii_downcase == "microsoft.keyvault/vaults") | .name]' <<<"$resources")
cognitive=$(jq -c '[.[] | select(.type | ascii_downcase == "microsoft.cognitiveservices/accounts") | .name]' <<<"$resources")
afterwards=$(jq -n --argjson v "$vaults" --argjson c "$cognitive" '
  [ ($v[] | "Key Vault \(.) stays soft-deleted with purge protection: its name is reserved until Azure purges it (up to 90 days). This path never purges."),
    ($c[] | "Cognitive Services account \(.) stays soft-deleted for 48 hours, reserving its name.") ]')
# Groups Azure created for something in this group (Container Apps
# infrastructure, restore points): removed by Azure with their owner.
owned=$("$AZ" group list --subscription "$SUB" -o json 2>/dev/null \
  | jq -c --arg rg "/resourcegroups/$(tr '[:upper:]' '[:lower:]' <<<"$RG")/" \
      '[.[] | select((.managedBy // "" | ascii_downcase) | contains($rg)) | .name]' || echo '[]')

details=$(jq -n --argjson tags "$tags" --argjson inventory "$inventory" --argjson byType "$by_type" \
  --argjson afterwards "$afterwards" --argjson owned "$owned" --argjson locks "$lock_count" \
  '{tags: $tags, resourceCount: ($inventory | length), byType: $byType, resources: $inventory,
    keptByAzure: $afterwards, azureOwnedGroups: $owned, lockCount: $locks,
    deploymentRecords: "Unit stacks and their deployment history are resource-group scoped and go with the group."}')

if (( ${#refusals[@]} > 0 )); then
  report "REFUSED" "$details"
  exit 3
fi

if [[ "$MODE" == "plan" ]]; then
  report "PLAN" "$details"
  exit 0
fi

# --- destroy
if [[ "$CONFIRM" != "destroy-$RG" ]]; then
  refusals+=("Confirmation must be exactly destroy-$RG.")
  report "REFUSED" "$details"
  exit 3
fi

if ! "$AZ" tag update --resource-id "/subscriptions/$SUB/resourceGroups/$RG" --operation Merge \
     --tags PikeState=Deleting -o none 2>/dev/null; then
  report "FAILED" "$(jq -c '. + {note: "Could not tag the resource group PikeState=Deleting; nothing was deleted."}' <<<"$details")"
  exit 1
fi

errfile=$(mktemp)
if ! "$AZ" group delete --subscription "$SUB" --name "$RG" --yes 2>"$errfile"; then
  err=$(tail -c 600 "$errfile" 2>/dev/null || true)
  report "FAILED" "$(jq -c --arg e "$err" '. + {note: "az group delete failed; the group may be partly deleted. Re-run plan to see what is left.", error: $e}' <<<"$details")"
  exit 1
fi

# What Azure kept.
deleted_vaults=$("$AZ" keyvault list-deleted --subscription "$SUB" -o json 2>/dev/null \
  | jq -c --argjson v "$vaults" '[.[] | select(.name as $n | $v | index($n)) | {name, scheduledPurgeDate: .properties.scheduledPurgeDate}]' || echo '[]')
left_owned=$("$AZ" group list --subscription "$SUB" -o json 2>/dev/null \
  | jq -c --argjson o "$owned" '[.[] | select(.name as $n | $o | index($n)) | .name]' || echo '[]')
after=$(jq -c --argjson dv "$deleted_vaults" --argjson lo "$left_owned" \
  '. + {softDeletedVaults: $dv, leftoverAzureOwnedGroups: $lo}' <<<"$details")
if [[ "$(jq 'length' <<<"$left_owned")" -gt 0 ]]; then
  report "CLEAN-UP NEEDED" "$after"
else
  report "DESTROYED" "$after"
fi

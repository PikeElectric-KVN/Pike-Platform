#!/usr/bin/env bash
# pike-platform :: ci/inventory/snapshot.sh
#
# ADR-0007 Phase 4a: a read-only snapshot of what exists in the tenant,
# taken from Azure Resource Graph. It's what adoption (codifying existing
# subscriptions into deployment units) and the AI Development Factory work
# from, so they never infer tenant state (CLAUDE.md: "treat it as unknown
# until docs/ is updated") and the factory never needs Azure access itself.
#
# Deliberately minimal (data minimization; a map of the tenant is sensitive):
#   exported:     ids, names, types, locations, resource group, subscription,
#                 kind, sku, tags, management-group parent/ancestry, state
#   NOT exported: resource `properties` (hostnames, IPs, connection details),
#                 role assignments (principal names are personal data),
#                 anything from Key Vault or other data planes
# Widening that list is a reviewed change to this file, not a flag.
#
# Output (deterministic: sorted by id, stable key order, so snapshots diff
# cleanly and a diff between two snapshots IS the drift):
#   <out>/management-groups.json
#   <out>/subscriptions.json
#   <out>/resource-groups.json
#   <out>/resources/<subscriptionId>.json
#   <out>/summary.json   (counts, plus generatedAt, the only non-deterministic field)
#
# Fails, and writes nothing to <out>, on any query error: a partial
# inventory would look complete and be wrong.
#
# Usage: snapshot.sh --out <dir> [--management-group <id>]
#   --management-group   limit to one management group's subtree (default:
#                        everything the caller can read)
# Env:
#   INVENTORY_AZ          az binary (default: az). Tests use a stub.
#   INVENTORY_PAGE_SIZE   rows per Resource Graph page (default 1000, the max)
#   INVENTORY_MAX_PAGES   safety stop per query (default 5000)
# Exit: 0 ok, 1 usage or query error.

set -euo pipefail

AZ="${INVENTORY_AZ:-az}"
PAGE_SIZE="${INVENTORY_PAGE_SIZE:-1000}"
MAX_PAGES="${INVENTORY_MAX_PAGES:-5000}"
OUT=""
MG=""

while [ $# -gt 0 ]; do
  case "$1" in
    --out) OUT="${2:-}"; shift 2 ;;
    --management-group) MG="${2:-}"; shift 2 ;;
    *) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
  esac
done
[ -n "$OUT" ] || { echo "::error::Usage: snapshot.sh --out <dir> [--management-group <id>]" >&2; exit 1; }

WORK="$(mktemp -d)"
# Fail closed (found 2026-09-27): under bash 3.2, the default on macOS, a
# fatal error such as an unbound variable in a script with an EXIT trap
# exits 0, so a crash looks like success. COMPLETED is set only at the
# very end; exiting without it is always a failure.
COMPLETED=""
# shellcheck disable=SC2329  # invoked by the EXIT trap
on_exit() {
  local rc=$?
  rm -rf "$WORK"
  if [ -z "$COMPLETED" ] && [ "$rc" -eq 0 ]; then
    echo "::error::snapshot aborted before finishing; treating as a failure" >&2
    rc=1
  fi
  exit "$rc"
}
trap on_exit EXIT

# Management groups live ABOVE subscriptions, so Resource Graph's default
# (subscription) scope never returns them (found 2026-09-27 on the first live
# run: 0 rows, versus 21 at tenant-root scope). That query always runs at
# management-group scope: the given --management-group, else the tenant root,
# whose ID is the tenant ID.
if [ -n "$MG" ]; then
  MG_SCOPE="$MG"
else
  if ! MG_SCOPE="$("$AZ" account show --query tenantId --output tsv 2>/dev/null)" || [ -z "$MG_SCOPE" ]; then
    echo "::error::couldn't read the tenant ID (az account show) to scope the management-group query" >&2
    exit 1
  fi
fi

# query <name> <kql> [<management-group scope>]: every page into
# $WORK/<name>.json as one array.
query() {
  local name="$1" kql="$2" scope_mg="${3:-$MG}" token="" page=0
  local scope_args=()
  [ -n "$scope_mg" ] && scope_args=(--management-groups "$scope_mg")
  echo "[]" > "$WORK/$name.json"
  while :; do
    page=$((page + 1))
    if [ "$page" -gt "$MAX_PAGES" ]; then
      echo "::error::$name: more than $MAX_PAGES pages; refusing to continue (raise INVENTORY_MAX_PAGES if this is real)" >&2
      exit 1
    fi
    local args=(graph query --graph-query "$kql" --first "$PAGE_SIZE" --output json)
    [ -n "$token" ] && args+=(--skip-token "$token")
    if ! "$AZ" "${args[@]}" ${scope_args[@]+"${scope_args[@]}"} > "$WORK/page.json" 2> "$WORK/err"; then
      echo "::error::$name: Resource Graph query failed: $(tr '\n' ' ' < "$WORK/err")" >&2
      exit 1
    fi
    if ! jq -e '.data | type == "array"' "$WORK/page.json" >/dev/null 2>&1; then
      echo "::error::$name: unexpected Resource Graph response (no .data array)" >&2
      exit 1
    fi
    jq -s '.[0] + .[1].data' "$WORK/$name.json" "$WORK/page.json" > "$WORK/acc.json" && mv "$WORK/acc.json" "$WORK/$name.json"
    token="$(jq -r '.skip_token // .skipToken // empty' "$WORK/page.json")"
    [ -z "$token" ] && break
  done
  echo "inventory: $name: $(jq length "$WORK/$name.json") rows ($page page(s))" >&2
}

# `order by id` keeps paging stable. `project` is the export allowlist.
query management-groups "resourcecontainers
| where type =~ 'microsoft.management/managementgroups'
| project id, name, displayName = tostring(properties.displayName), parent = tostring(properties.details.parent.name)
| order by id asc" "$MG_SCOPE"

query subscriptions "resourcecontainers
| where type =~ 'microsoft.resources/subscriptions'
| project id, subscriptionId, name, state = tostring(properties.state), managementGroupAncestors = properties.managementGroupAncestorsChain, tags
| order by id asc"

query resource-groups "resourcecontainers
| where type =~ 'microsoft.resources/subscriptions/resourcegroups'
| project id, name, subscriptionId, location, tags, managedBy
| order by id asc"

query resources "resources
| project id, name, type, location, resourceGroup, subscriptionId, kind, sku, tags, managedBy
| order by id asc"

# Normalize: sort rows by id (case-insensitively; ARM ids aren't
# case-stable), sort keys, and turn null tags into {} so "no tags" reads
# the same everywhere. managementGroupAncestors is reduced to the MG names.
normalize() {
  jq -S '
    map(
      (if has("tags") then .tags = (.tags // {}) else . end)
      | (if has("managementGroupAncestors") then
           .managementGroupAncestors = [ (.managementGroupAncestors // [])[] | .name ]
         else . end)
    )
    | sort_by(.id | ascii_downcase)
  ' "$1"
}

STAGE="$WORK/out"
mkdir -p "$STAGE/resources"
normalize "$WORK/management-groups.json" > "$STAGE/management-groups.json"
normalize "$WORK/subscriptions.json" > "$STAGE/subscriptions.json"
normalize "$WORK/resource-groups.json" > "$STAGE/resource-groups.json"
normalize "$WORK/resources.json" > "$WORK/resources.norm.json"
for sub in $(jq -r '[.[].subscriptionId] | unique | .[]' "$WORK/resources.norm.json"); do
  jq -S --arg s "$sub" '[ .[] | select(.subscriptionId == $s) ]' "$WORK/resources.norm.json" > "$STAGE/resources/$sub.json"
done

jq -n -S \
  --arg generatedAt "${INVENTORY_NOW:-$(date -u +%Y-%m-%dT%H:%M:%SZ)}" \
  --arg mg "$MG" \
  --slurpfile mgs "$STAGE/management-groups.json" \
  --slurpfile subs "$STAGE/subscriptions.json" \
  --slurpfile rgs "$STAGE/resource-groups.json" \
  --slurpfile res "$WORK/resources.norm.json" '
  {
    generatedAt: $generatedAt,
    scope: (if $mg == "" then "all readable" else "management group \($mg)" end),
    counts: {
      managementGroups: ($mgs[0] | length),
      subscriptions: ($subs[0] | length),
      resourceGroups: ($rgs[0] | length),
      untaggedResourceGroups: ([ $rgs[0][] | select((.tags // {}) == {}) ] | length),
      resources: ($res[0] | length)
    }
  }' > "$STAGE/summary.json"

# Only now touch <out>: a failure above leaves any previous snapshot intact.
mkdir -p "$OUT"
rm -rf "$OUT/resources"
cp -R "$STAGE/." "$OUT/"
jq -c .counts "$OUT/summary.json" >&2
COMPLETED=1

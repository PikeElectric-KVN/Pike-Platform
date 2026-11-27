#!/usr/bin/env bash
# pike-platform :: ci/units/scaffold-adoption.sh
#
# ADR-0007 Phase 4: scaffolds DRAFT deployment units for an EXISTING
# subscription, in mode: adoption. The drafts are a starting point. The
# what-if gate then requires zero diff against live before they can merge,
# so adopting never changes anything (ADR-0006). Existing subscriptions are
# codified as they are, never restructured, and tags are reproduced exactly
# as they are live (ADR-0007 §8, the brownfield tagging exception).
#
# Two commands:
#
#   subscription   From an inventory snapshot (ci/inventory/snapshot.sh):
#                  subscription-vending/subscriptions/<slug>/ declaring the
#                  subscription's resource groups (name, location, tags as-is)
#                  and its subscription-level tags. RGs with managedBy set
#                  (AKS MC_*, Databricks and similar) are SKIPPED and
#                  reported: Azure manages them, and codifying them would
#                  fight their owner.
#
#   resource-group From an export of one RG (`az group export`, ARM JSON or
#                  Bicep): workloads/<domain>/<stage>/<rg>/ with the export
#                  as a draft main.bicep (decompiled if JSON), dependsOn the
#                  subscription unit.
#
# Never overwrites an existing unit folder: that's codified work.
# Needs no Azure access (the AI factory can run it from committed or
# downloaded inputs). Producing an export does need access, and
# `az group export` requires the exportTemplate action, which Reader doesn't
# include; see ci/units/README.md.
#
# Usage:
#   scaffold-adoption.sh subscription --inventory <dir> --subscription-id <id>
#       --domain <slug> --stage <nonprod|prod> [--root <repo>]
#   scaffold-adoption.sh resource-group --export <file.json|file.bicep>
#       --subscription-id <id> --resource-group <name>
#       --domain <slug> --stage <nonprod|prod> [--root <repo>]
# Stdout: JSON report of what was written and skipped. Exit: 0 ok, 1 error.

set -euo pipefail

CMD="${1:-}"; [ $# -gt 0 ] && shift
INVENTORY=""; EXPORT=""; SUB=""; RG=""; DOMAIN=""; STAGE=""; LOCATION=""
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

while [ $# -gt 0 ]; do
  case "$1" in
    --inventory) INVENTORY="${2:-}"; shift 2 ;;
    --export) EXPORT="${2:-}"; shift 2 ;;
    --subscription-id) SUB="${2:-}"; shift 2 ;;
    --resource-group) RG="${2:-}"; shift 2 ;;
    --domain) DOMAIN="${2:-}"; shift 2 ;;
    --stage) STAGE="${2:-}"; shift 2 ;;
    --location) LOCATION="${2:-}"; shift 2 ;;
    --root) ROOT="${2:-}"; shift 2 ;;
    *) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
  esac
done

die() { echo "::error::$1" >&2; exit 1; }

echo "$DOMAIN" | grep -qE '^[a-z0-9][a-z0-9-]*[a-z0-9]$' || die "--domain must be a lowercase slug (e.g. field-services)"
case "$STAGE" in nonprod|prod) ;; *) die "--stage must be nonprod or prod" ;; esac
echo "$SUB" | grep -qE '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' || die "--subscription-id must be a subscription GUID"

# Unit names must match unit.schema.json: lowercase, [a-z0-9-], 3-80 chars.
unit_name() {
  local n
  n="$(echo "$1" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9-]+/-/g; s/-+/-/g; s/^-//; s/-$//')"
  echo "${n:0:80}" | sed -E 's/-$//'
}

SUB_UNIT_NAME="$(unit_name "${DOMAIN}-${STAGE}-subscription")"
TODAY="$(date -u +%Y-%m-%d)"

refuse_existing() {
  [ -e "$1" ] && die "$1 already exists; the scaffolder never overwrites a unit. Remove it deliberately first if you really mean to re-scaffold."
  return 0
}

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

case "$CMD" in
  subscription)
    [ -n "$INVENTORY" ] && [ -f "$INVENTORY/subscriptions.json" ] && [ -f "$INVENTORY/resource-groups.json" ] \
      || die "--inventory must be a snapshot directory (ci/inventory/snapshot.sh output)"
    SUBJSON="$(jq --arg s "$SUB" '[ .[] | select(.subscriptionId == $s) ][0] // empty' "$INVENTORY/subscriptions.json")"
    [ -n "$SUBJSON" ] || die "subscription $SUB is not in the inventory"
    RGS="$(jq -S --arg s "$SUB" '[ .[] | select(.subscriptionId == $s) ]' "$INVENTORY/resource-groups.json")"
    ADOPTABLE="$(echo "$RGS" | jq '[ .[] | select((.managedBy // "") == "") ] | length')"
    # A subscription with no resource groups is still worth recording: it
    # exists, sits under a management group, and may carry tags. Its unit
    # just has nothing but those tags.
    if [ "$ADOPTABLE" -eq 0 ] && [ -z "$LOCATION" ]; then
      die "$SUB has no adoptable resource groups, so the deployment location can't be derived; pass --location (it only sets where deployment metadata is stored)"
    fi
    if [ -z "$LOCATION" ]; then
      # The unit's own deployments need a location; use the most common RG
      # location (deterministic tie-break by name).
      LOCATION="$(echo "$RGS" | jq -r '[ .[] | select((.managedBy // "") == "") | .location ] | group_by(.) | map({l: .[0], n: length}) | sort_by(-.n, .l) | .[0].l')"
    fi

    DIR="$ROOT/subscription-vending/subscriptions/${DOMAIN}-${STAGE}"
    refuse_existing "$DIR"
    mkdir -p "$DIR"

    jq -n -S --arg name "$SUB_UNIT_NAME" --arg sub "$SUB" --arg loc "$LOCATION" --arg stage "$STAGE" '{
      "$schema": "../../../ci/units/unit.schema.json",
      name: $name, scope: "subscription", subscriptionId: $sub, location: $loc,
      mode: "adoption", stage: $stage,
      stack: {actionOnUnmanage: "detachAll", denySettingsMode: "none"}
    }' > "$DIR/unit.json"

    {
      echo "// subscription-vending/subscriptions/${DOMAIN}-${STAGE}/main.bicep"
      echo "// DRAFT scaffolded $TODAY by ci/units/scaffold-adoption.sh from an inventory"
      echo "// snapshot, for subscription '$(echo "$SUBJSON" | jq -r .name)' ($SUB), in mode: adoption."
      echo "// It declares what exists today, exactly as it is (ADR-0007: codified as-is,"
      echo "// tags reproduced live per §8). Iterate until the what-if gate shows zero diff."
      echo "//"
      [ "$ADOPTABLE" -eq 0 ] && { echo "//"; echo "// This subscription has no resource groups. The unit records that it"; echo "// exists and is known, and carries its subscription tags if any."; }
      echo "// Not in the inventory, so not here yet: budgets, activity-log diagnostic"
      echo "// settings, subscription-scope role assignments and policy assignments. Add"
      echo "// what exists before switching this unit to mode: managed."
      echo "targetScope = 'subscription'"
      echo
      echo "$SUBJSON" | jq -r --arg what subscription-tags -f "$HERE/lib/scaffold-bicep.jq"
      echo
      echo "$RGS" | jq '[ .[] | select((.managedBy // "") == "") ]' | jq -r --arg what resource-groups -f "$HERE/lib/scaffold-bicep.jq"
    } > "$DIR/main.bicep"
    printf "using './main.bicep'\n" > "$DIR/main.bicepparam"

    jq -n --arg dir "${DIR#"$ROOT"/}" --arg name "$SUB_UNIT_NAME" --argjson rgs "$RGS" '{
      written: [$dir],
      unit: $name,
      resourceGroups: [ $rgs[] | select((.managedBy // "") == "") | .name ],
      skipped: [ $rgs[] | select((.managedBy // "") != "") | {name, reason: "managed by \(.managedBy)"} ]
    }'
    ;;

  resource-group)
    [ -n "$EXPORT" ] && [ -f "$EXPORT" ] || die "--export must be an az group export file (.json or .bicep)"
    [ -n "$RG" ] || die "--resource-group is required"
    DIR="$ROOT/workloads/${DOMAIN}/${STAGE}/${RG}"
    refuse_existing "$DIR"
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
        echo "::error::scaffold-adoption aborted before finishing; treating as a failure" >&2
        rc=1
      fi
      exit "$rc"
    }
    trap on_exit EXIT

    case "$EXPORT" in
      *.json)
        jq -e '.resources | type == "array"' "$EXPORT" >/dev/null 2>&1 || die "$EXPORT is not an ARM template (no resources array)"
        # Curate before decompiling: drop platform defaults, Azure-managed
        # state and secrets (lib/export-curation.jq), and report what was
        # dropped.
        jq -f "$HERE/lib/export-curation.jq" "$EXPORT" > "$WORK/curated.json" || die "export curation failed"
        jq '.template' "$WORK/curated.json" > "$WORK/export.json"
        jq '.dropped' "$WORK/curated.json" > "$WORK/dropped.json"
        jq '.stripped' "$WORK/curated.json" > "$WORK/stripped.json"
        # az bicep decompile fails intermittently under repeated invocation
        # (seen 2026-09-28: several resource groups failed, then succeeded
        # unchanged on retry, and it made the test suite flaky). Retry before
        # treating it as a real failure, so a transient fault isn't reported
        # as a broken export.
        decompiled=""
        for attempt in 1 2 3; do
          if az bicep decompile --file "$WORK/export.json" --force >/dev/null 2>"$WORK/decompile.err"; then
            decompiled=1
            break
          fi
          [ "$attempt" -lt 3 ] && sleep 2
        done
        [ -n "$decompiled" ] || die "az bicep decompile failed after 3 attempts: $(tr '\n' ' ' < "$WORK/decompile.err")"
        BODY="$WORK/export.bicep"
        ;;
      *.bicep)
        # Bicep exports can't be curated reliably; prefer ARM JSON exports.
        echo "scaffold-adoption: warning: Bicep export is not curated (defaults, Azure-managed state and secrets are kept); use an ARM JSON export (az group export without --export-format)" >&2
        BODY="$EXPORT"
        ;;
      *) die "--export must end in .json (ARM) or .bicep" ;;
    esac

    mkdir -p "$DIR"
    {
      echo "// workloads/${DOMAIN}/${STAGE}/${RG}/main.bicep"
      echo "// DRAFT scaffolded $TODAY by ci/units/scaffold-adoption.sh from an export of"
      echo "// resource group '$RG' ($SUB), in mode: adoption. Exports are a starting"
      echo "// point, not the finished code: expect what-if noise and unsupported types."
      echo "// Iterate until the what-if gate shows zero diff, then refactor onto repo"
      echo "// modules in managed mode. Tags stay exactly as live (ADR-0007 §8)."
      if [ -s "$WORK/stripped.json" ] && [ "$(jq length "$WORK/stripped.json")" -gt 0 ]; then
        echo "//"
        echo "// Read-only back-references stripped ($(jq length "$WORK/stripped.json")); Azure computes"
        echo "// them and they can't be set. See ci/units/lib/export-curation.jq:"
        jq -r 'group_by(.type + .path) | .[] | "//   \(length)  \(.[0].type) \(.[0].path)"' "$WORK/stripped.json"
      fi
      if [ -s "$WORK/dropped.json" ]; then
        echo "//"
        echo "// Curated out of the export ($(jq length "$WORK/dropped.json") resources; not configuration,"
        echo "// or must not be in code). See ci/units/lib/export-curation.jq:"
        jq -r 'group_by(.rule) | .[] | "//   \(length)  \(.[0].rule)"' "$WORK/dropped.json"
      fi
      echo
      cat "$BODY"
    } > "$DIR/main.bicep"
    printf "using './main.bicep'\n" > "$DIR/main.bicepparam"

    jq -n -S --arg name "$(unit_name "${DOMAIN}-${STAGE}-${RG}")" --arg sub "$SUB" --arg rg "$RG" \
             --arg stage "$STAGE" --arg dep "$SUB_UNIT_NAME" '{
      "$schema": "../../../../ci/units/unit.schema.json",
      name: $name, scope: "resourceGroup", subscriptionId: $sub, resourceGroup: $rg,
      mode: "adoption", stage: $stage,
      stack: {actionOnUnmanage: "detachAll", denySettingsMode: "none"},
      dependsOn: [$dep]
    }' > "$DIR/unit.json"

    [ -s "$WORK/dropped.json" ] || echo '[]' > "$WORK/dropped.json"
    [ -s "$WORK/stripped.json" ] || echo '[]' > "$WORK/stripped.json"
    # Large resource groups can drop thousands of entries (e.g. WAD
    # diagnostics tables); passing that through --argjson on the command
    # line can exceed the OS argument-list limit ("Argument list too long"),
    # so feed dropped/stripped in as --slurpfile inputs instead. Found
    # 2026-10-06 on Pike-Perimeter (Microsoft Azure Enterprise adoption,
    # 1132 dropped wad-diagnostics-table entries): this step failed after
    # the unit's files were already written correctly, which made a
    # successful scaffold look like a failure.
    jq -n --arg dir "${DIR#"$ROOT"/}" --arg name "$(jq -r .name "$DIR/unit.json")" --slurpfile droppedf "$WORK/dropped.json" --slurpfile strippedf "$WORK/stripped.json" \
      '($droppedf[0]) as $dropped | ($strippedf[0]) as $stripped |
       {written: [$dir], unit: $name, skipped: [], curated: {dropped: ($dropped | length), byRule: ($dropped | group_by(.rule | split(":")[0]) | map({key: (.[0].rule | split(":")[0]), value: length}) | from_entries), strippedBackrefs: ($stripped | length)}}'
    ;;

  *)
    die "Usage: scaffold-adoption.sh <subscription|resource-group> [options] (see header)"
    ;;
esac
COMPLETED=1

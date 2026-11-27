#!/usr/bin/env bash
# pike-platform :: ci/what-if-gate/evaluate-what-if.sh
#
# Turns `az deployment ... what-if --no-pretty-print` JSON into a pass/block
# verdict. Before this gate existed, iac-ci's what-if job only printed the
# plan: nothing stopped a PR whose deploy would delete a resource or silently
# reset a property. Bicep has no state file and no `ignore_changes`, so every
# deploy is a full PUT of each declared resource. A property that is set on
# the live resource but missing from the template gets removed. What-if is
# the only place that shows up before it happens, so this script is what
# makes that preview binding. See docs/adr/0006 for the reasoning.
#
# Rules (the name is also the override label suffix, `what-if:allow-<rule>`):
#   what-if-error     what-if itself failed or returned an error. The change
#                     can't be verified. No override.
#   resource-delete   a resource would be deleted.
#   property-removal  a property present on the live resource would be
#                     removed. This includes array elements such as a subnet,
#                     NSG rule or app setting. It's the classic brownfield
#                     reset.
#   adoption-creates-resource
#                     (adoption mode only) the template declares a resource
#                     that is not there. Adoption asserts the code describes
#                     what is already running, so a Create disproves it.
#   adoption-drift    (adoption mode only) any property change at all. A
#                     newly codified resource must show zero diff against
#                     live before the pipeline may own it. That's our
#                     equivalent of `terraform import` followed by a clean
#                     plan.
#   unverifiable      what-if couldn't compute the diff: changeType Deploy or
#                     Unsupported, or a property whose new value is still an
#                     unresolved ARM expression ("[reference(...)]"), which
#                     what-if can't evaluate before the deploy runs. Blocks in
#                     adoption mode, warns in managed mode.
#   service-managed-record
#                     (adoption mode only, warns, never blocks) a private DNS
#                     A record whose ONLY change is its IP, and which
#                     dns-record-owners.sh verified live is kept up to date by
#                     Azure (a VNet-integrated Postgres server's record, with
#                     the new IP inside the server's subnet). Records it didn't
#                     verify, or with any other change, stay adoption-drift.
#
# Deltas with propertyChangeType NoEffect (read-only properties the RP
# ignores) are always dropped. Known what-if false positives can be listed in
# a noise file. Every entry must carry a reason, because suppressing a real
# diff is exactly the failure this gate exists to prevent. An entry with an
# `after` key matches only when the template's value is exactly that value,
# so a default the RP doesn't echo back can be dropped without also hiding a
# real change to the same property.
#
# Usage:
#   evaluate-what-if.sh --input <what-if.json> --target <name>
#       [--mode managed|adoption] [--allow rule1,rule2]
#       [--noise <noise.json>] [--owned-records <owners.json>]
#       [--markdown <out.md>]
#
# Stdout: JSON verdict. Exit: 0 pass, 2 blocked, 1 usage/input error.

set -euo pipefail

INPUT_FILE=""
TARGET=""
MODE="managed"
ALLOW=""
NOISE_FILE=""
MARKDOWN_FILE=""
OWNED_FILE=""

usage() {
  echo "Usage: evaluate-what-if.sh --input <file> --target <name> [--mode managed|adoption] [--allow rules] [--noise <file>] [--owned-records <file>] [--markdown <file>]" >&2
  exit 1
}

while [ $# -gt 0 ]; do
  case "$1" in
    --input) INPUT_FILE="${2:-}"; shift 2 ;;
    --target) TARGET="${2:-}"; shift 2 ;;
    --mode) MODE="${2:-}"; shift 2 ;;
    --allow) ALLOW="${2:-}"; shift 2 ;;
    --noise) NOISE_FILE="${2:-}"; shift 2 ;;
    --owned-records) OWNED_FILE="${2:-}"; shift 2 ;;
    --markdown) MARKDOWN_FILE="${2:-}"; shift 2 ;;
    *) echo "::error::Unknown argument: $1" >&2; usage ;;
  esac
done

[ -n "$INPUT_FILE" ] && [ -n "$TARGET" ] || usage

case "$MODE" in
  managed|adoption) ;;
  *) echo "::error::--mode must be 'managed' or 'adoption', got '${MODE}'" >&2; exit 1 ;;
esac

if [ ! -f "$INPUT_FILE" ]; then
  echo "::error::No such file: ${INPUT_FILE}" >&2
  exit 1
fi
if ! jq -e . "$INPUT_FILE" >/dev/null 2>&1; then
  echo "::error::Not valid JSON: ${INPUT_FILE}" >&2
  exit 1
fi

NOISE='[]'
if [ -n "$NOISE_FILE" ]; then
  if [ ! -f "$NOISE_FILE" ] || ! jq -e . "$NOISE_FILE" >/dev/null 2>&1; then
    echo "::error::Noise file missing or not valid JSON: ${NOISE_FILE}" >&2
    exit 1
  fi
  if ! jq -e '(.entries // []) | all(.resourceType and .pathPattern and ((.reason // "") | length > 0))' "$NOISE_FILE" >/dev/null; then
    echo "::error::Every noise entry needs resourceType, pathPattern and a non-empty reason: ${NOISE_FILE}" >&2
    exit 1
  fi
  NOISE=$(jq -c '.entries // []' "$NOISE_FILE")
fi

OWNED='[]'
if [ -n "$OWNED_FILE" ]; then
  if [ ! -f "$OWNED_FILE" ] || ! jq -e 'type == "array" and all(.[]; .resourceId and .owner)' "$OWNED_FILE" >/dev/null 2>&1; then
    echo "::error::Owned-records file missing or not an array of {resourceId, owner}: ${OWNED_FILE}" >&2
    exit 1
  fi
  OWNED=$(jq -c '.' "$OWNED_FILE")
fi

ALLOW_JSON=$(jq -cn --arg a "$ALLOW" '$a | split(",") | map(gsub("^\\s+|\\s+$"; "")) | map(select(length > 0))')

VERDICT=$(jq \
  --arg target "$TARGET" \
  --arg mode "$MODE" \
  --argjson allow "$ALLOW_JSON" \
  --argjson noise "$NOISE" \
  --argjson owned "$OWNED" '
  def rtype:
    if test("/providers/") then
      (split("/providers/") | last | split("/")) as $s
      | ([$s[0]] + [range(1; $s | length; 2) as $i | $s[$i]]) | join("/")
    elif test("/resourceGroups/[^/]+$"; "i") then "Microsoft.Resources/resourceGroups"
    else "unknown" end;

  # what-if nests object/array changes under .children with relative paths;
  # flatten to leaf changes with full dotted paths (array index = segment).
  def leaves($prefix):
    .[]? as $d
    | (if $prefix == "" then ($d.path | tostring) else $prefix + "." + ($d.path | tostring) end) as $p
    | if (($d.children // []) | length) > 0
      then ($d.children | leaves($p))
      else {path: $p, type: $d.propertyChangeType, before: $d.before, after: $d.after}
      end;

  # resourceType "*" matches any type, for patterns that genuinely are
  # cross-cutting - e.g. what-if expanding a resource id and reporting its
  # .resourceGroup as a new property, which showed up on six unrelated types
  # before this existed. Anything narrower stays an exact type match.
  def is_noise($t; $d):
    any($noise[] as $n
        | (($n.resourceType == "*") or (($n.resourceType | ascii_downcase) == ($t | ascii_downcase)))
          and ($d.path | test($n.pathPattern))
          and (($n | has("after") | not) or ($n.after == $d.after))
          and (($n | has("before") | not) or ($n.before == $d.before)); .);

  # A new value that is still an ARM expression: what-if could not evaluate
  # it (typically reference() to a principalId or workspace customerId), so
  # it shows the expression text against the live value. That is "cannot
  # tell", not a change. "[[" is the ARM escape for a literal "[".
  def unresolved:
    .type != "Delete" and (.after | type == "string")
    and (.after | startswith("[")) and (.after | startswith("[[") | not) and (.after | endswith("]"));

  . as $r
  | [ $r.changes[]? | . as $c | ($c.resourceId | rtype) as $t
      | {
          resourceId: $c.resourceId,
          resourceType: $t,
          changeType: $c.changeType,
          unsupportedReason: $c.unsupportedReason,
          leaves: (if $c.changeType == "Modify"
                   then [ $c.delta | leaves("") | select(.type != "NoEffect") | . as $d | select(is_noise($t; $d) | not) ]
                   else [] end)
        }
      | .deltas = [ .leaves[] | select(unresolved | not) ]
      | .unresolved = [ .leaves[] | select(unresolved) | .path ]
      | del(.leaves)
    ] as $changes

  | ( if $r.error != null or (($r.status // "Succeeded") != "Succeeded") then
        [{rule: "what-if-error", severity: "block", overridable: false,
          detail: ($r.error.message // ("what-if status: " + ($r.status | tostring)))}]
      else [] end
    ) as $errorFindings

  | [ $changes[] as $c
      | if $c.changeType == "Delete" then
          {rule: "resource-delete", resourceId: $c.resourceId}
        elif $c.changeType == "Modify" then
          ( $c.deltas[] | select(.type == "Delete")
            | {rule: "property-removal", resourceId: $c.resourceId, path: .path} ),
          ( if $mode == "adoption" then
              [ $c.deltas[] | select(.type != "Delete") | .path ] as $paths
              | ([ $owned[] | select((.resourceId | ascii_downcase) == ($c.resourceId | ascii_downcase)) ] | first) as $own
              | if ($paths | length) == 0 then empty
                elif $own != null
                     and ($c.resourceType | ascii_downcase) == "microsoft.network/privatednszones/a"
                     and ([ $c.deltas[] | select(.type == "Delete") ] | length) == 0
                     and all($paths[]; test("^properties\\.aRecords\\.[0-9]+\\.ipv4Address$"))
                then {rule: "service-managed-record", resourceId: $c.resourceId, paths: $paths,
                      detail: ("IP set by Azure for " + ($own.owner | split("/") | last) + "; live " + (($own.ips // []) | join(", "))),
                      baseSeverity: "warn"}
                else {rule: "adoption-drift", resourceId: $c.resourceId, paths: $paths} end
            else empty end ),
          ( if ($c.unresolved | length) > 0 then
              {rule: "unverifiable", resourceId: $c.resourceId, paths: $c.unresolved,
               detail: "new value is an ARM expression what-if could not evaluate before deploy",
               baseSeverity: (if $mode == "adoption" then "block" else "warn" end)}
            else empty end )
        elif $c.changeType == "Create" and $mode == "adoption" then
          # adoption mode asserts the code describes what is already running.
          # A Create disproves that: the template declares a resource which
          # is not there. Found 2026-09-29, when a unit scaffolded from the
          # wrong export declared another subscriptions Log Analytics
          # workspace and the gate still reported zero diff. In managed mode
          # a Create is ordinary and expected.
          {rule: "adoption-creates-resource", resourceId: $c.resourceId}
        elif $c.changeType == "Deploy" or $c.changeType == "Unsupported" then
          {rule: "unverifiable", resourceId: $c.resourceId, changeType: $c.changeType,
           detail: ($c.unsupportedReason // "what-if could not compute property-level changes"),
           baseSeverity: (if $mode == "adoption" then "block" else "warn" end)}
        else empty end
    ]
    | map(
        (.baseSeverity // "block") as $base
        | del(.baseSeverity)
        | . + {overridable: true}
        | if $base == "block" and (.rule as $rule | $allow | index($rule)) then . + {severity: "overridden"}
          else . + {severity: $base} end
      ) as $changeFindings

  | ($errorFindings + $changeFindings) as $findings
  | {
      target: $target,
      mode: $mode,
      verdict: (if any($findings[]; .severity == "block") then "block" else "pass" end),
      summary: {
        create:      ([$changes[] | select(.changeType == "Create")] | length),
        modify:      ([$changes[] | select(.changeType == "Modify" and (.deltas | length) > 0)] | length),
        noiseOnly:   ([$changes[] | select(.changeType == "Modify" and (.deltas | length) == 0 and (.unresolved | length) == 0)] | length),
        delete:      ([$changes[] | select(.changeType == "Delete")] | length),
        noChange:    ([$changes[] | select(.changeType == "NoChange")] | length),
        ignore:      ([$changes[] | select(.changeType == "Ignore")] | length),
        unverifiable:([$changes[] | select(.changeType == "Deploy" or .changeType == "Unsupported"
                                           or (.changeType == "Modify" and (.deltas | length) == 0 and (.unresolved | length) > 0))] | length)
      },
      overridesApplied: ([$findings[] | select(.severity == "overridden") | .rule] | unique),
      findings: $findings
    }
' "$INPUT_FILE")

if [ -n "$MARKDOWN_FILE" ]; then
  echo "$VERDICT" | jq -r '
    def icon: if . == "block" then "❌" elif . == "warn" then "⚠️" elif . == "overridden" then "🔓" else "ℹ️" end;
    def where: (.resourceId // "") + (if .path then " → `" + .path + "`" elif .paths then " → " + (.paths | map("`" + . + "`") | join(", ")) else "" end);
    "### What-if gate: `\(.target)` (\(.mode) mode): " + (if .verdict == "block" then "❌ BLOCKED" else "✅ PASS" end),
    "",
    "| Create | Modify | Noise-only | Delete | No change | Ignore | Unverifiable |",
    "|---|---|---|---|---|---|---|",
    "| \(.summary.create) | \(.summary.modify) | \(.summary.noiseOnly) | \(.summary.delete) | \(.summary.noChange) | \(.summary.ignore) | \(.summary.unverifiable) |",
    "",
    (if (.findings | length) == 0 then "No findings." else
      (.findings[] | "- \(.severity | icon) **\(.rule)** (\(.severity)): \(where)" + (if .detail then " (\(.detail))" else "" end))
    end),
    (if any(.findings[]; .severity == "block" and .overridable) then
      "", "To proceed intentionally, a reviewer applies the label `what-if:allow-<rule>` to the PR (see ci/what-if-gate/README.md)."
    else empty end),
    ""
  ' >> "$MARKDOWN_FILE"
fi

echo "$VERDICT"

if [ "$(echo "$VERDICT" | jq -r .verdict)" = "block" ]; then
  exit 2
fi
exit 0

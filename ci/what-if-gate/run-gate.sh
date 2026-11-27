#!/usr/bin/env bash
# pike-platform :: ci/what-if-gate/run-gate.sh
#
# Runs what-if for deployment units (ADR-0007) and evaluates each result
# with evaluate-what-if.sh. With --units, previews exactly the units in that
# file (ci/units/affected-units.sh output: what CI passes for a PR). Without
# it, previews every active unit in the repo (local runs, drift checks).
# Planned units (no subscription yet) are listed but never previewed. It's the single entry point for both CI
# (iac-ci.yml) and local runs, so "what CI checks" and "what I checked before
# opening the PR" are the same thing.
#
# A what-if call that fails outright (bad parameters, missing RG, no access)
# is a block, never a skip. A plan we couldn't produce is a plan nobody
# reviewed.
#
# One missing RG is expected: a new unit whose grant instance
# (modules/iac-deploy-workloads-nonprod-rg-grant/instances/<unit>.bicepparam)
# creates its resource group (createAppResourceGroup = true; the request
# engine renders these). When `az group exists` says that group isn't there
# yet, the unit is previewed at subscription scope together with its grant
# instance, in deploy order (onboarding-preview.sh), so the report shows the
# group, its role assignments and the unit's resources. Any other missing
# RG still blocks.
#
# Usage: run-gate.sh [--units <affected.json>] [--allow rule1,rule2]
#                    [--markdown <out.md>] [--concurrency N]
#                    [--save-raw <dir>] [--reuse-raw <dir>]
#   --allow is normally built from PR labels (what-if:allow-<rule>).
#   --concurrency is how many what-if calls are in flight at once (default 1,
#     i.e. the previous serial behaviour). A PR previews a handful of units and
#     gains nothing from concurrency; the scheduled drift run (ADR-0010)
#     previews every adoption unit and is where this earns its keep. Results
#     are always evaluated in index order, so the report does not depend on it.
#   --save-raw writes each successful what-if result to <dir>/<unit name>.json
#     (the nightly what-if-snapshot workflow).
#   --reuse-raw judges a preview-only unit (previewOnly: true, i.e. only a
#     global file touched it) from <dir>/<unit name>.json instead of calling
#     what-if. Only for PRs whose global changes are all judging files
#     (noise.json, evaluate-what-if.sh): those change the verdict, not what
#     Azure returns. A unit the PR really affects, or one with no saved
#     result, is always previewed fresh. The caller decides eligibility and
#     prunes stale results (see what-if-snapshot-reuse.sh).
#
# Whole-tenant previews (Joel, 2026-11-09): a PR that changes the gate or
# the unit tooling (global files, all under ci/) previews every unit, and
# most of those units are ones the PR doesn't change (previewOnly). Their
# live drift and what-if errors were blocking unrelated gate changes. So
# each such unit is judged twice on the same what-if output, by main's
# gate (evaluate-what-if.sh and noise.json from WHATIF_GATE_BASELINE_REF)
# and by this PR's:
#   - the verdicts differ (either way): the gate change itself alters this
#     unit's result. Blocks.
#   - they agree: its findings and errors predate this PR. Listed as
#     warnings, not blocking; the nightly what-if snapshot owns them.
# Units the PR changes are judged as always. Without --units (local runs,
# the nightly snapshot), when bicepconfig.json or any other non-ci/ global
# file changed (it can change the what-if output itself, which comparing
# gates can't see), or when main's gate can't be read, every unit is
# judged as always too.
# Env:
#   WHATIF_GATE_AZ   az binary to call (default: az). Tests point this at a stub.
#   PIKE_REPO_ROOT   repo to resolve unit paths against (default: this checkout).
#   WHATIF_GATE_BICEP az binary onboarding-preview.sh compiles with (default: az).
#   WHATIF_GATE_BASELINE_REF  main's gate, for the comparison (default: origin/main).
# Exit: 0 all targets pass, 2 any target blocked, 1 usage error.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${PIKE_REPO_ROOT:-$HERE/../..}" && pwd)"
UNITS_FILE=""
NOISE_FILE="$HERE/noise.json"
ALLOW=""
MARKDOWN_FILE=""
CONCURRENCY=1
SAVE_RAW=""
REUSE_RAW=""
AZ="${WHATIF_GATE_AZ:-az}"

while [ $# -gt 0 ]; do
  case "$1" in
    --units) UNITS_FILE="${2:-}"; shift 2 ;;
    --allow) ALLOW="${2:-}"; shift 2 ;;
    --markdown) MARKDOWN_FILE="${2:-}"; shift 2 ;;
    --concurrency) CONCURRENCY="${2:-}"; shift 2 ;;
    --save-raw) SAVE_RAW="${2:-}"; shift 2 ;;
    --reuse-raw) REUSE_RAW="${2:-}"; shift 2 ;;
    *) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
  esac
done

case "$CONCURRENCY" in
  ''|*[!0-9]*|0) echo "::error::--concurrency must be a positive integer, got '${CONCURRENCY}'" >&2; exit 1 ;;
esac
for d in "$SAVE_RAW" "$REUSE_RAW"; do
  if [ -n "$d" ] && [ ! -d "$d" ]; then
    echo "::error::not a directory: ${d}" >&2; exit 1
  fi
done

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
    echo "::error::run-gate aborted before finishing; treating as a failure" >&2
    rc=1
  fi
  exit "$rc"
}
trap on_exit EXIT

MD_ARGS=()
[ -n "$MARKDOWN_FILE" ] && MD_ARGS=(--markdown "$MARKDOWN_FILE")

if [ -z "$UNITS_FILE" ]; then
  # No list given: every unit in the repo, in the same shape affected-units
  # emits, so the rest of this script has one input format.
  UNITS_FILE="$WORK/all-units.json"
  if ! PIKE_REPO_ROOT="$REPO_ROOT" bash "$HERE/../units/validate-units.sh" --json > "$WORK/units.json"; then
    echo "::error::unit validation failed; fix the errors above first" >&2
    exit 1
  fi
  jq '{totalUnits: length, wideBlastRadius: false,
       units: [ .[] | . + {status: (.status // "active"), reasons: ["all units (no --units given)"], previewOnly: false} ]}' \
    "$WORK/units.json" > "$UNITS_FILE"
fi
if ! jq -e '.units | type == "array"' "$UNITS_FILE" >/dev/null 2>&1; then
  echo "::error::--units file missing or has no .units array: ${UNITS_FILE}" >&2
  exit 1
fi

# Main's gate, for judging unchanged units in a whole-tenant preview (see
# the header). Only for a --units file whose global files are all under
# ci/; without it BASELINE stays empty and every unit is judged as always.
BASELINE=""
BASELINE_REF="${WHATIF_GATE_BASELINE_REF:-origin/main}"
if [ "$(jq -r '.global == true and ((.globalFiles // []) | length) > 0 and all(.globalFiles[]; startswith("ci/"))
               and any(.units[]; .previewOnly == true)' "$UNITS_FILE")" = "true" ]; then
  mkdir -p "$WORK/baseline"
  if git -C "$REPO_ROOT" archive "$BASELINE_REF" ci/what-if-gate 2>/dev/null | tar -x -C "$WORK/baseline" 2>/dev/null \
     && [ -f "$WORK/baseline/ci/what-if-gate/evaluate-what-if.sh" ] && [ -f "$WORK/baseline/ci/what-if-gate/noise.json" ]; then
    BASELINE="$WORK/baseline/ci/what-if-gate"
  else
    echo "::warning::couldn't read main's gate at ${BASELINE_REF}; every unit is judged by this PR's gate alone" >&2
  fi
fi

if [ -n "$MARKDOWN_FILE" ]; then
  jq -r '
    "### Affected deployment units: \(.units | length) of \(.totalUnits)"
    + (if .wideBlastRadius then " ⚠️ **wide blast radius**: platform-leads review expected" else "" end),
    "",
    (if (.units | length) == 0 then "No deployment units affected by this change."
     else (.units[] | "- " + (if (.status // "active") == "planned" then "⏸️ " elif (.status // "active") == "disabled" then "⛔ " else "" end) + "`\(.path)` (\(.scope), \(.mode)\(if (.status // "active") == "planned" then ", planned: no subscription yet, what-if skipped" elif (.status // "active") == "disabled" then ", disabled subscription: what-if skipped" elif .staticOnly then ", lint and PSRule only: no what-if" elif .previewOnly then ", preview only" else "" end)): \(.reasons | join("; "))")
     end),
    ""
  ' "$UNITS_FILE" >> "$MARKDOWN_FILE"
fi

# Planned units have no subscription yet: nothing to preview against.
# Disabled ones are read-only, and ARM refuses even a what-if there
# (ReadOnlyDisabledSubscription, which no override label can clear).
# Static-only units (affected-units.sh: only ps-rule.yaml touched them)
# can't have a different what-if result. Both are listed in the report
# above, and lint/PSRule still check them.
ALL="$WORK/all-targets.json"
jq '[ .units[] | select(((.status // "active") | IN("planned", "disabled") | not) and (.staticOnly // false) == false)
      | {name, scope, subscriptionId, resourceGroup, location, template, parameters, mode, previewOnly: (.previewOnly // false)} ]' "$UNITS_FILE" > "$ALL"

# Fetching and evaluating are separate phases on purpose. A what-if call is
# almost entirely waiting on ARM -- measured 2026-09-29, a 12-resource unit
# and a 100-resource unit both take ~18s, because that floor is ARM's own
# latency, not template size or CLI startup (0.19s). So the calls are run
# concurrently, and the results are then evaluated strictly in index order.
# The report is byte-for-byte identical to a serial run; only the waiting
# overlaps.
#
# A rolling window, not batches: a new call starts as soon as any call
# finishes. Batches waited for the slowest call in each: measured on PR
# #259 (2026-10-29), 613 units at concurrency 8 averaged ~43s per batch
# against ~18s per call, 55 minutes in all. `wait -n` needs bash 4.3 and
# macOS ships 3.2, so the window is a token pipe: CONCURRENCY tokens, each
# call takes one before starting and puts it back when done.
COUNT=$(jq 'length' "$ALL")

fetch_one() {
  local i="$1"
  local T NAME SCOPE TEMPLATE PARAMS SUB LOCATION RG RECOVERED
  T=$(jq -c ".[$i]" "$ALL")
  NAME=$(echo "$T" | jq -r .name)
  SCOPE=$(echo "$T" | jq -r '.scope // "resourceGroup"')
  TEMPLATE="$REPO_ROOT/$(echo "$T" | jq -r .template)"
  PARAMS="$REPO_ROOT/$(echo "$T" | jq -r .parameters)"
  SUB=$(echo "$T" | jq -r '.subscriptionId // empty')
  LOCATION=$(echo "$T" | jq -r '.location // empty')

  if [ -n "$REUSE_RAW" ] && [ "$(echo "$T" | jq -r .previewOnly)" = "true" ] && [ -s "$REUSE_RAW/$NAME.json" ]; then
    cp "$REUSE_RAW/$NAME.json" "$WORK/$i.json"
    : > "$WORK/$i.reused"
    return 0
  fi

  local WHATIF SCOPE_ARGS INSTANCE ONBOARD_LOCATION
  local PARAM_ARGS=(--parameters "$PARAMS")
  case "$SCOPE" in
    resourceGroup)
      RG=$(echo "$T" | jq -r .resourceGroup)
      WHATIF=(deployment group what-if)
      SCOPE_ARGS=(--resource-group "$RG")
      [ -n "$SUB" ] && SCOPE_ARGS+=(--subscription "$SUB")
      # A new unit whose grant instance creates its RG: preview both
      # together while the RG doesn't exist (see the header). Only units
      # with such an instance pay for the existence check. If the check
      # itself fails, this falls through to the plain what-if, which then
      # blocks on the missing RG: fail closed.
      INSTANCE="$REPO_ROOT/modules/iac-deploy-workloads-nonprod-rg-grant/instances/$NAME.bicepparam"
      if [ -n "$SUB" ] && [ -f "$INSTANCE" ] && grep -qE '^param createAppResourceGroup = true' "$INSTANCE" \
         && [ "$("$AZ" group exists --name "$RG" --subscription "$SUB" --only-show-errors 2>/dev/null)" = "false" ]; then
        if ! ONBOARD_LOCATION=$(bash "$HERE/onboarding-preview.sh" --instance "$INSTANCE" --unit-params "$PARAMS" \
              --unit-name "$NAME" --resource-group "$RG" --out "$WORK/$i.onboarding.json" 2> "$WORK/$i.err"); then
          jq -n --rawfile err "$WORK/$i.err" '{status: "Failed", error: {message: ($err | gsub("\\s+$"; ""))}, changes: []}' > "$WORK/$i.json"
          return 0
        fi
        : > "$WORK/$i.onboarding"
        WHATIF=(deployment sub what-if)
        SCOPE_ARGS=(--subscription "$SUB" --location "$ONBOARD_LOCATION")
        TEMPLATE="$WORK/$i.onboarding.json"
        PARAM_ARGS=()
      fi
      ;;
    subscription)
      # ADR-0007 Phase 4: a subscription unit (its resource groups, budgets,
      # subscription tags, activity-log diagnostics). Both IDs are required:
      # a subscription-scope what-if against the caller's *default*
      # subscription would preview the wrong one silently.
      if [ -z "$SUB" ] || [ -z "$LOCATION" ]; then
        echo "target '${NAME}': subscription scope needs subscriptionId and location" > "$WORK/$i.fatal"
        return 0
      fi
      WHATIF=(deployment sub what-if)
      SCOPE_ARGS=(--subscription "$SUB" --location "$LOCATION")
      ;;
    *)
      # Management-group and tenant scope arrive with the first real
      # landing-zone/ unit (ADR-0007 Phase 5), not speculatively.
      echo "target '${NAME}': scope '${SCOPE}' not supported yet" > "$WORK/$i.fatal"
      return 0
      ;;
  esac

  # --validation-level providerNoRbac (ADR-0008 decision A): plan
  # identities are read-only (Reader + What-If Operator), and the default
  # "provider" validation also checks the caller could actually DEPLOY,
  # which a read-only identity never can. This is the same setting
  # Microsoft's ALZ accelerator requires for its What-If role. It still
  # validates the template and evaluates Azure Policy; it only skips the
  # caller's own write-permission check. Needs az CLI 2.75 or later.
  if ! "$AZ" "${WHATIF[@]}" \
        --validation-level providerNoRbac \
        "${SCOPE_ARGS[@]}" \
        --template-file "$TEMPLATE" \
        ${PARAM_ARGS[@]+"${PARAM_ARGS[@]}"} \
        --no-pretty-print --only-show-errors > "$WORK/$i.json" 2> "$WORK/$i.err"; then
    # az has a bug (seen on 2.88.0, 2026-09-29): when ARM returns a
    # template-based error, its handler tries to re-read an HTTP response
    # body it has already consumed and dies with "The content for this
    # response was already consumed", throwing the real message away. What
    # reaches the report is a Python traceback and nothing about the cause.
    # Twelve units failed this way on a plain AuthorizationFailed and the
    # report said only "unexpected error". Re-run once with --debug, which
    # logs the response before the handler crashes, and recover it.
    if grep -qF 'The content for this response was already consumed' "$WORK/$i.err" \
       || grep -qF 'unexpected error. Here is the traceback' "$WORK/$i.err"; then
      "$AZ" "${WHATIF[@]}" \
        --validation-level providerNoRbac \
        "${SCOPE_ARGS[@]}" \
        --template-file "$TEMPLATE" \
        ${PARAM_ARGS[@]+"${PARAM_ARGS[@]}"} \
        --no-pretty-print --debug > /dev/null 2> "$WORK/$i.debug" || true
      # The one line worth having, e.g.
      #   HttpResponseError: (AuthorizationFailed) The client '...' does not
      #   have authorization to perform action '...' over scope '...'
      #   HttpResponseError: ... or, for other exception types, the
      #   Message: line. `|| true` on both: with pipefail, a grep that finds
      #   nothing fails the assignment, and under set -e that killed this
      #   function before it wrote $i.json, so the whole gate failed to run
      #   instead of reporting a what-if-error (2026-10-30, PR #259: a
      #   disabled subscription raised ResourceExistsError, not
      #   HttpResponseError).
      RECOVERED=$(grep -ohE 'HttpResponseError: \(.*' "$WORK/$i.debug" 2>/dev/null | head -1 | sed 's/^HttpResponseError: //' || true)
      [ -z "$RECOVERED" ] && RECOVERED=$(grep -ohE '^Message: .*' "$WORK/$i.debug" 2>/dev/null | head -1 | sed 's/^Message: //' || true)
      if [ -n "$RECOVERED" ]; then
        printf '%s\n\n(recovered with --debug: the az CLI discarded this error. See ci/what-if-gate/README.md.)\n' \
          "$RECOVERED" > "$WORK/$i.err"
      fi
    fi
    # Feed the failure through the evaluator as a what-if-error so it shows
    # up in the same report as everything else.
    jq -n --rawfile err "$WORK/$i.err" '{status: "Failed", error: {message: ($err | gsub("\\s+$"; ""))}, changes: []}' > "$WORK/$i.json"
    return 0
  fi
  # Failures are never saved: a reused result must be a real plan.
  if [ -n "$SAVE_RAW" ]; then cp "$WORK/$i.json" "$SAVE_RAW/$NAME.json"; fi
}

mkfifo "$WORK/tokens"
exec 3<>"$WORK/tokens"
for ((n = 0; n < CONCURRENCY; n++)); do printf '.' >&3; done
for ((i = 0; i < COUNT; i++)); do
  read -r -n 1 -u 3
  # `|| true`: a call that dies must still hand its token back, or the
  # window shrinks and the loop can hang. Its missing result is caught
  # below, when the evaluator finds no input for it.
  { fetch_one "$i" || true; printf '.' >&3; } &
done
wait
exec 3>&-

# A scope error is a usage error, not a finding: report it and stop, rather
# than evaluating a partial set and implying the rest were clean.
if ls "$WORK"/*.fatal >/dev/null 2>&1; then
  for f in "$WORK"/*.fatal; do echo "::error::$(cat "$f")" >&2; done
  exit 1
fi

REUSED=$(find "$WORK" -maxdepth 1 -name '*.reused' | wc -l | tr -d ' ')
if [ "$REUSED" -gt 0 ]; then
  SNAPSHOT=$(jq -r '"\(.createdAt) (commit \(.sha[0:7]))"' "$REUSE_RAW/meta.json" 2>/dev/null || echo "an unknown time")
  echo "::notice::${REUSED} of ${COUNT} unit(s) judged from saved what-if output taken ${SNAPSHOT}" >&2
  if [ -n "$MARKDOWN_FILE" ]; then
    {
      echo "> ${REUSED} of ${COUNT} previewed unit(s) were judged from the nightly what-if snapshot taken ${SNAPSHOT}, not a fresh what-if: this PR only changes how results are judged. Units it really affects were previewed fresh."
      echo ""
    } >> "$MARKDOWN_FILE"
  fi
fi

verdict() { if [ "$1" -eq 2 ]; then echo "block"; else echo "pass"; fi; }

BLOCKED=0
# Not `seq 0 $((COUNT - 1))`: BSD/macOS seq counts down when COUNT is 0.
for ((i = 0; i < COUNT; i++)); do
  NAME=$(jq -r ".[$i].name" "$ALL")
  MODE=$(jq -r ".[$i].mode // \"managed\"" "$ALL")
  echo "::group::what-if: ${NAME} (${MODE})" >&2
  [ -s "$WORK/$i.err" ] && cat "$WORK/$i.err" >&2
  echo "::endgroup::" >&2
  if [ -e "$WORK/$i.onboarding" ] && [ -n "$MARKDOWN_FILE" ]; then
    printf '> %s: %s\n\n' "\`$NAME\`" "its resource group doesn't exist yet, so this previews its grant instance (the group, its tags and the pipeline's role assignments) and then the unit, at subscription scope, in the order deploy-units applies them." >> "$MARKDOWN_FILE"
  fi

  # Adoption units: private DNS A records whose IP Azure itself keeps up
  # to date (a VNet-integrated Postgres server's) are verified live here and
  # reported as service-managed, not drift (dns-record-owners.sh). The
  # lookup makes no Azure call unless the what-if has an A-record change,
  # and anything it can't verify still blocks.
  OWNED_ARGS=()
  if [ "$MODE" = "adoption" ]; then
    if WHATIF_GATE_AZ="$AZ" bash "$HERE/dns-record-owners.sh" --input "$WORK/$i.json" > "$WORK/$i.owned.json"; then
      OWNED_ARGS=(--owned-records "$WORK/$i.owned.json")
    fi
  fi

  if [ -n "$BASELINE" ] && [ "$(jq -r ".[$i].previewOnly" "$ALL")" = "true" ]; then
    # An unchanged unit in a whole-tenant preview: main's gate and this
    # PR's on the same output (see the header).
    set +e
    bash "$HERE/evaluate-what-if.sh" --input "$WORK/$i.json" --target "$NAME" --mode "$MODE" \
      --allow "$ALLOW" --noise "$NOISE_FILE" ${OWNED_ARGS[@]+"${OWNED_ARGS[@]}"} --markdown "$WORK/$i.md"
    RC=$?
    bash "$BASELINE/evaluate-what-if.sh" --input "$WORK/$i.json" --target "$NAME" --mode "$MODE" \
      --allow "$ALLOW" --noise "$BASELINE/noise.json" ${OWNED_ARGS[@]+"${OWNED_ARGS[@]}"} > /dev/null 2>&1
    MAIN_RC=$?
    set -e
    case "$RC" in 0|2) ;; *) echo "::error::evaluator failed for target '${NAME}' (exit ${RC})" >&2; exit 1 ;; esac
    case "$MAIN_RC" in 0|2) ;; *) echo "::error::main's evaluator failed for target '${NAME}' (exit ${MAIN_RC})" >&2; exit 1 ;; esac
    NOTE=""
    if [ "$RC" -ne "$MAIN_RC" ]; then
      BLOCKED=1
      echo "::error::${NAME}: this PR's gate changes its verdict (main: $(verdict "$MAIN_RC"), this PR: $(verdict "$RC")) on the same what-if output" >&2
      NOTE="> ❌ **Blocks: this PR's gate changes this unit's verdict** (main: $(verdict "$MAIN_RC"), this PR: $(verdict "$RC")) on the same what-if output. The PR doesn't change the unit."
    elif [ "$RC" -eq 2 ]; then
      echo "::warning::${NAME}: blocked under main's gate too; existing drift or a what-if error, not this PR (left to the nightly snapshot)" >&2
      NOTE="> ⚠️ **Not blocking this PR.** The PR doesn't change this unit, and main's gate gives the same verdict on the same what-if output, so these findings predate it. The nightly what-if snapshot reports them."
    fi
    if [ -n "$MARKDOWN_FILE" ]; then
      { [ -z "$NOTE" ] || printf '%s\n\n' "$NOTE"; cat "$WORK/$i.md"; } >> "$MARKDOWN_FILE"
    fi
    continue
  fi

  set +e
  bash "$HERE/evaluate-what-if.sh" --input "$WORK/$i.json" --target "$NAME" --mode "$MODE" \
    --allow "$ALLOW" --noise "$NOISE_FILE" ${OWNED_ARGS[@]+"${OWNED_ARGS[@]}"} ${MD_ARGS[@]+"${MD_ARGS[@]}"}
  RC=$?
  set -e
  case "$RC" in
    0) ;;
    2) BLOCKED=1 ;;
    *) echo "::error::evaluator failed for target '${NAME}' (exit ${RC})" >&2; exit 1 ;;
  esac
done

COMPLETED=1
[ "$BLOCKED" -eq 0 ] || exit 2
exit 0

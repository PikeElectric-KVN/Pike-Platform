#!/usr/bin/env bash
# pike-platform :: .github/actions/canary/canary.sh
#
# Canary releases for build-deploy-api-service (plan B4, strategy 3.3).
# Three modes, set by MODE:
#
#   single   (every deploy that doesn't ask for a canary) Leaves the app as
#            it is, unless a canary run left it in multiple revision mode:
#            then it goes back to single, so the next revision takes all
#            traffic again. An app that never used canary sees one read and
#            no change.
#   prepare  (before the deploy) Turns on multiple revision mode and pins
#            all traffic to the revision serving now, by name. The deploy's
#            new revisions (image, runtime config, probes) then start at 0%.
#            Writes `stable` to GITHUB_OUTPUT; empty for a new app, which
#            has nothing to compare against and deploys as usual.
#   rollout  (after the deploy) The app's latest revision is the canary.
#            Labels it `canary`, runs SMOKE_TEST_COMMAND against its label
#            URL if set, then for each step in STEPS sends that share of
#            traffic to it, waits BAKE_MINUTES, and checks its health:
#              - restarts (RestartCount) above MAX_RESTARTS, or
#              - 5xx above MAX_ERROR_PERCENT of its requests, once it has
#                had at least MIN_REQUESTS (fewer can't be judged; the
#                summary says so).
#            On a breach it sends all traffic back to STABLE, deactivates
#            every other revision and fails. On success the canary takes
#            all traffic and the `stable` label, and the rest are
#            deactivated (they can be reactivated to roll back by hand).
#
# Health comes from the Container App's own metrics, which the deploy
# identity can read (Contributor on its resource group). The strategy's
# App Insights comparison (failure rate and p95 against the stable
# revision) would need a read grant on the domain's shared App Insights;
# it's a later step.
#
# Env: MODE, APP, RG; for rollout also STABLE, STEPS (default 10,50,100),
# BAKE_MINUTES (5), MAX_ERROR_PERCENT (5), MAX_RESTARTS (0),
# MIN_REQUESTS (20), SMOKE_TEST_COMMAND (optional; gets CANARY_URL).
# BAKE_SECONDS overrides BAKE_MINUTES (tests set it to 0).

set -euo pipefail

: "${MODE:?}" "${APP:?}" "${RG:?}"
summary="${GITHUB_STEP_SUMMARY:-/dev/null}"

show() { az containerapp show --name "$APP" --resource-group "$RG" --query "$1" -o tsv; }

set_traffic() {
  az containerapp ingress traffic set --name "$APP" --resource-group "$RG" --revision-weight "$@" --output none
}

# Deactivates every active revision except $1.
deactivate_others() {
  local keep="$1" r
  for r in $(az containerapp revision list --name "$APP" --resource-group "$RG" --query "[?properties.active].name" -o tsv); do
    [ "$r" = "$keep" ] && continue
    az containerapp revision deactivate --name "$APP" --resource-group "$RG" --revision "$r" --output none
  done
}

case "$MODE" in
  single)
    if ! mode=$(show properties.configuration.activeRevisionsMode 2>/dev/null); then
      echo "New app: nothing to set."
      exit 0
    fi
    if [ "$mode" = "Multiple" ]; then
      az containerapp revision set-mode --name "$APP" --resource-group "$RG" --mode single --output none
      echo "Back to single revision mode (an earlier canary run left it multiple)." | tee -a "$summary"
    fi
    ;;

  prepare)
    if ! app=$(az containerapp show --name "$APP" --resource-group "$RG" -o json 2>/dev/null); then
      echo "stable=" >> "$GITHUB_OUTPUT"
      echo "New app: the first deploy takes all traffic; canary starts with the next one." | tee -a "$summary"
      exit 0
    fi
    # The revision serving now: the one with all traffic, by name or as
    # "latest" (single mode, or an app never pinned).
    stable=$(jq -r '
      (.properties.configuration.ingress.traffic // []) as $t
      | ([$t[] | select(.weight == 100 and .revisionName != null) | .revisionName][0])
        // (if any($t[]; .weight == 100 and .latestRevision == true) then .properties.latestRevisionName else empty end)
        // empty' <<<"$app")
    if [ -z "$stable" ]; then
      echo "::error::$APP's traffic is split ($(jq -c '.properties.configuration.ingress.traffic' <<<"$app")): finish or roll back the previous rollout before deploying"
      exit 1
    fi
    if [ "$(jq -r '.properties.configuration.activeRevisionsMode' <<<"$app")" != "Multiple" ]; then
      az containerapp revision set-mode --name "$APP" --resource-group "$RG" --mode multiple --output none
    fi
    set_traffic "$stable=100"
    echo "stable=$stable" >> "$GITHUB_OUTPUT"
    echo "Canary: all traffic pinned to $stable; the new revision starts at 0%." | tee -a "$summary"
    ;;

  rollout)
    steps="${STEPS:-10,50,100}"
    [[ "$steps" =~ ^[0-9]+(,[0-9]+)*$ ]] || { echo "::error::canary-steps must be comma-separated percentages, e.g. 10,50,100"; exit 1; }
    IFS=, read -r -a step_list <<<"$steps"
    prev=0
    for s in "${step_list[@]}"; do
      { [ "$s" -gt "$prev" ] && [ "$s" -le 100 ]; } || { echo "::error::canary-steps must rise from 1 to 100 ($steps)"; exit 1; }
      prev="$s"
    done
    [ "$prev" -eq 100 ] || { echo "::error::canary-steps must end at 100 ($steps)"; exit 1; }
    bake="${BAKE_SECONDS:-$(( ${BAKE_MINUTES:-5} * 60 ))}"
    max_err="${MAX_ERROR_PERCENT:-5}"; max_restarts="${MAX_RESTARTS:-0}"; min_req="${MIN_REQUESTS:-20}"

    if [ -z "${STABLE:-}" ]; then
      echo "No stable revision (a new app): nothing to compare, done."
      exit 0
    fi
    canary=$(show properties.latestRevisionName)
    if [ "$canary" = "$STABLE" ]; then
      echo "No new revision: $STABLE still serves all traffic." | tee -a "$summary"
      exit 0
    fi
    app_id=$(show id)

    rollback() {
      echo "::error::Canary $canary failed: $1. Rolling back to $STABLE."
      set_traffic "$STABLE=100"
      deactivate_others "$STABLE"
      az containerapp revision label remove --name "$APP" --resource-group "$RG" --label canary --output none 2>/dev/null || true
      printf '\n**Rolled back:** %s. All traffic is on %s; %s is deactivated.\n' "$1" "$STABLE" "$canary" >> "$summary"
      exit 1
    }

    az containerapp revision label add --name "$APP" --resource-group "$RG" --label canary --revision "$canary" --yes --output none
    {
      echo "| Canary | \`$canary\` |"
      echo "|---|---|"
      echo "| Stable | \`$STABLE\` |"
      echo "| Steps | $steps, ${bake}s each |"
      echo "| Gate | restarts <= $max_restarts; 5xx <= ${max_err}% once it has $min_req requests |"
    } >> "$summary"

    if [ -n "${SMOKE_TEST_COMMAND:-}" ]; then
      fqdn=$(show properties.configuration.ingress.fqdn)
      CANARY_URL="https://${APP}---canary.${fqdn#*.}"
      export CANARY_URL
      echo "Smoke test against $CANARY_URL"
      bash -c "$SMOKE_TEST_COMMAND" || rollback "the smoke test failed"
    fi

    for s in "${step_list[@]}"; do
      started=$(date -u +%Y-%m-%dT%H:%M:%SZ)
      if [ "$s" -lt 100 ]; then
        set_traffic "$canary=$s" "$STABLE=$(( 100 - s ))"
      else
        set_traffic "$canary=100" "$STABLE=0"
      fi
      echo "$s% to $canary; baking ${bake}s"
      sleep "$bake"

      restarts=$(az monitor metrics list --resource "$app_id" --metric RestartCount --aggregation Total --interval PT1M \
        --start-time "$started" --filter "revisionName eq '$canary'" -o json |
        jq '[.value[0].timeseries[]?.data[]?.total // 0] | add // 0 | floor')
      requests=$(az monitor metrics list --resource "$app_id" --metric Requests --aggregation Total --interval PT1M \
        --start-time "$started" --filter "revisionName eq '$canary' and statusCodeCategory eq '*'" -o json |
        jq '[.value[0].timeseries[]? | {cat: ([.metadatavalues[]? | select(.name.value | ascii_downcase == "statuscodecategory") | .value][0] // ""),
             n: ([.data[]?.total // 0] | add // 0)}]
            | {total: (map(.n) | add // 0 | floor), errors: (map(select(.cat == "5xx") | .n) | add // 0 | floor)}')
      total=$(jq '.total' <<<"$requests"); errors=$(jq '.errors' <<<"$requests")
      echo "| $s% | $total requests, $errors 5xx, $restarts restarts |" >> "$summary"

      [ "$restarts" -le "$max_restarts" ] || rollback "$restarts restart(s) at $s% (allowed $max_restarts)"
      if [ "$total" -ge "$min_req" ]; then
        [ $(( errors * 100 )) -le $(( max_err * total )) ] || rollback "$errors of $total requests were 5xx at $s% (allowed ${max_err}%)"
      else
        echo "Only $total request(s) at $s%: too few to judge the error rate."
      fi
    done

    # A traffic entry holds one label, so adding `stable` to the canary
    # replaces its `canary` label: remove `canary` first (v2.5.0 removed it
    # after, which failed and left the old revision active). Tolerant, like
    # rollback(), so a missing label never stops the promotion.
    az containerapp revision label remove --name "$APP" --resource-group "$RG" --label canary --output none 2>/dev/null || true
    az containerapp revision label add --name "$APP" --resource-group "$RG" --label stable --revision "$canary" --yes --output none
    deactivate_others "$canary"
    printf '\n**Promoted:** %s takes all traffic and the "stable" label; older revisions are deactivated.\n' "$canary" >> "$summary"
    ;;

  *) echo "::error::MODE must be single, prepare or rollout" >&2; exit 2 ;;
esac

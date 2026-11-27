#!/usr/bin/env bash
# pike-platform :: ci/units/deploy-base.sh
#
# The commit deploy-units.yml diffs this merge against: the head of the last
# deploy-units run on main that succeeded, not the previous tip of main.
#
# Why (found 2026-11-13): deploy-units runs one at a time (concurrency group
# deploy-units, cancel-in-progress: false), and GitHub keeps only one run
# waiting per group, so a merge landing while another waits cancels the
# waiting one before any job starts. Diffing against github.event.before
# then left the cancelled merge's units out of every later diff: 12 runs
# were cancelled that way between 2026-10-30 and 11-13, one of them A5's
# change to rg-mdm-dev (ef52020a). From the last successful run, a
# cancelled merge's units roll into the next run, and so do a failed run's:
# a unit that fails is retried on every merge until it deploys or its change
# is reverted, rather than dropped after one try.
#
# Falls back to the previous tip of main (--before), with a warning, when no
# successful run is found in the last 100, the API call fails, or the
# successful run's commit isn't an ancestor of HEAD (main was rewritten);
# and to HEAD~1 when --before is empty, all zeros or not in the clone.
#
# Usage (from the repo root, full history fetched):
#   deploy-base.sh --repo <owner/name> --run-id <this run's id> --before <sha>
# Prints the base commit on stdout and why it was chosen on stderr.
# DEPLOY_BASE_GH overrides the gh binary (tests).

set -euo pipefail

gh_bin="${DEPLOY_BASE_GH:-gh}"
repo="" run_id="" before=""
while [ $# -gt 0 ]; do
  case "$1" in
    --repo) repo="$2"; shift 2 ;;
    --run-id) run_id="$2"; shift 2 ;;
    --before) before="$2"; shift 2 ;;
    *) echo "::error::deploy-base.sh: unknown argument $1" >&2; exit 2 ;;
  esac
done
[ -n "$repo" ] && [ -n "$run_id" ] || { echo "::error::deploy-base.sh: --repo and --run-id are required" >&2; exit 2; }

fallback() {
  if [ -z "$before" ] || [ "$before" = "0000000000000000000000000000000000000000" ] \
     || ! git cat-file -e "${before}^{commit}" 2>/dev/null; then
    before="HEAD~1"
  fi
  echo "::warning::deploy-units: $1; diffing against the previous tip of main ($before) instead. A merge whose run was cancelled or failed before this one may need its units redeployed." >&2
  echo "$before"
  exit 0
}

if ! last=$("$gh_bin" api "repos/$repo/actions/workflows/deploy-units.yml/runs?branch=main&event=push&status=success&per_page=100" \
      --jq "[.workflow_runs[] | select(.id != $run_id and .conclusion == \"success\")][0].head_sha // empty" 2>/dev/null); then
  fallback "couldn't list deploy-units runs"
fi
[ -n "$last" ] || fallback "no successful deploy-units run in the last 100"
git cat-file -e "${last}^{commit}" 2>/dev/null || fallback "the last successful run's commit ${last:0:7} isn't in this clone"
git merge-base --is-ancestor "$last" HEAD || fallback "the last successful run's commit ${last:0:7} isn't an ancestor of HEAD"

skipped=$(git rev-list --count "$last..HEAD")
echo "Diffing from ${last:0:7}, the last successful deploy-units run ($skipped commit(s) up to this merge)." >&2
echo "$last"

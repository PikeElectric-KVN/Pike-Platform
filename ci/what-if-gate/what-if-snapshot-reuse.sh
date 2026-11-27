#!/usr/bin/env bash
# pike-platform :: ci/what-if-gate/what-if-snapshot-reuse.sh
#
# Decides whether a PR's what-if gate may judge preview-only units from the
# nightly what-if snapshot (run-gate.sh --reuse-raw) instead of previewing
# every unit again, and prunes snapshot results that no longer apply.
#
# Why: a PR that changes only how results are judged (noise.json,
# evaluate-what-if.sh) is a global match, so every unit is previewed, though
# what Azure returns can't have changed. That took 30-70 minutes (#259 55,
# #275 33). Judging last night's results with the PR's rules gives the same
# verdicts in about a minute.
#
# Eligible only when ALL hold; otherwise exit 3 and the caller runs the full
# preview as before:
#   - the PR changes at least one judging file, and no other global file
#     (anything else affected-units.sh treats as global: run-gate.sh,
#     bicepconfig.json, unit tooling, ...);
#   - the snapshot is newer than --max-age-hours;
#   - nothing global changed on main since the snapshot's commit.
# Units that did change on main since the snapshot have their saved result
# removed, so run-gate.sh previews them fresh. Live drift since the snapshot
# is not seen by a reused result; the next nightly run sees it.
#
# Usage: what-if-snapshot-reuse.sh --pr-changed <file> --main-changed <file>
#                                  --raw <dir> [--max-age-hours N]
#   --pr-changed    files the PR changes, one per line
#   --main-changed  files changed on main between the snapshot's commit and
#                   the PR's base, one per line
#   --raw           the downloaded snapshot (<unit name>.json + meta.json)
# Env: PIKE_REPO_ROOT, as for affected-units.sh. NOW_EPOCH overrides the
#   clock (tests).
# Exit: 0 eligible (snapshot pruned in place), 3 not eligible, 1 usage error.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
JUDGING_FILES=("ci/what-if-gate/noise.json" "ci/what-if-gate/evaluate-what-if.sh")
PR_CHANGED="" MAIN_CHANGED="" RAW="" MAX_AGE_HOURS=36

while [ $# -gt 0 ]; do
  case "$1" in
    --pr-changed) PR_CHANGED="${2:-}"; shift 2 ;;
    --main-changed) MAIN_CHANGED="${2:-}"; shift 2 ;;
    --raw) RAW="${2:-}"; shift 2 ;;
    --max-age-hours) MAX_AGE_HOURS="${2:-}"; shift 2 ;;
    *) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
  esac
done
if [ ! -f "$PR_CHANGED" ] || [ ! -f "$MAIN_CHANGED" ] || [ ! -d "$RAW" ]; then
  echo "::error::Usage: what-if-snapshot-reuse.sh --pr-changed <file> --main-changed <file> --raw <dir>" >&2
  exit 1
fi

not_eligible() { echo "Full preview: $1"; exit 3; }

WORK="$(mktemp -d)"
# Fail closed: under bash 3.2 (macOS) a fatal error in a script with an
# EXIT trap exits 0, which here would mean "reuse". COMPLETED is set only
# at the very end (same as run-gate.sh).
COMPLETED=""
# shellcheck disable=SC2329  # invoked by the EXIT trap
on_exit() {
  local rc=$?
  rm -rf "$WORK"
  if [ -z "$COMPLETED" ] && [ "$rc" -eq 0 ]; then
    echo "::error::what-if-snapshot-reuse aborted before finishing; treating as a failure" >&2
    rc=1
  fi
  exit "$rc"
}
trap on_exit EXIT

is_judging() { local f; for f in "${JUDGING_FILES[@]}"; do [ "$1" = "$f" ] && return 0; done; return 1; }

judging=0
: > "$WORK/pr-other"
while IFS= read -r f; do
  [ -z "$f" ] && continue
  if is_judging "$f"; then judging=1; else echo "$f" >> "$WORK/pr-other"; fi
done < "$PR_CHANGED"
[ "$judging" -eq 1 ] || not_eligible "the PR changes no judging file (${JUDGING_FILES[*]})"

if [ -s "$WORK/pr-other" ]; then
  bash "$HERE/../units/affected-units.sh" --changed "$WORK/pr-other" > "$WORK/pr-other.json" 2>/dev/null \
    || not_eligible "couldn't compute what the PR's other files affect"
  [ "$(jq -r .global "$WORK/pr-other.json")" = "false" ] \
    || not_eligible "the PR also changes a global file that changes what-if output, not just its judging"
fi

[ -s "$RAW/meta.json" ] || not_eligible "the snapshot has no meta.json"
created=$(jq -r '.createdAt // empty' "$RAW/meta.json")
[ -n "$created" ] || not_eligible "the snapshot's meta.json has no createdAt"
created_epoch=$(date -u -d "$created" +%s 2>/dev/null || date -u -j -f "%Y-%m-%dT%H:%M:%SZ" "$created" +%s 2>/dev/null) \
  || not_eligible "couldn't read the snapshot time '$created'"
now="${NOW_EPOCH:-$(date -u +%s)}"
age_hours=$(( (now - created_epoch) / 3600 ))
[ "$age_hours" -lt "$MAX_AGE_HOURS" ] || not_eligible "the snapshot is ${age_hours}h old (limit ${MAX_AGE_HOURS}h)"

if [ -s "$MAIN_CHANGED" ]; then
  bash "$HERE/../units/affected-units.sh" --changed "$MAIN_CHANGED" > "$WORK/main.json" 2>/dev/null \
    || not_eligible "couldn't compute what changed on main since the snapshot"
  [ "$(jq -r .global "$WORK/main.json")" = "false" ] \
    || not_eligible "a global file changed on main since the snapshot"
  pruned=0
  while IFS= read -r name; do
    if [ -f "$RAW/$name.json" ]; then rm -f "$RAW/$name.json"; pruned=$((pruned + 1)); fi
  done < <(jq -r '.units[] | select((.previewOnly // false) | not) | .name' "$WORK/main.json")
  echo "Pruned ${pruned} unit(s) changed on main since the snapshot; they'll be previewed fresh."
fi

echo "Reusing the snapshot from ${created} (${age_hours}h old)."
COMPLETED=1
exit 0

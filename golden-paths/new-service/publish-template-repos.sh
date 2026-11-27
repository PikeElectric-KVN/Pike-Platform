#!/usr/bin/env bash
# pike-platform :: golden-paths/new-service/publish-template-repos.sh
#
# Publishes golden-paths/new-service/templates/<archetype>/ as the GitHub
# template repos resolve-archetype.sh names (<org>/pike-new-service-<archetype>),
# which .github/workflows/repo-request.yml creates new app repos from. The
# folders here are the source of truth; the template repos are copies.
#
# An org-level write: run by an org owner (or someone allowed to create
# repos in the org), never by a pipeline or an agent. --dry-run (the
# default) prints what it would do and changes nothing; --apply does it.
# Re-running --apply updates an existing template repo to match the folder.
#
# Usage: publish-template-repos.sh [--org PikeElectric] [--apply] [archetype...]
#   archetypes default to every folder under templates/.
# Needs: gh (signed in), git.

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ORG="PikeElectric"
APPLY=false
ARCHETYPES=()

while [ $# -gt 0 ]; do
  case "$1" in
    --org) ORG="${2:?--org needs a value}"; shift 2 ;;
    --apply) APPLY=true; shift ;;
    --dry-run) APPLY=false; shift ;;
    -*) echo "::error::Unknown argument: $1" >&2; exit 1 ;;
    *) ARCHETYPES+=("$1"); shift ;;
  esac
done
if [ ${#ARCHETYPES[@]} -eq 0 ]; then
  for d in "$HERE"/templates/*/; do ARCHETYPES+=("$(basename "$d")"); done
fi

run() { if $APPLY; then "$@"; else echo "would run: $*"; fi; }

for archetype in "${ARCHETYPES[@]}"; do
  src="$HERE/templates/$archetype"
  [ -d "$src" ] || { echo "::error::No template folder $src" >&2; exit 1; }
  # The same name resolve-archetype.sh resolves to, so the two can't drift.
  repo=$(ARCHETYPE="$archetype" ORG="$ORG" bash "$HERE/../github-repo-request/resolve-archetype.sh")
  echo "== $archetype -> $repo"
  if ! gh api "repos/$repo" --silent 2>/dev/null; then
    run gh repo create "$repo" --private --description "Pike golden-path template: $archetype (source: pike-platform golden-paths/new-service/templates/$archetype)"
  fi
  run gh api --method PATCH "repos/$repo" -F is_template=true --silent
  if $APPLY; then
    work=$(mktemp -d)
    git clone -q "https://github.com/$repo.git" "$work/repo" 2>/dev/null || git init -q -b main "$work/repo"
    find "$work/repo" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
    cp -R "$src"/. "$work/repo"/
    git -C "$work/repo" add -A
    if git -C "$work/repo" diff --cached --quiet; then
      echo "   up to date"
    else
      git -C "$work/repo" commit -q -m "Sync from pike-platform golden-paths/new-service/templates/$archetype"
      git -C "$work/repo" remote get-url origin >/dev/null 2>&1 || git -C "$work/repo" remote add origin "https://github.com/$repo.git"
      git -C "$work/repo" push -q origin HEAD:main
      echo "   pushed"
    fi
    rm -rf "$work"
  else
    echo "would sync $src -> $repo (main)"
  fi
done

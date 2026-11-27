#!/usr/bin/env bash
# Applies .github/rulesets/*.json to a repository, creating each ruleset or
# updating the one with the same name. Idempotent: running it twice changes
# nothing the second time.
#
# Usage: ci/github/apply-rulesets.sh [--dry-run] [owner/repo]
#   --dry-run  print what would be created or updated, change nothing
#
# Needs a GitHub token with admin on the repository (repo admins and org
# owners only). Run by a person, never by a workflow: a pipeline that can
# rewrite main's rules can switch off the checks that gate it.
set -euo pipefail

DRY_RUN=false
if [[ "${1:-}" == "--dry-run" ]]; then DRY_RUN=true; shift; fi
REPO="${1:-PikeElectric/pike-platform}"
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.github/rulesets" && pwd)"

existing="$(gh api "repos/$REPO/rulesets" --paginate --jq '.[] | "\(.name)\t\(.id)"')"

for file in "$DIR"/*.json; do
  name="$(jq -r .name "$file")"
  id="$(awk -F'\t' -v n="$name" '$1 == n { print $2 }' <<<"$existing")"
  if [[ -z "$id" ]]; then
    echo "create ruleset '$name' from $(basename "$file")"
    $DRY_RUN || gh api --method POST "repos/$REPO/rulesets" --input "$file" --jq '"  created id \(.id)"'
  else
    echo "update ruleset '$name' (id $id) from $(basename "$file")"
    $DRY_RUN || gh api --method PUT "repos/$REPO/rulesets/$id" --input "$file" --jq '"  updated id \(.id)"'
  fi
done

#!/usr/bin/env bash
# pike-platform :: golden-paths/build-deploy/release/promote.sh
#
# Moves the major tag (v2) to an existing release vX.Y.Z, so every app
# repo calling build-deploy-*.yml@v2 gets it on its next deploy. This is
# the step release.sh leaves out on purpose (plan item B0b).
#
# Moving forward needs the URL of a successful deploy run in one app repo
# that called the workflow at @vX.Y.Z exactly. The script can't read
# that run (app repos are private to this token), so it checks the URL's
# shape and records it in the major tag's message: the promoter is
# vouching for it, and the tag says who did and with what evidence.
#
# Moving back to an older release is the rollback and needs no run URL.
#
# Refuses: a version that isn't an annotated tag on origin (releases are
# made by release.sh, never by hand), a release whose internal refs aren't
# pinned to its own tag, and a major tag that already points there.
#
# Usage (from the repo root, with origin's tags fetched):
#   promote.sh vX.Y.Z [canary-run-url]
# Run by hand by a cloud-team admin from a clean checkout of origin/main
# with their own gh login: only admins and cloud-engineers may push v*
# tags (tags-release-create), and the release commit edits workflow files,
# which no workflow token here can push. Manual by design (Joel,
# 2026-11-15; GAPS #198).
# Force-pushes one tag (the major) to origin and nothing else.

set -euo pipefail

version="${1:-}"
canary="${2:-}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

fail() { echo "::error::$*" >&2; exit 1; }

[[ "$version" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "version must look like v2.0.0, got '$version'"
major="${version%%.*}"

[ "$(git cat-file -t "refs/tags/$version" 2>/dev/null)" = "tag" ] \
  || fail "$version is not a release: no annotated tag $version (run release.sh first)"
[ -n "$(git ls-remote --tags origin "refs/tags/$version")" ] || fail "$version is not on origin"
target="$(git rev-parse "$version^{commit}")"

# The tagged tree must call its own actions at $version; check it as
# release.sh did, in a scratch checkout of the tag.
tree="$(mktemp -d)"
trap 'rm -rf "$tree"' EXIT
git archive "$version" .github | tar -x -C "$tree"
"$here/pin-internal-refs.sh" --check "$version" "$tree" \
  || fail "$version's internal refs aren't pinned to $version; it wasn't made by release.sh"

current=""
if git rev-parse -q --verify "refs/tags/$major" >/dev/null; then
  current="$(git rev-parse "$major^{commit}")"
fi
[ "$current" != "$target" ] || fail "$major already points at $version"

# The release the major tag points at now, if any (the highest vN.x.y on
# that commit).
from="$(if [ -n "$current" ]; then git tag --points-at "$current" --list "$major.*.*" | sort -V | tail -n1; fi)"

rollback=false
if [ -n "$from" ] && [ "$(printf '%s\n%s\n' "$from" "$version" | sort -V | head -n1)" = "$version" ]; then
  rollback=true
fi

if $rollback; then
  message="build-deploy workflows $major -> $version (rollback from $from)"
else
  [[ "$canary" =~ ^https://github\.com/PikeElectric/[A-Za-z0-9._-]+/actions/runs/[0-9]+(/attempts/[0-9]+)?/?$ ]] \
    || fail "promoting needs the URL of a successful deploy run on @$version (https://github.com/PikeElectric/<repo>/actions/runs/<id>), got '$canary'"
  message="build-deploy workflows $major -> $version (canary: $canary)"
fi

git tag -fa "$major" "$target" -m "$message"
git push -q --force origin "refs/tags/$major"

{
  echo "**$major** now points at **$version** (\`${target:0:7}\`), was ${from:-nothing}."
  if $rollback; then echo; echo "Rollback: callers on @$major get $version on their next deploy."; fi
  if [ -n "$canary" ]; then echo; echo "Canary run: $canary"; fi
} >> "${GITHUB_STEP_SUMMARY:-/dev/null}"
echo "$message"

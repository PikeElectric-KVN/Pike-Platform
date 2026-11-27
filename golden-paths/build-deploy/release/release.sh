#!/usr/bin/env bash
# pike-platform :: golden-paths/build-deploy/release/release.sh
#
# Cuts a release of the reusable build & deploy workflows: creates the
# annotated tag vX.Y.Z and pushes it. It never touches the major tag
# (v2). Callers pinned to @v2 see nothing until promote.sh moves v2,
# after one app has deployed on @vX.Y.Z exactly (plan item B0b).
#
# Pinning internal refs. `uses:` can't take an expression, so a
# workflow can't say "my own ref" when it calls one of pike-platform's
# composite actions or reusable workflows (experiment 0002). A tagged
# workflow whose actions said @main or @v2 would run whatever those point
# at later, and a canary on @vX.Y.Z wouldn't prove anything. So every
# `uses: PikeElectric/pike-platform/.github/{actions,workflows}/...@<ref>`
# under .github/ is rewritten to @vX.Y.Z in a release commit on top of
# the current commit, and the tag points at that commit. main keeps its
# own refs; the release commit is reachable only through the tag. With
# no internal refs the tag goes on the current commit, as before.
#
# Usage (from the repo root, with origin's tags fetched):
#   release.sh vX.Y.Z
# Run by hand by a cloud-team admin from a clean checkout of origin/main
# with their own gh login: only admins and cloud-engineers may push v*
# tags (tags-release-create), and the release commit edits workflow files,
# which no workflow token here can push. Manual by design (Joel,
# 2026-11-15; GAPS #198).
# Pushes one tag to origin and nothing else.

set -euo pipefail

version="${1:-}"
changelog="golden-paths/build-deploy/CHANGELOG.md"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

fail() { echo "::error::$*" >&2; exit 1; }

[[ "$version" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "version must look like v2.0.0, got '$version'"
major="${version%%.*}"

if git rev-parse -q --verify "refs/tags/$version" >/dev/null \
  || [ -n "$(git ls-remote --tags origin "refs/tags/$version")" ]; then
  fail "$version already exists; releases are never moved"
fi
grep -qE "^## ${version}( |\$)" "$changelog" \
  || fail "$changelog has no '## $version' heading (rename '(unreleased)' in the release PR)"

base="$(git rev-parse HEAD)"

"$here/pin-internal-refs.sh" "$version" .
if ! git diff --quiet; then
  git commit -qam "build-deploy workflows $version: pin internal refs to $version" \
    -m "Release commit, reachable only through the $version tag. main keeps its own refs."
fi
"$here/pin-internal-refs.sh" --check "$version" .

git tag -a "$version" -m "build-deploy workflows $version"
git push -q origin "refs/tags/$version"

commit="$(git rev-parse --short "$version^{commit}")"
current="$(git ls-remote --tags origin "refs/tags/$major^{}" | cut -c1-7)"
{
  echo "Released **$version** at \`$commit\` (built on \`${base:0:7}\`)."
  echo
  echo "\`$major\` was not moved (still \`${current:-none}\`). Next: deploy one app with"
  echo "\`build-deploy-*.yml@$version\`, then run **promote.sh** with \`$version\`"
  echo "and the URL of that app's successful run."
} >> "${GITHUB_STEP_SUMMARY:-/dev/null}"
echo "Released $version at $commit; $major not moved."
